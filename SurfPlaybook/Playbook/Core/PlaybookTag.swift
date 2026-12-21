//
//  PlaybookTag.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 15.12.2026.
//

import UIKit

/// Тег страницы или отдельного пресета: показывается чипом на карточке, на экране страницы
/// и в списке пресетов, по тегам фильтруется главный экран.
///
/// Теги сравниваются по `title`, цвет влияет только на отображение.
/// ```
/// PlaybookPage("Button", tags: [.uiKit]) {
///     PlaybookPreset("Primary") { ... }
///     PlaybookPreset("Primary 2.0", tags: [.new, "UIKit 2.0"]) { ... }
/// }
/// ```
public struct PlaybookTag: Hashable, ExpressibleByStringLiteral {

    // MARK: - Properties

    public let title: String
    /// Цвет чипа, `nil` — акцентный цвет плейбука `ColorsConfig.Main.active`
    public let color: UIColor?

    // MARK: - Initialization

    public init(_ title: String, color: UIColor? = nil) {
        self.title = title
        self.color = color
    }

    public init(stringLiteral value: String) {
        self.init(value)
    }

    // MARK: - Hashable

    public static func == (lhs: PlaybookTag, rhs: PlaybookTag) -> Bool {
        lhs.title == rhs.title
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(title)
    }

}

// MARK: - Presets

public extension PlaybookTag {

    static let uiKit = PlaybookTag("UIKit", color: .systemBlue)
    static let swiftUI = PlaybookTag("SwiftUI", color: .systemOrange)
    static let new = PlaybookTag("New", color: .systemGreen)
    static let deprecated = PlaybookTag("Deprecated", color: .systemRed)
    /// Ячейка таблицы или коллекции; ставится автоматически пресетам `tableCell:` / `collectionCell:`
    static let cell = PlaybookTag("Cell", color: .systemIndigo)

}

// MARK: - PlaybookTagged

/// Объект с тегами. Реализуется `PlaybookPreset`; перечисление пресетов для
/// `PlaybookPage(name:presets:...)` тоже может его реализовать, чтобы пометить отдельные кейсы:
/// ```
/// enum ButtonPreset: String, CaseIterable, StringRepresentable, PlaybookTagged {
///     case primary, primaryNew
///     var tags: [PlaybookTag] { self == .primaryNew ? [.new] : [] }
/// }
/// ```
public protocol PlaybookTagged {
    var tags: [PlaybookTag] { get }
}
