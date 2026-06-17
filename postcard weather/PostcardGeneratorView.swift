import SwiftUI
import PhotosUI
import WeatherKit

struct PostcardGeneratorView: View {
    var weather: CurrentWeather?
    @ObservedObject var stampManager: LandmarkStampManager
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var processedImage: UIImage?
    @State private var isGenerating = false
    @State private var goToResult = false

    var body: some View {
        VStack(spacing: 25) {

            PhotosPicker(selection: $selectedItem, matching: .images) {
                VStack(spacing: 15) {
                    if isGenerating {
                        ProgressView().scaleEffect(1.5)
                    } else {
                        Image(systemName: "photo.badge.plus")
                            .font(.system(size: 50))
                        Text("Select a photo to start")
                            .font(.title3.bold())
                    }
                }
                .foregroundColor(.gray)
                .frame(maxWidth: .infinity, maxHeight: 400)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(20)
            }
            .padding()
            .disabled(isGenerating)
        }
        .navigationTitle("Create Postcard")
        .navigationDestination(isPresented: $goToResult) {
            if let finalImage = processedImage {
                PostcardResultView(image: finalImage)
            }
        }
        .onChange(of: selectedItem) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    isGenerating = true
                    await generatePostcard(uiImage)
                    isGenerating = false
                    goToResult = true
                }
            }
        }
    }

    @MainActor
    func generatePostcard(_ inputImage: UIImage) async {

        // 解析天气数据（与 HomeView 一致）
        let condition = weather?.condition.description ?? "Clear"
        let temperature = weather?.temperature.value ?? 20
        let symbol = weather?.symbolName ?? "sun.max.fill"
        let wind = weather?.wind.speed.description ?? "--"
        let uv = weather?.uvIndex.value ?? 0
        let pressure = weather?.pressure.description ?? "--"
        let city = stampManager.cityName

        let snapshotView = ZStack {

            // 背景照片
            Image(uiImage: inputImage)
                .resizable()
                .scaledToFill()
                .frame(width: 1200, height: 1600)

            // 天气特效
            WeatherEffectCanvas(condition: condition, temperature: temperature)

            // ⭐ 左上角：再放大 + 再往中心移动
            VStack {
                HStack {
                    HomeWeatherInfoOverlay(wind: wind, uv: uv, pressure: pressure)
                        .scaleEffect(2.6)   // ← 再放大
                        .shadow(color: .black.opacity(0.85), radius: 8)
                    Spacer()
                }
                Spacer()
            }
            .padding(140)   // ← 再往中心移动

            // ⭐ 左下角：再放大 + 再往中心移动 + 黑色阴影
            VStack {
                Spacer()
                HStack {
                    BottomLeftWeatherView(
                        condition: condition,
                        symbolName: symbol,
                        temperature: temperature
                    )
                    .scaleEffect(3.0)   // ← 再放大
                    .shadow(color: .black.opacity(0.9), radius: 10)
                    Spacer()
                }
            }
            .padding(150)   // ← 再往中心移动

            // ⭐ 右下角：再放大 + 再往中心移动 + 黑色阴影
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    ElegantBrokenStamp(city: city)
                        .rotationEffect(.degrees(-4))
                        .scaleEffect(3.2)   // ← 再放大
                        .shadow(color: .black.opacity(0.9), radius: 10)
                }
            }
            .padding(.bottom, 150)   // ← 再往中心移动
            .padding(.trailing, 110) // ← 再往中心移动
        }
        .frame(width: 1200, height: 1600)
        .clipped()

        let renderer = ImageRenderer(content: snapshotView)
        renderer.scale = 2.0

        if let uiImage = renderer.uiImage {
            self.processedImage = uiImage
        }
    }

}
