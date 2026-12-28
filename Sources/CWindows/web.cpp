#include "common.h"
#include <atomic>
#include <algorithm>
#include <mutex>
#include <wincred.h>
#include <winhttp.h>

#pragma comment(lib, "winhttp.lib")
#pragma comment(lib, "advapi32.lib")

namespace {
struct Internet {
    HINTERNET h;
    ~Internet() { if (h) WinHttpCloseHandle(h); }
};

std::atomic<bool> usesProxy{false};

// Kept open, so the next question can use the connection the last one made.
HINTERNET sessionFor(bool proxy) {
    static std::mutex lock;
    static HINTERNET kept[2] = {};
    std::lock_guard<std::mutex> hold(lock);
    HINTERNET &session = kept[proxy];
    if (!session) {
        session = WinHttpOpen(L"Murmur", proxy ? WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY : WINHTTP_ACCESS_TYPE_NO_PROXY, nullptr, nullptr, 0);
        BOOL both = TRUE;
        WinHttpSetOption(session, WINHTTP_OPTION_IPV6_FAST_FALLBACK, &both, sizeof(both));
    }
    return session;
}

int ask(const std::wstring &host, const std::wstring &path, const std::wstring &headers, const std::string *body, bool proxy, ULONGLONG end, std::string &reply) {
    auto left = [&] { ULONGLONG now = GetTickCount64(); return now < end ? (int)(end - now) : 0; };
    if (!left()) return 0;
    Internet connection{WinHttpConnect(sessionFor(proxy), host.c_str(), INTERNET_DEFAULT_HTTPS_PORT, 0)};
    Internet request{WinHttpOpenRequest(connection.h, body ? L"POST" : L"GET", path.c_str(), nullptr, nullptr, nullptr, WINHTTP_FLAG_SECURE)};
    int connect = proxy ? left() : std::max(1000, left() / 2);
    WinHttpSetTimeouts(request.h, connect, connect, left(), left());
    // The key must never follow a redirect to another address.
    DWORD off = WINHTTP_DISABLE_REDIRECTS | WINHTTP_DISABLE_COOKIES;
    if (!request.h || !WinHttpSetOption(request.h, WINHTTP_OPTION_DISABLE_FEATURE, &off, sizeof(off))) return 0;
    if (!WinHttpSendRequest(request.h, headers.c_str(), (DWORD)-1, body ? (void *)body->data() : nullptr, body ? (DWORD)body->size() : 0, body ? (DWORD)body->size() : 0, 0)) return 0;
    if (!WinHttpReceiveResponse(request.h, nullptr)) return 0;
    DWORD code = 0, size = sizeof(code), n = 0;
    WinHttpQueryHeaders(request.h, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER, nullptr, &code, &size, nullptr);
    char some[8192];
    do {
        if (!left() || reply.size() > 4000000 || !WinHttpReadData(request.h, some, sizeof(some), &n)) return 0;
        reply.append(some, n);
    } while (n);
    return (int)code;
}

std::wstring place(const char *name) { return L"Murmur/" + wide(name); }
}

int32_t mw_ask(const char *host, const char *path, const char *headers, const char *body, double seconds, char **reply) {
    ULONGLONG end = GetTickCount64() + (ULONGLONG)(seconds * 1000);
    std::string said, sent = body ? body : "";
    // Straight there first, because looking for a proxy can hang on a home network. Work networks may need one.
    bool proxy = usesProxy;
    int code = ask(wide(host), wide(path), wide(headers), body ? &sent : nullptr, proxy, end, said);
    if (!code) {
        said.clear();
        code = ask(wide(host), wide(path), wide(headers), body ? &sent : nullptr, !proxy, end, said);
        if (code) usesProxy = !proxy;
    }
    *reply = copied(said);
    return code;
}

bool mw_secret_save(const char *name, const char *text) {
    std::wstring target = place(name), user = L"Murmur";
    CREDENTIALW one{};
    one.Type = CRED_TYPE_GENERIC;
    one.TargetName = target.data();
    one.UserName = user.data();
    one.CredentialBlob = (BYTE *)text;
    one.CredentialBlobSize = (DWORD)strlen(text);
    one.Persist = CRED_PERSIST_LOCAL_MACHINE;
    return CredWriteW(&one, 0);
}

char *mw_secret_read(const char *name) {
    CREDENTIALW *one = nullptr;
    if (!CredReadW(place(name).c_str(), CRED_TYPE_GENERIC, 0, &one)) return nullptr;
    std::string text((const char *)one->CredentialBlob, one->CredentialBlobSize);
    CredFree(one);
    return copied(text);
}

void mw_secret_remove(const char *name) { CredDeleteW(place(name).c_str(), CRED_TYPE_GENERIC, 0); }
