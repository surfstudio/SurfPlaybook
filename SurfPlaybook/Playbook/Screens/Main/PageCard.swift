//
//  PageCard.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import Combine
import SwiftUI

/// Карточка превью страницы: на главном экране (карусель) и на экране главы (сетка).
///
/// - Снимок запрашивается лениво при появлении карточки; `PlaybookSnapshotsCache` откладывает рендер
///   до окончания скролла.
/// - Карточка слушает готовность только своего снимка (`snapshotReady` с фильтром по ключу) и хранит его
///   в локальном состоянии: готовый снимок одной страницы не пересчитывает остальные карточки.
/// - Пока снимка нет, показывается индикатор загрузки.
/// - При `presets.count > 1` — бейдж с количеством пресетов и контекстное меню для перехода сразу к пресету.
struct PageCard: View {

    // MARK: - Constants

    enum Constants {
        static let height: CGFloat = 209
        static let carouselWidth: CGFloat = 168
        /// Отступ карточки внутри её ячейки: место под тень
        static let inset: CGFloat = 8
        static let cornerRadius: CGFloat = 12
        static let imageHeight: CGFloat = 152
        static let maxTags = 2
    }

    // MARK: - Properties

    let page: PageModel
    /// Выбор страницы; индекс пресета задан, если страница открыта из контекстного меню
    let onSelect: (_ presetIndex: Int?) -> Void

    // MARK: - Private Properties

    private let cache = PlaybookSnapshotsCache.shared
    @State private var snapshot: Snapshot

    // MARK: - Initialization

    init(page: PageModel, onSelect: @escaping (_ presetIndex: Int?) -> Void) {
        self.page = page
        self.onSelect = onSelect
        // готовый снимок показывается сразу, без промежуточного лоадера
        self._snapshot = State(initialValue: Snapshot(page: page.playbookPage, in: .shared))
    }

    // MARK: - View

    var body: some View {
        Button {
            onSelect(nil)
        } label: {
            card
        }
        .buttonStyle(CardPressStyle())
        .padding(Constants.inset)
        .frame(height: Constants.height)
        .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: Constants.cornerRadius, style: .continuous)
            .inset(by: Constants.inset))
        .modifier(PresetsContextMenu(page: page, onSelect: onSelect))
        .onAppear {
            guard case .loading = snapshot else {
                return
            }
            // пока карточка была вне экрана, снимок мог стать готовым
            snapshot = Snapshot(page: page.playbookPage, in: cache)
            cache.add(page: page.playbookPage)
        }
        .onReceive(cache.snapshotReady.filter { [key = page.playbookPage.snapshotKey] in $0 == key }) { _ in
            snapshot = .ready(cache.get(page: page.playbookPage))
        }
        .accessibilityIdentifier("page.\(page.name)")
    }

}

// MARK: - Private

private extension PageCard {

    var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            snapshotView
                .frame(maxWidth: .infinity)
                .frame(height: Constants.imageHeight)
            Spacer(minLength: 0)
            Text(page.name)
                .playbookStyle(.textRegular14)
                .lineLimit(1)
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            // тень рисуется только по фигуре фона, а не по всему содержимому: так дешевле при скролле
            RoundedRectangle(cornerRadius: Constants.cornerRadius, style: .continuous)
                .fill(PlaybookColor.background)
                .shadow(color: PlaybookColor.shadow, radius: 4, x: 0, y: 2)
        )
        .overlay(alignment: .topTrailing) {
            presetsBadge
        }
        .overlay(alignment: .topLeading) {
            tagChips
        }
    }

    /// Не больше двух чипов, остальные — счётчиком «+N».
    /// Чипы не обрезаются: если два не влезают, показывается один.
    @ViewBuilder
    var tagChips: some View {
        let tags = page.cardTags
        if !tags.isEmpty {
            ViewThatFits(in: .horizontal) {
                ForEach((1...min(tags.count, Constants.maxTags)).reversed(), id: \.self) { visible in
                    tagRow(tags, visible: visible)
                }
                // даже один чип не влез — только счётчик
                tagRow(tags, visible: 0)
            }
            .padding(8)
            // место справа под бейдж количества пресетов
            .padding(.trailing, 28)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    func tagRow(_ tags: [(tag: PlaybookTag, presetCount: Int?)], visible: Int) -> some View {
        HStack(spacing: 4) {
            ForEach(Array(tags.prefix(visible).enumerated()), id: \.offset) { _, item in
                TagChip(tag: item.tag, presetCount: item.presetCount)
                    .fixedSize()
            }
            if tags.count > visible {
                Text("+\(tags.count - visible)")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(PlaybookColor.textSecond)
                    .fixedSize()
            }
        }
    }

    @ViewBuilder
    var snapshotView: some View {
        switch snapshot {
        case .loading:
            ProgressView()
        case .ready(let image):
            if let image {
                SnapshotImage(image: image)
            }
        }
    }

    @ViewBuilder
    var presetsBadge: some View {
        let count = page.playbookPage.presets.count
        if count > 1 {
            Text("\(count)")
                .font(.system(size: 11, weight: .semibold).monospacedDigit())
                .foregroundColor(.white)
                .padding(.horizontal, 6)
                .frame(minWidth: 20, minHeight: 20)
                .background(Capsule().fill(PlaybookColor.active))
                .padding(8)
                .accessibilityLabel("\(count) presets")
        }
    }

}

// MARK: - Snapshot

/// Состояние снимка карточки
private enum Snapshot {

    case loading
    /// Снимок готов; `nil` — рендер не удался
    case ready(UIImage?)

    init(page: PlaybookPage, in cache: PlaybookSnapshotsCache) {
        self = cache.contains(page: page) ? .ready(cache.get(page: page)) : .loading
    }

}

// MARK: - SnapshotImage

/// Снимок вписывается в область, если больше неё, иначе показывается в натуральном размере по центру
private struct SnapshotImage: View {

    let image: UIImage

    var body: some View {
        GeometryReader { proxy in
            let fits = image.size.width <= proxy.size.width && image.size.height <= proxy.size.height
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: fits ? image.size.width : .infinity,
                       maxHeight: fits ? image.size.height : .infinity)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .clipShape(RoundedRectangle(cornerRadius: PageCard.Constants.cornerRadius, style: .continuous))
    }

}

// MARK: - CardPressStyle

/// Нажатие: полупрозрачность и уменьшение, как у ячейки UIKit-версии
private struct CardPressStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.5 : 1)
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: AnimationTime.tiny), value: configuration.isPressed)
    }

}

// MARK: - PresetsContextMenu

/// Контекстное меню с пресетами страницы, только если пресетов больше одного
private struct PresetsContextMenu: ViewModifier {

    let page: PageModel
    let onSelect: (_ presetIndex: Int?) -> Void

    func body(content: Content) -> some View {
        let titles = page.presetTitles
        let tags = page.presetTags
        if titles.count > 1 {
            content.contextMenu {
                Section(page.name) {
                    ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                        Button {
                            onSelect(index)
                        } label: {
                            // второй Text — подзаголовок пункта меню
                            Text(title)
                            if !tags[index].isEmpty {
                                Text(tags[index].map(\.title).joined(separator: " · "))
                            }
                        }
                    }
                }
            }
        } else {
            content
        }
    }

}
