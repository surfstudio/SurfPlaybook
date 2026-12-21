//
//  PlaybookSettingsStore.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import Combine
import Foundation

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

    // MARK: - Private Properties

    private let defaults: UserDefaults

    // MARK: - Initialization

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.isColoredBackground = defaults.bool(forKey: Keys.isColoredBackground)
    }

}
