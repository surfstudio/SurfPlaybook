//
//  ChapterModel.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 19.04.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

/// Глава для отображения на главном экране и экране главы
struct ChapterModel: Identifiable {

    /// Идентичность главы — сам объект `PlaybookChapter`: названия глав могут совпадать
    let id: ObjectIdentifier
    let name: String
    let pages: [PageModel]

    init(from chapter: PlaybookChapter) {
        self.id = ObjectIdentifier(chapter)
        self.name = chapter.name
        self.pages = chapter.pages.map { PageModel(from: $0) }
    }

    init(id: ObjectIdentifier, name: String, pages: [PageModel]) {
        self.id = id
        self.name = name
        self.pages = pages
    }

}

/// Страница компонента в карусели или сетке
struct PageModel {

    let name: String
    let playbookPage: PlaybookPage

    var presetTitles: [String] {
        playbookPage.presets.map { $0.preset.title }
    }

    var fullDescription: [String?] {
        [name, playbookPage.description] + presetTitles
    }

    init(from page: PlaybookPage) {
        self.name = page.name
        self.playbookPage = page
    }

    func isContain(text: String) -> Bool {
        return fullDescription
            .compactMap { $0 }
            .joined(separator: " ")
            .containsCaseInsensitive(string: text)
    }

}
