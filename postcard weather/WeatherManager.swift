//
//  WeatherManager.swift
//  postcard weather
//
//  Created by 张瑞夕 on 2/24/26.
//

//
//  WeatherManager.swift
//  weather postcard
//
//  Created by 张瑞夕 on 2/24/26.
//
import Combine

import Foundation
import WeatherKit
import CoreLocation
import SwiftUI

@MainActor
class WeatherManager: ObservableObject {
    @Published var currentWeather: Weather?
    @Published var isLoading = false
    
    // 适配 HomeView 中的 Demo 逻辑
    @Published var demoMode = false
    var demoTemperatureC: Double = 22.0
    var demoCondition: WeatherCondition = .clear

    private let weatherService = WeatherService.shared

    func fetchWeather(for location: CLLocation) async {
        isLoading = true
        do {
            let weather = try await weatherService.weather(for: location)
            self.currentWeather = weather
            self.demoMode = false
        } catch {
            print("WeatherKit Error: \(error.localizedDescription)")
            loadDemoWeather()
        }
        isLoading = false
    }

    func fetchWeatherWithFallback(location: CLLocation?) async {
        if let loc = location {
            await fetchWeather(for: loc)
        } else {
            loadDemoWeather()
        }
    }

    func loadDemoWeather() {
        self.demoMode = true
    }
}
