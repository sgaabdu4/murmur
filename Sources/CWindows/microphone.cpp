#include "common.h"
#include "parts.h"
#include <audioclient.h>
#include <mmdeviceapi.h>
#include <functiondiscoverykeys_devpkey.h>
#include <atomic>
#include <thread>

namespace {
const CLSID enumeratorClass = __uuidof(MMDeviceEnumerator);

struct Microphone {
    HANDLE ready = CreateEventW(nullptr, FALSE, FALSE, nullptr);
    HANDLE opened = CreateEventW(nullptr, TRUE, FALSE, nullptr);
    std::atomic<bool> stopping{false};
    bool works = false;
    std::wstring id;
    MwSound sound = nullptr;
    void *context = nullptr;
    std::thread thread;

    ~Microphone() {
        CloseHandle(ready);
        CloseHandle(opened);
    }

    bool open(Com<IAudioClient> &client, Com<IAudioCaptureClient> &capture) {
        Com<IMMDeviceEnumerator> all;
        if (FAILED(CoCreateInstance(enumeratorClass, nullptr, CLSCTX_ALL, IID_PPV_ARGS(all.out())))) return false;
        Com<IMMDevice> device;
        DWORD state = 0;
        bool found = !id.empty() && SUCCEEDED(all->GetDevice(id.c_str(), device.out())) && SUCCEEDED(device->GetState(&state)) && state == DEVICE_STATE_ACTIVE;
        if (!found && FAILED(all->GetDefaultAudioEndpoint(eCapture, eConsole, device.out()))) return false;
        if (FAILED(device->Activate(__uuidof(IAudioClient), CLSCTX_ALL, nullptr, reinterpret_cast<void **>(client.out())))) return false;
        WAVEFORMATEX format{};
        format.wFormatTag = WAVE_FORMAT_IEEE_FLOAT;
        format.nChannels = 1;
        format.nSamplesPerSec = 16000;
        format.wBitsPerSample = 32;
        format.nBlockAlign = 4;
        format.nAvgBytesPerSec = 64000;
        const DWORD flags = AUDCLNT_STREAMFLAGS_EVENTCALLBACK | AUDCLNT_STREAMFLAGS_AUTOCONVERTPCM | AUDCLNT_STREAMFLAGS_SRC_DEFAULT_QUALITY;
        return SUCCEEDED(client->Initialize(AUDCLNT_SHAREMODE_SHARED, flags, 1000000, 0, &format, nullptr))
            && SUCCEEDED(client->SetEventHandle(ready))
            && SUCCEEDED(client->GetService(IID_PPV_ARGS(capture.out())))
            && SUCCEEDED(client->Start());
    }

    void listen() {
        CoInitializeEx(nullptr, COINIT_MULTITHREADED);
        {
            Com<IAudioClient> client;
            Com<IAudioCaptureClient> capture;
            works = open(client, capture);
            SetEvent(opened);
            std::vector<float> quiet;
            bool alive = works;
            while (alive && !stopping) {
                WaitForSingleObject(ready, 200);
                UINT32 waiting = 0;
                while ((alive = SUCCEEDED(capture->GetNextPacketSize(&waiting))) && waiting) {
                    BYTE *data = nullptr;
                    UINT32 frames = 0;
                    DWORD flags = 0;
                    alive = SUCCEEDED(capture->GetBuffer(&data, &frames, &flags, nullptr, nullptr));
                    if (!alive) break;
                    if (flags & AUDCLNT_BUFFERFLAGS_SILENT) {
                        quiet.assign(frames, 0);
                        sound(context, quiet.data(), (int32_t)frames);
                    } else {
                        sound(context, reinterpret_cast<const float *>(data), (int32_t)frames);
                    }
                    capture->ReleaseBuffer(frames);
                }
            }
            if (works) client->Stop();
        }
        CoUninitialize();
    }
};
}

std::vector<std::pair<std::wstring, std::wstring>> microphones() {
    std::vector<std::pair<std::wstring, std::wstring>> found;
    useCom();
    Com<IMMDeviceEnumerator> all;
    Com<IMMDeviceCollection> devices;
    UINT count = 0;
    if (FAILED(CoCreateInstance(enumeratorClass, nullptr, CLSCTX_ALL, IID_PPV_ARGS(all.out())))) return found;
    if (FAILED(all->EnumAudioEndpoints(eCapture, DEVICE_STATE_ACTIVE, devices.out())) || FAILED(devices->GetCount(&count))) return found;
    for (UINT i = 0; i < count; i++) {
        Com<IMMDevice> device;
        Com<IPropertyStore> about;
        LPWSTR id = nullptr;
        if (FAILED(devices->Item(i, device.out())) || FAILED(device->GetId(&id))) continue;
        PROPVARIANT name;
        PropVariantInit(&name);
        if (SUCCEEDED(device->OpenPropertyStore(STGM_READ, about.out())) && SUCCEEDED(about->GetValue(PKEY_Device_FriendlyName, &name)) && name.vt == VT_LPWSTR)
            found.push_back({id, name.pwszVal});
        PropVariantClear(&name);
        CoTaskMemFree(id);
    }
    return found;
}

void *mw_microphone_start(const char *id, MwSound sound, void *context) {
    auto microphone = new Microphone;
    microphone->id = wide(id);
    microphone->sound = sound;
    microphone->context = context;
    microphone->thread = std::thread([microphone] { microphone->listen(); });
    WaitForSingleObject(microphone->opened, INFINITE);
    if (microphone->works) return microphone;
    mw_microphone_stop(microphone);
    return nullptr;
}

void mw_microphone_stop(void *handle) {
    auto microphone = static_cast<Microphone *>(handle);
    microphone->stopping = true;
    SetEvent(microphone->ready);
    microphone->thread.join();
    delete microphone;
}
