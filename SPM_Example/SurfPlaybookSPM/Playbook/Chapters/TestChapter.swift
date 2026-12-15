//
//  TestChapter.swift
//  SurfPlaybookSPM
//
//  Created by Александр Чаусов on 04.05.2021.
//

import SurfPlaybook
import SwiftUI
import UIKit

final class TestChapter {

    func build() -> PlaybookChapter {
        let chapter = PlaybookChapter(name: "Test", pages: [])
        chapter
            .add(page: label)
            .add(page: pinsLegacy)
            .add(page: pins)
            .add(page: badges)
            .add(page: banner)
        return chapter
    }

}

// MARK: - Pages

private extension TestChapter {

    /// Старый API без изменений: `ViewContainer(_:width:height:)`
    var label: PlaybookPage {
        return PlaybookPage(name: "UILabel", description: nil) { _ in
            let label = UILabel()
            label.text = "Test"
            let container = ViewContainer(label, width: nil, height: nil)
            return container
        }
    }

    /// Старый API: ручные `presets` и `SUIViewContainer(parent:)`
    var pinsLegacy: PlaybookPage {
        var page = PlaybookPage(name: "Pins (legacy)",
                                description: "Старый API с parent",
                                config: Self.pins(for: .four))
        page.presets = PinsPreset.allCases.map { (preset: $0, config: Self.pins(for: $0)) }
        return page
    }

    static func pins(for preset: PinsPreset) -> PlaybookContainerProvider {
        return { controller in
            SUIViewContainer(parent: controller) {
                PinsView(count: preset.count)
            }
        }
    }

    /// Новый API: CaseIterable-пресеты + SwiftUI без parent, switch без `Group {}`
    var pins: PlaybookPage {
        PlaybookPage(name: "Pins",
                     description: "CaseIterable + SwiftUI",
                     tags: [.swiftUI],
                     presets: PinsPreset.self,
                     swiftUI: { preset in
            switch preset {
            case .four, .six:
                PinsView(count: preset.count)
            case .eight:
                PinsView(count: preset.count).tint(.red)
            }
        })
    }

    /// Новый API: CaseIterable-пресеты + UIView с insets
    var badges: PlaybookPage {
        PlaybookPage(name: "Badge", description: "CaseIterable + UIView", presets: BadgePreset.self,
                     insets: .init(top: 8, left: 16, bottom: 8, right: 16), view: { preset in
            let label = UILabel()
            label.text = preset.title
            label.textColor = .white
            label.backgroundColor = preset.color
            label.textAlignment = .center
            return label
        })
    }

    /// Новый API: `ViewContainer` с `.fillWidth` и прозрачным фоном
    var banner: PlaybookPage {
        PlaybookPage(name: "Banner", description: "fillWidth") { _ in
            let label = UILabel()
            label.text = "Растягивается на всю ширину"
            label.textAlignment = .center
            label.backgroundColor = .systemYellow
            return ViewContainer(label,
                                 sizing: .fillWidth(height: 60),
                                 insets: .init(top: 0, left: 16, bottom: 0, right: 16),
                                 backgroundColor: nil)
        }
    }

}

// MARK: - Presets

/// `PlaybookTagged` помечает отдельные кейсы тегами
private enum PinsPreset: String, CaseIterable, StringRepresentable, PlaybookTagged {
    case four = "4 pins"
    case six = "6 pins"
    case eight = "8 pins"

    var tags: [PlaybookTag] {
        self == .eight ? [.new] : []
    }

    var count: Int {
        switch self {
        case .four: return 4
        case .six: return 6
        case .eight: return 8
        }
    }
}

private enum BadgePreset: String, CaseIterable, StringRepresentable {
    case new = "New"
    case sale = "Sale"

    var color: UIColor {
        switch self {
        case .new: return .systemGreen
        case .sale: return .systemRed
        }
    }
}

// MARK: - Views

private struct PinsView: View {

    let count: Int

    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<count, id: \.self) { _ in
                Circle()
                    .fill(.tint)
                    .frame(width: 14, height: 14)
            }
        }
        .padding()
    }

}
