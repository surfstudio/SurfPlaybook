//
//  MainScreen.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import Combine
import SwiftUI

// MARK: - Model

/// Состояние главного экрана: главы, поиск по страницам и пресетам, фильтр по тегам
final class MainScreenModel: ObservableObject {

    // MARK: - Properties

    @Published var isSearching = false
    @Published var searchText = ""
    /// Выбранные теги: страница видна, если хоть один из них есть у неё или у её пресета
    @Published var selectedTags: Set<PlaybookTag> = []

    /// Все теги страниц и пресетов, в порядке появления
    let allTags: [PlaybookTag]

    /// Главы с учётом поиска и фильтра по тегам
    var chapters: [ChapterModel] {
        let text = isSearching ? searchText : ""
        let tags = selectedTags
        guard !text.isEmpty || !tags.isEmpty else {
            return allChapters
        }
        return allChapters
            .map { chapter in
                ChapterModel(id: chapter.id,
                             name: chapter.name,
                             pages: chapter.pages.filter { page in
                                 (text.isEmpty || page.isContain(text: text))
                                     && (tags.isEmpty || page.playbookPage.matches(anyOf: tags))
                             },
                             filterTags: tags)
            }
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
        self.allTags = chapters.flatMap { $0.pages.flatMap(\.allTags) }.uniqued()
    }

    // MARK: - Methods

    func startSearch() {
        isSearching = true
    }

    func closeSearch() {
        searchText = ""
        isSearching = false
    }

    func toggle(tag: PlaybookTag) {
        if selectedTags.contains(tag) {
            selectedTags.remove(tag)
        } else {
            selectedTags.insert(tag)
        }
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
            if !model.allTags.isEmpty {
                tagFilter
            }
            content
        }
        .animation(.easeInOut(duration: AnimationTime.small), value: model.isSearching)
        .background(PlaybookColor.background)
    }

}

// MARK: - Private

private extension MainScreen {

    var tagFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(model.allTags, id: \.self) { tag in
                    TagFilterChip(tag: tag, isSelected: model.selectedTags.contains(tag)) {
                        model.toggle(tag: tag)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }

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
                                       // при фильтре по тегу пресета страница открывается сразу на нём
                                       let index = presetIndex
                                           ?? page.playbookPage.presetIndex(matching: chapter.filterTags)
                                       select { onPageSelect(page.playbookPage, index) }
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
                    ForEach(chapter.pages) { page in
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
