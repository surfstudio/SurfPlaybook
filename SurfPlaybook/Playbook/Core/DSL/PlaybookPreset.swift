//
//  PlaybookPreset.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 11.12.2026.
//

import UIKit
import SwiftUI

/// Вариант отображения UI-компонента на странице плейбука.
///
/// Используется внутри `PlaybookPage(_:description:presets:)`.
/// Хранит только название и ленивую фабрику контейнера: компонент создаётся
/// лишь при показе страницы или снятии превью.
///
/// Варианты инициализации различаются меткой и сигнатурой замыкания:
/// - `PlaybookPreset("Title") { SomeSwiftUIView() }` - `SwiftUI.View`, без параметров;
/// - `PlaybookPreset("Title", view: { UILabel() })` - `UIView`, без параметров;
/// - `PlaybookPreset("Title", tableCell: Cell.self) { cell, _ in ... }` - `UITableViewCell`;
/// - `PlaybookPreset("Title", collectionCell: Cell.self, ...) { cell, _ in ... }` - `UICollectionViewCell`;
/// - `PlaybookPreset("Title", container: { controller in ... })` - произвольный `PlaybookContainer`.
///
/// Во всех вариантах можно передать `tags:` — теги отдельного пресета (например, `[.new]` для нового стиля).
/// Варианты `swiftUI:` и `view:` / `tableCell:` / `collectionCell:` дополнительно получают автотег
/// `.swiftUI` / `.uiKit` (см. `Playbook.automaticFrameworkTags`), ячейки — ещё и `.cell`; `container:` — нет.
public struct PlaybookPreset: StringRepresentable, PlaybookTagged {

    // MARK: - Properties

    public let title: String
    /// Теги пресета: показываются в списке пресетов, на экране страницы и учитываются фильтром главного экрана
    public let tags: [PlaybookTag]
    /// Автотеги по способу создания (`.swiftUI` / `.uiKit`), см. `Playbook.automaticFrameworkTags`
    let automaticTags: [PlaybookTag]
    let provider: PlaybookContainerProvider

    // MARK: - Initialization

    /// Пресет с произвольным `PlaybookContainer`
    public init(_ title: String, tags: [PlaybookTag] = [], container: @escaping PlaybookContainerProvider) {
        self.init(title, tags: tags, automaticTags: [], provider: container)
    }

    init(_ title: String,
         tags: [PlaybookTag],
         automaticTags: [PlaybookTag],
         provider: @escaping PlaybookContainerProvider) {
        self.title = title
        self.tags = tags
        self.automaticTags = automaticTags
        self.provider = provider
    }

    /// Пресет для `SwiftUI.View`. Контент оборачивается в `SUIViewContainer`.
    public init<Content: SwiftUI.View>(_ title: String,
                                       tags: [PlaybookTag] = [],
                                       width: CGFloat? = nil,
                                       height: CGFloat? = nil,
                                       @ViewBuilder swiftUI content: @escaping () -> Content) {
        self.init(title, tags: tags, automaticTags: [.swiftUI], provider: { _ in
            SUIViewContainer(width: width, height: height, content)
        })
    }

    /// Пресет для `UIView`. Вьюшка оборачивается в `ViewContainer`.
    public init<View: UIView>(_ title: String,
                              tags: [PlaybookTag] = [],
                              sizing: PlaybookSizing = .intrinsic,
                              insets: UIEdgeInsets = .zero,
                              view: @escaping () -> View) {
        self.init(title, tags: tags, automaticTags: [.uiKit], provider: { _ in
            ViewContainer(view(), sizing: sizing, insets: insets)
        })
    }

    /// Пресет для `UITableViewCell`. Ячейка оборачивается в `TableViewCellContainer`.
    /// При `width == nil` ячейка растягивается на ширину холста экрана страницы.
    public init<Cell: PlaybookTableCell>(_ title: String,
                                         tags: [PlaybookTag] = [],
                                         tableCell: Cell.Type,
                                         width: CGFloat? = nil,
                                         registerType: CellRegisterType = .nib,
                                         heightResolver: TableViewCellContainer<Cell>.HeightResolver? = nil,
                                         configure: @escaping TableViewCellContainer<Cell>.CellConfigurator) {
        self.init(title, tags: tags, automaticTags: [.uiKit, .cell], provider: { _ in
            TableViewCellContainer<Cell>(width: width,
                                         registerType: registerType,
                                         configureCell: configure,
                                         heightResolver: heightResolver)
        })
    }

    /// Пресет для `UICollectionViewCell`. Ячейка оборачивается в `CollectionViewCellContainer`.
    /// При `width == nil` контейнер растягивается на ширину холста экрана страницы.
    public init<Cell: PlaybookCollectionCell>(_ title: String,
                                              tags: [PlaybookTag] = [],
                                              collectionCell: Cell.Type,
                                              itemSize: NSCollectionLayoutSize,
                                              containerHeight: CGFloat,
                                              width: CGFloat? = nil,
                                              registerType: CellRegisterType = .nib,
                                              configure: @escaping CollectionViewCellContainer<Cell>.CellConfigurator) {
        self.init(title, tags: tags, automaticTags: [.uiKit, .cell], provider: { _ in
            CollectionViewCellContainer<Cell>(itemSize: itemSize,
                                              containerHeight: containerHeight,
                                              width: width,
                                              registerType: registerType,
                                              configureCell: configure)
        })
    }

}
