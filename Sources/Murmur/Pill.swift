import AppKit
import MurmurCore
import SwiftUI

@Observable
final class PillModel {
    enum State: Equatable {
        case hidden, listening, finishing, working, done, notPasted
        case learned(WordBook.Fix)
        case message(String)
    }
    var state = State.hidden
    var levels = [CGFloat](repeating: 0, count: 14)
    var openSettings: () -> Void = {}
    var undo: (WordBook.Fix) -> Void = { _ in }
    private var loudest: Float = 0.004

    func reset() {
        levels = [CGFloat](repeating: 0, count: 14)
        loudest = 0.004
    }

    func heard(_ level: Float) {
        loudest = max(level, loudest * 0.995, 0.0015)
        levels.removeFirst()
        levels.append(CGFloat(min(1, (level / loudest).squareRoot())))
    }
}

struct PillView: View {
    let model: PillModel
    @State private var pointedAt = false

    var body: some View {
        VStack {
            Spacer()
            if model.state != .hidden {
                pill.transition(.scale(scale: 0.85, anchor: .bottom).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 12)
        .animation(.spring(duration: 0.28), value: model.state)
    }

    private var isWave: Bool { [.listening, .finishing, .working].contains(model.state) }

    private var sides: (leading: CGFloat, trailing: CGFloat) {
        switch model.state {
        case .done: (12, 12)
        case .notPasted: (20, 12)
        default: (24, isWave && pointedAt ? 8 : 24)
        }
    }

    private var pill: some View {
        HStack(spacing: 0) {
            switch model.state {
            case .learned(let fix):
                Text("Learned \(fix.meant)").lineLimit(1)
                Button("Undo") { model.undo(fix) }.buttonStyle(.plain).foregroundStyle(.white.opacity(0.6)).padding(.leading, 14)
            case .done:
                Tick()
            case .notPasted:
                Text("Paste with").padding(.trailing, 10)
                Key(name: "⌘").padding(.trailing, 4).accessibilityLabel("Command")
                Key(name: "V")
            case .message(let text):
                Text(text).lineLimit(1)
            default:
                if model.state == .listening { Wave(levels: model.levels) } else { Dots() }
                if pointedAt {
                    Rectangle().fill(.white.opacity(0.2)).frame(width: 1, height: 18).padding(.leading, 16).padding(.trailing, 8)
                    SettingsButton(action: model.openSettings)
                }
            }
        }
        .font(.system(size: 13))
        .foregroundStyle(.white)
        .padding(.leading, sides.leading)
        .padding(.trailing, sides.trailing)
        .frame(height: 44)
        .background(.black, in: .capsule)
        .overlay(Capsule().strokeBorder(.white.opacity(0.24), lineWidth: 1))
        .contentShape(.capsule)
        .onHover { inside in withAnimation(.easeInOut(duration: 0.26)) { pointedAt = inside } }
    }
}

private struct SettingsButton: View {
    let action: () -> Void
    @State private var pointedAt = false

    var body: some View {
        Button(action: action) {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(pointedAt ? 1 : 0.7))
                .frame(width: 28, height: 28)
                .background(.white.opacity(pointedAt ? 0.17 : 0), in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Settings")
        .onHover { pointedAt = $0 }
    }
}

private struct Wave: View {
    let levels: [CGFloat]
    private static let shape: [CGFloat] = [0.35, 0.5, 0.65, 0.55, 0.8, 0.95, 1, 1, 0.95, 0.8, 0.55, 0.65, 0.5, 0.35]

    var body: some View {
        HStack(spacing: 3) {
            ForEach(Self.shape.indices, id: \.self) { i in
                Capsule()
                    .fill(.white)
                    .frame(width: 3, height: height(i))
            }
        }
        .frame(height: 24)
        .animation(.easeOut(duration: 0.12), value: levels)
        .accessibilityLabel("Listening")
    }

    private func height(_ i: Int) -> CGFloat {
        let fromMiddle = abs(CGFloat(i) - 6.5)
        let level = levels[max(0, levels.count - 1 - Int(fromMiddle * 1.2))]
        return 4 + 20 * Self.shape[i] * level
    }
}

private struct Tick: View {
    @State private var drawn = false

    var body: some View {
        Path { line in
            line.move(to: CGPoint(x: 4.5, y: 10.5))
            line.addLine(to: CGPoint(x: 8.3, y: 14.3))
            line.addLine(to: CGPoint(x: 15.5, y: 6.3))
        }
        .trim(from: 0, to: drawn ? 1 : 0)
        .stroke(.white, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        .frame(width: 20, height: 20)
        .onAppear { withAnimation(.easeOut(duration: 0.25).delay(0.15)) { drawn = true } }
        .accessibilityLabel("Done")
    }
}

private struct Key: View {
    let name: String

    var body: some View {
        Text(name)
            .fontWeight(.medium)
            .frame(width: 24, height: 24)
            .background(.white.opacity(0.13), in: .rect(cornerRadius: 7))
            .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(.white.opacity(0.28), lineWidth: 1))
    }
}

private struct Dots: View {
    var body: some View {
        TimelineView(.animation) { moment in
            let turn = moment.date.timeIntervalSinceReferenceDate / 1.2
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(.white.opacity(0.3 + 0.7 * max(0, sin((turn - Double(i) / 6) * 2 * .pi))))
                        .frame(width: 6, height: 6)
                }
            }
        }
        .frame(width: 81, height: 24)
        .accessibilityLabel("Writing")
    }
}

final class PillPanel: NSPanel {
    init(model: PillModel) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 80), styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        level = .statusBar
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        contentView = NSHostingView(rootView: PillView(model: model))
    }

    override var canBecomeKey: Bool { false }

    func show() {
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) }) ?? .main else { return }
        setFrameOrigin(NSPoint(x: screen.visibleFrame.midX - frame.width / 2, y: screen.visibleFrame.minY))
        orderFrontRegardless()
    }
}
