//
//  PostcardStampOverlay.swift
//  postcard weather
//
//  Created by 张瑞夕 on 2/25/26.
//

import SwiftUI

struct PostcardStampOverlay: View {
    var city: String
    var date: Date = Date()

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(city.uppercased())
                .font(.custom("Georgia-Bold", size: 18))
            
            Text(date.formatted(date: .abbreviated, time: .omitted))
                .font(.custom("Snell Roundhand", size: 16)) // 手写感字体
            
            // 装饰线条
            Rectangle()
                .frame(width: 80, height: 1)
                .opacity(0.6)
        }
        .foregroundColor(.black.opacity(0.7))
        .padding(15)
        .background(
            Circle()
                .strokeBorder(lineWidth: 1)
                .foregroundColor(.black.opacity(0.3))
                .frame(width: 140, height: 140)
                .offset(x: 20, y: 10)
        )
    }
}
