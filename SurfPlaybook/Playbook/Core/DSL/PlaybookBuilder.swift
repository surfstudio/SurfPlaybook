//
//  PlaybookBuilder.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 11.12.2026.
//

/// Result builder для декларативного описания глав, страниц и пресетов плейбука.
///
/// Собирает плоский массив элементов одного конкретного типа
/// (`PlaybookChapter`, `PlaybookPage` или `PlaybookPreset`).
/// Поддерживает `if`/`else`, `switch`, `for ... in`, `if #available`,
/// а также вставку готовых массивов элементов:
/// ```
/// PlaybookChapter("Controls") {
///     PlaybookPage("PinView") {
///         for count in [4, 6] {
///             PlaybookPreset("\(count) pins") { PinView(count: count) }
///         }
///         if showExperimental {
///             PlaybookPreset("Experimental") { PinView(count: 10) }
///         }
///     }
///     legacyPages // [PlaybookPage]
/// }
/// ```
@resultBuilder
public enum PlaybookBuilder<Element> {

    public static func buildExpression(_ element: Element) -> [Element] {
        [element]
    }

    public static func buildExpression(_ elements: [Element]) -> [Element] {
        elements
    }

    public static func buildBlock(_ components: [Element]...) -> [Element] {
        components.flatMap { $0 }
    }

    public static func buildOptional(_ component: [Element]?) -> [Element] {
        component ?? []
    }

    public static func buildEither(first component: [Element]) -> [Element] {
        component
    }

    public static func buildEither(second component: [Element]) -> [Element] {
        component
    }

    public static func buildArray(_ components: [[Element]]) -> [Element] {
        components.flatMap { $0 }
    }

    public static func buildLimitedAvailability(_ component: [Element]) -> [Element] {
        component
    }

}
