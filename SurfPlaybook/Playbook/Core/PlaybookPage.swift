//
//  PlaybookPage.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 15.04.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

/**
 Отдельная страница playbook-а.

 Содержит информацию о названии UI-компонента, ей соответствующего,
 опционально его описания, а также замыкание, при вызове которого
 можно получить UIView, содержащий данный компонент.

 Имеется возможность задать несколько вариантов отображения UI-компонента,
 для этого предусмотрен по умолчанию пустой массив `presets`
 ```
 public var presets: [(preset: StringRepresentable, config: (() -> UIView))] = []
 ```

 При генерации отображения обычных UIView или же UITableViewCell,
 которое происходит внутри замыкания `config: (() -> UIView))`,
 можно использовать вспомогательные обертки `ViewContainer` и `TableViewCellContainer`.
 Подробнее о причинах возникновения этих оберток можно прочитать в документации к этим классам.
 Посмотреть пример использования можно в example-проекте.
*/
public struct PlaybookPage {

    // MARK: - Properties

    let name: String
    let description: String?
    // она же будет уметь делать snapshot
    // и при необходимости просить контроллер
    let previewConfig: PlaybookContainerProvider
    var snapshot: UIImage? {
        return PlaybookSnapshotsCache.shared.get(page: self)
    }

    /// Предпочтительная конфигурация.
    /// При наличии вариантов конфигурации предпочтение отдаётся первой конфигурации.
    /// Это сделано для того, чтобы в частном случае можно было в `config` записать
    /// эксклюзивную конфигурацию для snapshot, с дополнительным фоном или отключенными анимациями.
    var preferredConfig: PlaybookContainerProvider {
        presets.first?.config ?? previewConfig
    }

    // MARK: - Public Properties

    /// Массив, содержащий различные варианты конфигурации UI-компонента.
    ///
    /// Представляет собой массив элементов, где каждый состоит из двух компонентов
    /// - **preset** - абстрактный объект, выполняющий протокол `StringRepresentable`,
    ///     где протокол содержит лишь одно поле `title`. Так что, фактически,
    ///     это просто `название состояния`
    /// - **config** - замыкание, при вызове которого строится нужное состояние UI-компонента
    ///     и возвращается UIView, его содержащее
    public var presets: [(preset: StringRepresentable, config: PlaybookContainerProvider)] = []

    /// Теги страницы: показываются на карточке и экране страницы, по ним фильтруется главный экран.
    /// Теги отдельных пресетов задаются через `PlaybookTagged` у объекта пресета (например, `PlaybookPreset(_:tags:)`).
    public var tags: [PlaybookTag] = []

    // MARK: - Public Initialization

    /// Конструктор для создание страницы плейбука
    ///
    /// - Parameters:
    ///    - name: название UI-компонента, будет отображено в приложении
    ///    - description: опциональное описание компонента, показывается в шапке экрана страницы
    ///         и участвует в поиске
    ///    - config: замыкание, при вызове которого должно строится нужное состояние UI-компонента
    ///         и возвращаться UIView, его содержащее
    ///  - Warning: Снимок для превью компонента делается с `config`, а не с `presets`.
    ///  В случае, если UI-компонент **анимирован** и анимации **искажают** его preview или оставляют его **пустым**,
    ///  либо если контент пресета неудобен для превью,
    /// можно передать в `config` уникальную конфигурацию с отключенной анимацией,
    /// а конфигурацию для показа установить в `presets`.
    public init(name: String,
                description: String?,
                config: @escaping PlaybookContainerProvider) {
        self.name = name
        self.description = description
        self.previewConfig = config
    }

}

// MARK: - Tags

extension PlaybookPage {

    /// Теги пресета по индексу в `presets`
    func presetTags(at index: Int) -> [PlaybookTag] {
        guard presets.indices.contains(index) else {
            return []
        }
        return (presets[index].preset as? PlaybookTagged)?.tags ?? []
    }

    /// Теги страницы и всех её пресетов без повторов, в порядке появления
    var allTags: [PlaybookTag] {
        (tags + presets.indices.flatMap { presetTags(at: $0) }).uniqued()
    }

    /// Есть ли у страницы или любого её пресета хотя бы один из тегов
    func matches(anyOf filter: Set<PlaybookTag>) -> Bool {
        !filter.isDisjoint(with: allTags)
    }

    /// Пресет, который стоит открыть для фильтра: если тег совпал только у пресетов — первый такой пресет,
    /// если у самой страницы — `nil` (страница открывается как обычно)
    func presetIndex(matching filter: Set<PlaybookTag>) -> Int? {
        guard !filter.isEmpty, filter.isDisjoint(with: tags) else {
            return nil
        }
        return presets.indices.first { !filter.isDisjoint(with: presetTags(at: $0)) }
    }

}
