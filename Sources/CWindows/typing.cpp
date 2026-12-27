#include "common.h"
#include "parts.h"
#include <spellcheck.h>
#include <uiautomation.h>

namespace {
struct Saved { UINT kind; HGLOBAL data; };
std::vector<Saved> before;
DWORD mine = 0;

bool openClipboard() {
    for (int i = 0; i < 20; i++) {
        if (OpenClipboard(mainWindow())) return true;
        Sleep(10);
    }
    return false;
}

// These are drawing handles, not memory. Windows rebuilds the common ones from the kinds that are kept.
bool isMemory(UINT kind) {
    switch (kind) {
    case CF_BITMAP: case CF_PALETTE: case CF_METAFILEPICT: case CF_ENHMETAFILE: case CF_OWNERDISPLAY:
    case CF_DSPBITMAP: case CF_DSPMETAFILEPICT: case CF_DSPENHMETAFILE: return false;
    default: return !(kind >= CF_GDIOBJFIRST && kind <= CF_GDIOBJLAST) && !(kind >= CF_PRIVATEFIRST && kind <= CF_PRIVATELAST);
    }
}

void forget() {
    for (auto &item : before) GlobalFree(item.data);
    before.clear();
}

void remember() {
    forget();
    for (UINT kind = EnumClipboardFormats(0); kind; kind = EnumClipboardFormats(kind)) {
        if (!isMemory(kind)) continue;
        HANDLE from = GetClipboardData(kind);
        SIZE_T size = from ? GlobalSize(from) : 0;
        if (!size) continue;
        HGLOBAL copy = GlobalAlloc(GMEM_MOVEABLE, size);
        const void *source = GlobalLock(from);
        void *target = copy ? GlobalLock(copy) : nullptr;
        if (source && target) {
            memcpy(target, source, size);
            before.push_back({kind, copy});
        } else if (copy && !target) {
            GlobalFree(copy);
        }
        if (target) GlobalUnlock(copy);
        if (source) GlobalUnlock(from);
    }
}

bool put(UINT kind, const void *data, SIZE_T size) {
    HGLOBAL copy = GlobalAlloc(GMEM_MOVEABLE, size);
    if (!copy) return false;
    memcpy(GlobalLock(copy), data, size);
    GlobalUnlock(copy);
    if (SetClipboardData(kind, copy)) return true;
    GlobalFree(copy);
    return false;
}

bool putWords(const std::wstring &words) {
    EmptyClipboard();
    return put(CF_UNICODETEXT, words.c_str(), (words.size() + 1) * sizeof(wchar_t));
}

void CALLBACK putBack(HWND window, UINT, UINT_PTR timer, DWORD) {
    KillTimer(window, timer);
    if (GetClipboardSequenceNumber() == mine && openClipboard()) {
        EmptyClipboard();
        for (auto &item : before) if (!SetClipboardData(item.kind, item.data)) GlobalFree(item.data);
        before.clear();
        CloseClipboard();
    }
    forget();
}

DWORD trust(HANDLE process) {
    HANDLE token = nullptr;
    if (!OpenProcessToken(process, TOKEN_QUERY, &token)) return MAXDWORD;
    BYTE buffer[256];
    DWORD size = 0, level = MAXDWORD;
    if (GetTokenInformation(token, TokenIntegrityLevel, buffer, sizeof(buffer), &size)) {
        PSID id = reinterpret_cast<TOKEN_MANDATORY_LABEL *>(buffer)->Label.Sid;
        level = *GetSidSubAuthority(id, *GetSidSubAuthorityCount(id) - 1);
    }
    CloseHandle(token);
    return level;
}

// Windows does not let a normal app type into one that runs as administrator.
bool canType() {
    HWND front = GetForegroundWindow();
    DWORD id = 0;
    if (!front || !GetWindowThreadProcessId(front, &id)) return false;
    HANDLE process = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, id);
    if (!process) return false;
    DWORD theirs = trust(process);
    CloseHandle(process);
    return theirs <= trust(GetCurrentProcess());
}

