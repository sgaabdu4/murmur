import AVFoundation
import MurmurCore
import SwiftUI

struct VoiceTestView: View {
    let store: Store
    @State private var number = VoiceTest.firstMissing
    @State private var recording = false
    @State private var level: Float = 0
    @State private var problem: String?
    @State private var recorder: Recorder?
    @State private var isClosed = false

    var body: some View {
        VStack(spacing: 18) {
            if number < VoiceTest.lines.count {
                let line = VoiceTest.lines[number]
                Text("\(number + 1) of \(VoiceTest.lines.count)").foregroundStyle(.secondary)
                Text(line.how.rawValue).font(.headline)
                Text(line.text).font(.title2).multilineTextAlignment(.center).frame(minHeight: 70)
                Button(recording ? "Stop" : "Record") { Task { await toggle(line) } }
                    .keyboardShortcut(.defaultAction).controlSize(.large)
                HStack {
                    Button("Back") { number = max(0, number - 1) }.disabled(recording || number == 0)
                    Button("Skip") { number += 1 }.disabled(recording)
                }
            } else {
                Text("All done. Thank you!").font(.title2)
                Button("Start again") { number = 0 }
            }
            if let problem { Text(problem).foregroundStyle(.red) }
            Text("Recordings stay on this Mac.").font(.footnote).foregroundStyle(.secondary)
        }
        .padding(28)
        .frame(width: 460, height: 320)
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.willCloseNotification)) { note in
            guard (note.object as? NSWindow)?.contentViewController is NSHostingController<Self> else { return }
            isClosed = true
            Task { await stopUnsaved() }
        }
    }

    private func stopUnsaved() async {
        guard recording, let recorder else { return }
        recording = false
        _ = await recorder.stop()
    }

    private func toggle(_ line: VoiceTest.Line) async {
        problem = nil
        do {
            if recording, let recorder {
                try? await Task.sleep(for: .milliseconds(400))
                guard recording else { return }
                recording = false
                let samples = await recorder.stop()
                try VoiceTest.save(samples, line)
                number += 1
            } else {
                isClosed = false
                let recorder = Recorder { _ in }
                try await recorder.start(microphone: store.microphone)
                self.recorder = recorder
                recording = true
                if isClosed { await stopUnsaved() }
            }
        } catch {
            recording = false
            problem = "That didn't record: \(error.localizedDescription)"
        }
    }
}

enum VoiceTest {
    enum How: String { case normal = "Say it normally", quiet = "Say it quietly", whisper = "Whisper it" }
    struct Line {
        let id: Int
        let how: How
        let text: String
    }

    static let folder = Store.folder.appending(path: "voice-test")
    static let lines: [Line] = {
        let normal = [
            "I asked Claude to fix the bug.", "Open Claude Code and run the tests.", "Save the file in the cloud.",
            "Ask Claude to move it to the cloud.", "Our cloud storage bill went up.", "Codex and Claude both missed it.",
            "Google Cloud is down again.", "Claude's plan looks good to me.", "My name is Abid Gafoor.",
            "Abdul Gafoor is my name.", "Please send it to Abid by Friday.", "Can you ask Abdul to call me?",
            "The rating is 5.5 out of 10.", "We need 25 chairs and 3 tables.", "It costs £250.",
            "The meeting is at 3:30 pm.", "Update it to version 2.1.", "About 95% of people agree.",
            "إن شاء الله", "الحمد لله", "ما شاء الله", "سبحان الله", "جزاك الله خيرا", "السلام عليكم",
            "I will finish it tomorrow إن شاء الله", "الحمد لله everything is working now.", "أستغفر الله", "بسم الله",
            "Do you know what I mean when I say it feels slow?", "Please make the button a little bigger.",
        ]
        let soft = [
            "I asked Claude to fix the bug.", "Save the file in the cloud.", "My name is Abid Gafoor.",
            "The rating is 5.5 out of 10.", "الحمد لله everything is working now.", "Please make the button a little bigger.",
        ]
        let all = normal.map { (How.normal, $0) } + soft.map { (How.quiet, $0) } + soft.map { (How.whisper, $0) }
        return all.enumerated().map { Line(id: $0.offset, how: $0.element.0, text: $0.element.1) }
    }()

    private static func file(_ line: Line) -> URL { folder.appending(path: String(format: "%03d-you.wav", line.id)) }

    static var firstMissing: Int {
        lines.firstIndex { !FileManager.default.fileExists(atPath: file($0).path) } ?? lines.count
    }

    static func save(_ samples: [Float], _ line: Line) throws {
        try Diary.write(samples, to: file(line))
        let cases = lines.map { "\($0.how == .normal ? "normal" : $0.how == .quiet ? "quiet" : "whisper")\tyou\t-\t\($0.text)" }
        try cases.joined(separator: "\n").write(to: folder.appending(path: "cases.tsv"), atomically: true, encoding: .utf8)
    }
}
