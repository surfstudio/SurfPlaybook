//
//  ChapterScreen.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import SwiftUI

/// Все страницы главы сеткой в две колонки
struct ChapterScreen: View {

    // MARK: - Properties

    let chapter: ChapterModel
    let onPageSelect: (_ page: PlaybookPage, _ presetIndex: Int?) -> Void

    // MARK: - Private Properties

    private let columns = [
        GridItem(.flexible(), spacing: 0),
        GridItem(.flexible(), spacing: 0)
    ]

    // MARK: - View

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 0) {
                ForEach(Array(chapter.pages.enumerated()), id: \.offset) { _, page in
                    PageCard(page: page) { presetIndex in
                        onPageSelect(page.playbookPage, presetIndex)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 20)
        }
        .background(PlaybookColor.background)
    }

}
