#ifndef MURMUR_WINDOWS_H
#define MURMUR_WINDOWS_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// All text is UTF-8. Text that is returned must be freed with mw_free.
void mw_free(char *text);

// Speech
typedef struct { double from, to; } MwSpan;
// "picks" has a line for each piece: 1 for a new stretch, certainty from 0 to 1, the piece, and what it was chosen from, split by tabs.
typedef struct { char *text; MwSpan *words; int32_t count; char *picks; } MwHeard;
void *mw_speech_open(const char *folder, const char *model, int32_t threads, char **problem);
// It leans towards the listed names, one on each line, when it is not sure what it heard.
bool mw_speech_run(void *speech, const float *samples, int32_t count, const char *names, MwHeard *heard, char **problem);
void mw_heard_free(MwHeard *heard);
void mw_speech_close(void *speech);

// Makes 16 kHz sound into a small MP3, or nothing when this copy of Windows cannot. Free it with mw_free_sound.
uint8_t *mw_squeeze(const float *samples, int32_t count, int32_t *size);
void mw_free_sound(uint8_t *sound);

// Files
typedef void (*MwProgress)(void *context, double part);
bool mw_download(const char *url, const char *file, const char *sha256, MwProgress progress, void *context, char **problem);
char *mw_file_sha256(const char *file);
char *mw_data_folder(void);
char *mw_app_folder(void);
char *mw_user_name(void);

// Web
// Gives back the status, or 0 when nobody answered in time.
int32_t mw_ask(const char *host, const char *path, const char *headers, const char *body, double seconds, char **reply);

// Secrets, kept in Windows Credential Manager for this person on this PC
bool mw_secret_save(const char *name, const char *text);
char *mw_secret_read(const char *name);
void mw_secret_remove(const char *name);

// Microphone, 16 kHz mono
typedef void (*MwSound)(void *context, const float *samples, int32_t count);
void *mw_microphone_start(const char *id, MwSound sound, void *context);
void mw_microphone_stop(void *microphone);

// Other sound while someone talks. The form factor is Windows' own number, or -1. Muting returns the names of the apps it muted, one on each line.
int32_t mw_output_form_factor(void);
char *mw_quiet_others(void);
void mw_unquiet(const char *names);

// Keyboard
typedef enum { MW_KEY_PRESSED, MW_KEY_RELEASED, MW_KEY_USED_AS_SHORTCUT } MwKeyEvent;
typedef void (*MwKey)(MwKeyEvent event, double held);
void mw_keys_start(int32_t key, MwKey happened);
void mw_keys_choose(int32_t key);

// Typing
// The app in front, or 0 when there is none.
uint32_t mw_front_app(void);
// Only types into that app. In any other case the text is left on the clipboard.
bool mw_paste(const char *text, uint32_t app);
bool mw_leave_on_clipboard(const char *text);
void *mw_field_focused(bool *is_password);
char *mw_field_text(void *field, int32_t longest);
char *mw_field_before_cursor(void *field);
void mw_field_free(void *field);
bool mw_is_everyday(const char *word);

// Pill
typedef enum { MW_PILL_HIDDEN, MW_PILL_LISTENING, MW_PILL_FINISHING, MW_PILL_WORKING, MW_PILL_LEARNED, MW_PILL_MESSAGE, MW_PILL_DONE, MW_PILL_NOT_PASTED } MwPillState;
typedef enum { MW_PILL_SETTINGS, MW_PILL_UNDO } MwPillButton;
void mw_pill_create(void (*clicked)(MwPillButton button));
void mw_pill_set(MwPillState state, const char *text);
void mw_pill_levels(const float *levels, int32_t count);

// Tray and windows
typedef enum {
    MW_MENU_SETTINGS, MW_MENU_UPDATES, MW_MENU_MISTAKE, MW_MENU_RECORDINGS, MW_MENU_QUIT,
    MW_MENU_TIDY, MW_MENU_TIDY_SECOND, MW_MENU_TIDY_THIRD
} MwMenu;
void mw_tray_create(bool has_updates, void (*chosen)(MwMenu item));
// A line for each model with a key: "+" when in use or "-", its name, a tab and what it has cost.
void mw_tray_set_tidying(const char *models);
void mw_when_locked(void (*locked)(void));
void mw_show_folder(const char *folder);
void mw_run(void (*wake)(void));
void mw_wake(void);
void mw_quit(void);
bool mw_only_copy(void);
bool mw_opens_at_start(void);
void mw_set_opens_at_start(bool on);

typedef struct {
    int32_t key;
    const char *microphone;
    double tail;
    bool opens_at_start, has_updates, checks_updates, keeps_day, quietens;
    double download;
    const char *problem;
    const char *words;
    const char *fixes;
    // Tidying with AI. The maker is 0 for Anthropic, 1 for OpenAI, 2 for Google and -1 for none. An ending is empty when there is no key.
    bool tidies, checks_key;
    int32_t maker;
    const char *endings[3];
    const char *tidy_problem;
} MwSettings;
typedef enum {
    MW_SET_KEY, MW_SET_MICROPHONE, MW_SET_TAIL, MW_SET_START, MW_SET_UPDATES, MW_SET_KEEPS_DAY,
    MW_ADD_WORD, MW_REMOVE_WORD, MW_REMOVE_FIX, MW_TRY_AGAIN,
    MW_SET_TIDIES, MW_SET_MAKER, MW_ADD_KEY, MW_REMOVE_KEY, MW_SET_QUIETENS
} MwEdit;
void mw_settings_show(const MwSettings *settings, void (*edited)(MwEdit edit, const char *text, double number));
void mw_settings_update(const MwSettings *settings);

// Updates
bool mw_updates_start(const char *feed, const char *key, const char *version, void (*should_quit)(void));
void mw_updates_check(void);
bool mw_updates_checks(void);
void mw_updates_set_checks(bool on);

#ifdef __cplusplus
}
#endif
#endif
