//
//  PlaybookPage+Presets.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 11.12.2026.
//

import UIKit
import SwiftUI

/// Хелперы для создания страницы, у которой пресеты описаны `CaseIterable`-перечислением.
///
/// Избавляют от ручного дублирования `config` и `presets`:
/// ```
/// PlaybookPage(name: "PinView", description: "Пины", presets: PinPreset.self, swiftUI: { preset in
///     PinView(count: preset.rawValue)
/// })
/// ```
/// Варианты различаются меткой замыкания: `swiftUI:`, `view:` или `container:`.
/// Используйте метку явно: при trailing-замыкании компилятор не всегда выберет нужную перегрузку
/// (например, `SUIViewContainer` - это одновременно `UIView` и `PlaybookContainer`).
/// Превью страницы строится по `preview`, а если он не задан - по первому кейсу перечисления.
public extension PlaybookPage {

    /// Страница с пресетами из `CaseIterable`-перечисления и произвольным `PlaybookContainer`.
    ///
    /// - Parameters:
    ///   - name: название UI-компонента
    ///   - description: опциональное описание компонента
    ///   - tags: теги страницы. Чтобы пометить отдельные кейсы, перечисление может реализовать `PlaybookTagged`
    ///   - presets: тип перечисления пресетов, порядок кейсов = порядок в списке пресетов
    ///   - preview: отдельная конфигурация для снимка превью, не совпадающая ни с одним пресетом
    ///     (например, с отключенной анимацией). Название пресета не используется.
    ///   - container: замыкание, строящее контейнер для выбранного пресета
    init<Preset: CaseIterable & StringRepresentable>(
        name: String,
        description: String? = nil,
        tags: [PlaybookTag] = [],
        presets: Preset.Type,
        preview: PlaybookPreset? = nil,
        container: @escaping (Preset) -> PlaybookContainer
    ) {
        let allPresets = Array(Preset.allCases)
        precondition(!allPresets.isEmpty, "PlaybookPage '\(name)': перечисление пресетов пустое")
        Self.assertUniqueTitles(allPresets.map(\.title), page: name)

        let first = allPresets[0]
        self.init(name: name, description: description, config: preview?.provider ?? { _ in container(first) })
        self.tags = tags
        self.presets = allPresets.map { preset in
            (preset: preset, config: { _ in container(preset) })
        }
    }

    /// Страница с пресетами из `CaseIterable`-перечисления для `SwiftUI.View`.
    ///
    /// Контент оборачивается в `SUIViewContainer`, родительский контроллер подставляется автоматически.
    init<Preset: CaseIterable & StringRepresentable, Content: SwiftUI.View>(
        name: String,
        description: String? = nil,
        tags: [PlaybookTag] = [],
        presets: Preset.Type,
        preview: PlaybookPreset? = nil,
        width: CGFloat? = nil,
        height: CGFloat? = nil,
        @ViewBuilder swiftUI content: @escaping (Preset) -> Content
    ) {
        self.init(name: name,
                  description: description,
                  tags: tags,
                  presets: presets,
                  preview: preview,
                  container: { preset in
            SUIViewContainer(width: width, height: height) { content(preset) }
        })
        self.automaticTags = [.swiftUI]
    }

    /// Страница с пресетами из `CaseIterable`-перечисления для `UIView`.
    ///
    /// Вьюшка оборачивается в `ViewContainer`.
    init<Preset: CaseIterable & StringRepresentable, View: UIView>(
        name: String,
        description: String? = nil,
        tags: [PlaybookTag] = [],
        presets: Preset.Type,
        preview: PlaybookPreset? = nil,
        sizing: PlaybookSizing = .intrinsic,
        insets: UIEdgeInsets = .zero,
        view: @escaping (Preset) -> View
    ) {
        self.init(name: name,
                  description: description,
                  tags: tags,
                  presets: presets,
                  preview: preview,
                  container: { preset in
            ViewContainer(view(preset), sizing: sizing, insets: insets)
        })
        self.automaticTags = [.uiKit]
    }

}

// MARK: - Internal

extension PlaybookPage {

    /// Проверка уникальности названий пресетов: выбор пресета на экране страницы идёт по `title`.
    static func assertUniqueTitles(_ titles: [String], page: String) {
        #if DEBUG
        var seen = Set<String>()
        let duplicates = titles.filter { !seen.insert($0).inserted }
        assert(duplicates.isEmpty, "PlaybookPage '\(page)': повторяющиеся названия пресетов \(duplicates)")
        #endif
    }

}

// MARK: - StringRepresentable

public extension StringRepresentable where Self: RawRepresentable, RawValue == String {

    /// По умолчанию название пресета - его `rawValue`
    var title: String {
        rawValue
    }

}
