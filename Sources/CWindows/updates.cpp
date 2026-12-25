#include "common.h"

namespace {
HMODULE library = nullptr;

template <class F> F *find(const char *name) { return reinterpret_cast<F *>(GetProcAddress(library, name)); }

typedef void __cdecl Plain(void);
typedef void __cdecl TakesText(const char *);
typedef int __cdecl TakesKey(const char *);
typedef void __cdecl TakesNames(const wchar_t *, const wchar_t *, const wchar_t *);
typedef void __cdecl TakesCallback(void(__cdecl *)(void));
typedef void __cdecl TakesNumber(int);
typedef int __cdecl GivesNumber(void);
}

bool mw_updates_start(const char *feed, const char *key, const char *version, void (*should_quit)(void)) {
    char *folder = mw_app_folder();
    library = LoadLibraryW((wide(folder) + L"\\WinSparkle.dll").c_str());
    mw_free(folder);
    if (!library) return false;
    find<TakesText>("win_sparkle_set_appcast_url")(feed);
    if (!find<TakesKey>("win_sparkle_set_eddsa_public_key")(key)) return false;
    find<TakesNames>("win_sparkle_set_app_details")(L"Afenso", L"Murmur", wide(version).c_str());
    find<TakesCallback>("win_sparkle_set_shutdown_request_callback")(should_quit);
    find<Plain>("win_sparkle_init")();
    return true;
}

void mw_updates_check(void) { if (library) find<Plain>("win_sparkle_check_update_with_ui")(); }
bool mw_updates_checks(void) { return library && find<GivesNumber>("win_sparkle_get_automatic_check_for_updates")() == 1; }
void mw_updates_set_checks(bool on) { if (library) find<TakesNumber>("win_sparkle_set_automatic_check_for_updates")(on); }
