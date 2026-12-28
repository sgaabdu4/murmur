import MurmurCore
import SwiftUI

struct TidySection: View {
    @Bindable var store: Store
    @State private var newKey = ""
    @State private var isChecking = false
    @State private var problem: String?

    var body: some View {
        Section {
            if let maker = store.tidying.maker {
                Toggle(isOn: $store.tidying.isOn) {
                    Text("Tidy what I say")
                    Text(maker.listens ? "Listens again when Murmur is not sure what it heard, and removes false starts." : "Fixes slips and removes false starts. Used only when a dictation needs it.")
                }
                if store.tidying.makers.count > 1 {
                    Picker("Model", selection: Binding(get: { maker }, set: { store.tidying.choose($0) })) {
                        ForEach(store.tidying.makers) { Text($0.model).tag($0) }
                    }
                } else {
                    LabeledContent("Model", value: maker.model)
                }
                ForEach(store.tidying.makers) { maker in
                    LabeledContent {
                        Button("Remove") { store.removeKey(maker) }.accessibilityLabel("Remove the \(maker.name) key")
                    } label: {
                        Text("\(maker.name) key")
                        Text("Ends in \(store.tidying.endings[maker] ?? "")")
                    }
                }
            }
            HStack {
                SecureField("Key", text: $newKey, prompt: Text(store.tidying.maker == nil ? "Paste an Anthropic, OpenAI or Gemini key" : "Paste another key"))
                    .labelsHidden().onSubmit(add)
                if isChecking { ProgressView().controlSize(.small) }
                Button("Add", action: add).disabled(isChecking || newKey.isEmpty)
            }
            if let problem = problem ?? store.tidyProblem { Text(problem).foregroundStyle(.red) }
        } header: {
            Text("Tidy with AI")
        } footer: {
            Text(note).font(.callout).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var note: String {
        guard let maker = store.tidying.maker else { return "Optional. Without a key, everything you say stays on this Mac." }
        if maker.listens {
            return "When Murmur is unsure of a word, the few seconds around it go to \(maker.name), with the text and your list of words. Words it keeps putting right join your list. Use a key with billing turned on, because Google may read and learn from what is sent with a free one. Keys are kept in your Mac's Keychain."
        }
        return "Text that needs tidying is sent to \(maker.name), with your list of words. Your voice stays on this Mac. Keys are kept in your Mac's Keychain."
    }

    private func add() {
        guard !isChecking else { return }
        isChecking = true
        Task {
            problem = await store.addKey(newKey.trimmingCharacters(in: .whitespacesAndNewlines))
            if problem == nil { newKey = "" }
            isChecking = false
        }
    }
}
