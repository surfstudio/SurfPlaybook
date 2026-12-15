//
//  PageToolsPanel.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 15.12.2026.
//

import SwiftUI
import UIKit

/// Панель внизу экрана страницы: размер шрифта (Dynamic Type) и ширина холста.
///
/// В свёрнутом виде — одна строка с текущими значениями, по тапу разворачивается.
/// Значения хранятся в `PlaybookSettingsStore` и действуют на все страницы до перезапуска приложения.
struct PageToolsPanel: View {

    // MARK: - Properties

    @ObservedObject var settings: PlaybookSettingsStore

    /// Системный размер шрифта: на саму панель переопределение трейтов холста не действует
    @Environment(\.dynamicTypeSize)
    private var systemTypeSize

    // MARK: - View

    var body: some View {
        VStack(spacing: 0) {
            Divider().overlay(PlaybookColor.separator)
            summaryRow
            if settings.isPageToolsExpanded {
                VStack(spacing: 12) {
                    sizeCategoryRow
                    widthRow
                    if settings.pageWidth.isCustom {
                        customWidthRow
                    }
                }
                .padding(.bottom, 12)
                .transition(.opacity)
            }
        }
        .background(PlaybookColor.background)
        .animation(.easeInOut(duration: AnimationTime.small), value: settings.isPageToolsExpanded)
        .animation(.easeInOut(duration: AnimationTime.small), value: settings.pageWidth.isCustom)
    }

}

// MARK: - Rows

private extension PageToolsPanel {

    var summaryRow: some View {
        Button {
            settings.isPageToolsExpanded.toggle()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "textformat.size")
                Text(sizeCategoryTitle)
                    .padding(.trailing, 8)
                Image(systemName: "arrow.left.and.right")
                Text(widthTitle)
                Spacer(minLength: 8)
                Image(systemName: settings.isPageToolsExpanded ? "chevron.down" : "chevron.up")
            }
            .font(.system(size: 14, weight: .medium).monospacedDigit())
            .foregroundColor(PlaybookColor.textMain)
            .padding(.horizontal, 16)
            .frame(height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("page.tools.toggle")
    }

    var sizeCategoryRow: some View {
        HStack(spacing: 12) {
            Text("A")
                .font(.system(size: 12))
            Slider(value: sizeCategoryIndex, in: 0...Double(SizeCategory.all.count - 1), step: 1)
                .tint(PlaybookColor.active)
                .accessibilityIdentifier("page.tools.sizeCategory")
            Text("A")
                .font(.system(size: 22))
            Button {
                settings.contentSizeCategory = nil
            } label: {
                Image(systemName: "arrow.counterclockwise")
            }
            .disabled(settings.contentSizeCategory == nil)
            .accessibilityLabel("Reset text size")
        }
        .foregroundColor(PlaybookColor.textMain)
        .padding(.horizontal, 16)
    }

    var widthRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(StringsConfig.pageToolsAutoWidth, isSelected: settings.pageWidth == .auto) {
                    settings.pageWidth = .auto
                }
                ForEach(PageWidthOption.presets, id: \.self) { width in
                    chip("\(Int(width))", isSelected: settings.pageWidth == .preset(width)) {
                        settings.pageWidth = .preset(width)
                    }
                }
                chip(StringsConfig.pageToolsCustomWidth, isSelected: settings.pageWidth.isCustom) {
                    guard !settings.pageWidth.isCustom else {
                        return
                    }
                    settings.pageWidth = .custom(settings.pageWidth.width ?? PageWidthOption.defaultCustomWidth)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    var customWidthRow: some View {
        HStack(spacing: 12) {
            Slider(value: customWidth, in: PageWidthOption.customRange, step: 1)
                .tint(PlaybookColor.active)
                .accessibilityIdentifier("page.tools.customWidth")
            Text("\(Int(settings.pageWidth.width ?? 0)) pt")
                .font(.system(size: 14).monospacedDigit())
                .foregroundColor(PlaybookColor.textMain)
                .frame(minWidth: 56, alignment: .trailing)
        }
        .padding(.horizontal, 16)
    }

    func chip(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium).monospacedDigit())
                .foregroundColor(isSelected ? .white : PlaybookColor.textMain)
                .padding(.horizontal, 12)
                .frame(height: 30)
                .background(
                    Capsule()
                        .fill(isSelected ? PlaybookColor.active : Color.clear)
                        .overlay(Capsule().stroke(isSelected ? Color.clear : PlaybookColor.separator))
                )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

}

// MARK: - Values

private extension PageToolsPanel {

    var currentCategory: SizeCategory {
        if let category = settings.contentSizeCategory, let item = SizeCategory.item(for: category) {
            return item
        }
        return SizeCategory.item(for: systemTypeSize) ?? SizeCategory.all[3]
    }

    var sizeCategoryTitle: String {
        settings.contentSizeCategory == nil
            ? "\(StringsConfig.pageToolsSystemSize) (\(currentCategory.title))"
            : currentCategory.title
    }

    var widthTitle: String {
        switch settings.pageWidth {
        case .auto:
            return StringsConfig.pageToolsAutoWidth
        case .preset(let width), .custom(let width):
            return "\(Int(width)) pt"
        }
    }

    var sizeCategoryIndex: Binding<Double> {
        Binding(
            get: { Double(SizeCategory.all.firstIndex(of: currentCategory) ?? 3) },
            set: { value in
                let index = min(max(Int(value.rounded()), 0), SizeCategory.all.count - 1)
                let category = SizeCategory.all[index].category
                if settings.contentSizeCategory != category {
                    settings.contentSizeCategory = category
                }
            }
        )
    }

    var customWidth: Binding<CGFloat> {
        Binding(
            get: { settings.pageWidth.width ?? PageWidthOption.defaultCustomWidth },
            set: { settings.pageWidth = .custom($0.rounded()) }
        )
    }

}

// MARK: - SizeCategory

/// Шаг слайдера размера шрифта
private struct SizeCategory: Equatable {

    let category: UIContentSizeCategory
    let typeSize: DynamicTypeSize
    let title: String

    static let all: [SizeCategory] = [
        .init(category: .extraSmall, typeSize: .xSmall, title: "XS"),
        .init(category: .small, typeSize: .small, title: "S"),
        .init(category: .medium, typeSize: .medium, title: "M"),
        .init(category: .large, typeSize: .large, title: "L"),
        .init(category: .extraLarge, typeSize: .xLarge, title: "XL"),
        .init(category: .extraExtraLarge, typeSize: .xxLarge, title: "XXL"),
        .init(category: .extraExtraExtraLarge, typeSize: .xxxLarge, title: "XXXL"),
        .init(category: .accessibilityMedium, typeSize: .accessibility1, title: "AX1"),
        .init(category: .accessibilityLarge, typeSize: .accessibility2, title: "AX2"),
        .init(category: .accessibilityExtraLarge, typeSize: .accessibility3, title: "AX3"),
        .init(category: .accessibilityExtraExtraLarge, typeSize: .accessibility4, title: "AX4"),
        .init(category: .accessibilityExtraExtraExtraLarge, typeSize: .accessibility5, title: "AX5")
    ]

    static func item(for category: UIContentSizeCategory) -> SizeCategory? {
        all.first { $0.category == category }
    }

    static func item(for typeSize: DynamicTypeSize) -> SizeCategory? {
        all.first { $0.typeSize == typeSize }
    }

}
