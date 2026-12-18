//
//  PresetPickerView.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import SwiftUI

/// Шит выбора пресета страницы: тап по строке сразу применяет пресет
struct PresetPickerView: View {

    // MARK: - Properties

    let title: String
    let titles: [String]
    /// Теги каждого пресета, в порядке `titles`
    var tags: [[PlaybookTag]] = []
    let selectedIndex: Int?
    let onSelect: (Int) -> Void
    let onCancel: () -> Void

    // MARK: - View

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().overlay(PlaybookColor.separator)
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                            row(title: title, tags: tags[safe: index] ?? [], isSelected: index == selectedIndex) {
                                onSelect(index)
                            }
                            .id(index)
                        }
                    }
                }
                .onAppear {
                    if let selectedIndex {
                        proxy.scrollTo(selectedIndex, anchor: .center)
                    }
                }
            }
        }
        .background(PlaybookColor.background)
    }

}

// MARK: - Private

private extension PresetPickerView {

    var header: some View {
        ZStack {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(PlaybookColor.textMain)
                .lineLimit(1)
                .padding(.horizontal, 80)
            HStack {
                Button(StringsConfig.cancel, action: onCancel)
                    .foregroundColor(PlaybookColor.textSecond)
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
    }

    func row(title: String, tags: [PlaybookTag], isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                HStack(spacing: 8) {
                    Text(title)
                        .playbookStyle(.textRegular16)
                    ForEach(tags, id: \.self) { tag in
                        TagChip(tag: tag)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(PlaybookColor.active)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableRowStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

}
