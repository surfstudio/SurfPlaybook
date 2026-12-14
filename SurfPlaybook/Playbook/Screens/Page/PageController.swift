//
//  PageController.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import Combine
import SwiftUI
import UIKit

/// Экран страницы компонента.
///
/// Остаётся UIKit-контроллером: контейнеры (`ViewContainer`, `SUIViewContainer`, ячейки)
/// встраиваются в его `view`, а `SUIViewContainer` находит его как родителя по responder chain.
/// Выбор пресета — SwiftUI-шит `PresetPickerView`.
final class PageController: UIViewController, PlaybookOwnScreen {

    // MARK: - Constants

    private enum Constants {
        static let contentTopInset: CGFloat = 50
    }

    // MARK: - Private Properties

    private let page: PlaybookPage
    private let settings: PlaybookSettingsStore
    /// Индекс выбранного пресета в `page.presets`, `nil` — пресетов нет
    private var selectedIndex: Int?
    private var contentView: UIView?
    private var settingsSubscription: AnyCancellable?

    // MARK: - Initialization

    /// - Parameters:
    ///   - page: страница компонента
    ///   - initialPresetIndex: пресет, с которого открыть страницу (например, из контекстного меню превью).
    ///     По умолчанию — первый.
    ///   - settings: настройки плейбука
    init(page: PlaybookPage, initialPresetIndex: Int? = nil, settings: PlaybookSettingsStore = .shared) {
        self.page = page
        self.settings = settings
        if !page.presets.isEmpty {
            let index = initialPresetIndex ?? 0
            self.selectedIndex = page.presets.indices.contains(index) ? index : 0
        }
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController

    override func viewDidLoad() {
        super.viewDidLoad()
        configureNavigationBar()
        configureGesture()
        showContent()
        settingsSubscription = settings.$isColoredBackground.sink { [weak self] isColored in
            self?.view.backgroundColor = isColored ? Colors.Main.coloredBackground : Colors.Main.background
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
    }

}

// MARK: - UIGestureRecognizerDelegate

extension PageController: UIGestureRecognizerDelegate {

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let content = contentView else {
            return true
        }
        return !(touch.view?.isDescendant(of: content) ?? true)
    }

}

// MARK: - Private Methods

private extension PageController {

    func configureNavigationBar() {
        navigationItem.title = page.name
        let presetsItem: NavigationBarItemModel? = page.presets.isEmpty
            ? nil
            : .init(style: .sort, selector: #selector(showPresets))
        // правые кнопки идут справа налево: пресеты крайние, тема рядом
        addRightBarButtons([presetsItem, themeToggleBarItem].compactMap { $0 })
    }

    func configureGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapOnView))
        tapGesture.delegate = self
        view.addGestureRecognizer(tapGesture)
    }

    func showContent() {
        let config = selectedIndex.map { page.presets[$0].config } ?? page.preferredConfig
        setContent(config(self).loadView())
    }

    func setContent(_ newContentView: UIView) {
        contentView?.removeFromSuperview()
        contentView = newContentView
        view.addSubview(newContentView)

        // ширину для `.fillWidth` задаёт сам `ViewContainer` по safeArea супервью
        NSLayoutConstraint.activate([
            newContentView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor,
                                                constant: Constants.contentTopInset),
            newContentView.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    func selectPreset(at index: Int) {
        guard page.presets.indices.contains(index), index != selectedIndex else {
            return
        }
        selectedIndex = index
        showContent()
    }

    @objc
    func tapOnView() {
        closeKeyboard()
    }

    @objc
    func showPresets() {
        guard !page.presets.isEmpty else {
            return
        }
        let picker = UIHostingController(rootView: PresetPickerView(
            title: page.name,
            titles: page.presets.map { $0.preset.title },
            selectedIndex: selectedIndex,
            onSelect: { [weak self] index in
                self?.dismiss(animated: true)
                self?.selectPreset(at: index)
            },
            onCancel: { [weak self] in
                self?.dismiss(animated: true)
            }
        ))
        picker.view.backgroundColor = Colors.Main.background
        if let sheet = picker.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        present(picker, animated: true)
    }

}
