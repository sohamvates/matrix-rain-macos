import ScreenSaver
import AppKit

// ── One falling stream — mirrors the Character class in the third-party ───────
private final class Stream {
    var x:             CGFloat
    var y:             CGFloat        // top of column (Y-up, falls toward minY)
    var speed:         CGFloat        // px/frame [2, 12]
    var lifespan:      CGFloat        // counts down from totalLifespan → 0
    let totalLifespan: CGFloat        // [300, 500]
    var glyphs:        [Character]    // grows every 3 lifespan units
    let special:       Bool           // 1% — empty/invisible placeholder

    init(x: CGFloat, y: CGFloat, speed: CGFloat,
         totalLifespan: CGFloat, glyphs: [Character], special: Bool) {
        self.x             = x
        self.y             = y
        self.speed         = speed
        self.lifespan      = totalLifespan
        self.totalLifespan = totalLifespan
        self.glyphs        = glyphs
        self.special       = special
    }
}

@objc(MatrixRainView)
final class MatrixRainView: ScreenSaverView {

    // ── 161-char pool (exact third-party pool) ────────────────────────────────
    private let pool = Array(
        "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ" +
        "0123456789" +
        "あアかカさサたタなナはハまマやヤらラわワ" +
        "いイきキしシちチにニひヒみミりリゐヰ" +
        "うウくクすスつツぬヌふフむムゆユるル" +
        "えエけケせセてテねネへヘめメれレゑヱ" +
        "おオこコそソとトのノほホもモよヨろロ" +
        "をヲんンゃゅょ"
    )

    // ── Constants (exact third-party values) ──────────────────────────────────
    private let noOfLines = 100
    private let charH: CGFloat = 12.0

    private var streams:  [Stream] = []
    private var monoFont: NSFont!

    // Head: (0.75, 1.0, 0.75, 1.0) — exact third-party value
    private let headColor = NSColor(calibratedRed: 0.75, green: 1.0, blue: 0.75, alpha: 1.0)

    // ── Init ─────────────────────────────────────────────────────────────────
    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        monoFont = NSFont.systemFont(ofSize: isPreview ? 6.0 : 12.0)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        monoFont = NSFont.systemFont(ofSize: 12.0)
    }

    // ── Helpers ───────────────────────────────────────────────────────────────
    private func rnd() -> CGFloat { CGFloat.random(in: 0..<1) }
    private func randomGlyph() -> Character { pool.randomElement()! }

    private func makeStream(scattered: Bool) -> Stream {
        let isSpecial = rnd() >= 0.99
        // X snapped to 12px grid (exact third-party formula)
        let x         = floor(rnd() * bounds.width / charH) * charH
        // Y: scattered = random on screen; new = just above top
        let y         = scattered
                        ? CGFloat.random(in: bounds.minY...bounds.maxY)
                        : bounds.maxY + rnd() * 50
        let speed     = rnd() * 10.0 + 2.0          // [2, 12]
        let totalLife = rnd() * 200.0 + 300.0        // [300, 500]
        let count     = isSpecial ? 0 : Int(rnd() * 15) + 6   // [6, 20]
        let glyphs    = (0..<count).map { _ in randomGlyph() }

        return Stream(x: x, y: y, speed: speed,
                      totalLifespan: totalLife, glyphs: glyphs, special: isSpecial)
    }

    // ── Start ─────────────────────────────────────────────────────────────────
    override func startAnimation() {
        streams = (0..<noOfLines).map { _ in makeStream(scattered: true) }
        // Randomise lifespan so streams start at different stages
        for s in streams { s.lifespan = rnd() * s.totalLifespan }
        super.startAnimation()
    }

    // ── Animate (default 30 fps — no override of animationTimeInterval) ───────
    override func animateOneFrame() {
        let prevLifespanInts = streams.map { Int($0.lifespan) }

        for (i, s) in streams.enumerated() {
            s.y        -= s.speed
            s.lifespan -= s.speed * 0.1

            if !s.special {
                // Grow trail: each time lifespan int crosses a multiple of 3
                let prev = prevLifespanInts[i]
                let curr = Int(s.lifespan)
                if curr < prev {
                    for v in stride(from: prev - 1, through: max(curr, 0), by: -1) {
                        if v % 3 == 0 { s.glyphs.append(randomGlyph()); break }
                    }
                }
                // Random glyph mutation
                if rnd() < 0.05, !s.glyphs.isEmpty {
                    let idx = Int(rnd() * CGFloat(s.glyphs.count))
                    s.glyphs[idx] = randomGlyph()
                }
            }
        }

        // Remove dead streams
        streams.removeAll { s in
            s.special ? s.y < bounds.minY - 100 : s.lifespan <= 0
        }

        // Replenish to exactly noOfLines
        while streams.count < noOfLines {
            streams.append(makeStream(scattered: false))
        }

        setNeedsDisplay(bounds)
    }

    // ── Draw ─────────────────────────────────────────────────────────────────
    override func draw(_ rect: NSRect) {
        NSColor.black.setFill()
        bounds.fill()

        guard let ctx = NSGraphicsContext.current?.cgContext else { return }

        for s in streams {
            guard !s.glyphs.isEmpty else { continue }

            // Alpha same for ALL trail chars: (lifespan/totalLifespan) × 0.5
            let alpha      = max(0, (s.lifespan / s.totalLifespan) * 0.5)
            let trailColor = NSColor(calibratedRed: 0.0, green: 1.0, blue: 0.0, alpha: alpha)
            let count      = s.glyphs.count

            // Horizontal mirror (exact third-party CTM technique)
            ctx.saveGState()
            ctx.translateBy(x: bounds.width, y: s.y)
            ctx.scaleBy(x: -1.0, y: 1.0)

            for i in 0..<count {
                let charY   = -CGFloat(i) * charH   // 0=top, negative=lower
                let screenY = s.y + charY

                guard screenY > bounds.minY - charH,
                      screenY < bounds.maxY + charH else { continue }

                // Last glyph = HEAD (leading edge, bottom of column)
                let isHead = (i == count - 1)
                let color  = isHead ? headColor : trailColor

                NSAttributedString(
                    string: String(s.glyphs[i]),
                    attributes: [.font: monoFont!, .foregroundColor: color]
                ).draw(at: NSPoint(x: bounds.width - s.x, y: charY))
            }

            ctx.restoreGState()
        }
    }

    override var hasConfigureSheet: Bool { false }
    override var configureSheet:   NSWindow? { nil }
}
