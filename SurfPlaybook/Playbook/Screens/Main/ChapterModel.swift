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
    /// Активный фильтр по тегам главного экрана: по нему выбирается пресет при открытии страницы
    let filterTags: Set<PlaybookTag>

    init(from chapter: PlaybookChapter) {
        self.id = ObjectIdentifier(chapter)
        self.name = chapter.name
        let chapterID = ObjectIdentifier(chapter)
        self.pages = chapter.pages.enumerated().map { index, page in
            PageModel(from: page, id: .init(chapter: chapterID, index: index))
        }
        self.filterTags = []
    }

    init(id: ObjectIdentifier, name: String, pages: [PageModel], filterTags: Set<PlaybookTag> = []) {
        self.id = id
        self.name = name
        self.pages = pages
        self.filterTags = filterTags
    }

}

/// Страница компонента в карусели или сетке
struct PageModel: Identifiable {

    /// Идентичность страницы — её позиция в исходной главе.
    ///
    /// Не зависит от фильтрации поиском: иначе на месте отфильтрованной карточки SwiftUI переиспользует
    /// вьюху другой страницы и не вызывает у неё `onAppear`. Название с описанием не подходят — могут совпадать.
    struct ID: Hashable {
        let chapter: ObjectIdentifier
        let index: Int
    }

    let id: ID
    let name: String
    let playbookPage: PlaybookPage

    var presetTitles: [String] {
        playbookPage.presets.map { $0.preset.title }
    }

    var fullDescription: [String?] {
        [name, playbookPage.description] + presetTitles + playbookPage.allTags.map(\.title)
    }

    /// Теги для карточки: у тега, которым помечены не все пресеты, — число таких пресетов
    var cardTags: [(tag: PlaybookTag, presetCount: Int?)] {
        let page = playbookPage
        return page.allTags.map { tag in
            guard !page.pageTags.contains(tag) else {
                return (tag, nil)
            }
            let count = page.presets.indices.filter { page.presetTags(at: $0).contains(tag) }.count
            return (tag, count == page.presets.count ? nil : count)
        }
    }

    /// Теги каждого пресета, в порядке `presetTitles`
    var presetTags: [[PlaybookTag]] {
        playbookPage.presets.indices.map { playbookPage.presetTags(at: $0) }
    }

    init(from page: PlaybookPage, id: ID) {
        self.id = id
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
