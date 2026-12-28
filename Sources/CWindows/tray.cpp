#include "drawing.h"
#include "parts.h"
#include <shellapi.h>
#include <wtsapi32.h>
#include <atomic>
#include <sstream>
#include <vector>

#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
#pragma comment(lib, "advapi32.lib")
#pragma comment(lib, "uuid.lib")
#pragma comment(lib, "wtsapi32.lib")
#pragma comment(lib, "shell32.lib")

namespace {
const UINT wakeMessage = WM_APP + 1, trayMessage = WM_APP + 2, openMessage = WM_APP + 3;
const wchar_t *className = L"MurmurMain";
const wchar_t *startKey = L"Software\\Microsoft\\Windows\\CurrentVersion\\Run";
std::atomic<HWND> window{nullptr};
std::atomic<bool> waking{false};
void (*wakeSwift)(void) = nullptr;
void (*menuChosen)(MwMenu) = nullptr;
void (*wentAway)(void) = nullptr;
bool hasUpdates = false;
std::vector<std::wstring> tidyModels;
UINT taskbarMade = 0;
HICON icon = nullptr;

bool taskbarIsLight() {
    DWORD light = 0, size = sizeof(light);
    RegGetValueW(HKEY_CURRENT_USER, L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize", L"SystemUsesLightTheme", RRF_RT_REG_DWORD, nullptr, &light, &size);
    return light != 0;
}

void showTray(DWORD action) {
    NOTIFYICONDATAW tray{sizeof(tray)};
    tray.hWnd = window;
    tray.uID = 1;
    if (action != NIM_DELETE) {
        HICON old = icon;
        icon = waveIcon(GetSystemMetricsForDpi(SM_CXSMICON, GetDpiForSystem()), taskbarIsLight() ? RGB(0, 0, 0) : RGB(255, 255, 255));
        tray.uFlags = NIF_ICON | NIF_MESSAGE | NIF_TIP | NIF_SHOWTIP;
        tray.uCallbackMessage = trayMessage;
        tray.hIcon = icon;
        wcscpy_s(tray.szTip, L"Murmur");
        Shell_NotifyIconW(action, &tray);
        if (action == NIM_ADD) {
            tray.uVersion = NOTIFYICON_VERSION_4;
            Shell_NotifyIconW(NIM_SETVERSION, &tray);
        }
        if (old) DestroyIcon(old);
    } else {
        Shell_NotifyIconW(NIM_DELETE, &tray);
    }
}

void showMenu() {
    HMENU menu = CreatePopupMenu();
    AppendMenuW(menu, MF_STRING, 1 + MW_MENU_SETTINGS, L"Words and settings…");
    if (tidyModels.size() > 1) AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
    for (size_t i = 0; i < tidyModels.size(); i++) AppendMenuW(menu, MF_STRING | (tidyModels[i][0] == L'+' ? MF_CHECKED : MF_UNCHECKED), 1 + MW_MENU_TIDY + i, tidyModels[i].c_str() + 1);
    if (tidyModels.size() > 1) AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
    AppendMenuW(menu, MF_STRING, 1 + MW_MENU_MISTAKE, L"Save last dictation as a mistake");
    AppendMenuW(menu, MF_STRING, 1 + MW_MENU_RECORDINGS, L"Show saved recordings");
    if (hasUpdates) AppendMenuW(menu, MF_STRING, 1 + MW_MENU_UPDATES, L"Check for updates…");
    AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
    AppendMenuW(menu, MF_STRING, 1 + MW_MENU_QUIT, L"Quit Murmur");
    POINT mouse;
    GetCursorPos(&mouse);
    // Without this the menu stays open when the user clicks elsewhere.
    SetForegroundWindow(window);
    int item = TrackPopupMenu(menu, TPM_RETURNCMD | TPM_RIGHTBUTTON, mouse.x, mouse.y, 0, window, nullptr);
    DestroyMenu(menu);
    if (item) menuChosen(static_cast<MwMenu>(item - 1));
}

LRESULT CALLBACK handle(HWND w, UINT message, WPARAM a, LPARAM b) {
    if (message == taskbarMade && taskbarMade) {
        showTray(NIM_ADD);
        return 0;
    }
    switch (message) {
    case wakeMessage:
        waking = false;
        wakeSwift();
        return 0;
    case openMessage:
        if (menuChosen) menuChosen(MW_MENU_SETTINGS);
        return 0;
    case trayMessage:
        if (LOWORD(b) == WM_CONTEXTMENU) showMenu();
        if (LOWORD(b) == NIN_SELECT || LOWORD(b) == NIN_KEYSELECT) menuChosen(MW_MENU_SETTINGS);
        return 0;
    case WM_SETTINGCHANGE:
        if (icon) showTray(NIM_MODIFY);
        return 0;
    case WM_WTSSESSION_CHANGE:
        if (wentAway && (a == WTS_SESSION_LOCK || a == WTS_CONSOLE_DISCONNECT || a == WTS_REMOTE_DISCONNECT)) wentAway();
        return 0;
    case WM_POWERBROADCAST:
        if (wentAway && a == PBT_APMSUSPEND) wentAway();
        return TRUE;
    case WM_ENDSESSION:
        if (a && menuChosen) menuChosen(MW_MENU_QUIT);
        return 0;
    case WM_CLOSE:
        if (menuChosen) menuChosen(MW_MENU_QUIT);
        return 0;
    default: return DefWindowProcW(w, message, a, b);
    }
}

std::wstring startCommand() {
    char *folder = mw_app_folder();
    std::wstring out = L"\"" + wide(folder) + L"\\Murmur.exe\" --at-start";
    mw_free(folder);
    return out;
}
}

HWND mainWindow() { return window; }

HICON waveIcon(int size, COLORREF colour) {
    startDrawing();
    Gdiplus::Bitmap canvas(size, size, PixelFormat32bppARGB);
    {
        Gdiplus::Graphics g(&canvas);
        g.SetSmoothingMode(Gdiplus::SmoothingModeAntiAlias);
        g.SetPixelOffsetMode(Gdiplus::PixelOffsetModeHalf);
        Gdiplus::SolidBrush brush(Gdiplus::Color(255, GetRValue(colour), GetGValue(colour), GetBValue(colour)));
        const float bars[5] = {5, 10, 14, 8, 5};
        g.ScaleTransform(size / 16.0f, size / 16.0f);
        for (int i = 0; i < 5; i++) {
            Gdiplus::GraphicsPath bar;
            addCapsule(bar, 1 + i * 3.0f, 8 - bars[i] / 2, 1.8f, bars[i]);
            g.FillPath(&brush, &bar);
        }
    }
    HICON made = nullptr;
    canvas.GetHICON(&made);
    return made;
}

bool mw_only_copy(void) {
    static HANDLE mine = CreateMutexW(nullptr, FALSE, L"Local\\MurmurDictation");
    if (mine && GetLastError() != ERROR_ALREADY_EXISTS) return true;
    if (HWND other = FindWindowW(className, nullptr)) {
        DWORD process = 0;
        GetWindowThreadProcessId(other, &process);
        AllowSetForegroundWindow(process);
        PostMessageW(other, openMessage, 0, 0);
    }
    return false;
}

void mw_run(void (*wake)(void)) {
    SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
    OleInitialize(nullptr);
    wakeSwift = wake;
    taskbarMade = RegisterWindowMessageW(L"TaskbarCreated");
    WNDCLASSW kind{};
    kind.lpfnWndProc = handle;
    kind.hInstance = GetModuleHandleW(nullptr);
    kind.lpszClassName = className;
    RegisterClassW(&kind);
    window = CreateWindowExW(WS_EX_TOOLWINDOW, className, L"Murmur", WS_POPUP, 0, 0, 0, 0, nullptr, nullptr, kind.hInstance, nullptr);
    wake();
    MSG message;
    while (GetMessageW(&message, nullptr, 0, 0) > 0) {
        if (settingsMessage(&message)) continue;
        TranslateMessage(&message);
        DispatchMessageW(&message);
    }
    if (icon) showTray(NIM_DELETE);
}

void mw_wake(void) {
    HWND to = window;
    if (to && !waking.exchange(true)) PostMessageW(to, wakeMessage, 0, 0);
}

void mw_quit(void) { PostQuitMessage(0); }

void mw_when_locked(void (*locked)(void)) {
    wentAway = locked;
    WTSRegisterSessionNotification(window, NOTIFY_FOR_THIS_SESSION);
}

void mw_show_folder(const char *folder) { ShellExecuteW(nullptr, L"explore", wide(folder).c_str(), nullptr, nullptr, SW_SHOWNORMAL); }

void mw_tray_create(bool has_updates, void (*chosen)(MwMenu item)) {
    hasUpdates = has_updates;
    menuChosen = chosen;
    showTray(NIM_ADD);
}

void mw_tray_set_tidying(const char *models) {
    tidyModels.clear();
    std::wistringstream lines(wide(models));
    for (std::wstring line; std::getline(lines, line);) tidyModels.push_back(line);
}

bool mw_opens_at_start(void) {
    return RegGetValueW(HKEY_CURRENT_USER, startKey, L"Murmur", RRF_RT_REG_SZ, nullptr, nullptr, nullptr) == ERROR_SUCCESS;
}

void mw_set_opens_at_start(bool on) {
    if (on) {
        std::wstring command = startCommand();
        RegSetKeyValueW(HKEY_CURRENT_USER, startKey, L"Murmur", REG_SZ, command.c_str(), (DWORD)((command.size() + 1) * sizeof(wchar_t)));
    } else {
        RegDeleteKeyValueW(HKEY_CURRENT_USER, startKey, L"Murmur");
    }
}
