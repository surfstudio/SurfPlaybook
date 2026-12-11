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
    /// - Превью страницы строится по первому пресету.
    /// - Если пресет один, кнопка выбора пресетов не показывается.
    /// - Названия пресетов должны быть уникальны (проверяется в DEBUG).
    init(_ name: String,
         description: String? = nil,
         @PlaybookBuilder<PlaybookPreset> presets: () -> [PlaybookPreset]) {
        let presets = presets()
        Self.assertUniqueTitles(presets.map(\.title), page: name)

        guard let first = presets.first else {
            assertionFailure("PlaybookPage '\(name)': не задано ни одного пресета")
            self.init(name: name, description: description, config: { _ in ViewContainer(UIView()) })
            return
        }

        self.init(name: name, description: description, config: first.provider)
        if presets.count > 1 {
            self.presets = presets.map { (preset: $0, config: $0.provider) }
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
