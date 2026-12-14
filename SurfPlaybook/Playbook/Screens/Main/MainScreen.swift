//
//  MainScreen.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import Combine
import SwiftUI

// MARK: - Model

/// Состояние главного экрана: главы и поиск по страницам и пресетам
final class MainScreenModel: ObservableObject {

    // MARK: - Properties

    @Published var isSearching = false
    @Published var searchText = ""

    /// Главы с учётом поиска
    var chapters: [ChapterModel] {
        guard isSearching, !searchText.isEmpty else {
            return allChapters
        }
        return allChapters
            .map { ChapterModel(id: $0.id, name: $0.name, pages: $0.pages.filter { $0.isContain(text: searchText) }) }
            .filter { !$0.pages.isEmpty }
    }

    var emptyMessage: String {
        allChapters.isEmpty ? StringsConfig.emptyStateMessage : StringsConfig.emptySearchMessage
    }

    // MARK: - Private Properties

    private let allChapters: [ChapterModel]

    // MARK: - Initialization

    init(chapters: [PlaybookChapter]) {
        self.allChapters = chapters.map { ChapterModel(from: $0) }
    }

    // MARK: - Methods

    func startSearch() {
        isSearching = true
    }

    func closeSearch() {
        searchText = ""
        isSearching = false
    }

}

// MARK: - Screen

/// Главный экран: главы с горизонтальными каруселями превью страниц
struct MainScreen: View {

    // MARK: - Properties

    @ObservedObject var model: MainScreenModel
    let onPageSelect: (_ page: PlaybookPage, _ presetIndex: Int?) -> Void
    let onChapterSelect: (ChapterModel) -> Void

    // MARK: - View

    var body: some View {
        VStack(spacing: 0) {
            if model.isSearching {
                SearchField(text: $model.searchText, onCancel: model.closeSearch)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            content
        }
        .animation(.easeInOut(duration: AnimationTime.small), value: model.isSearching)
        .background(PlaybookColor.background)
    }

}

// MARK: - Private

private extension MainScreen {

    @ViewBuilder
    var content: some View {
        let chapters = model.chapters
        if chapters.isEmpty {
            Text(model.emptyMessage)
                .playbookStyle(.textRegular14Secondary)
                .multilineTextAlignment(.center)
                .padding(32)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(chapters) { chapter in
                        ChapterRow(chapter: chapter,
                                   onPageSelect: { page, presetIndex in
                                       select { onPageSelect(page.playbookPage, presetIndex) }
                                   },
                                   onShowAll: {
                                       select { onChapterSelect(chapter) }
                                   })
                    }
                }
                .padding(.bottom, 8)
            }
            .scrollDismissesKeyboard(.immediately)
        }
    }

    /// Переход с главного экрана закрывает поиск, как в UIKit-версии
    func select(_ action: () -> Void) {
        if model.isSearching {
            model.closeSearch()
        }
        action()
    }

}

// MARK: - ChapterRow

/// Заголовок главы, кнопка «Все» и карусель карточек.
///
/// Карусель живёт в `LazyVStack`, который не переиспользует строки, поэтому горизонтальная позиция
/// каждой главы сохраняется при прокрутке главного списка. Идентичность строки — сама глава,
/// так что позиция сохраняется и при фильтрации поиском.
private struct ChapterRow: View {

    let chapter: ChapterModel
    let onPageSelect: (_ page: PageModel, _ presetIndex: Int?) -> Void
    let onShowAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(chapter.name)
                    .playbookStyle(.displayHeavy24)
                    .lineLimit(1)
                Spacer(minLength: 16)
                ShowAllButton(action: onShowAll)
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) {
                    ForEach(Array(chapter.pages.enumerated()), id: \.offset) { _, page in
                        PageCard(page: page) { presetIndex in
                            onPageSelect(page, presetIndex)
                        }
                        .frame(width: PageCard.Constants.carouselWidth)
                    }
                }
                .padding(.horizontal, 8)
            }
            .frame(height: PageCard.Constants.height)
        }
        .padding(.bottom, 8)
    }

}

// MARK: - ShowAllButton

struct ShowAllButton: View {

    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(StringsConfig.showAllTitle)
                    .font(.system(size: 17, weight: .medium))
                Image(uiImage: Resources.Assets.Icons.rightArrow.image.withRenderingMode(.alwaysTemplate))
                    .padding(.top, 2)
            }
            .foregroundColor(Color(uiColor: Colors.Text.active))
        }
        .accessibilityIdentifier("main.showAll")
    }

}
