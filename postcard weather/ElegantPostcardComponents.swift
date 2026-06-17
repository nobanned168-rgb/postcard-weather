import SwiftUI
import WeatherKit

// MARK: - 1. 高清版波浪线
struct WavyLines: View {
    var body: some View {
        VStack(spacing: 8) {
            ForEach(0..<3) { _ in
                WaveShape(waveFactor: 20, amplitude: 4)
                    .stroke(Color.white, lineWidth: 1.5)
                    .frame(width: 80, height: 10)
            }
        }
    }
}

// MARK: - 2. 复古双圆邮戳 (高清版)
struct RetroStampOverlay: View {
    var city: String
    var date: Date = Date()
    var isHighRes: Bool = false

    var body: some View {
        let scale: CGFloat = isHighRes ? 2.5 : 1.0
        HStack(alignment: .center, spacing: 10 * scale) {
            WavyLines().scaleEffect(scale)
            ZStack {
                Circle().stroke(Color.white, lineWidth: 2.5 * scale).frame(width: 130 * scale, height: 130 * scale)
                Circle().stroke(Color.white, lineWidth: 1.0 * scale).frame(width: 110 * scale, height: 110 * scale)
                Text(city.uppercased())
                    .font(.elegantSerif(size: 14 * scale))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8 * scale)
                    .background(Color.black.opacity(0.001))
                    .offset(y: -25 * scale)
                Text(date.formatted(.dateTime.day().month().year()))
                    .font(.elegantScript(size: 16 * scale))
                    .foregroundColor(.white)
                    .offset(y: 10 * scale)
            }
        }
    }
}

// MARK: - 3. 天气状态 (高清版)
struct WeatherStatusOverlay: View {
    let condition: String
    let symbolName: String
    let temperature: Double
    var isHighRes: Bool = false

    var body: some View {
        let scale: CGFloat = isHighRes ? 2.0 : 1.0
        VStack(alignment: .leading, spacing: -2 * scale) {
            HStack(alignment: .center, spacing: 8 * scale) {
                Image(systemName: symbolName).symbolRenderingMode(.multicolor).font(.system(size: 28 * scale))
                Text("\(Int(temperature))°").font(.elegantSerif(size: 34 * scale))
            }
            Text(condition).font(.elegantStatus(size: 16 * scale)).padding(.leading, 4 * scale)
        }
        .foregroundColor(.white)
    }
}

// MARK: - 4. 详细数据 (高清版)
struct DetailedWeatherOverlay: View {
    let wind: String
    let uv: Int
    let pressure: String
    var isHighRes: Bool = false

    var body: some View {
        let scale: CGFloat = isHighRes ? 1.5 : 1.0
        HStack(spacing: 12 * scale) {
            Label(wind, systemImage: "wind")
            Label("UV \(uv)", systemImage: "sun.max")
            Label(pressure, systemImage: "gauge")
        }
        .font(.elegantSerif(size: 12 * scale))
        .foregroundColor(.white)
        .padding(8 * scale)
        .background(Color.black.opacity(0.2).blur(radius: 5 * scale))
        .cornerRadius(10)
    }
}
