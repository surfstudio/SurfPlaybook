//
//  Playbook+DSL.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 11.12.2026.
//

import UIKit

// MARK: - PlaybookPage

public extension PlaybookPage {

    /// Декларативное создание страницы из набора пресетов.
    ///
    /// ```
    /// PlaybookPage("PinView", description: "Горизонтальные пины") {
    ///     PlaybookPreset("4 pins") { PinView(count: 4) }
    ///     PlaybookPreset("6 pins") { PinView(count: 6) }
    /// }
    /// ```
    /// - Превью страницы строится по `preview`, а если он не задан - по первому пресету.
    /// - Если пресет один и `preview` не задан, кнопка выбора пресетов не показывается.
    /// - Названия пресетов должны быть уникальны (проверяется в DEBUG).
    ///
    /// - Parameters:
    ///   - name: название UI-компонента
    ///   - description: опциональное описание компонента
    ///   - tags: теги страницы; теги отдельных пресетов задаются в `PlaybookPreset(_:tags:)`
    ///   - preview: отдельная конфигурация для снимка превью, не попадающая в список пресетов.
    ///     Пригодится, если компонент анимирован или его пресеты неудобны для превью.
    ///     Название пресета не используется.
    ///   - presets: пресеты страницы, порядок сохраняется в списке выбора
    init(_ name: String,
         description: String? = nil,
         tags: [PlaybookTag] = [],
         preview: PlaybookPreset? = nil,
         @PlaybookBuilder<PlaybookPreset> presets: () -> [PlaybookPreset]) {
        let presets = presets()
        Self.assertUniqueTitles(presets.map(\.title), page: name)

        guard let first = presets.first else {
            assertionFailure("PlaybookPage '\(name)': не задано ни одного пресета")
            self.init(name: name, description: description, config: { _ in ViewContainer(UIView()) })
            self.tags = tags
            return
        }

        self.init(name: name, description: description, config: preview?.provider ?? first.provider)
        self.tags = tags
        // При отдельном превью единственный пресет тоже нужен в списке: иначе страница покажет превью
        if presets.count > 1 || preview != nil {
            self.presets = presets.map { (preset: $0, config: $0.provider) }
        } else {
            // единственный пресет не попадает в список — его теги становятся тегами страницы
            self.tags = (tags + first.tags).uniqued()
            self.automaticTags = first.automaticTags
        }
    }

}

// MARK: - PlaybookChapter

public extension PlaybookChapter {

    /// Декларативное создание главы.
    ///
    /// ```
    /// PlaybookChapter("Controls") {
    ///     PlaybookPage("PinView") { ... }
    ///     existingPage // PlaybookPage, созданная старым API
    /// }
    /// ```
    convenience init(_ name: String,
                     @PlaybookBuilder<PlaybookPage> pages: () -> [PlaybookPage]) {
        let pages = pages()
        #if DEBUG
        var seen = Set<String>()
        let duplicates = pages.map(\.name).filter { !seen.insert($0).inserted }
        assert(duplicates.isEmpty, "PlaybookChapter '\(name)': повторяющиеся названия страниц \(duplicates)")
        #endif
        self.init(name: name, pages: pages)
    }

}

// MARK: - Playbook

public extension Playbook {

    /// Декларативное добавление глав.
    ///
    /// ```
    /// Playbook.shared.add {
    ///     PlaybookChapter("Controls") { ... }
    ///     PlaybookChapter("Cells") { ... }
    /// }
    /// ```
    @discardableResult
    func add(@PlaybookBuilder<PlaybookChapter> chapters: () -> [PlaybookChapter]) -> Playbook {
        chapters().forEach { add(chapter: $0) }
        return self
    }

}
