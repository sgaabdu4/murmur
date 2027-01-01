#include "common.h"
#include <bcrypt.h>
#include <shlobj.h>
#include <winhttp.h>
#define SECURITY_WIN32
#include <security.h>
#include <vector>

#pragma comment(lib, "winhttp.lib")
#pragma comment(lib, "bcrypt.lib")
#pragma comment(lib, "shell32.lib")
#pragma comment(lib, "ole32.lib")
#pragma comment(lib, "secur32.lib")

namespace {
struct Internet {
    HINTERNET h;
    ~Internet() { if (h) WinHttpCloseHandle(h); }
};

struct Hash {
    BCRYPT_ALG_HANDLE kind = nullptr;
    BCRYPT_HASH_HANDLE hash = nullptr;
    Hash() {
        BCryptOpenAlgorithmProvider(&kind, BCRYPT_SHA256_ALGORITHM, nullptr, 0);
        BCryptCreateHash(kind, &hash, nullptr, 0, nullptr, 0, 0);
    }
    ~Hash() {
        BCryptDestroyHash(hash);
        BCryptCloseAlgorithmProvider(kind, 0);
    }
    void add(BYTE *data, DWORD size) { BCryptHashData(hash, data, size, 0); }
    std::string text() {
        BYTE digest[32];
        BCryptFinishHash(hash, digest, 32, 0);
        std::string out;
        for (BYTE b : digest) { char two[3]; snprintf(two, 3, "%02x", b); out += two; }
        return out;
    }
};

std::string fetch(const char *url, const std::wstring &file, const char *sha256, DWORD route, MwProgress progress, void *context, bool &isLost, LONGLONG &have) {
    std::wstring address = wide(url);
    wchar_t host[256], path[2048];
    URL_COMPONENTS parts{sizeof(parts)};
    parts.lpszHostName = host; parts.dwHostNameLength = 256;
    parts.lpszUrlPath = path; parts.dwUrlPathLength = 2048;
    auto lost = [&] {
        isLost = true;
        return "Could not reach github.com for the speech model (" + std::to_string(GetLastError()) + "). The internet may be off, or a security app may be blocking it.";
    };
    if (!WinHttpCrackUrl(address.c_str(), 0, 0, &parts)) return lost();
    Internet session{WinHttpOpen(L"Murmur", route, nullptr, nullptr, 0)};
    // Left alone, Windows looks up an address for ever and tries each dead one for a minute, five times over.
    WinHttpSetTimeouts(session.h, 10000, 10000, 20000, 20000);
    DWORD once = 1, wait = 20000;
    BOOL both = TRUE;
    WinHttpSetOption(session.h, WINHTTP_OPTION_CONNECT_RETRIES, &once, sizeof(once));
    WinHttpSetOption(session.h, WINHTTP_OPTION_RECEIVE_RESPONSE_TIMEOUT, &wait, sizeof(wait));
    WinHttpSetOption(session.h, WINHTTP_OPTION_IPV6_FAST_FALLBACK, &both, sizeof(both));
    Internet connection{WinHttpConnect(session.h, host, parts.nPort, 0)};
    Internet request{WinHttpOpenRequest(connection.h, L"GET", path, nullptr, nullptr, nullptr, WINHTTP_FLAG_SECURE)};
    if (!request.h) return lost();

    std::wstring part = file + L".part";
    HANDLE out = CreateFileW(part.c_str(), GENERIC_READ | GENERIC_WRITE, 0, nullptr, OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (out == INVALID_HANDLE_VALUE) return "Could not save the speech model. Is the disk full?";
    struct Close { HANDLE h; ~Close() { if (h) CloseHandle(h); } } close{out};
    Hash hash;
    std::vector<BYTE> buffer(1 << 16);
    have = 0;
    DWORD n = 0;
    while (ReadFile(out, buffer.data(), (DWORD)buffer.size(), &n, nullptr) && n) { hash.add(buffer.data(), n); have += n; }
    if (have) {
        std::wstring range = L"Range: bytes=" + std::to_wstring(have) + L"-";
        WinHttpAddRequestHeaders(request.h, range.c_str(), (DWORD)-1, WINHTTP_ADDREQ_FLAG_ADD);
    }
    if (!WinHttpSendRequest(request.h, nullptr, 0, nullptr, 0, 0, 0) || !WinHttpReceiveResponse(request.h, nullptr)) return lost();
    DWORD code = 0, size = sizeof(code);
    WinHttpQueryHeaders(request.h, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER, nullptr, &code, &size, nullptr);
    // 416 means the whole file was already here.
    if (code != 416) {
        if (code != (have ? 206u : 200u)) {
            CloseHandle(out); close.h = nullptr;
            DeleteFileW(part.c_str());
            return "The speech model could not be downloaded (" + std::to_string(code) + ").";
        }
        wchar_t length[32] = L"0";
        size = sizeof(length);
        WinHttpQueryHeaders(request.h, WINHTTP_QUERY_CONTENT_LENGTH, nullptr, length, &size, nullptr);
        LONGLONG total = have + _wtoi64(length);
        ULONGLONG shown = 0;
        for (;;) {
            if (!WinHttpReadData(request.h, buffer.data(), (DWORD)buffer.size(), &n)) return lost();
            if (!n) break;
            DWORD wrote = 0;
            if (!WriteFile(out, buffer.data(), n, &wrote, nullptr) || wrote != n) return "Could not save the speech model. Is the disk full?";
            hash.add(buffer.data(), n);
            have += n;
            if (total > 0 && GetTickCount64() - shown >= 250) { shown = GetTickCount64(); progress(context, (double)have / total); }
        }
        if (total > 0 && have < total) return lost();
    }
    CloseHandle(out);
    close.h = nullptr;
    if (hash.text() != sha256) {
        DeleteFileW(part.c_str());
        return "The speech model did not arrive in one piece. Please try again.";
    }
    return MoveFileExW(part.c_str(), file.c_str(), MOVEFILE_REPLACE_EXISTING) ? "" : "Could not save the speech model.";
}
}

char *mw_file_sha256(const char *file) {
    HANDLE h = CreateFileW(wide(file).c_str(), GENERIC_READ, FILE_SHARE_READ, nullptr, OPEN_EXISTING, FILE_FLAG_SEQUENTIAL_SCAN, nullptr);
    if (h == INVALID_HANDLE_VALUE) return copied(std::string());
    Hash hash;
    std::string buffer(1 << 20, '\0');
    DWORD got = 0;
    while (ReadFile(h, &buffer[0], (DWORD)buffer.size(), &got, nullptr) && got > 0) hash.add((BYTE *)&buffer[0], got);
    CloseHandle(h);
    return copied(hash.text());
}

bool mw_download(const char *url, const char *file, const char *sha256, MwProgress progress, void *context, char **problem) {
    std::string wrong;
    LONGLONG before = 0;
    // Straight there first, because looking for a proxy can hang on a home network. Work networks may need one.
    for (int failed = 0; failed < 4; failed++) {
        bool isLost = false;
        LONGLONG have = 0;
        wrong = fetch(url, wide(file), sha256, failed % 2 ? WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY : WINHTTP_ACCESS_TYPE_NO_PROXY, progress, context, isLost, have);
        if (!isLost) break;
        if (have > before) failed = -1;
        before = have;
        Sleep(2000);
    }
    if (!wrong.empty()) *problem = copied(wrong);
    return wrong.empty();
}

char *mw_data_folder(void) {
    PWSTR path = nullptr;
    if (FAILED(SHGetKnownFolderPath(FOLDERID_LocalAppData, 0, nullptr, &path))) return nullptr;
    std::wstring folder = std::wstring(path) + L"\\Murmur";
    CoTaskMemFree(path);
    CreateDirectoryW(folder.c_str(), nullptr);
    return copied(folder);
}

char *mw_app_folder(void) {
    wchar_t path[32768];
    DWORD n = GetModuleFileNameW(nullptr, path, 32768);
    std::wstring file(path, n);
    return copied(file.substr(0, file.find_last_of(L'\\')));
}

char *mw_user_name(void) {
    wchar_t name[512];
    ULONG size = 512;
    if (GetUserNameExW(NameDisplay, name, &size) && size) return copied(std::wstring(name));
    DWORD length = 512;
    return GetUserNameW(name, &length) ? copied(std::wstring(name)) : copied(std::string());
}
