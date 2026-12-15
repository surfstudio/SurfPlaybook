//
//  TagChip.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 15.12.2026.
//

import SwiftUI

/// Чип тега страницы или пресета.
///
/// - `presetCount` — сколько пресетов страницы помечено тегом, если не все (показывается рядом с названием).
struct TagChip: View {

    // MARK: - Properties

    let tag: PlaybookTag
    var presetCount: Int?

    // MARK: - View

    var body: some View {
        HStack(spacing: 3) {
            Text(tag.title)
            if let presetCount {
                Text("\(presetCount)")
                    .opacity(0.75)
            }
        }
        .font(.system(size: 10, weight: .semibold).monospacedDigit())
        .foregroundColor(.white)
        .lineLimit(1)
        .padding(.horizontal, 6)
        .frame(height: 18)
        .background(Capsule().fill(tag.chipColor))
        .accessibilityElement(children: .combine)
    }

}

/// Чип-фильтр по тегу на главном экране: выбранный — залит цветом тега, иначе — контур
struct TagFilterChip: View {

    // MARK: - Properties

    let tag: PlaybookTag
    let isSelected: Bool
    let action: () -> Void

    // MARK: - View

    var body: some View {
        Button(action: action) {
            Text(tag.title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : tag.chipColor)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .frame(height: 30)
                .background(
                    Capsule()
                        .fill(isSelected ? tag.chipColor : Color.clear)
                        .overlay(Capsule().stroke(tag.chipColor, lineWidth: isSelected ? 0 : 1))
                )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("main.tag.\(tag.title)")
    }

}

// MARK: - PlaybookTag

extension PlaybookTag {

    /// Цвет тега или акцентный цвет плейбука
    var uiChipColor: UIColor {
        color ?? Colors.Main.active
    }

    var chipColor: Color {
        Color(uiColor: uiChipColor)
    }

}
