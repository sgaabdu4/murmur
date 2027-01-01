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
            if !isSetUp { setup }
            if let problem = store.problem { Section {
                HStack {
                    Text(problem).foregroundStyle(.red)
                    Spacer()
                    Button("Try again") { store.tryAgain() }
                }
            } }

            Section("Settings") {
                Picker("Key", selection: $store.key) { ForEach(TalkKey.allCases) { Text($0.name).tag($0) } }
                Picker("Microphone", selection: $store.microphone) {
                    Text("Mac default").tag("")
                    ForEach(Store.microphones, id: \.uniqueID) { Text($0.localizedName).tag($0.uniqueID) }
                }
                Picker("Keep listening after I stop", selection: $store.tail) {
                    ForEach([0.5, 1, 1.5, 2, 3], id: \.self) { Text($0 == 1 ? "1 second" : "\($0.formatted()) seconds").tag($0) }
                }
                Toggle(isOn: $store.quietens) {
                    Text("Turn other sounds off while I talk")
                    Text("Only sound from the speakers. A video or song playing nearby can be written down instead of you.")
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
            TidySection(store: store)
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

    private var isSetUp: Bool { canListen && canType && store.speech == .ready }

    private var setup: some View {
        Section {
            permission("1. Microphone", why: "Lets Murmur hear you.", allowed: canListen, pane: "Privacy_Microphone")
            permission("2. Accessibility", why: "Lets Murmur see your key and type for you.", allowed: canType, pane: "Privacy_Accessibility")
            step("3. Speech model", icon: speechIcon) {
                switch store.speech {
                case .downloading(let part):
                    ProgressView(value: part)
                    Text("Downloading, \(Int(part * 590)) of 590 MB. Only once.")
                case .preparing:
                    ProgressView().progressViewStyle(.linear)
                    Text("Getting it ready for this Mac. The first time can take a few minutes.")
                case .ready: Text("Ready")
                case .failed: Text("Not ready yet")
                }
            }
        } header: {
            Text("Set up Murmur")
            Text(advice)
        }
    }

    private var advice: String {
        switch (canListen && canType, store.speech) {
        case (true, .failed): "The speech model still needs to load."
        case (true, _): "Nearly there. Nothing left for you to do."
        case (false, .downloading): "Do steps 1 and 2 while the download runs."
        case (false, _): "Allow steps 1 and 2 to start talking."
        }
    }

    private var speechIcon: (name: String, colour: Color) {
        switch store.speech {
        case .downloading: ("arrow.down.circle", .accentColor)
        case .preparing: ("gearshape", .accentColor)
        case .ready: ("checkmark.circle.fill", .green)
        case .failed: ("exclamationmark.circle", .red)
        }
    }

    private func permission(_ title: String, why: String, allowed: Bool, pane: String) -> some View {
        HStack {
            step(title, icon: allowed ? ("checkmark.circle.fill", .green) : ("circle", .secondary)) { Text(allowed ? "Allowed" : why) }
            if !allowed {
                Link("Allow", destination: URL(string: "x-apple.systempreferences:com.apple.preference.security?\(pane)")!)
                    .buttonStyle(.bordered)
            }
        }
    }

    private func step(_ title: String, icon: (name: String, colour: Color), @ViewBuilder detail: () -> some View) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon.name).foregroundStyle(icon.colour).font(.title3).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).fontWeight(.medium)
                detail().font(.callout).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
    }
}
