//
//  PageHeaderView.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 15.12.2026.
//

import UIKit

/// Шапка экрана страницы над компонентом: описание страницы и текущий пресет.
///
/// UIKit, а не SwiftUI: многострочное описание в `UIHostingController` с `intrinsicContentSize`
/// получает высоту по идеальной (однострочной) ширине. Шапка не входит в холст,
/// поэтому на неё не действуют Dynamic Type и ширина холста.
final class PageHeaderView: UIView {

    // MARK: - Private Properties

    private let stackView = UIStackView()
    private let descriptionLabel = UILabel()
    private let presetButton = UIButton(type: .system)

    // MARK: - Properties

    /// Тап по названию текущего пресета
    var onPresetTap: (() -> Void)?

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

    /// Название текущего пресета, `nil` — строка пресета скрыта
    func setPresetTitle(_ title: String?) {
        presetButton.isHidden = title == nil
        var configuration = presetButton.configuration
        configuration?.attributedTitle = title.map {
            AttributedString($0, attributes: .init([.font: UIFont.systemFont(ofSize: 15, weight: .semibold)]))
        }
        presetButton.configuration = configuration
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

        descriptionLabel.text = description
        descriptionLabel.isHidden = description?.isEmpty ?? true
        descriptionLabel.numberOfLines = 0
        descriptionLabel.font = .systemFont(ofSize: 14)
        descriptionLabel.textColor = Colors.Text.second
        stackView.addArrangedSubview(descriptionLabel)

        var configuration = UIButton.Configuration.plain()
        configuration.image = UIImage(systemName: "chevron.up.chevron.down",
                                      withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold))
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 4
        configuration.contentInsets = .zero
        configuration.baseForegroundColor = Colors.Main.active
        presetButton.configuration = configuration
        presetButton.isHidden = true
        presetButton.accessibilityIdentifier = "page.preset"
        presetButton.addAction(UIAction { [weak self] _ in self?.onPresetTap?() }, for: .touchUpInside)
        stackView.addArrangedSubview(presetButton)
    }

}
