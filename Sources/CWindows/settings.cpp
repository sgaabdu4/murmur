#include "common.h"
#include "parts.h"
#include <commctrl.h>
#include <dwmapi.h>
#include <sstream>

#pragma comment(lib, "comctl32.lib")
#pragma comment(lib, "dwmapi.lib")

namespace {
enum Control {
    addButton = IDOK, notice = 100, progress, again, keyLabel, keyBox, microphoneLabel, microphoneBox, tailLabel, tailBox,
    startBox, updatesBox, quietBox, keepsBox, keepsNote,
    tidyLabel, tidyBox, modelLabel, modelBox, firstKey, firstRemove, secondKey, secondRemove, thirdKey, thirdRemove, keyEdit, keyAdd, tidyProblem, tidyNote, wordsLabel, wordEdit, wordList, wordRemove, fixesLabel, fixList, fixRemove
};
struct Key { int code; const wchar_t *name; };
const Key keys[] = {{VK_RCONTROL, L"Right Ctrl"}, {VK_RMENU, L"Right Alt"}, {VK_RSHIFT, L"Right Shift"}};
struct Tail { double seconds; const wchar_t *name; };
const Tail tails[] = {{0.5, L"0.5 seconds"}, {1, L"1 second"}, {1.5, L"1.5 seconds"}, {2, L"2 seconds"}, {3, L"3 seconds"}};

HWND window = nullptr;
HFONT plain = nullptr, bold = nullptr, little = nullptr;
void (*tell)(MwEdit, const char *, double) = nullptr;
std::vector<std::pair<std::wstring, std::wstring>> found;
std::vector<std::wstring> words, fixes;
const wchar_t *const makers[] = {L"Anthropic", L"OpenAI", L"Google"}, *const models[] = {L"Claude Haiku", L"GPT Luna", L"Gemini Helium"};
const int makerCount = 3, google = 2;
std::vector<int> haveKeys;
bool hasTidyProblem = false, listens = false;
bool hasUpdates = false, hasNotice = false, isDownloading = false;

HWND at(int id) { return GetDlgItem(window, id); }

std::vector<std::wstring> lines(const char *text) {
    std::vector<std::wstring> out;
    std::wstringstream all(wide(text));
    for (std::wstring line; std::getline(all, line);) if (!line.empty()) out.push_back(line);
    return out;
}

void make(int id, const wchar_t *kind, const wchar_t *text, DWORD style, DWORD extra = 0) {
    CreateWindowExW(extra, kind, text, WS_CHILD | WS_VISIBLE | style, 0, 0, 0, 0, window, (HMENU)(INT_PTR)id, GetModuleHandleW(nullptr), nullptr);
}

void makeFonts(UINT dpi) {
    for (HFONT old : {plain, bold, little}) if (old) DeleteObject(old);
    auto font = [&](int size, int weight) {
        return CreateFontW(-MulDiv(size, dpi, 96), 0, 0, 0, weight, 0, 0, 0, DEFAULT_CHARSET, 0, 0, CLEARTYPE_QUALITY, 0, L"Segoe UI");
    };
    plain = font(14, FW_NORMAL);
    bold = font(14, FW_SEMIBOLD);
    little = font(12, FW_NORMAL);
    for (int id = notice; id <= fixRemove; id++) SendMessageW(at(id), WM_SETFONT, (WPARAM)plain, TRUE);
    SendMessageW(at(addButton), WM_SETFONT, (WPARAM)plain, TRUE);
    for (int id : {tidyLabel, wordsLabel, fixesLabel}) SendMessageW(at(id), WM_SETFONT, (WPARAM)bold, TRUE);
    for (int id : {keepsNote, tidyNote}) SendMessageW(at(id), WM_SETFONT, (WPARAM)little, TRUE);
}

void layout(bool resize) {
    UINT dpi = GetDpiForWindow(window);
    auto px = [&](int n) { return MulDiv(n, dpi, 96); };
    const int left = 20, wide = 400, right = left + wide;
    int y = 18;
    auto place = [&](int id, int x, int top, int w, int h, bool visible = true) {
        SetWindowPos(at(id), nullptr, px(x), px(top), px(w), px(h), SWP_NOZORDER | SWP_NOACTIVATE | SWP_NOCOPYBITS);
        ShowWindow(at(id), visible ? SW_SHOWNA : SW_HIDE);
    };
    bool canRetry = hasNotice && !isDownloading;
    place(notice, left, y, canRetry ? wide - 100 : wide, canRetry ? 60 : 22, hasNotice);
    place(again, right - 90, y, 90, 28, canRetry);
    place(progress, left, y + 24, wide, 8, isDownloading);
    if (hasNotice) y += canRetry ? 74 : 52;
    for (auto [label, box] : {std::pair{keyLabel, keyBox}, {microphoneLabel, microphoneBox}, {tailLabel, tailBox}}) {
        place(label, left, y + 4, 200, 22);
        place(box, left + 200, y, wide - 200, 300);
        y += 36;
    }
    y += 4;
    for (int box : {quietBox, startBox, updatesBox, keepsBox}) {
        bool visible = box != updatesBox || hasUpdates;
        place(box, left, y, wide, 22, visible);
        if (visible) y += 28;
    }
    place(keepsNote, left + 18, y - 4, wide - 18, 34);
    y += 44;
    bool canTidy = !haveKeys.empty();
    place(tidyLabel, left, y, wide, 22);
    y += 26;
    place(tidyBox, left, y, wide, 22, canTidy);
    if (canTidy) y += 30;
    place(modelLabel, left, y + 4, 200, 22, canTidy);
    place(modelBox, left + 200, y, wide - 200, 300, canTidy);
    if (canTidy) y += 36;
    for (int i = 0; i < makerCount; i++) {
        bool visible = std::find(haveKeys.begin(), haveKeys.end(), i) != haveKeys.end();
        place(firstKey + 2 * i, left, y + 4, wide - 100, 22, visible);
        place(firstRemove + 2 * i, right - 90, y, 90, 28, visible);
        if (visible) y += 36;
    }
    place(keyEdit, left, y, wide - 100, 26);
    place(keyAdd, right - 90, y - 1, 90, 28);
    y += 34;
    place(tidyProblem, left, y, wide, 40, hasTidyProblem);
    if (hasTidyProblem) y += 44;
    place(tidyNote, left, y, wide, listens ? 88 : 34);
    y += listens ? 98 : 44;
    const int side = right + 30, edge = side + wide;
    int down = 18;
    place(wordsLabel, side, down, wide, 22);
    down += 26;
    place(wordEdit, side, down, wide - 100, 26);
    place(addButton, edge - 90, down - 1, 90, 28);
    down += 36;
    place(wordList, side, down, wide - 100, 180);
    place(wordRemove, edge - 90, down, 90, 28);
    down += 192;
    bool learned = !fixes.empty();
    place(fixesLabel, side, down, wide, 22, learned);
    place(fixList, side, down + 26, wide - 100, 130, learned);
    place(fixRemove, edge - 90, down + 26, 90, 28, learned);
    if (learned) down += 168;
    y = std::max(y, down);
    RedrawWindow(window, nullptr, nullptr, RDW_INVALIDATE | RDW_ERASE | RDW_ALLCHILDREN);
    if (!resize) return;
    RECT box{0, 0, px(edge + left), px(y + 8)};
    AdjustWindowRectExForDpi(&box, (DWORD)GetWindowLongPtrW(window, GWL_STYLE), FALSE, 0, dpi);
    SetWindowPos(window, nullptr, 0, 0, box.right - box.left, box.bottom - box.top, SWP_NOMOVE | SWP_NOZORDER | SWP_NOACTIVATE);
}

void fillList(int id, std::vector<std::wstring> &now, const std::vector<std::wstring> &next, bool areFixes) {
    if (now == next && SendMessageW(at(id), LB_GETCOUNT, 0, 0) == (LRESULT)next.size()) return;
    now = next;
    SendMessageW(at(id), WM_SETREDRAW, FALSE, 0);
    SendMessageW(at(id), LB_RESETCONTENT, 0, 0);
    for (auto &line : now) {
        auto tab = line.find(L'\t');
        std::wstring shown = areFixes && tab != std::wstring::npos ? line.substr(0, tab) + L"   (heard as " + line.substr(tab + 1) + L")" : line;
        SendMessageW(at(id), LB_ADDSTRING, 0, (LPARAM)shown.c_str());
    }
    SendMessageW(at(id), WM_SETREDRAW, TRUE, 0);
    InvalidateRect(at(id), nullptr, TRUE);
}

void fillTidy(const MwSettings &s) {
    static std::string before;
    std::string now = std::string(s.endings[0]) + "|" + s.endings[1] + "|" + s.endings[2] + "|" + s.tidy_problem + "|" + std::to_string(s.maker) + (s.tidies ? "y" : "n") + (s.checks_key ? "y" : "n");
    if (now == before) return;
    before = now;
    SendMessageW(at(tidyBox), BM_SETCHECK, s.tidies, 0);
    haveKeys.clear();
    SendMessageW(at(modelBox), CB_RESETCONTENT, 0, 0);
    for (int i = 0; i < makerCount; i++) {
        if (!*s.endings[i]) continue;
        haveKeys.push_back(i);
        SendMessageW(at(modelBox), CB_ADDSTRING, 0, (LPARAM)models[i]);
        if (s.maker == i) SendMessageW(at(modelBox), CB_SETCURSEL, haveKeys.size() - 1, 0);
        SetWindowTextW(at(firstKey + 2 * i), (std::wstring(makers[i]) + L" key, ends in " + wide(s.endings[i])).c_str());
    }
    EnableWindow(at(modelBox), haveKeys.size() > 1);
    std::wstring wrong = wide(s.tidy_problem);
    hasTidyProblem = !wrong.empty();
    SetWindowTextW(at(tidyProblem), wrong.c_str());
    EnableWindow(at(keyAdd), !s.checks_key);
    SetWindowTextW(at(keyAdd), s.checks_key ? L"Checking" : L"Add");
    std::wstring note = s.maker < 0 ? L"Optional. Without a key, everything you say stays on this PC."
        : s.maker == google ? L"When Murmur is unsure of a word, the few seconds around it go to Google, with the text and your list of words. Words it keeps putting right join your list. Use a key with billing turned on, because Google may read and learn from what is sent with a free one. Keys are kept in Windows Credential Manager."
        : std::wstring(L"Text that needs tidying is sent to ") + makers[s.maker] + L", with your list of words. Your voice stays on this PC. Keys are kept in Windows Credential Manager.";
    listens = s.maker == google;
    SetWindowTextW(at(tidyNote), note.c_str());
}

void fill(const MwSettings &s) {
    isDownloading = s.download >= 0;
    std::wstring problem = wide(s.problem);
    hasNotice = isDownloading || !problem.empty();
    hasUpdates = s.has_updates;
    std::wstring said = isDownloading
        ? s.download > 0 ? L"Downloading the speech model, only once. " + std::to_wstring((int)(s.download * 421)) + L" of 421 MB."
                         : L"Connecting to download the speech model. About 421 MB, only once."
        : problem;
    wchar_t old[512];
    GetWindowTextW(at(notice), old, 512);
    if (said != old) SetWindowTextW(at(notice), said.c_str());
    SendMessageW(at(progress), PBM_SETPOS, (WPARAM)(std::max(0.0, s.download) * 1000), 0);
    for (int i = 0; i < 3; i++) if (keys[i].code == s.key) SendMessageW(at(keyBox), CB_SETCURSEL, i, 0);
    for (int i = 0; i < 5; i++) if (tails[i].seconds == s.tail) SendMessageW(at(tailBox), CB_SETCURSEL, i, 0);
    std::wstring microphone = wide(s.microphone);
    int chosen = 0;
    for (size_t i = 0; i < found.size(); i++) if (found[i].first == microphone) chosen = (int)i + 1;
    SendMessageW(at(microphoneBox), CB_SETCURSEL, chosen, 0);
    SendMessageW(at(startBox), BM_SETCHECK, s.opens_at_start, 0);
    SendMessageW(at(updatesBox), BM_SETCHECK, s.checks_updates, 0);
    SendMessageW(at(keepsBox), BM_SETCHECK, s.keeps_day, 0);
    SendMessageW(at(quietBox), BM_SETCHECK, s.quietens, 0);
    fillList(wordList, words, lines(s.words), false);
    fillList(fixList, fixes, lines(s.fixes), true);
    fillTidy(s);
    static int before = -1;
    int now = hasNotice | isDownloading << 1 | hasUpdates << 2 | !fixes.empty() << 3 | hasTidyProblem << 4 | (*s.endings[0] != 0) << 5 | (*s.endings[1] != 0) << 6 | (*s.endings[google] != 0) << 7 | (s.maker == google) << 8;
    if (now != before) layout(true);
    before = now;
}

void findMicrophones() {
    found = microphones();
    SendMessageW(at(microphoneBox), CB_RESETCONTENT, 0, 0);
    SendMessageW(at(microphoneBox), CB_ADDSTRING, 0, (LPARAM)L"Windows default");
    for (auto &one : found) SendMessageW(at(microphoneBox), CB_ADDSTRING, 0, (LPARAM)one.second.c_str());
}

bool isChecked(int id) { return SendMessageW(at(id), BM_GETCHECK, 0, 0) == BST_CHECKED; }

void command(int id, int what) {
    auto selected = [&](int box, UINT ask) { return (int)SendMessageW(at(box), ask, 0, 0); };
    int i;
    switch (id) {
    case tidyBox: tell(MW_SET_TIDIES, "", isChecked(tidyBox)); break;
    case modelBox:
        if (what == CBN_SELCHANGE && (i = selected(modelBox, CB_GETCURSEL)) >= 0) tell(MW_SET_MAKER, "", haveKeys[i]);
        break;
    case firstRemove: tell(MW_REMOVE_KEY, "", 0); break;
    case secondRemove: tell(MW_REMOVE_KEY, "", 1); break;
    case thirdRemove: tell(MW_REMOVE_KEY, "", google); break;
    case keyAdd: {
        wchar_t text[600];
        GetWindowTextW(at(keyEdit), text, 600);
        SetWindowTextW(at(keyEdit), L"");
        if (*text) tell(MW_ADD_KEY, narrow(text).c_str(), 0);
        SecureZeroMemory(text, sizeof(text));
        break;
    }
    case addButton: {
        if (GetFocus() == at(keyEdit)) return command(keyAdd, 0);
        wchar_t text[200];
        GetWindowTextW(at(wordEdit), text, 200);
        SetWindowTextW(at(wordEdit), L"");
        if (*text) tell(MW_ADD_WORD, narrow(text).c_str(), 0);
        break;
    }
    case IDCANCEL: ShowWindow(window, SW_HIDE); break;
    case again: tell(MW_TRY_AGAIN, "", 0); break;
    case keyBox:
        if (what == CBN_SELCHANGE && (i = selected(keyBox, CB_GETCURSEL)) >= 0) tell(MW_SET_KEY, "", keys[i].code);
        break;
    case tailBox:
        if (what == CBN_SELCHANGE && (i = selected(tailBox, CB_GETCURSEL)) >= 0) tell(MW_SET_TAIL, "", tails[i].seconds);
        break;
    case microphoneBox:
        if (what == CBN_SELCHANGE && (i = selected(microphoneBox, CB_GETCURSEL)) >= 0) tell(MW_SET_MICROPHONE, i ? narrow(found[i - 1].first).c_str() : "", 0);
        break;
    case startBox: tell(MW_SET_START, "", isChecked(startBox)); break;
    case updatesBox: tell(MW_SET_UPDATES, "", isChecked(updatesBox)); break;
    case keepsBox: tell(MW_SET_KEEPS_DAY, "", isChecked(keepsBox)); break;
    case quietBox: tell(MW_SET_QUIETENS, "", isChecked(quietBox)); break;
    case wordRemove:
        if ((i = selected(wordList, LB_GETCURSEL)) >= 0) tell(MW_REMOVE_WORD, narrow(words[i]).c_str(), 0);
        break;
    case fixRemove:
        if ((i = selected(fixList, LB_GETCURSEL)) >= 0) tell(MW_REMOVE_FIX, narrow(fixes[i].substr(fixes[i].find(L'\t') + 1)).c_str(), 0);
        break;
    }
}

LRESULT CALLBACK handle(HWND w, UINT message, WPARAM a, LPARAM b) {
    switch (message) {
    case WM_COMMAND:
        command(LOWORD(a), HIWORD(a));
        return 0;
    case WM_CLOSE:
        ShowWindow(w, SW_HIDE);
        return 0;
    case WM_CTLCOLORSTATIC:
        SetBkColor((HDC)a, GetSysColor(COLOR_WINDOW));
        if ((HWND)b == at(notice) && !isDownloading) SetTextColor((HDC)a, RGB(196, 43, 28));
        if ((HWND)b == at(tidyProblem)) SetTextColor((HDC)a, RGB(196, 43, 28));
        if ((HWND)b == at(keepsNote) || (HWND)b == at(tidyNote)) SetTextColor((HDC)a, RGB(96, 96, 96));
        return (LRESULT)GetSysColorBrush(COLOR_WINDOW);
    case WM_DPICHANGED: {
        auto box = reinterpret_cast<RECT *>(b);
        makeFonts(LOWORD(a));
        SetWindowPos(w, nullptr, box->left, box->top, 0, 0, SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
        layout(true);
        return 0;
    }
    default: return DefWindowProcW(w, message, a, b);
    }
}

void create() {
    INITCOMMONCONTROLSEX parts{sizeof(parts), ICC_STANDARD_CLASSES | ICC_PROGRESS_CLASS};
    InitCommonControlsEx(&parts);
    WNDCLASSW kind{};
    kind.lpfnWndProc = handle;
    kind.hInstance = GetModuleHandleW(nullptr);
    kind.hIcon = LoadIconW(kind.hInstance, MAKEINTRESOURCEW(1));
    kind.hCursor = LoadCursorW(nullptr, IDC_ARROW);
    kind.hbrBackground = GetSysColorBrush(COLOR_WINDOW);
    kind.lpszClassName = L"MurmurSettings";
    RegisterClassW(&kind);
    window = CreateWindowExW(0, kind.lpszClassName, L"Murmur", WS_OVERLAPPED | WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX, CW_USEDEFAULT, CW_USEDEFAULT, 460, 600, nullptr, nullptr, kind.hInstance, nullptr);

    const DWORD tab = WS_TABSTOP, drop = tab | CBS_DROPDOWNLIST | WS_VSCROLL, check = tab | BS_AUTOCHECKBOX, list = tab | WS_VSCROLL | LBS_NOTIFY | LBS_NOINTEGRALHEIGHT;
    make(notice, L"STATIC", L"", SS_NOPREFIX);
    make(progress, PROGRESS_CLASSW, L"", 0);
    SendMessageW(at(progress), PBM_SETRANGE32, 0, 1000);
    make(again, L"BUTTON", L"Try again", tab);
    make(keyLabel, L"STATIC", L"Key", 0);
    make(keyBox, L"COMBOBOX", L"", drop);
    for (auto &key : keys) SendMessageW(at(keyBox), CB_ADDSTRING, 0, (LPARAM)key.name);
    make(microphoneLabel, L"STATIC", L"Microphone", 0);
    make(microphoneBox, L"COMBOBOX", L"", drop);
    make(tailLabel, L"STATIC", L"Keep listening after I stop", 0);
    make(tailBox, L"COMBOBOX", L"", drop);
    for (auto &tail : tails) SendMessageW(at(tailBox), CB_ADDSTRING, 0, (LPARAM)tail.name);
    make(quietBox, L"BUTTON", L"Turn other sounds off while I talk", check);
    make(startBox, L"BUTTON", L"Open when Windows starts", check);
    make(updatesBox, L"BUTTON", L"Check for updates by itself", check);
    make(keepsBox, L"BUTTON", L"Keep my dictations for 24 hours", check);
    make(keepsNote, L"STATIC", L"Sound and text, only on this PC. Used to fix mistakes. Turning this off deletes them.", 0);
    make(tidyLabel, L"STATIC", L"Tidy with AI", 0);
    make(tidyBox, L"BUTTON", L"Tidy what I say, when it needs it", check);
    make(modelLabel, L"STATIC", L"Model", 0);
    make(modelBox, L"COMBOBOX", L"", drop);
    make(firstKey, L"STATIC", L"", 0);
    make(firstRemove, L"BUTTON", L"Remove", tab);
    make(secondKey, L"STATIC", L"", 0);
    make(secondRemove, L"BUTTON", L"Remove", tab);
    make(thirdKey, L"STATIC", L"", 0);
    make(thirdRemove, L"BUTTON", L"Remove", tab);
    make(keyEdit, L"EDIT", L"", tab | ES_AUTOHSCROLL | ES_PASSWORD, WS_EX_CLIENTEDGE);
    SendMessageW(at(keyEdit), EM_SETLIMITTEXT, 500, 0);
    SendMessageW(at(keyEdit), EM_SETCUEBANNER, TRUE, (LPARAM)L"Paste an Anthropic, OpenAI or Gemini key");
    make(keyAdd, L"BUTTON", L"Add", tab);
    make(tidyProblem, L"STATIC", L"", SS_NOPREFIX);
    make(tidyNote, L"STATIC", L"", 0);
    make(wordsLabel, L"STATIC", L"Your words", 0);
    make(wordEdit, L"EDIT", L"", tab | ES_AUTOHSCROLL, WS_EX_CLIENTEDGE);
    SendMessageW(at(wordEdit), EM_SETLIMITTEXT, 100, 0);
    SendMessageW(at(wordEdit), EM_SETCUEBANNER, TRUE, (LPARAM)L"Add a word or name");
    make(addButton, L"BUTTON", L"Add", tab | BS_DEFPUSHBUTTON);
    make(wordList, L"LISTBOX", L"Your words", list, WS_EX_CLIENTEDGE);
    make(wordRemove, L"BUTTON", L"Remove", tab);
    make(fixesLabel, L"STATIC", L"Learned from your fixes", 0);
    make(fixList, L"LISTBOX", L"Learned from your fixes", list, WS_EX_CLIENTEDGE);
    make(fixRemove, L"BUTTON", L"Remove", tab);
    makeFonts(GetDpiForWindow(window));
}
}

static void centre() {
    POINT mouse;
    GetCursorPos(&mouse);
    MONITORINFO screen{sizeof(screen)};
    GetMonitorInfoW(MonitorFromPoint(mouse, MONITOR_DEFAULTTONEAREST), &screen);
    // Moving twice, because Windows resizes the window when it reaches a sharper screen.
    for (int i = 0; i < 2; i++) {
        RECT box;
        GetWindowRect(window, &box);
        LONG x = (screen.rcWork.left + screen.rcWork.right - (box.right - box.left)) / 2;
        LONG y = std::max(screen.rcWork.top, (screen.rcWork.top + screen.rcWork.bottom - (box.bottom - box.top)) / 2);
        SetWindowPos(window, nullptr, x, y, 0, 0, SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
    }
}

bool settingsMessage(MSG *message) { return window && IsWindowVisible(window) && IsDialogMessageW(window, message); }

void mw_settings_show(const MwSettings *settings, void (*edited)(MwEdit edit, const char *text, double number)) {
    tell = edited;
    if (!window) create();
    if (!IsWindowVisible(window)) findMicrophones();
    bool wasHidden = !IsWindowVisible(window);
    fill(*settings);
    if (wasHidden) centre();
    ShowWindow(window, IsIconic(window) ? SW_RESTORE : SW_SHOW);
    SetForegroundWindow(window);
}

void mw_settings_update(const MwSettings *settings) { if (window) fill(*settings); }
