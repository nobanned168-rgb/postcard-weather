//
//  postcard_weatherApp.swift
//  postcard weather
//
//  Created by 张瑞夕 on 2/24/26.
//

import SwiftUI

@main
struct postcard_weatherApp: App {
    // 在这里初始化单例，确保全局唯一性
    @StateObject private var locationManager = LocationManager.shared
    @StateObject private var weatherManager = WeatherManager()
    @StateObject private var stampManager = LandmarkStampManager() // 提升到全局

    var body: some Scene {
        WindowGroup {
            LaunchView()
                .environmentObject(locationManager)
                .environmentObject(weatherManager)
                .environmentObject(stampManager)
        }
    }
}
