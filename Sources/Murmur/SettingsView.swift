import AVFoundation
import MurmurCore
import SwiftUI

struct SettingsView: View {
    @Bindable var store: Store
    @State private var newWord = ""
    @State private var canType = AXIsProcessTrusted()
    @State private var canListen = AVCaptureDevice.authorizationStatus(for: .audio) == .authorized

    var body: some View {
        Form {
            if let part = store.download {
                Section {
                    ProgressView(value: part) { Text("Downloading the speech model") } currentValueLabel: {
                        Text("About 610 MB, only once")
                    }
                }
            }
            if let problem = store.problem { Section {
                HStack {
                    Text(problem).foregroundStyle(.red)
                    Spacer()
                    Button("Try again") { store.tryAgain() }
                }
            } }
            if !canListen { permission("Murmur needs the microphone to hear you.", pane: "Privacy_Microphone") }
            if !canType { permission("Murmur needs Accessibility to see the key and type for you.", pane: "Privacy_Accessibility") }

            Section("Settings") {
                Picker("Key", selection: $store.key) { ForEach(TalkKey.allCases) { Text($0.name).tag($0) } }
                Picker("Microphone", selection: $store.microphone) {
                    Text("Mac default").tag("")
                    ForEach(Store.microphones, id: \.uniqueID) { Text($0.localizedName).tag($0.uniqueID) }
                }
                Picker("Keep listening after I stop", selection: $store.tail) {
                    ForEach([0.5, 1, 1.5, 2, 3], id: \.self) { Text($0 == 1 ? "1 second" : "\($0.formatted()) seconds").tag($0) }
                }
                Toggle("Open when my Mac starts", isOn: $store.opensAtLogin)
                if store.updates.isOn {
                    Toggle("Check for updates by itself", isOn: $store.updates.checksByItself)
                }
                Toggle(isOn: $store.keepsDay) {
                    Text("Keep my dictations for 24 hours")
                    Text("Sound and text, only on this Mac. Used to fix mistakes. Turning this off deletes them.")
                }
            }
            Section("Your words") {
                HStack {
                    TextField("Add a word", text: $newWord, prompt: Text("Add a word or name")).labelsHidden().onSubmit(add)
                    Button("Add", action: add)
                }
                ForEach(store.book.words, id: \.self) { word in
                    row(word, note: nil) { store.change { $0.remove(word: word) } }
                }
            }
            if !store.book.fixes.isEmpty {
                Section("Learned from your fixes") {
                    ForEach(store.book.fixes) { fix in
                        row(fix.meant, note: "heard as \(fix.heard)") { store.change { $0.remove(fix: fix) } }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 420, height: 560)
        .task {
            while !Task.isCancelled {
                canType = AXIsProcessTrusted()
                canListen = AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    private func add() {
        store.change { $0.add(newWord) }
        newWord = ""
    }

    private func row(_ title: String, note: String?, remove: @escaping () -> Void) -> some View {
        HStack {
            Text(title)
            Spacer()
            if let note { Text(note).foregroundStyle(.secondary) }
            Button("Remove \(title)", systemImage: "minus.circle", action: remove)
                .labelStyle(.iconOnly).buttonStyle(.borderless).foregroundStyle(.secondary)
        }
    }

    private func permission(_ why: String, pane: String) -> some View {
        Section {
            HStack {
                Text(why)
                Spacer()
                Link("Open Settings", destination: URL(string: "x-apple.systempreferences:com.apple.preference.security?\(pane)")!)
            }
        }
    }
}
