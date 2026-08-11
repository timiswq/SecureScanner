//
//  IntroScreen.swift
//  MarkOnce_SwiftUI
//
//  Created by Qing Wang on 2025/2/26.
//  Copyright © 2025 Tim. All rights reserved.
//

import SwiftUI
import MKCommonUI

struct IntroScreen: View {
    @AppStorage("showIntroView") private var showIntroView: Bool = true

    var body: some View {
        VStack(spacing: 15) {
            Text("\(AppName)\n新功能介绍")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
                .padding(.top, 65)
                .padding(.bottom, 35)
            
            VStack(alignment: .leading, spacing: 25) {
                PointView(
                    title: "随身扫描",
                    image: "scanner",
                    desc: "使用系统文档相机自动识别边缘并校正文档画面"
                )
                
                PointView(
                    title: "隐私保护",
                    image: "faceid",
                    desc: "文档保存在本机；可为文档开启生物识别访问门槛"
                )
                
                PointView(
                    title: "本地无注册",
                    image: "tray.full.fill",
                    desc: "核心扫描无需注册，扫描与文字识别都在本机完成"
                )
            }
            .padding(.horizontal, 25)
            
            Spacer(minLength: 0)
            
            Button {
                showIntroView = false
            } label: {
                Text("开始扫描文档")
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .hSpacing(.center)
                    .padding(.vertical, 12)
                    .background(Color.markonceRed.gradient, in: .capsule)
            }

        }
        .padding(15)
    }
    
    @ViewBuilder
    private func PointView(title: String, image: String, desc: String) -> some View{
        HStack(spacing: 15) {
            Image(systemName: image)
                .font(.largeTitle)
                .foregroundStyle(Color.markonceRed)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Text(desc)
                    .font(.callout)
                    .foregroundStyle(.gray)
            }
        }
    }
}

#Preview {
    IntroScreen()
}