IUIAutomation *automation() {
    static IUIAutomation *shared = [] {
        useCom();
        IUIAutomation2 *made = nullptr;
        if (FAILED(CoCreateInstance(__uuidof(CUIAutomation8), nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&made)))) return (IUIAutomation *)nullptr;
        made->put_ConnectionTimeout(500);
        made->put_TransactionTimeout(500);
        made->put_AutoSetFocus(FALSE);
        return (IUIAutomation *)made;
    }();
    return shared;
}

std::wstring taken(BSTR text) {
    std::wstring out(text ? text : L"", text ? SysStringLen(text) : 0);
    SysFreeString(text);
    return out;
}

// Plain Windows text boxes answer this quickly, and some of them get the slower question below wrong.
char *beforeCursorInBox() {
    GUITHREADINFO front{sizeof(front)};
    wchar_t kind[100] = L"";
    if (!GetGUIThreadInfo(0, &front) || !front.hwndFocus || !RealGetWindowClassW(front.hwndFocus, kind, 100) || _wcsicmp(kind, L"Edit")) return nullptr;
    auto ask = [&](UINT message, WPARAM w, LPARAM l, DWORD_PTR &answer) {
        return SendMessageTimeoutW(front.hwndFocus, message, w, l, SMTO_ABORTIFHUNG, 300, &answer) != 0;
    };
    DWORD_PTR selection = 0, size = 0;
    if (!ask(EM_GETSEL, 0, 0, selection) || !ask(WM_GETTEXTLENGTH, 0, 0, size)) return nullptr;
    // The short answer only holds the first 65,535 characters.
    if (size >= 0xFFFF) return nullptr;
    size_t cursor = LOWORD(selection);
    std::wstring text(size + 1, L'\0');
    if (!cursor || !ask(WM_GETTEXT, size + 1, (LPARAM)&text[0], size) || cursor > size) return nullptr;
    return copied(text.substr(cursor > 1 ? cursor - 2 : 0, cursor > 1 ? 2 : 1));
}

bool textPattern(void *field, Com<IUIAutomationTextPattern> &pattern) {
    return SUCCEEDED(static_cast<IUIAutomationElement *>(field)->GetCurrentPatternAs(UIA_TextPatternId, IID_PPV_ARGS(pattern.out()))) && pattern;
}
}

bool mw_leave_on_clipboard(const char *text) {
    if (!openClipboard()) return false;
    KillTimer(mainWindow(), 77);
    bool ok = putWords(wide(text));
    CloseClipboard();
    return ok;
}

uint32_t mw_front_app(void) {
    DWORD id = 0;
    HWND front = GetForegroundWindow();
    if (front) GetWindowThreadProcessId(front, &id);
    return id;
}

bool mw_paste(const char *text, uint32_t app) {
    std::wstring words = wide(text);
    if (!openClipboard()) return false;
    KillTimer(mainWindow(), 77);
    bool willPutBack = canType() && (!app || app == mw_front_app());
    // A second dictation inside the wait must not save the first one as the user's clipboard.
    if (willPutBack && GetClipboardSequenceNumber() != mine) remember();
    bool ok = putWords(words);
    if (willPutBack) {
        DWORD no = 0;
        put(RegisterClipboardFormatW(L"ExcludeClipboardContentFromMonitorProcessing"), &no, sizeof(no));
        put(RegisterClipboardFormatW(L"CanIncludeInClipboardHistory"), &no, sizeof(no));
        put(RegisterClipboardFormatW(L"CanUploadToCloudClipboard"), &no, sizeof(no));
    }
    CloseClipboard();
    if (!ok || !willPutBack) return false;
    mine = GetClipboardSequenceNumber();
    INPUT keys[4]{};
    const WORD codes[4] = {VK_LCONTROL, 'V', 'V', VK_LCONTROL};
    for (int i = 0; i < 4; i++) {
        keys[i].type = INPUT_KEYBOARD;
        keys[i].ki.wVk = codes[i];
        keys[i].ki.wScan = (WORD)MapVirtualKeyW(codes[i], MAPVK_VK_TO_VSC);
        keys[i].ki.dwFlags = i > 1 ? KEYEVENTF_KEYUP : 0;
    }
    if (SendInput(4, keys, sizeof(INPUT)) != 4) return false;
    SetTimer(mainWindow(), 77, 600, putBack);
    return true;
}

