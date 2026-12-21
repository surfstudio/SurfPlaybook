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
    var tags: [PlaybookTag] = []
    let action: () -> Void
}

/// Список пунктов со стрелкой: вкладка UIKit-страниц и вкладка flow-координаторов.
/// Если у пунктов есть теги — чипы в строках и фильтр «любой из» над списком.
struct MenuListScreen: View {

    // MARK: - Properties

    let items: [MenuItem]

    @State private var selectedTags: Set<PlaybookTag> = []

    private var allTags: [PlaybookTag] {
        items.flatMap(\.tags).uniqued()
    }

    private var visibleItems: [MenuItem] {
        guard !selectedTags.isEmpty else {
            return items
        }
        return items.filter { !selectedTags.isDisjoint(with: $0.tags) }
    }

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
                VStack(spacing: 0) {
                    if !allTags.isEmpty {
                        tagFilter
                    }
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(visibleItems) { item in
                                MenuRow(title: item.title, tags: item.tags, action: item.action)
                            }
                        }
                    }
                }
            }
        }
        .background(PlaybookColor.background)
    }

}

// MARK: - Private

private extension MenuListScreen {

    var tagFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(allTags, id: \.self) { tag in
                    TagFilterChip(tag: tag, isSelected: selectedTags.contains(tag)) {
                        if selectedTags.contains(tag) {
                            selectedTags.remove(tag)
                        } else {
                            selectedTags.insert(tag)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }

}

// MARK: - MenuRow

private struct MenuRow: View {

    let title: String
    let tags: [PlaybookTag]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                HStack(spacing: 8) {
                    Text(title)
                        .playbookStyle(.textRegular16)
                        .multilineTextAlignment(.leading)
                    ForEach(tags, id: \.self) { tag in
                        TagChip(tag: tag)
                            .fixedSize()
                    }
                }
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
