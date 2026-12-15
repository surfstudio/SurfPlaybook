//
//  PageHeaderView.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 15.12.2026.
//

import UIKit

/// Шапка экрана страницы над компонентом: теги, описание страницы и подпись текущего пресета.
/// Пресет переключается только кнопкой в навбаре.
///
/// UIKit, а не SwiftUI: многострочное описание в `UIHostingController` с `intrinsicContentSize`
/// получает высоту по идеальной (однострочной) ширине. Шапка не входит в холст,
/// поэтому на неё не действуют Dynamic Type и ширина холста.
final class PageHeaderView: UIView {

    // MARK: - Private Properties

    private let stackView = UIStackView()
    private let tagsStackView = UIStackView()
    private let descriptionLabel = UILabel()
    private let presetLabel = UILabel()
    private let dynamicTypeLabel = UILabel()

    // MARK: - Properties

    /// Есть ли в шапке что показывать
    var isEmpty: Bool {
        stackView.arrangedSubviews.allSatisfy(\.isHidden)
    }

    // MARK: - Initialization

    init(description: String?) {
        super.init(frame: .zero)
        configure(description: description)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Methods

    /// Теги страницы и текущего пресета
    func setTags(_ tags: [PlaybookTag]) {
        tagsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        tags.forEach { tagsStackView.addArrangedSubview(TagChipView(tag: $0)) }
        tagsStackView.isHidden = tags.isEmpty
    }

    /// Результат проверки Dynamic Type: пометка показывается, только если размер не меняется
    func setDynamicTypeScales(_ scales: Bool?) {
        dynamicTypeLabel.isHidden = scales != false
    }

    /// Название текущего пресета, `nil` — строка пресета скрыта
    func setPresetTitle(_ title: String?) {
        presetLabel.isHidden = title == nil
        guard let title else {
            presetLabel.attributedText = nil
            return
        }
        let text = NSMutableAttributedString(
            string: StringsConfig.pagePresetCaption + " ",
            attributes: [.font: UIFont.systemFont(ofSize: 14), .foregroundColor: Colors.Text.second]
        )
        text.append(NSAttributedString(
            string: title,
            attributes: [.font: UIFont.systemFont(ofSize: 14, weight: .semibold), .foregroundColor: Colors.Text.main]
        ))
        presetLabel.attributedText = text
    }

}

// MARK: - Private Methods

private extension PageHeaderView {

    func configure(description: String?) {
        stackView.axis = .vertical
        stackView.alignment = .leading
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16)
        ])

        tagsStackView.axis = .horizontal
        tagsStackView.spacing = 4
        tagsStackView.isHidden = true
        stackView.addArrangedSubview(tagsStackView)

        descriptionLabel.text = description
        descriptionLabel.isHidden = description?.isEmpty ?? true
        descriptionLabel.numberOfLines = 0
        descriptionLabel.font = .systemFont(ofSize: 14)
        descriptionLabel.textColor = Colors.Text.second
        stackView.addArrangedSubview(descriptionLabel)

        presetLabel.numberOfLines = 0
        presetLabel.isHidden = true
        presetLabel.accessibilityIdentifier = "page.preset"
        stackView.addArrangedSubview(presetLabel)

        let attachment = NSTextAttachment(image: UIImage(
            systemName: "textformat.size",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .medium)
        )?.withTintColor(Colors.Text.second, renderingMode: .alwaysOriginal) ?? UIImage())
        let text = NSMutableAttributedString(attachment: attachment)
        text.append(NSAttributedString(string: " " + StringsConfig.pageDynamicTypeFixed))
        dynamicTypeLabel.attributedText = text
        dynamicTypeLabel.font = .systemFont(ofSize: 12)
        dynamicTypeLabel.textColor = Colors.Text.second
        dynamicTypeLabel.numberOfLines = 0
        dynamicTypeLabel.isHidden = true
        dynamicTypeLabel.accessibilityIdentifier = "page.dynamicTypeFixed"
        stackView.addArrangedSubview(dynamicTypeLabel)
    }

}

// MARK: - TagChipView

/// UIKit-вариант `TagChip` для шапки
private final class TagChipView: UIView {

    private let label = UILabel()

    init(tag: PlaybookTag) {
        super.init(frame: .zero)
        backgroundColor = tag.uiChipColor
        layer.cornerRadius = 9
        label.text = tag.title
        label.font = .systemFont(ofSize: 10, weight: .semibold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 18),
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 6),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}
