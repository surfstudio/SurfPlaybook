//
//  MenuListScreen.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import SwiftUI

/// Пункт списка меню
struct MenuItem: Identifiable {
    let id: String
    let title: String
    let action: () -> Void
}

/// Список пунктов со стрелкой: вкладка UIKit-страниц и вкладка flow-координаторов
struct MenuListScreen: View {

    // MARK: - Properties

    let items: [MenuItem]

    // MARK: - View

    var body: some View {
        Group {
            if items.isEmpty {
                Text(StringsConfig.emptyStateMessage)
                    .playbookStyle(.textRegular14Secondary)
                    .multilineTextAlignment(.center)
                    .padding(32)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(items) { item in
                            MenuRow(title: item.title, action: item.action)
                        }
                    }
                }
            }
        }
        .background(PlaybookColor.background)
    }

}

// MARK: - MenuRow

private struct MenuRow: View {

    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(title)
                    .playbookStyle(.textRegular16)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(uiImage: Resources.Assets.Icons.rightArrow.image)
                    .frame(width: 24, height: 24)
            }
            .padding(.leading, 16)
            .padding(.trailing, 12)
            .padding(.vertical, 12)
            .frame(minHeight: 44)
            .overlay(alignment: .bottom) {
                PlaybookColor.separator
                    .frame(height: 1)
                    .padding(.leading, 16)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableRowStyle())
        .accessibilityIdentifier("menu.\(title)")
    }

}
