#include "common.h"
#include <algorithm>
#include <mfapi.h>
#include <mferror.h>
#include <mftransform.h>
#include <vector>
#include <wmcodecdsp.h>

#pragma comment(lib, "mfuuid.lib")
#pragma comment(lib, "wmcodecdspuuid.lib")
#pragma comment(lib, "ole32.lib")

namespace {
// Some copies of Windows come without the media parts, so they are only looked for when needed.
struct Media {
    HMODULE library = LoadLibraryExW(L"mfplat.dll", nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32);
#define FN(name) decltype(&::name) name = library ? reinterpret_cast<decltype(&::name)>(GetProcAddress(library, #name)) : nullptr
    FN(MFStartup);
    FN(MFCreateMediaType);
    FN(MFCreateSample);
    FN(MFCreateMemoryBuffer);
#undef FN
    bool works = MFStartup && MFCreateMediaType && MFCreateSample && MFCreateMemoryBuffer && SUCCEEDED(MFStartup(MF_VERSION, MFSTARTUP_LITE));
};

const UINT32 rate = 32000, bytesEachSecond = 5000;

bool choose(IMFTransform *encoder) {
    Com<IMFMediaType> best;
    UINT32 bestBytes = UINT32_MAX;
    for (DWORD i = 0;; i++) {
        Com<IMFMediaType> type;
        if (FAILED(encoder->GetOutputAvailableType(0, i, type.out()))) break;
        GUID kind{};
        UINT32 channels = 0, speed = 0, bytes = 0;
        type->GetGUID(MF_MT_SUBTYPE, &kind);
        type->GetUINT32(MF_MT_AUDIO_NUM_CHANNELS, &channels);
        type->GetUINT32(MF_MT_AUDIO_SAMPLES_PER_SECOND, &speed);
        type->GetUINT32(MF_MT_AUDIO_AVG_BYTES_PER_SECOND, &bytes);
        if (kind != MFAudioFormat_MP3 || channels != 1 || speed != rate || bytes < bytesEachSecond || bytes >= bestBytes) continue;
        bestBytes = bytes;
        *best.out() = type.p;
        type.p->AddRef();
    }
    return best && SUCCEEDED(encoder->SetOutputType(0, best.p, 0));
}

bool take(const Media &media, IMFTransform *encoder, std::vector<uint8_t> &all) {
    MFT_OUTPUT_STREAM_INFO info{};
    if (FAILED(encoder->GetOutputStreamInfo(0, &info))) return false;
    for (;;) {
        Com<IMFSample> sample;
        Com<IMFMediaBuffer> room;
        MFT_OUTPUT_DATA_BUFFER out{};
        if (!(info.dwFlags & MFT_OUTPUT_STREAM_PROVIDES_SAMPLES)) {
            if (FAILED(media.MFCreateSample(sample.out())) || FAILED(media.MFCreateMemoryBuffer(std::max<DWORD>(info.cbSize, 8192), room.out())) || FAILED(sample->AddBuffer(room.p))) return false;
            out.pSample = sample.p;
        }
        DWORD status = 0;
        HRESULT result = encoder->ProcessOutput(0, 1, &out, &status);
        if (out.pEvents) out.pEvents->Release();
        if (!sample.p && out.pSample) *sample.out() = out.pSample;
        if (result == MF_E_TRANSFORM_NEED_MORE_INPUT) return true;
        Com<IMFMediaBuffer> made;
        BYTE *data = nullptr;
        DWORD size = 0;
        if (FAILED(result) || !sample || FAILED(sample->ConvertToContiguousBuffer(made.out())) || FAILED(made->Lock(&data, nullptr, &size))) return false;
        all.insert(all.end(), data, data + size);
        made->Unlock();
    }
}

bool squeeze(const Media &media, const std::vector<int16_t> &sound, std::vector<uint8_t> &all) {
    Com<IMFTransform> encoder;
    Com<IMFMediaType> type;
    if (FAILED(CoCreateInstance(CLSID_MP3ACMCodecWrapper, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(encoder.out()))) || !choose(encoder.p)) return false;
    if (FAILED(media.MFCreateMediaType(type.out()))) return false;
    type->SetGUID(MF_MT_MAJOR_TYPE, MFMediaType_Audio);
    type->SetGUID(MF_MT_SUBTYPE, MFAudioFormat_PCM);
    type->SetUINT32(MF_MT_AUDIO_NUM_CHANNELS, 1);
    type->SetUINT32(MF_MT_AUDIO_SAMPLES_PER_SECOND, rate);
    type->SetUINT32(MF_MT_AUDIO_BITS_PER_SAMPLE, 16);
    type->SetUINT32(MF_MT_AUDIO_BLOCK_ALIGNMENT, 2);
    type->SetUINT32(MF_MT_AUDIO_AVG_BYTES_PER_SECOND, rate * 2);
    if (FAILED(encoder->SetInputType(0, type.p, 0))) return false;
    encoder->ProcessMessage(MFT_MESSAGE_NOTIFY_BEGIN_STREAMING, 0);
    encoder->ProcessMessage(MFT_MESSAGE_NOTIFY_START_OF_STREAM, 0);
    for (size_t at = 0; at < sound.size();) {
        size_t count = std::min<size_t>(rate, sound.size() - at);
        Com<IMFSample> sample;
        Com<IMFMediaBuffer> buffer;
        BYTE *data = nullptr;
        DWORD bytes = (DWORD)(count * 2);
        if (FAILED(media.MFCreateSample(sample.out())) || FAILED(media.MFCreateMemoryBuffer(bytes, buffer.out())) || FAILED(buffer->Lock(&data, nullptr, nullptr))) return false;
        memcpy(data, sound.data() + at, bytes);
        buffer->Unlock();
        buffer->SetCurrentLength(bytes);
        sample->AddBuffer(buffer.p);
        sample->SetSampleTime((LONGLONG)at * 10000000 / rate);
        sample->SetSampleDuration((LONGLONG)count * 10000000 / rate);
        if (FAILED(encoder->ProcessInput(0, sample.p, 0)) || !take(media, encoder.p, all)) return false;
        at += count;
    }
    encoder->ProcessMessage(MFT_MESSAGE_NOTIFY_END_OF_STREAM, 0);
    return SUCCEEDED(encoder->ProcessMessage(MFT_MESSAGE_COMMAND_DRAIN, 0)) && take(media, encoder.p, all) && !all.empty();
}
}

uint8_t *mw_squeeze(const float *samples, int32_t count, int32_t *size) {
    static const Media media;
    if (!media.works || count < 1) return nullptr;
    // The encoder starts at 32 kHz, so a point is added halfway between every two.
    std::vector<int16_t> sound((size_t)count * 2);
    auto whole = [](float x) { return (int16_t)(std::clamp(x, -1.0f, 1.0f) * 32767); };
    for (int32_t i = 0; i < count; i++) {
        sound[(size_t)i * 2] = whole(samples[i]);
        sound[(size_t)i * 2 + 1] = whole((samples[i] + samples[std::min(i + 1, count - 1)]) / 2);
    }
    std::vector<uint8_t> all;
    HRESULT com = CoInitializeEx(nullptr, COINIT_MULTITHREADED);
    bool done = squeeze(media, sound, all);
    if (SUCCEEDED(com)) CoUninitialize();
    auto out = done ? static_cast<uint8_t *>(malloc(all.size())) : nullptr;
    if (!out) return nullptr;
    memcpy(out, all.data(), all.size());
    *size = (int32_t)all.size();
    return out;
}

void mw_free_sound(uint8_t *sound) { free(sound); }
