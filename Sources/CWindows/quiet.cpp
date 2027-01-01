#include "common.h"
#include <audiopolicy.h>
#include <mmdeviceapi.h>
#include <set>
#include <sstream>
#pragma comment(lib, "ole32.lib")

namespace {
const PROPERTYKEY formFactorKey = {{0x1da5d803, 0xd492, 0x4edd, {0x8c, 0x23, 0xe0, 0xc0, 0xff, 0xee, 0x7f, 0x0e}}, 0};

bool speakers(Com<IMMDevice> &device) {
    useCom();
    Com<IMMDeviceEnumerator> all;
    if (FAILED(CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr, CLSCTX_ALL, IID_PPV_ARGS(all.out())))) return false;
    return SUCCEEDED(all->GetDefaultAudioEndpoint(eRender, eConsole, device.out()));
}

template <class Each> void eachSession(Each each) {
    Com<IMMDevice> device;
    if (!speakers(device)) return;
    Com<IAudioSessionManager2> manager;
    if (FAILED(device->Activate(__uuidof(IAudioSessionManager2), CLSCTX_ALL, nullptr, reinterpret_cast<void **>(manager.out())))) return;
    Com<IAudioSessionEnumerator> sessions;
    if (FAILED(manager->GetSessionEnumerator(sessions.out()))) return;
    int count = 0;
    sessions->GetCount(&count);
    for (int i = 0; i < count; i++) {
        Com<IAudioSessionControl> plain;
        Com<IAudioSessionControl2> control;
        Com<ISimpleAudioVolume> volume;
        if (FAILED(sessions->GetSession(i, plain.out()))) continue;
        if (FAILED(plain->QueryInterface(IID_PPV_ARGS(control.out())))) continue;
        if (FAILED(plain->QueryInterface(IID_PPV_ARGS(volume.out())))) continue;
        LPWSTR id = nullptr;
        if (FAILED(control->GetSessionIdentifier(&id)) || !id) continue;
        std::string name = narrow(id);
        CoTaskMemFree(id);
        each(control, volume, name);
    }
}
}

int32_t mw_output_form_factor(void) {
    Com<IMMDevice> device;
    if (!speakers(device)) return -1;
    Com<IPropertyStore> store;
    if (FAILED(device->OpenPropertyStore(STGM_READ, store.out()))) return -1;
    PROPVARIANT value;
    PropVariantInit(&value);
    int32_t form = -1;
    if (SUCCEEDED(store->GetValue(formFactorKey, &value)) && value.vt == VT_UI4) form = (int32_t)value.ulVal;
    PropVariantClear(&value);
    return form;
}

char *mw_quiet_others(void) {
    std::string muted;
    DWORD self = GetCurrentProcessId();
    eachSession([&](Com<IAudioSessionControl2> &control, Com<ISimpleAudioVolume> &volume, const std::string &name) {
        DWORD process = 0;
        AudioSessionState state = AudioSessionStateInactive;
        BOOL isMuted = FALSE;
        control->GetProcessId(&process);
        control->GetState(&state);
        volume->GetMute(&isMuted);
        if (process == self || control->IsSystemSoundsSession() == S_OK || state != AudioSessionStateActive || isMuted) return;
        if (SUCCEEDED(volume->SetMute(TRUE, nullptr))) muted += name + "\n";
    });
    return copied(muted);
}

void mw_unquiet(const char *names) {
    std::set<std::string> wanted;
    std::istringstream lines(names ? names : "");
    for (std::string line; std::getline(lines, line);) if (!line.empty()) wanted.insert(line);
    if (wanted.empty()) return;
    eachSession([&](Com<IAudioSessionControl2> &, Com<ISimpleAudioVolume> &volume, const std::string &name) {
        if (wanted.count(name)) volume->SetMute(FALSE, nullptr);
    });
}
