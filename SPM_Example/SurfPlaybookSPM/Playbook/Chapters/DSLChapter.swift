//
//  DSLChapter.swift
//  SurfPlaybookSPM
//
//  Created by Nikita Korobeinikov on 11.12.2026.
//

import SurfPlaybook
import SwiftUI
import UIKit

/// Демонстрация декларативного API: главы, страницы и пресеты на `PlaybookBuilder`.
enum DSLChapter {

    static var showExperimental = true

    static func build() -> PlaybookChapter {
        PlaybookChapter("DSL") {
            // SwiftUI-пресеты, сгенерированные циклом, + условный пресет
            // теги страницы и отдельного пресета
            PlaybookPage("Dots", description: "for + if в билдере", tags: [.swiftUI]) {
                for count in [3, 5, 7] {
                    PlaybookPreset("\(count) dots") { DotsView(count: count) }
                }
                if showExperimental {
                    PlaybookPreset("Experimental", tags: [.new], width: 240) {
                        DotsView(count: 12).tint(.purple)
                    }
                }
            }

            // UIView-пресеты с if/else
            PlaybookPage("Button", description: "UIView + if/else", tags: [.uiKit]) {
                for style in ButtonStyle.allCases {
                    if style == .filled {
                        PlaybookPreset(style.title, insets: .init(top: 8, left: 8, bottom: 8, right: 8), view: {
                            makeButton(style: style)
                        })
                    } else {
                        PlaybookPreset(style.title, tags: style == .plain ? [.deprecated] : [], view: {
                            makeButton(style: style)
                        })
                    }
                }
            }

            // Отдельное превью: в списке пресетов его нет
            PlaybookPage("Progress", description: "preview отдельно от пресетов",
                         preview: PlaybookPreset("preview", swiftUI: { ProgressView(value: 0.5).frame(width: 160) })) {
                PlaybookPreset("Spinner") { ProgressView() }
                PlaybookPreset("Linear", width: 240) { ProgressView(value: 0.3) }
            }

            // Ячейка таблицы
            // ячейка без width: тянется по ширине холста, в том числе симулируемой
            PlaybookPage("Cell", description: "UITableViewCell", tags: [.uiKit, "Cells"]) {
                PlaybookPreset("Title", tableCell: DemoTableCell.self, registerType: .class) { cell, _ in
                    cell.textLabel?.text = "Только заголовок"
                }
                PlaybookPreset("Title + subtitle", tableCell: DemoTableCell.self, registerType: .class) { cell, _ in
                    cell.textLabel?.text = "Заголовок"
                    cell.detailTextLabel?.text = "Подзаголовок"
                }
            }

            // Один пресет: кнопки выбора пресетов нет
            PlaybookPage("Single", description: "Один пресет") {
                PlaybookPreset("Default") {
                    Text("Единственный вариант").padding()
                }
            }

            // Произвольный контейнер + #available
            PlaybookPage("Custom", description: "container + #available") {
                PlaybookPreset("Container", container: { _ in
                    ViewContainer(makeButton(style: .plain), sizing: .fillWidth(height: 44))
                })
                if #available(iOS 17, *) {
                    PlaybookPreset("iOS 17") {
                        Text("Доступно с iOS 17").padding()
                    }
                }
            }

            // Страница старого API внутри DSL
            legacyPage
        }
    }

}

// MARK: - Private

private extension DSLChapter {

    static var legacyPage: PlaybookPage {
        PlaybookPage(name: "Legacy inside DSL", description: nil) { _ in
            let label = UILabel()
            label.text = "Страница старого API"
            return ViewContainer(label, width: nil, height: nil)
        }
    }

    static func makeButton(style: ButtonStyle) -> UIButton {
        var configuration: UIButton.Configuration
        switch style {
        case .filled:
            configuration = .filled()
        case .tinted:
            configuration = .tinted()
        case .plain:
            configuration = .plain()
        }
        configuration.title = style.title
        return UIButton(configuration: configuration)
    }

}

private enum ButtonStyle: String, CaseIterable {
    case filled = "Filled"
    case tinted = "Tinted"
    case plain = "Plain"

    var title: String { rawValue }
}

private final class DemoTableCell: UITableViewCell, PlaybookCellConfigurable {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}

private struct DotsView: View {

    let count: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { _ in
                Circle()
                    .fill(.tint)
                    .frame(width: 12, height: 12)
            }
        }
        .padding()
    }

}
