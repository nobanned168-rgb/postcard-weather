//
//  LandmarkStampManager.swift
//  weather postcard
//
//  Created by 张瑞夕 on 2/24/26.
//
import Combine
import Foundation
import CoreLocation
import SwiftUI

@MainActor
class LandmarkStampManager: ObservableObject {
    @Published var cityName: String = "Detecting..."
    @Published var stampIcon: String = "globe"
    @Published var isLoading: Bool = false // 新增加载状态

    private let geocoder = CLGeocoder()
    private var lastLocation: CLLocation?

    func updateLocation(_ location: CLLocation) {
        // 如果位置移动小于 500 米，则跳过请求，节省资源
        if let last = lastLocation, location.distance(from: last) < 500 { return }
        
        isLoading = true
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                if let placemark = placemarks?.first {
                    let city = placemark.locality ?? placemark.administrativeArea ?? "Unknown"
                    self?.cityName = city
                    self?.stampIcon = self?.icon(for: city) ?? "globe"
                    self?.lastLocation = location
                } else {
                    self?.useFallbackCity() // 失败时回退
                }
            }
        }
    }

    func useFallbackCity() {
        self.cityName = "Tokyo"
        self.stampIcon = "tower"
    }

    private func icon(for city: String) -> String {
        let icons = ["Shanghai": "building.columns", "New York": "statue.of.liberty", "Paris": "eiffel.tower"]
        return icons[city] ?? "globe"
    }
}
