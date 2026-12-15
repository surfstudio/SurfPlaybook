//
//  PageScreenChapter.swift
//  SurfPlaybookSPM
//
//  Created by Nikita Korobeinikov on 15.12.2026.
//

import SurfPlaybook
import SwiftUI
import UIKit

/// Проверка возможностей экрана страницы: скролл, Dynamic Type, симуляция ширины.
enum PageScreenChapter {

    static func build() -> PlaybookChapter {
        PlaybookChapter("Page screen") {
            // высокий компонент: прокрутка по вертикали
            PlaybookPage("Tall", description: "Выше экрана — прокручивается") {
                PlaybookPreset("30 rows") {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(1...30, id: \.self) { index in
                            Text("Строка \(index)")
                        }
                    }
                    .padding()
                }
            }

            // широкий компонент с жёсткой шириной: прокрутка по горизонтали
            PlaybookPage("Wide", description: "Ширина 700pt — прокручивается по горизонтали") {
                PlaybookPreset("700pt", sizing: .fixed(width: 700, height: 80), view: {
                    let label = UILabel()
                    label.text = "← Левый край · компонент шириной 700pt · правый край →"
                    label.textAlignment = .center
                    label.backgroundColor = .systemTeal
                    return label
                })
            }

            // Dynamic Type: UIKit-шрифты реагируют только с adjustsFontForContentSizeCategory
            PlaybookPage("Dynamic Type",
                         description: "Слайдер «Aa» внизу меняет размер шрифта только у компонента",
                         tags: [.new]) {
                PlaybookPreset("SwiftUI", tags: [.swiftUI]) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Заголовок").font(.headline)
                        Text("Основной текст, который переносится на несколько строк при крупном шрифте.")
                            .font(.body)
                        Text("Подпись").font(.caption).foregroundColor(.secondary)
                    }
                    .padding()
                }
                PlaybookPreset("UIKit", tags: [.uiKit], sizing: .fillWidth(), insets: labelInsets, view: {
                    makeDynamicLabel()
                })
                PlaybookPreset("UIKit (fixed font)",
                               tags: [.uiKit, .deprecated],
                               sizing: .fillWidth(),
                               insets: labelInsets,
                               view: {
                    let label = makeDynamicLabel()
                    label.adjustsFontForContentSizeCategory = false
                    label.font = .systemFont(ofSize: 17)
                    label.text = "Фиксированный шрифт: не реагирует на Dynamic Type"
                    return label
                })
            }

            // симуляция ширины: fillWidth тянется по холсту
            PlaybookPage("Width", description: "fillWidth следует за шириной холста: выберите 320 или «Своя»") {
                PlaybookPreset("fillWidth", sizing: .fillWidth(height: 56), view: {
                    let label = UILabel()
                    label.text = "fillWidth"
                    label.textAlignment = .center
                    label.backgroundColor = .systemYellow
                    return label
                })
            }
        }
    }

}

// MARK: - Private

private extension PageScreenChapter {

    static let labelInsets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)

    static func makeDynamicLabel() -> UILabel {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .body)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        label.text = "UILabel с preferredFont(.body) и adjustsFontForContentSizeCategory = true"
        return label
    }

}