void *mw_field_focused(bool *is_password) {
    useCom();
    *is_password = false;
    IUIAutomationElement *field = nullptr;
    if (!automation() || FAILED(automation()->GetFocusedElement(&field)) || !field) return nullptr;
    BOOL secret = FALSE;
    field->get_CurrentIsPassword(&secret);
    if (!secret) return field;
    *is_password = true;
    field->Release();
    return nullptr;
}

char *mw_field_text(void *field, int32_t longest) {
    useCom();
    Com<IUIAutomationTextPattern> pattern;
    Com<IUIAutomationTextRange> all;
    BSTR text = nullptr;
    if (textPattern(field, pattern) && SUCCEEDED(pattern->get_DocumentRange(all.out())) && all && SUCCEEDED(all->GetText(longest + 1, &text))) {
        std::wstring out = taken(text);
        return (int32_t)out.size() > longest ? nullptr : copied(out);
    }
    Com<IUIAutomationValuePattern> value;
    if (FAILED(static_cast<IUIAutomationElement *>(field)->GetCurrentPatternAs(UIA_ValuePatternId, IID_PPV_ARGS(value.out()))) || !value) return nullptr;
    if (FAILED(value->get_CurrentValue(&text))) return nullptr;
    std::wstring out = taken(text);
    return (int32_t)out.size() > longest ? nullptr : copied(out);
}

char *mw_field_before_cursor(void *field) {
    useCom();
    if (char *found = beforeCursorInBox()) return found;
    Com<IUIAutomationTextPattern> pattern;
    Com<IUIAutomationTextRangeArray> chosenText;
    Com<IUIAutomationTextRange> cursor;
    int count = 0, moved = 0;
    if (!textPattern(field, pattern) || FAILED(pattern->GetSelection(chosenText.out())) || !chosenText) return nullptr;
    if (FAILED(chosenText->get_Length(&count)) || !count || FAILED(chosenText->GetElement(0, cursor.out()))) return nullptr;
    cursor->MoveEndpointByRange(TextPatternRangeEndpoint_End, cursor.p, TextPatternRangeEndpoint_Start);
    if (FAILED(cursor->MoveEndpointByUnit(TextPatternRangeEndpoint_Start, TextUnit_Character, -1, &moved)) || !moved) return nullptr;
    BSTR text = nullptr;
    if (FAILED(cursor->GetText(4, &text))) return nullptr;
    return copied(taken(text));
}

void mw_field_free(void *field) { static_cast<IUIAutomationElement *>(field)->Release(); }

bool mw_is_everyday(const char *word) {
    useCom();
    thread_local ISpellChecker *checker = [] {
        ISpellChecker *made = nullptr;
        Com<ISpellCheckerFactory> factory;
        if (FAILED(CoCreateInstance(__uuidof(SpellCheckerFactory), nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(factory.out())))) return made;
        for (auto language : {L"en-GB", L"en-US"}) {
            BOOL has = FALSE;
            if (SUCCEEDED(factory->IsSupported(language, &has)) && has && SUCCEEDED(factory->CreateSpellChecker(language, &made))) break;
        }
        return made;
    }();
    if (!checker) return true;
    Com<IEnumSpellingError> mistakes;
    Com<ISpellingError> first;
    return FAILED(checker->Check(wide(word).c_str(), mistakes.out())) || mistakes->Next(first.out()) != S_OK;
}
