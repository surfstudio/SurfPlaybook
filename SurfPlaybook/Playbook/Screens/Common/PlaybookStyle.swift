//
//  PlaybookStyle.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import SwiftUI

/// Цвета плейбука для SwiftUI-экранов.
///
/// Значения читаются из `ColorsConfig` при каждом обращении, поэтому настройка палитры
/// перед `start`/`show` применяется и к SwiftUI-экранам.
enum PlaybookColor {
    static var active: Color { Color(uiColor: Colors.Main.active) }
    static var background: Color { Color(uiColor: Colors.Main.background) }
    static var coloredBackground: Color { Color(uiColor: Colors.Main.coloredBackground) }
    static var press: Color { Color(uiColor: Colors.Main.press) }
    static var separator: Color { Color(uiColor: Colors.Main.separator) }
    static var shadow: Color { Color(uiColor: Colors.Main.shadow) }
    static var textMain: Color { Color(uiColor: Colors.Text.main) }
    static var textSecond: Color { Color(uiColor: Colors.Text.second) }
}

/// Текстовые стили плейбука, аналог `LabelStyleType` для SwiftUI
enum PlaybookTextStyle {
    case textRegular16
    case textRegular14
    case textRegular14Secondary
    case displayHeavy24

    var font: Font {
        switch self {
        case .textRegular16:
            return .system(size: 16, weight: .regular)
        case .textRegular14, .textRegular14Secondary:
            return .system(size: 14, weight: .regular)
        case .displayHeavy24:
            return .system(size: 24, weight: .heavy)
        }
    }

    var color: Color {
        switch self {
        case .textRegular14Secondary:
            return PlaybookColor.textSecond
        default:
            return PlaybookColor.textMain
        }
    }

    var kerning: CGFloat {
        switch self {
        case .textRegular16:
            return -0.32
        case .textRegular14, .textRegular14Secondary:
            return -0.18
        case .displayHeavy24:
            return 0.33
        }
    }
}

extension Text {

    func playbookStyle(_ style: PlaybookTextStyle) -> some View {
        font(style.font)
            .kerning(style.kerning)
            .foregroundColor(style.color)
    }

}
