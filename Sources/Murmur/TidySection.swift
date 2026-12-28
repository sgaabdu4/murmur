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
                    Text("Fixes slips and removes false starts. Used only when a dictation needs it.")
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
                SecureField("Key", text: $newKey, prompt: Text(store.tidying.maker == nil ? "Paste an Anthropic or OpenAI key" : "Paste another key"))
                    .labelsHidden().onSubmit(add)
                if isChecking { ProgressView().controlSize(.small) }
                Button("Add", action: add).disabled(isChecking)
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
