#include "common.h"
#include <atomic>
#include <thread>

namespace {
std::atomic<int32_t> chosen{VK_RCONTROL};
MwKey tell = nullptr;
bool down = false;
ULONGLONG downAt = 0;
// An unused key code. Pressing it stops a lone right Alt from opening the app's menu.
const USHORT nothingKey = 0xE8;

void listenToMouse(HWND window, bool on) {
    RAWINPUTDEVICE mouse{1, 2, (DWORD)(on ? RIDEV_INPUTSINK : RIDEV_REMOVE), on ? window : nullptr};
    RegisterRawInputDevices(&mouse, 1, sizeof(mouse));
}

int sided(const RAWKEYBOARD &key) {
    switch (key.VKey) {
    case VK_CONTROL: return key.Flags & RI_KEY_E0 ? VK_RCONTROL : VK_LCONTROL;
    case VK_MENU: return key.Flags & RI_KEY_E0 ? VK_RMENU : VK_LMENU;
    case VK_SHIFT: return key.MakeCode == 0x36 ? VK_RSHIFT : VK_LSHIFT;
    default: return key.VKey;
    }
}

bool othersHeld(int key) {
    for (int other : {VK_LSHIFT, VK_RSHIFT, VK_LCONTROL, VK_RCONTROL, VK_LMENU, VK_RMENU, VK_LWIN, VK_RWIN}) {
        // Alt Gr also presses left Ctrl.
        if (other == key || (key == VK_RMENU && other == VK_LCONTROL)) continue;
        if (GetAsyncKeyState(other) & 0x8000) return true;
    }
    return false;
}

void letGo(HWND window, MwKeyEvent event, double held) {
    down = false;
    listenToMouse(window, false);
    tell(event, held);
}

// After this long the key is being held to talk, so a click or key press must not throw the words away.
void othersUsed(HWND window) {
    if (down && GetTickCount64() - downAt < 600) letGo(window, MW_KEY_USED_AS_SHORTCUT, 0);
}

void keyMoved(HWND window, const RAWKEYBOARD &raw) {
    int key = sided(raw);
    bool isUp = raw.Flags & RI_KEY_BREAK;
    int mine = chosen;
    if (raw.VKey == nothingKey || raw.VKey == 0xFF) return;
    if (key != mine) {
        bool isAltGr = mine == VK_RMENU && key == VK_LCONTROL;
        if (!isUp && !isAltGr) othersUsed(window);
        return;
    }
    if (isUp) {
        if (down) letGo(window, MW_KEY_RELEASED, (GetTickCount64() - downAt) / 1000.0);
        return;
    }
    if (down || othersHeld(mine)) return;
    down = true;
    downAt = GetTickCount64();
    listenToMouse(window, true);
    if (mine == VK_RMENU) {
        INPUT quiet[2]{};
        for (int i = 0; i < 2; i++) { quiet[i].type = INPUT_KEYBOARD; quiet[i].ki.wVk = nothingKey; quiet[i].ki.dwFlags = i ? KEYEVENTF_KEYUP : 0; }
        SendInput(2, quiet, sizeof(INPUT));
    }
    tell(MW_KEY_PRESSED, 0);
}

LRESULT CALLBACK heard(HWND window, UINT message, WPARAM w, LPARAM l) {
    if (message == WM_INPUT) {
        RAWINPUT input;
        UINT size = sizeof(input);
        if (GetRawInputData((HRAWINPUT)l, RID_INPUT, &input, &size, sizeof(RAWINPUTHEADER)) != (UINT)-1) {
            if (input.header.dwType == RIM_TYPEKEYBOARD) keyMoved(window, input.data.keyboard);
            const USHORT clicks = RI_MOUSE_LEFT_BUTTON_DOWN | RI_MOUSE_RIGHT_BUTTON_DOWN;
            if (input.header.dwType == RIM_TYPEMOUSE && (input.data.mouse.usButtonFlags & clicks)) othersUsed(window);
        }
    }
    return DefWindowProcW(window, message, w, l);
}
}

void mw_keys_choose(int32_t key) { chosen = key; }

void mw_keys_start(int32_t key, MwKey happened) {
    chosen = key;
    tell = happened;
    std::thread([] {
        WNDCLASSW kind{};
        kind.lpfnWndProc = heard;
        kind.hInstance = GetModuleHandleW(nullptr);
        kind.lpszClassName = L"MurmurKeys";
        RegisterClassW(&kind);
        HWND window = CreateWindowExW(0, kind.lpszClassName, L"", 0, 0, 0, 0, 0, HWND_MESSAGE, nullptr, kind.hInstance, nullptr);
        RAWINPUTDEVICE keyboard{1, 6, RIDEV_INPUTSINK, window};
        RegisterRawInputDevices(&keyboard, 1, sizeof(keyboard));
        MSG message;
        while (GetMessageW(&message, nullptr, 0, 0) > 0) DispatchMessageW(&message);
    }).detach();
}
