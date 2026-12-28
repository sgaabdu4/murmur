#include "common.h"
#include "transcribe.h"
#include <algorithm>
#include <sstream>
#include <vector>

// Added to the engine by lean.patch.
extern "C" const char *murmur_picks(const transcribe_session *session);

namespace {
struct Engine {
    HMODULE library = nullptr;
#define FN(name) decltype(&::name) name = nullptr
    FN(transcribe_init_backends);
    FN(transcribe_status_string);
    FN(transcribe_model_load_params_init);
    FN(transcribe_model_load_file);
    FN(transcribe_model_free);
    FN(transcribe_session_params_init);
    FN(transcribe_session_init);
    FN(transcribe_session_free);
    FN(transcribe_run_params_init);
    FN(transcribe_run);
    FN(transcribe_full_text);
    FN(transcribe_n_words);
    FN(transcribe_word_init);
    FN(transcribe_get_word);
    FN(murmur_picks);
#undef FN

    bool load(const std::wstring &folder) {
        if (library) return true;
        library = LoadLibraryExW((folder + L"\\transcribe.dll").c_str(), nullptr, LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_DEFAULT_DIRS);
        if (!library) return false;
        bool all = true;
#define FN(name) all = (name = reinterpret_cast<decltype(name)>(GetProcAddress(library, #name))) && all
        FN(transcribe_init_backends);
        FN(transcribe_status_string);
        FN(transcribe_model_load_params_init);
        FN(transcribe_model_load_file);
        FN(transcribe_model_free);
        FN(transcribe_session_params_init);
        FN(transcribe_session_init);
        FN(transcribe_session_free);
        FN(transcribe_run_params_init);
        FN(transcribe_run);
        FN(transcribe_full_text);
        FN(transcribe_n_words);
        FN(transcribe_word_init);
        FN(transcribe_get_word);
        FN(murmur_picks);
#undef FN
        if (all) transcribe_init_backends(narrow(folder).c_str());
        return all;
    }
};
Engine engine;

struct Speech {
    transcribe_model *model = nullptr;
    transcribe_session *session = nullptr;
    static bool isStuck(transcribe_status status) { return status == TRANSCRIBE_ERR_OUTPUT_TRUNCATED || status == TRANSCRIBE_ERR_OUTPUT_REPETITION; }
    ~Speech() {
        if (session) engine.transcribe_session_free(session);
        if (model) engine.transcribe_model_free(model);
    }
};
}

void mw_free(char *text) { free(text); }

void *mw_speech_open(const char *folder, const char *model, int32_t threads, char **problem) {
    if (!engine.load(wide(folder))) {
        *problem = copied("The speech engine is missing. Please install Murmur again.");
        return nullptr;
    }
    auto speech = new Speech;
    transcribe_model_load_params load;
    engine.transcribe_model_load_params_init(&load);
    load.backend = TRANSCRIBE_BACKEND_CPU;
    auto status = engine.transcribe_model_load_file(model, &load, &speech->model);
    if (status == TRANSCRIBE_OK) {
        transcribe_session_params params;
        engine.transcribe_session_params_init(&params);
        params.n_threads = threads;
        status = engine.transcribe_session_init(speech->model, &params, &speech->session);
    }
    if (status == TRANSCRIBE_OK) return speech;
    *problem = copied(std::string(engine.transcribe_status_string(status)));
    delete speech;
    return nullptr;
}

bool mw_speech_run(void *handle, const float *samples, int32_t count, const char *names, MwHeard *heard, char **problem) {
    auto speech = static_cast<Speech *>(handle);
    transcribe_run_params params;
    engine.transcribe_run_params_init(&params);
    params.language = "en";
    params.timestamps = TRANSCRIBE_TIMESTAMPS_WORD;
    std::vector<std::string> lines;
    std::istringstream list(names);
    for (std::string line; std::getline(list, line);) if (!line.empty()) lines.push_back(line);
    std::vector<const char *> listed;
    for (auto &line : lines) listed.push_back(line.c_str());
    // The model can get stuck repeating a word. Leaving out the list or changing its style often gets it out, and part of the words is better than none.
    struct Try { transcribe_transcript_style style; bool leans; };
    auto status = TRANSCRIBE_OK;
    std::string picks;
    for (auto now : {Try{TRANSCRIBE_TRANSCRIPT_STYLE_CLEAN, true}, Try{TRANSCRIBE_TRANSCRIPT_STYLE_CLEAN, false}, Try{TRANSCRIBE_TRANSCRIPT_STYLE_VERBATIM, false}}) {
        if (listed.empty() && now.leans) continue;
        params.transcript_style = now.style;
        params.vocabulary = now.leans ? listed.data() : nullptr;
        params.n_vocabulary = now.leans ? static_cast<int32_t>(listed.size()) : 0;
        status = engine.transcribe_run(speech->session, samples, count, &params);
        picks += engine.murmur_picks(speech->session);
        if (!Speech::isStuck(status)) break;
    }
    if (status != TRANSCRIBE_OK && !Speech::isStuck(status)) {
        *problem = copied(std::string(engine.transcribe_status_string(status)));
        return false;
    }
    const char *text = engine.transcribe_full_text(speech->session);
    heard->text = copied(std::string(text ? text : ""));
    heard->picks = copied(picks);
    int words = engine.transcribe_n_words(speech->session);
    heard->words = static_cast<MwSpan *>(calloc(words > 0 ? words : 1, sizeof(MwSpan)));
    heard->count = 0;
    for (int i = 0; i < words; i++) {
        transcribe_word word;
        engine.transcribe_word_init(&word);
        if (engine.transcribe_get_word(speech->session, i, &word) != TRANSCRIBE_OK) continue;
        double from = word.t0_ms / 1000.0, to = word.t1_ms / 1000.0;
        heard->words[heard->count++] = {from, to > from ? to : from};
    }
    return true;
}

void mw_heard_free(MwHeard *heard) {
    free(heard->text);
    free(heard->words);
    free(heard->picks);
    *heard = {};
}

void mw_speech_close(void *speech) { delete static_cast<Speech *>(speech); }
