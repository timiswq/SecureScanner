//
//  EmptyStateInteraction.swift
//  SecureScanner
//
//  Extracted from the `.none` presentation of MKCommonUI's Interactions view.
//  Original component created by Qing Wang on 2025/3/4.
//  Copyright © 2025 Tim. All rights reserved.
//

import SwiftUI

/// Repeats the empty-state scan hint without carrying the unused interaction effects.
struct EmptyStateInteraction<Content: View>: View {
    let circlePosition: CGPoint

    @ViewBuilder
    let content: (CGSize, Bool, Bool) -> Content

    @State private var showsTouch = false
    @State private var animates = false
    @State private var isStarted = false

    init(
        circlePosition: CGPoint = .zero,
        @ViewBuilder content: @escaping (CGSize, Bool, Bool) -> Content
    ) {
        self.circlePosition = circlePosition
        self.content = content
    }

    var body: some View {
        RoundedRectangle(cornerRadius: 15)
            .stroke(
                Color.primary,
                style: .init(lineWidth: 6, lineCap: .round, lineJoin: .round)
            )
            .frame(width: 100, height: 200)
            .background {
                GeometryReader { geometry in
                    content(geometry.size, showsTouch, animates)
                }
                .clipped()
            }
            .overlay(alignment: .top) {
                Capsule()
                    .frame(width: 22, height: 7)
                    .offset(y: 7)
            }
            .overlay(alignment: .bottom) {
                Capsule()
                    .frame(width: 32, height: 2)
                    .offset(y: -7)
            }
            .overlay {
                Circle()
                    .fill(.fill)
                    .frame(width: 20, height: 20)
                    .offset(y: circlePosition.y)
                    .opacity(showsTouch ? 1 : 0)
                    .blur(radius: showsTouch ? 0 : 5)
                    .offset(x: circlePosition.x, y: circlePosition.y)
                    .scaleEffect(0.8)
            }
            .onAppear {
                guard !isStarted else { return }
                isStarted = true

                Task {
                    try await animateEffect()
                }
            }
            .onDisappear {
                isStarted = false
            }
    }

    private func animateEffect() async throws {
        guard isStarted else { return }

        showsTouch = true
        try await Task.sleep(for: .seconds(0.5))

        withAnimation(.snappy(duration: 1, extraBounce: 0)) {
            animates = true
        }

        try await Task.sleep(for: .seconds(1))

        withAnimation {
            showsTouch = false
        } completion: {
            withAnimation(.linear(duration: 0.2)) {
                animates = false
            }
        }

        try await Task.sleep(for: .seconds(1))
        try await animateEffect()
    }
}
