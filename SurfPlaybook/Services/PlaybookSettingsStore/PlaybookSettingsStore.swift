//
//  PlaybookSettingsStore.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import Combine
import UIKit

/// Настройки плейбука, сохраняемые между запусками.
///
/// Экраны подписываются на `@Published`-свойства, поэтому изменения применяются сразу.
final class PlaybookSettingsStore: ObservableObject {

    // MARK: - Shared

    static let shared = PlaybookSettingsStore()

    // MARK: - Keys

    private enum Keys {
        static let isColoredBackground = "com.playbook.isColoredBackground"
    }

    // MARK: - Properties

    /// Показывать компоненты на цветном фоне, чтобы видеть их границы
    @Published var isColoredBackground: Bool {
        didSet {
            defaults.set(isColoredBackground, forKey: Keys.isColoredBackground)
        }
    }

    /// Размер шрифта для компонента на экране страницы, `nil` — системный.
    /// Живёт до перезапуска приложения.
    @Published var contentSizeCategory: UIContentSizeCategory?

    /// Ширина холста на экране страницы. Живёт до перезапуска приложения.
    @Published var pageWidth: PageWidthOption = .auto

    /// Развёрнута ли панель инструментов на экране страницы
    @Published var isPageToolsExpanded = false

    // MARK: - Private Properties

    private let defaults: UserDefaults

    // MARK: - Initialization

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.isColoredBackground = defaults.bool(forKey: Keys.isColoredBackground)
    }

}

// MARK: - PageWidthOption

/// Ширина холста для симуляции разных экранов на странице компонента
enum PageWidthOption: Equatable {
    /// Ширина экрана
    case auto
    /// Одна из типовых ширин `presets`
    case preset(CGFloat)
    /// Произвольная ширина из `customRange`
    case custom(CGFloat)

    /// Типовые ширины iPhone: SE 1-го поколения, Standard (375–393), Pro Max
    static let presets: [CGFloat] = [320, 375, 393, 430]
    static let customRange: ClosedRange<CGFloat> = 280...1024
    static let defaultCustomWidth: CGFloat = 360

    /// Ширина холста, `nil` — по ширине экрана
    var width: CGFloat? {
        switch self {
        case .auto:
            return nil
        case .preset(let width), .custom(let width):
            return width
        }
    }

    var isCustom: Bool {
        if case .custom = self {
            return true
        }
        return false
    }
}
