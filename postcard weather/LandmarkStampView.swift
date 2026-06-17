//
//  LandmarkStampView.swift
//  weather postcard
//
//  Created by 张瑞夕 on 2/24/26.
//

import SwiftUI

// 自定义锯齿形状遮罩
struct StampEdgeMask: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path(rect)
        let holeRadius: CGFloat = 3.5
        let spacing: CGFloat = 12
        
        // 上下边缘打孔
        for x in stride(from: spacing, to: rect.width, by: spacing) {
            path.addEllipse(in: CGRect(x: x - holeRadius, y: -holeRadius, width: holeRadius*2, height: holeRadius*2))
            path.addEllipse(in: CGRect(x: x - holeRadius, y: rect.height - holeRadius, width: holeRadius*2, height: holeRadius*2))
        }
        // 左右边缘打孔
        for y in stride(from: spacing, to: rect.height, by: spacing) {
            path.addEllipse(in: CGRect(x: -holeRadius, y: y - holeRadius, width: holeRadius*2, height: holeRadius*2))
            path.addEllipse(in: CGRect(x: rect.width - holeRadius, y: y - holeRadius, width: holeRadius*2, height: holeRadius*2))
        }
        return path
    }
}

struct LandmarkStampView: View {
    var city: String
    var iconName: String

    var body: some View {
        ZStack {
            Color.white
            VStack(spacing: 6) {
                Image(systemName: iconName)
                    .font(.system(size: 32))
                Text(city.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .multilineTextAlignment(.center)
            }
            .foregroundColor(.black)
            .padding(8)
        }
        .frame(width: 80, height: 100)
        .compositingGroup() // 必须组合后应用遮罩
        .mask(StampEdgeMask())
        .shadow(color: .black.opacity(0.15), radius: 4, x: 2, y: 2)
    }
}
