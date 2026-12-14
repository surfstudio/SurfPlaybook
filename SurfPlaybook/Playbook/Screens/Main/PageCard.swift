//
//  PageCard.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import SwiftUI

/// Карточка превью страницы: на главном экране (карусель) и на экране главы (сетка).
///
/// - Снимок запрашивается лениво при появлении карточки; `PlaybookSnapshotsCache` откладывает рендер
///   до окончания скролла.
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
    }

    // MARK: - Properties

    let page: PageModel
    /// Выбор страницы; индекс пресета задан, если страница открыта из контекстного меню
    let onSelect: (_ presetIndex: Int?) -> Void

    @ObservedObject private var cache = PlaybookSnapshotsCache.shared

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
            cache.add(page: page.playbookPage)
        }
        .accessibilityIdentifier("page.\(page.name)")
    }

}

// MARK: - Private

private extension PageCard {

    var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            snapshot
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
    }

    @ViewBuilder
    var snapshot: some View {
        if cache.contains(page: page.playbookPage) {
            if let image = cache.get(page: page.playbookPage) {
                SnapshotImage(image: image)
            }
        } else {
            ProgressView()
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
        if titles.count > 1 {
            content.contextMenu {
                Section(page.name) {
                    ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                        Button(title) {
                            onSelect(index)
                        }
                    }
                }
            }
        } else {
            content
        }
    }

}
