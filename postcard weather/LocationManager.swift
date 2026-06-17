import Foundation
import CoreLocation
import Combine
import SwiftUI

/// 地理位置管理器：负责获取经纬度及权限监控
@MainActor
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = LocationManager()
    // MARK: - Published Properties
    /// 最近一次获取到的位置信息
    @Published var lastLocation: CLLocation?
    
    /// 是否被用户拒绝了定位权限
    @Published var permissionDenied = false
    
    /// 当前权限状态（可选，用于更复杂的 UI 逻辑）
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    // MARK: - Private Properties
    private let manager = CLLocationManager()

    private override init() {
        super.init()
        // 设置代理
        manager.delegate = self
        
        // 设置定位精度：百米精度对于天气App来说既省电又足够
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        
        // 初始同步状态
        self.authorizationStatus = manager.authorizationStatus
        
        // 检查权限并尝试开始定位
        checkPermissionAndStart()
    }

    // MARK: - Public Methods
    
    /// 手动触发权限请求（通常在用户点击某个按钮时调用）
    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    /// 重新启动定位更新
    func start() {
        checkPermissionAndStart()
    }

    /// 停止定位更新（省电）
    func stop() {
        manager.stopUpdatingLocation()
    }

    // MARK: - Private Helper
    private func checkPermissionAndStart() {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            permissionDenied = false
            manager.startUpdatingLocation()
        case .denied, .restricted:
            permissionDenied = true
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        @unknown default:
            break
        }
    }

    // MARK: - CLLocationManagerDelegate 代理回调

    /// 定位成功回调
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        
        // 异步回到主线程更新数据（由于类已标记 @MainActor，这里会自动处理）
        self.lastLocation = location
    }

    /// 定位失败回调
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("定位获取失败: \(error.localizedDescription)")
        // 如果是模拟器没有设置位置，会报 kCLErrorDomain error 0
    }

    /// 权限状态变化监听
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        self.authorizationStatus = manager.authorizationStatus
        
        switch manager.authorizationStatus {
        case .denied, .restricted:
            self.permissionDenied = true
            self.lastLocation = nil
        case .authorizedWhenInUse, .authorizedAlways:
            self.permissionDenied = false
            manager.startUpdatingLocation()
        case .notDetermined:
            break
        @unknown default:
            break
        }
    }
}
