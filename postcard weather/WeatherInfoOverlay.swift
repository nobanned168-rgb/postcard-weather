//
//  WeatherInfoOverlay.swift
//  postcard weather
//
//  Created by 张瑞夕 on 2/25/26.
//

import SwiftUI
import WeatherKit

struct WeatherInfoOverlay: View {
    let wind: String
    let uv: Int
    let pressure: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // 使用优雅的衬线字体 (Georgia) 或系统纤细体
            HStack(spacing: 12) {
                Label(wind, systemImage: "wind")
                Label("UV \(uv)", systemImage: "sun.max")
                Label(pressure, systemImage: "gauge.with.reprographic.line")
            }
            .font(.custom("Georgia", size: 14).italic())
            .foregroundColor(.white)
            .padding(10)
            .background(BlurView(style: .systemThinMaterialDark).cornerRadius(8))
            .shadow(radius: 5)
        }
    }
}

// 模糊背景辅助
struct BlurView: UIViewRepresentable {
    var style: UIBlurEffect.Style
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}
