import SwiftUI

// MARK: - 1. 统一字体扩展
extension Font {
    static func elegantSerif(size: CGFloat) -> Font {
        .custom("Georgia-BoldItalic", size: size)
    }
    static func elegantClassic(size: CGFloat) -> Font {
        .custom("Baskerville-SemiBold", size: size)
    }
    static func elegantScript(size: CGFloat) -> Font {
        .custom("SnellRoundhand-Bold", size: size)
    }
    static func elegantStatus(size: CGFloat) -> Font {
        .custom("HoeflerText-Italic", size: size)
    }
}

// MARK: - 2. 基础波浪形状 (全局唯一)
struct WaveShape: Shape {
    var waveFactor: CGFloat = 12 // 控制波浪密度
    var amplitude: CGFloat = 2.5  // 控制波浪高度
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.midY))
        for x in stride(from: 0, through: rect.width, by: 1) {
            let relativeX = x / waveFactor
            let y = sin(relativeX * .pi) * amplitude + rect.midY
            path.addLine(to: CGPoint(x: x, y: y))
        }
        return path
    }
}

// MARK: - 3. 首页使用的组件
struct PostmarkWaves: View {
    var body: some View {
        VStack(spacing: 5) {
            ForEach(0..<3) { _ in
                WaveShape(waveFactor: 12, amplitude: 2.5)
                    .stroke(Color.white, lineWidth: 1.2)
                    .frame(width: 45, height: 6)
            }
        }
    }
}

struct ElegantBrokenStamp: View {
    var city: String
    var date: Date = Date()
    var body: some View {
        HStack(spacing: 10) {
            PostmarkWaves()
            ZStack {
                Circle().stroke(Color.white, lineWidth: 1.8).frame(width: 95, height: 95)
                Circle().stroke(Color.white, lineWidth: 0.7).frame(width: 80, height: 80)
                Text(city.uppercased())
                    .font(.elegantSerif(size: 10))
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .background(Color.black.opacity(0.001))
                    .offset(y: -30)
                Text(date.formatted(.dateTime.day().month().year()))
                    .font(.elegantScript(size: 13))
                    .foregroundColor(.white)
                    .offset(y: 4)
            }
        }
    }
}

struct BottomLeftWeatherView: View {
    let condition: String
    let symbolName: String
    let temperature: Double
    var body: some View {
        VStack(alignment: .leading, spacing: -2) {
            HStack(alignment: .center, spacing: 6) {
                Image(systemName: symbolName).symbolRenderingMode(.multicolor).font(.system(size: 26))
                Text("\(Int(temperature))°").font(.elegantClassic(size: 34))
            }
            Text(condition).font(.elegantSerif(size: 14)).italic().padding(.leading, 2)
        }
        .foregroundColor(.white)
    }
}

struct HomeWeatherInfoOverlay: View {
    let wind: String
    let uv: Int
    let pressure: String
    var body: some View {
        HStack(spacing: 12) {
            Label(wind, systemImage: "wind")
            Label("UV \(uv)", systemImage: "sun.max")
            Label(pressure, systemImage: "gauge")
        }
        .font(.elegantSerif(size: 12))
        .foregroundColor(.white)
        .padding(8)
        .background(Color.black.opacity(0.2).blur(radius: 4))
        .cornerRadius(8)
    }
}
