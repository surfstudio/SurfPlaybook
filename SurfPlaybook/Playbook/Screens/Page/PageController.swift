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
/// Остаётся UIKit-контроллером. Компонент встраивается в холст `PageCanvasController`
/// внутри `UIScrollView`: высокие и широкие компоненты прокручиваются, узкие центрируются.
/// Выбор пресета — SwiftUI-шит `PresetPickerView`.
final class PageController: UIViewController, PlaybookOwnScreen {

    // MARK: - Constants

    private enum Constants {
        static let contentInset: CGFloat = 16
    }

    // MARK: - Private Properties

    private let page: PlaybookPage
    private let settings: PlaybookSettingsStore
    /// Индекс выбранного пресета в `page.presets`, `nil` — пресетов нет
    private var selectedIndex: Int?
    private var settingsSubscription: AnyCancellable?

    private let scrollView = UIScrollView()
    /// Документ scroll view: не уже экрана, расширяется под широкий холст
    private let documentView = UIView()
    private let canvasController = PageCanvasController()
    /// Целевая ширина холста; приоритет ниже required, чтобы компонент с жёсткой шириной мог расширить холст
    private var canvasWidthConstraint: NSLayoutConstraint?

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
        configureScrollView()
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
        !canvasController.containsContent(touch.view)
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

    func configureScrollView() {
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .interactive
        scrollView.backgroundColor = .clear
        documentView.backgroundColor = .clear

        addChild(canvasController)
        let canvas: UIView = canvasController.view

        [scrollView, documentView, canvas].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        view.addSubview(scrollView)
        scrollView.addSubview(documentView)
        documentView.addSubview(canvas)
        canvasController.didMove(toParent: self)

        let content = scrollView.contentLayoutGuide
        let frame = scrollView.frameLayoutGuide
        let canvasWidth = canvas.widthAnchor.constraint(equalTo: frame.widthAnchor)
        canvasWidth.priority = .required - 1
        canvasWidthConstraint = canvasWidth
        let documentWidth = documentView.widthAnchor.constraint(equalTo: frame.widthAnchor)
        documentWidth.priority = .defaultLow
        // при открытой клавиатуре scroll view заканчивается над ней
        let scrollBottom = scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        scrollBottom.priority = .defaultHigh

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.bottomAnchor.constraint(lessThanOrEqualTo: view.keyboardLayoutGuide.topAnchor),
            scrollBottom,

            documentView.topAnchor.constraint(equalTo: content.topAnchor),
            documentView.bottomAnchor.constraint(equalTo: content.bottomAnchor),
            documentView.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            documentView.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            documentView.widthAnchor.constraint(greaterThanOrEqualTo: frame.widthAnchor),
            documentWidth,

            canvas.topAnchor.constraint(equalTo: documentView.topAnchor, constant: Constants.contentInset),
            canvas.bottomAnchor.constraint(equalTo: documentView.bottomAnchor, constant: -Constants.contentInset),
            canvas.centerXAnchor.constraint(equalTo: documentView.centerXAnchor),
            canvas.leadingAnchor.constraint(greaterThanOrEqualTo: documentView.leadingAnchor),
            canvasWidth
        ])
    }

    func configureGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapOnView))
        tapGesture.delegate = self
        view.addGestureRecognizer(tapGesture)
    }

    func showContent() {
        let config = selectedIndex.map { page.presets[$0].config } ?? page.preferredConfig
        canvasController.setContent(config(canvasController).loadView())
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
