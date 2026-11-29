import SwiftUI

/// Lenny's first sight: the one time he introduces himself. **He stays big
/// the whole time**: his head is there from the first frame in the upper third,
/// his eyes come in, and **each line is a bubble right under him that you tap
/// through** (no typing to wait for, two lines only), with a pose per line: a
/// hop on "Hi", then his eyes glance down to the button. It ends on **one
/// highlighted pill**, "Let's go", in the usual pill row (the first line's pill
/// says "Next"; a tap anywhere also moves on). He keeps breathing and blinking
/// while you read. It plays once per install (`lennyIntroSeen`). Reduce Motion
/// keeps the order and the taps, drops the rise, the hop and the blinks.
struct LennyIntroView: View {
    /// The session is still being read: he waits, head only, and nothing plays
    /// (this view is replaced by a fresh one once it's read).
    var isWaiting = false
    /// The screen is on its way out: everything fades and drifts down.
    var isLeaving = false
    var onContinue: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    /// The sequence has started (it waits for the app to be on screen).
    @State private var started = false
    @State private var settled = false
    /// The eyes' arrival: 0 = not there yet, 1 = open.
    @State private var eyesIn = 0.0
    @State private var blinkHeight = 1.0
    @State private var eyesOffset = CGSize.zero
    @State private var mood = LennyMood.idle
    /// The line on screen: -1 before the first.
    @State private var line = -1

    private static let size: CGFloat = 132
    private static let messages = [
        "Hi, I'm Lenny.",
        "Tell me where you want to go. I'll find the huts and plan your stays.",
    ]
    private var isLast: Bool { line >= Self.messages.count - 1 }

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                // Lenny, big, in the upper third.
                LennyDisc(
                    mood: mood,
                    eyesScale: 0.6 + 0.4 * eyesIn,
                    eyesHeight: blinkHeight,
                    eyesOpacity: eyesIn,
                    breathes: true,
                    eyesOffset: eyesOffset
                )
                .frame(width: Self.size, height: Self.size)
                .scaleEffect(settled || reduceMotion ? 1 : 0.92)
                .offset(y: settled || reduceMotion ? 0 : 12)
                .padding(.top, proxy.size.height * 0.2)
                .accessibilityLabel(tr("Lenny"))

                // His line, right under him: one at a time, the old one gives way.
                ZStack {
                    if line >= 0 {
                        T(Self.messages[line])
                            .font(AppFont.regularLabel(18))
                            .foregroundColor(.homeText)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 16)
                            .background(Color.homePill, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                            .frame(maxWidth: 300)
                            .id(line)
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .offset(y: reduceMotion ? 0 : 10)),
                                removal: .opacity
                            ))
                    }
                }
                .padding(.top, 28)
                .animation(.spring(response: 0.5, dampingFraction: 0.86), value: line)

                Spacer(minLength: 0)

                // One action: Next, then Let's go.
                DetailTextButton(title: isLast ? "Let's go" : "Next", isHighlighted: true, action: advance)
                    .padding(.horizontal, 40)
                    .opacity(line >= 0 ? 1 : 0)
                    .animation(.smooth(duration: 0.4), value: line >= 0)
                    .disabled(line < 0)
                    .controlStackPadding()
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            guard !isWaiting else { return }
            line >= 0 ? advance() : skipToFirstLine()
        }
        .opacity(isLeaving ? 0 : 1)
        .offset(y: isLeaving && !reduceMotion ? 14 : 0)
        .background(Color.homeBackground.ignoresSafeArea())
        .ignoresSafeArea(edges: .bottom)
        // Started from here rather than `.task`: it waits until the app is
        // really on screen (a launch in the background would play it unseen)
        // and nothing about the view's life can cut it halfway.
        .onAppear { start() }
        .onChange(of: scenePhase) { _, phase in if phase == .active { start() } }
        .task { await blinkNow() }
    }

    // MARK: - The order of things

    private func start() {
        guard !started, !isWaiting, scenePhase == .active else { return }
        started = true
        Task { await play() }
    }

    /// A tap before the first line: everything is there at once, never a
    /// blank head waiting.
    private func skipToFirstLine() {
        started = true
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            settled = true
            eyesIn = 1
        }
        line = 0
    }

    /// From the first frame he is there: he settles, his eyes come in, he hops
    /// and says hi.
    private func play() async {
        if reduceMotion {
            skipToFirstLine()
            return
        }
        withAnimation(.spring(response: 0.6, dampingFraction: 0.82)) { settled = true }
        try? await Task.sleep(for: .milliseconds(350))
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) { eyesIn = 1 }
        try? await Task.sleep(for: .milliseconds(450))
        // "Hi": a hop, and the line arrives with it (unless a tap got there first).
        guard line < 0 else { return }
        mood = .happy
        line = 0
        try? await Task.sleep(for: .milliseconds(850))
        mood = .idle
    }

    /// A tap: the next line (his eyes glance down to the button), or in.
    private func advance() {
        guard !isLast else {
            onContinue()
            return
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        line += 1
        if reduceMotion { return }
        if isLast {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                eyesOffset = CGSize(width: -0.03, height: 0.05)
            }
        }
    }

    /// While the lines are read, he blinks now and then.
    private func blinkNow() async {
        guard !reduceMotion else { return }
        try? await Task.sleep(for: .seconds(3))
        while !Task.isCancelled {
            await blink()
            try? await Task.sleep(for: .milliseconds(Int.random(in: 3000...5000)))
        }
    }

    private func blink() async {
        withAnimation(.easeIn(duration: 0.07)) { blinkHeight = 0.4 }
        try? await Task.sleep(for: .milliseconds(80))
        withAnimation(.easeOut(duration: 0.12)) { blinkHeight = 1 }
    }
}
