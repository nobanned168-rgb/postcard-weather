import SwiftUI
import WeatherKit

struct PostcardView: View {
    var image: UIImage
    var weather: CurrentWeather?
    @ObservedObject var stampManager: LandmarkStampManager

    var body: some View {
        GeometryReader { geo in
            let width: CGFloat = 320
            let height: CGFloat = 480

            // ⭐ 计算特效用的 condition / temperature
            let (condition, temperature): (String, Double) = {
                if let w = weather {
                    return (w.condition.description, w.temperature.value)
                } else {
                    // ⭐ 没有天气时的默认值（演示模式也会走这里）
                    return ("Clear", 20)
                }
            }()

            ZStack {

                // ⭐ 背景照片
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: width, height: height)
                    .clipped()

                // ⭐ 天气特效（始终有一层：真实 or 默认）
                WeatherEffectCanvas(
                    condition: condition,
                    temperature: temperature
                )
                .frame(width: width, height: height)
                .clipped()

                // ⭐ 左上角天气信息（只有真实 WeatherKit 数据时才显示）
                if let weather = weather {
                    VStack {
                        HStack {
                            WeatherInfoOverlay(
                                wind: weather.wind.speed.description,
                                // 或者使用格式化后的字符串
                                uv: weather.uvIndex.value,
                                pressure: weather.pressure.description
                            )
                                .padding(12)


                            Spacer()
                        }
                        Spacer()
                    }
                }

                // ⭐ 右上角城市邮票
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            let generator = UIImpactFeedbackGenerator(style: .light)
                            generator.impactOccurred()
                        } label: {
                            LandmarkStampView(
                                city: stampManager.cityName,
                                iconName: stampManager.stampIcon
                            )
                            .padding(12)
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                }

                // ⭐ 右下角邮戳
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        PostcardStampOverlay(city: stampManager.cityName)
                            .padding(12)
                    }
                }

                // ⭐ 底部温度 + 日期
                postcardTextOverlay(fallbackTemperature: temperature)
            }
            .frame(width: width, height: height)
            .cornerRadius(20)
            .shadow(radius: 10)
        }
    }

    // MARK: - 底部温度 + 日期
    func postcardTextOverlay(fallbackTemperature: Double) -> some View {
        VStack {
            Spacer()
            HStack {
                VStack(alignment: .leading) {
                    Text(Date().formatted(date: .abbreviated, time: .omitted))
                        .font(.system(size: 14, weight: .light, design: .serif))

                    // ⭐ 有真实天气用真实温度，没有就用 fallbackTemperature
                    let temp = weather?.temperature.value ?? fallbackTemperature
                    Text("\(Int(temp))°")
                        .font(.system(size: 48, weight: .bold, design: .serif))
                }
                .foregroundColor(.white)
                .shadow(radius: 3)

                Spacer()

                Image(systemName: weather?.symbolName ?? "cloud")
                    .font(.title)
                    .foregroundColor(.white)
            }
            .padding()
            .background(
                LinearGradient(
                    colors: [.clear, .black.opacity(0.6)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
}
