#pragma once
#ifndef UNICODE
#define UNICODE
#endif
#define NOMINMAX
#include <windows.h>
#include <cstdlib>
#include <cstring>
#include <string>
#include "include/CWindows.h"

inline std::wstring wide(const char *text) {
    if (!text || !*text) return {};
    int n = MultiByteToWideChar(CP_UTF8, 0, text, -1, nullptr, 0);
    std::wstring out(n > 0 ? n - 1 : 0, L'\0');
    if (n > 1) MultiByteToWideChar(CP_UTF8, 0, text, -1, &out[0], n);
    return out;
}

inline std::string narrow(const std::wstring &text) {
    if (text.empty()) return {};
    int n = WideCharToMultiByte(CP_UTF8, 0, text.data(), (int)text.size(), nullptr, 0, nullptr, nullptr);
    std::string out(n, '\0');
    WideCharToMultiByte(CP_UTF8, 0, text.data(), (int)text.size(), &out[0], n, nullptr, nullptr);
    return out;
}

inline char *copied(const std::string &text) { return _strdup(text.c_str()); }
inline char *copied(const std::wstring &text) { return copied(narrow(text)); }

template <class T> struct Com {
    T *p = nullptr;
    Com() = default;
    Com(const Com &) = delete;
    Com &operator=(const Com &) = delete;
    ~Com() { if (p) p->Release(); }
    T *operator->() const { return p; }
    explicit operator bool() const { return p != nullptr; }
    T **out() { if (p) { p->Release(); p = nullptr; } return &p; }
};

inline void useCom() {
    thread_local bool ready = false;
    if (!ready) { CoInitializeEx(nullptr, COINIT_MULTITHREADED); ready = true; }
}
