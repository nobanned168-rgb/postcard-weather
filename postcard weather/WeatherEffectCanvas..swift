import SwiftUI

struct WeatherEffectCanvas: View {
    let condition: String
    let temperature: Double

    var body: some View {
        ZStack {

            if isSnow {
                SnowLayer()
            }

            if isRain {
                RainLayer(intensity: rainIntensity)
            }

            if isHeavyRain {
                HeavyRainSplashLayer()
            }

            if isCloudy {
                CloudyFilter()
            }

            if isSunny {
                SunBeamLayer()
            }

            if isHot {
                HeatWaveLayer()
            }

            if isCold {
                FrostEdgeLayer()
            }

            if isFreezing {
                IceEdgeLayer()
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: - Conditions
    var lower: String { condition.lowercased() }

    var isRain: Bool {
        lower.contains("rain") || lower.contains("drizzle")
    }

    var isHeavyRain: Bool {
        lower.contains("heavy")
    }

    var rainIntensity: Double {
        if isHeavyRain { return 1.0 }
        if lower.contains("light") { return 0.4 }
        return 0.7
    }

    var isSnow: Bool {
        lower.contains("snow")
    }

    var isCloudy: Bool {
        lower.contains("cloud")
    }

    var isSunny: Bool {
        lower.contains("sun") || lower.contains("clear")
    }

    var isHot: Bool { temperature > 30 }
    var isCold: Bool { temperature < 10 && temperature >= 0 }
    var isFreezing: Bool { temperature < 0 }
}

struct RainLayer: View {
    let intensity: Double

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate

            Canvas { context, size in
                // 固定 seed，保证“随机但稳定”
                let seed = Int(size.width + size.height)
                var generator = SeededRandomNumberGenerator(seed: seed)

                let drops = Int(200 * intensity)

                for _ in 0..<drops {
                    let x = Double.random(in: 0...size.width, using: &generator)
                    let y = Double.random(in: 0...size.height, using: &generator)

                    // 用时间 t 做相位，让雨痕有轻微动态变化
                    let length = 10 + sin(t * 0.8 + x / 50) * 4

                    let path = Path { p in
                        p.move(to: CGPoint(x: x, y: y))
                        p.addLine(to: CGPoint(x: x + 2, y: y + length))
                    }

                    context.stroke(
                        path,
                        with: .color(.white.opacity(0.25)),
                        lineWidth: 1
                    )
                }
            }
        }
    }
}

struct HeavyRainSplashLayer: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate

            Canvas { context, size in
                for _ in 0..<40 {
                    let x = Double.random(in: 0...size.width)
                    let y = Double.random(in: 0...size.height)

                    let radius = 2 + sin(t * 2 + x / 30) * 1.5

                    let splash = Path(ellipseIn: CGRect(
                        x: x - radius,
                        y: y - radius,
                        width: radius * 2,
                        height: radius
                    ))

                    context.fill(
                        splash,
                        with: .color(.white.opacity(0.2))
                    )
                }
            }
        }
    }
}

struct SnowLayer: View {
    @State private var snowflakes: [Snowflake] = Snowflake.generate()

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                for i in snowflakes.indices {
                    var flake = snowflakes[i]
                    flake.update(in: size)
                    snowflakes[i] = flake

                    let rect = CGRect(
                        x: flake.x,
                        y: flake.y,
                        width: flake.size,
                        height: flake.size
                    )

                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(.white.opacity(0.9))
                    )
                }
            }
        }
    }
}

struct Snowflake {
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var speed: CGFloat

    mutating func update(in size: CGSize) {
        y += speed
        if y > size.height {
            y = -10
        }
    }

    static func generate() -> [Snowflake] {
        (0..<80).map { _ in
            Snowflake(
                x: CGFloat.random(in: 0...320),
                y: CGFloat.random(in: 0...480),
                size: CGFloat.random(in: 2...5),
                speed: CGFloat.random(in: 0.5...1.5)
            )
        }
    }
}

struct CloudyFilter: View {
    var body: some View {
        Color.black.opacity(0.25)
            .blendMode(.multiply)
    }
}

struct SunBeamLayer: View {
    @State private var angle: Double = -10

    var body: some View {
        LinearGradient(
            colors: [.white.opacity(0.35), .clear],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .rotationEffect(.degrees(angle))
        .blur(radius: 20)
        .onAppear {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                angle = 10
            }
        }
    }
}

struct HeatWaveLayer: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate

            Canvas { context, size in
                let rows = 20

                for i in 0..<rows {
                    let y = size.height * CGFloat(i) / CGFloat(rows)
                    let offset = sin(t * 1.5 + Double(i) * 0.5) * 6

                    var path = Path()
                    path.move(to: CGPoint(x: -20 + offset, y: y))
                    path.addLine(to: CGPoint(x: size.width + 20 + offset, y: y))

                    context.stroke(
                        path,
                        with: .color(.white.opacity(0.12)),
                        lineWidth: 2
                    )
                }
            }
            .blendMode(.overlay)
            .blur(radius: 4)
        }
    }
}



struct FrostEdgeLayer: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.white.opacity(0.4), .clear],
                startPoint: .top,
                endPoint: .center
            )
            LinearGradient(
                colors: [.white.opacity(0.4), .clear],
                startPoint: .bottom,
                endPoint: .center
            )
            LinearGradient(
                colors: [.white.opacity(0.4), .clear],
                startPoint: .leading,
                endPoint: .center
            )
            LinearGradient(
                colors: [.white.opacity(0.4), .clear],
                startPoint: .trailing,
                endPoint: .center
            )
        }
        .blur(radius: 6)
    }
}
struct IceEdgeLayer: View {
    var body: some View {
        ZStack {
            FrostEdgeLayer()

            // 冰裂纹纹理
            Canvas { context, size in
                for _ in 0..<40 {
                    let x = Double.random(in: 0...size.width)
                    let y = Double.random(in: 0...size.height)

                    let path = Path { p in
                        p.move(to: CGPoint(x: x, y: y))
                        p.addLine(to: CGPoint(x: x + Double.random(in: -20...20),
                                              y: y + Double.random(in: -20...20)))
                    }

                    context.stroke(path,
                                   with: .color(.white.opacity(0.3)),
                                   lineWidth: 0.6)
                }
            }
        }
        .blur(radius: 1)
    }
}

struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: Int) {
        self.state = UInt64(seed)
    }

    mutating func next() -> UInt64 {
        // 简单的 xorshift64* 伪随机算法
        state &+= 0x9e3779b97f4a7c15
        var x = state
        x ^= x >> 12
        x ^= x << 25
        x ^= x >> 27
        return x &* 2685821657736338717
    }
}
