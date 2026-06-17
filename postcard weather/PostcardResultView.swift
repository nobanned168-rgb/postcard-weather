//
//  PostcardResultView.swift
//  postcard weather
//
//  Created by 张瑞夕 on 2/24/26.
//

//
//  PostcardResultView.swift
//  weather postcard
//
//  Created by 张瑞夕 on 2/24/26.
//

import SwiftUI

struct PostcardResultView: View {
    var image: UIImage
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 20) {

            // 左上角返回按钮
            HStack {
                Button {
                    dismiss()   // ← 返回上一页（Home）
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.title2.bold())
                        .foregroundColor(.primary)
                        .padding()
                }
                Spacer()
            }

            // 显示生成的明信片
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .cornerRadius(20)
                .shadow(radius: 10)
                .padding(.horizontal)

            // 下载按钮
            Button {
                UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
            } label: {
                Text("Download")
                    .font(.title3.bold())
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.black.opacity(0.85))
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.horizontal)

            Spacer()
        }
        .navigationBarBackButtonHidden(true) // 隐藏系统返回按钮
    }
}
