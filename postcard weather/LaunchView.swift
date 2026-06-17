import SwiftUI
import CoreLocation
import PhotosUI

struct LaunchView: View {
    @State private var ready = false
    @EnvironmentObject var locationManager: LocationManager

    var body: some View {
        Group {
            if ready {
                HomeView()
            } else {
                VStack(spacing: 20) {
                    // 苹果风格的加载旋转
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Preparing your postcard studio…")
                        .font(.elegantSerif(size: 16))
                        .foregroundColor(.gray)
                }
                .task {
                    // 模拟启动加载时间并检查权限
                    await requestPermissions()
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    withAnimation {
                        ready = true
                    }
                }
            }
        }
    }

    func requestPermissions() async {
        // 请求相册权限
        PHPhotoLibrary.requestAuthorization { _ in }
        // 定位权限在 LocationManager 初始化时已触发
    }
}
