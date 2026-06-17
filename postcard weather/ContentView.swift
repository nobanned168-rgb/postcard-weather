import SwiftUI
import CoreLocation
import WeatherKit
import PhotosUI

struct ContentView: View {
    @EnvironmentObject var weatherManager: WeatherManager
    @EnvironmentObject var stampManager: LandmarkStampManager
    @EnvironmentObject var locationManager: LocationManager
    @State private var pickerItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?

        var body: some View {
            VStack(spacing: 30) {
                Text("Edit Postcard")
                    .font(.largeTitle.weight(.semibold))

                // 2. 如果没选照片，显示一个占位占位位
                if let image = selectedImage {
                    PostcardView(
                        image: image,
                        weather: weatherManager.currentWeather?.currentWeather, // 修复了之前的拼写错误
                        stampManager: stampManager
                    )
                } else {
                    // 引导用户选照片的占位框
                    ContentUnavailableView("No Photo Selected", systemImage: "photo.badge.plus", description: Text("Tap the button below to pick a photo"))
                        .frame(height: 300)
                }

                // 3. 添加照片选择器按钮
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Label("Select Photo", systemImage: "photo.on.rectangle")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .onChange(of: pickerItem) { newItem in
                    Task {
                        if let data = try? await newItem?.loadTransferable(type: Data.self),
                           let uiImage = UIImage(data: data) {
                            selectedImage = uiImage
                        }
                    }
                }
            }
            .padding()
        }
    }
