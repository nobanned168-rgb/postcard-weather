import SwiftUI
import WeatherKit
import CoreLocation

struct HomeView: View {
    @State private var randomImageName = ""
    let homeImages = ["home_1", "home_2", "home_3", "home_4","home_5","home_6","home_7","home_8","home_9","home_10"]

    @EnvironmentObject var weatherManager: WeatherManager
    @EnvironmentObject var stampManager: LandmarkStampManager
    @EnvironmentObject var locationManager: LocationManager
    
    @State private var goToGenerator = false

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let cardHeight = geo.size.height * 0.66

                VStack(spacing: 20) {
                    ZStack {
                        // 1. 背景随机照片
                        if !randomImageName.isEmpty {
                            Image(randomImageName)
                                .resizable()
                                .scaledToFill()
                                .frame(width: geo.size.width - 32, height: cardHeight)
                                .clipped()
                                .cornerRadius(24)
                        }

                        // 天气数据解析
                        let (condition, temperature, symbol, wind, uv, pressure): (String, Double, String, String, Int, String) = {
                            if weatherManager.demoMode {
                                return (
                                    weatherManager.demoCondition.description,
                                    weatherManager.demoTemperatureC,
                                    "sun.max.fill",
                                    "5 km/h",
                                    2,
                                    "1013 hPa"
                                )
                            } else if let w = weatherManager.currentWeather {
                                return (
                                    w.currentWeather.condition.description,
                                    w.currentWeather.temperature.value,
                                    w.currentWeather.symbolName,
                                    w.currentWeather.wind.speed.description,
                                    w.currentWeather.uvIndex.value,
                                    w.currentWeather.pressure.description
                                )
                            } else {
                                return ("Clear", 20, "sun.max.fill", "--", 0, "--")
                            }
                        }()

                        // 2. 天气特效
                        WeatherEffectCanvas(condition: condition, temperature: temperature)
                            .frame(width: geo.size.width - 32, height: cardHeight)
                            .clipped()
                            .cornerRadius(24)

                        // 3. 左上角详细数据
                        VStack {
                            HStack {
                                HomeWeatherInfoOverlay(wind: wind, uv: uv, pressure: pressure)
                                Spacer()
                            }
                            Spacer()
                        }
                        .padding(25)

                        // 4. 左下角：苹果风格天气
                        VStack {
                            Spacer()
                            HStack {
                                BottomLeftWeatherView(
                                    condition: condition,
                                    symbolName: symbol,
                                    temperature: temperature
                                )
                                Spacer()
                            }
                        }
                        .padding(30)

                        // 5. 右下角：复古波浪双圆邮戳
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                ElegantBrokenStamp(city: stampManager.cityName)
                                    .rotationEffect(.degrees(-4))
                            }
                        }
                        .padding(.bottom, 50)
                        .padding(.trailing, 40)
                    }
                    .frame(height: cardHeight)
                    .padding(.horizontal, 16)
                    .shadow(color: .black.opacity(0.2), radius: 15, y: 10)

                    // 底部生成按钮
                    Button {
                        goToGenerator = true
                    } label: {
                        Text("Generate Postcard")
                            .font(.title3.bold())
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.black.opacity(0.85))
                            .foregroundColor(.white)
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 16)
                }
                .navigationTitle("Weather Post")
                .navigationBarTitleDisplayMode(.inline)

                // ⬇⬇ 修复类型错误：传入 CurrentWeather? 而不是 Weather?
                .navigationDestination(isPresented: $goToGenerator) {
                    PostcardGeneratorView(
                        weather: weatherManager.currentWeather?.currentWeather,
                        stampManager: stampManager
                    )
                }

                .task {
                    let loc = locationManager.lastLocation
                    if loc == nil {
                        stampManager.useFallbackCity()
                        weatherManager.loadDemoWeather()
                    } else {
                        await weatherManager.fetchWeather(for: loc!)
                        stampManager.updateLocation(loc!)
                    }
                }
            }
        }
        .onAppear {
            if randomImageName.isEmpty {
                randomImageName = homeImages.randomElement() ?? ""
            }
        }
    }
}
