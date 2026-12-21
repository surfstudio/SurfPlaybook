//
//  SettingsScreen.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import SwiftUI

/// Вкладка настроек плейбука
struct SettingsScreen: View {

    // MARK: - Properties

    @ObservedObject var settings: PlaybookSettingsStore

    // MARK: - View

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                RadioRow(title: StringsConfig.coloredBackgroundName,
                         isSelected: settings.isColoredBackground) {
                    settings.isColoredBackground.toggle()
                }
            }
        }
        .background(PlaybookColor.background)
    }

}

// MARK: - RadioRow

private struct RadioRow: View {

    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(uiImage: isSelected
                      ? Resources.Assets.Icons.radioOn.image.withRenderingMode(.alwaysTemplate)
                      : Resources.Assets.Icons.radioOff.image)
                    .foregroundColor(PlaybookColor.active)
                Text(title)
                    .playbookStyle(.textRegular16)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableRowStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

}

/// Подсветка строки при нажатии, как у ячеек UIKit-версии
struct PressableRowStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? PlaybookColor.press : PlaybookColor.background)
            .animation(.easeOut(duration: AnimationTime.default), value: configuration.isPressed)
    }

}
