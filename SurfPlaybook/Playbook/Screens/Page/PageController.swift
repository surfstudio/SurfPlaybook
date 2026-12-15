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
/// Внизу — панель `PageToolsPanel` (размер шрифта и ширина холста), выбор пресета — SwiftUI-шит `PresetPickerView`.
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
    private var subscriptions = Set<AnyCancellable>()

    private let scrollView = UIScrollView()
    /// Документ scroll view: не уже экрана, расширяется под широкий холст
    private let documentView = UIView()
    private let canvasController = PageCanvasController()
    private lazy var headerView = PageHeaderView(description: page.description)
    /// Целевая ширина холста; приоритет ниже required, чтобы компонент с жёсткой шириной мог расширить холст
    private var canvasWidthConstraint: NSLayoutConstraint?
    /// Отступ холста от шапки: без шапки — ноль
    private var canvasTopConstraint: NSLayoutConstraint?
    private var didInitialCentering = false
    private lazy var dynamicTypeProbe = DynamicTypeProbe(host: self)
    /// Результаты проверки Dynamic Type по индексу пресета (`-1` — страница без пресетов)
    private var dynamicTypeResults: [Int: Bool] = [:]
    private lazy var toolsController = UIHostingController(rootView: PageToolsPanel(settings: settings))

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
        configureToolsPanel()
        configureGesture()
        showContent()
        subscribeToSettings()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        checkDynamicType()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        dynamicTypeProbe.cancel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // ширина могла остаться широкой с прошлой страницы — при первом лейауте показываем середину холста
        if !didInitialCentering, scrollView.bounds.width > 0 {
            didInitialCentering = true
            scrollView.contentOffset.x = max(0, (scrollView.contentSize.width - scrollView.bounds.width) / 2)
        }
    }

}

// MARK: - UIGestureRecognizerDelegate

extension PageController: UIGestureRecognizerDelegate {

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let touchView = touch.view else {
            return true
        }
        return !canvasController.containsContent(touchView) && !touchView.isDescendant(of: toolsController.view)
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

        [scrollView, documentView, headerView, canvas].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        view.addSubview(scrollView)
        scrollView.addSubview(documentView)
        documentView.addSubview(headerView)
        documentView.addSubview(canvas)
        canvasController.didMove(toParent: self)

        let content = scrollView.contentLayoutGuide
        let frame = scrollView.frameLayoutGuide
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

            // шапка всегда по ширине экрана и не уезжает при горизонтальном скролле широкого холста
            headerView.topAnchor.constraint(equalTo: documentView.topAnchor, constant: Constants.contentInset),
            headerView.leadingAnchor.constraint(equalTo: frame.leadingAnchor),
            headerView.widthAnchor.constraint(equalTo: frame.widthAnchor),

            canvas.bottomAnchor.constraint(equalTo: documentView.bottomAnchor, constant: -Constants.contentInset),
            canvas.centerXAnchor.constraint(equalTo: documentView.centerXAnchor),
            canvas.leadingAnchor.constraint(greaterThanOrEqualTo: documentView.leadingAnchor)
        ])
        let canvasTop = canvas.topAnchor.constraint(equalTo: headerView.bottomAnchor)
        canvasTop.isActive = true
        canvasTopConstraint = canvasTop
        updateHeader()
    }

    /// Теги и название текущего пресета в шапке; название — только если есть из чего выбирать
    func updateHeader() {
        let title = page.presets.count > 1 ? selectedIndex.map { page.presets[$0].preset.title } : nil
        headerView.setPresetTitle(title)
        let presetTags = selectedIndex.map { page.presetTags(at: $0) } ?? []
        headerView.setTags((page.pageTags + presetTags).uniqued())
        let range = Playbook.shared.dynamicTypeCheckRange
        let small = range.lowerBound.playbookShortTitle
        let large = range.upperBound.playbookShortTitle
        let isFixed = dynamicTypeResults[selectedIndex ?? -1] == false
        headerView.setDynamicTypeNote(isFixed ? StringsConfig.pageDynamicTypeFixed(small, large) : nil)
        canvasTopConstraint?.constant = headerView.isEmpty ? 0 : Constants.contentInset
    }

    func configureToolsPanel() {
        addChild(toolsController)
        let panel: UIView = toolsController.view
        panel.backgroundColor = Colors.Main.background
        toolsController.sizingOptions = [.intrinsicContentSize]
        // фон панели продолжается под индикатором home
        let panelBackground = UIView()
        panelBackground.backgroundColor = Colors.Main.background

        [panel, panelBackground].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        view.bringSubviewToFront(panel)
        toolsController.didMove(toParent: self)

        NSLayoutConstraint.activate([
            panel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            panel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            panel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            panelBackground.topAnchor.constraint(equalTo: panel.topAnchor),
            panelBackground.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            panelBackground.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            panelBackground.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.bottomAnchor.constraint(lessThanOrEqualTo: panel.topAnchor)
        ])
    }

    func subscribeToSettings() {
        settings.$isColoredBackground
            .sink { [weak self] isColored in
                self?.view.backgroundColor = isColored ? Colors.Main.coloredBackground : Colors.Main.background
            }
            .store(in: &subscriptions)
        // текущие значения применяем сразу, изменения — на следующем цикле: `@Published` шлёт значение
        // в willSet, и синхронный лейаут внутри перерисовал бы панель со старым значением
        applyContentSizeCategory(settings.contentSizeCategory)
        applyWidth(settings.pageWidth)
        settings.$contentSizeCategory
            .removeDuplicates()
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] category in
                self?.applyContentSizeCategory(category)
                // пересоздаём компонент: шрифты, прочитанные один раз при создании, иначе не обновятся
                self?.showContent()
            }
            .store(in: &subscriptions)
        settings.$pageWidth
            .removeDuplicates()
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] option in
                self?.applyWidth(option)
            }
            .store(in: &subscriptions)
        // состав панели меняется: hosting-контроллер не всегда сам перелейаутит родителя
        Publishers.CombineLatest(settings.$isPageToolsExpanded, settings.$pageWidth.map(\.isCustom))
            .removeDuplicates { $0 == $1 }
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.relayoutToolsPanel()
            }
            .store(in: &subscriptions)
    }

    func relayoutToolsPanel() {
        toolsController.view.invalidateIntrinsicContentSize()
        UIView.animate(withDuration: AnimationTime.small) {
            self.view.layoutIfNeeded()
        }
    }

    /// Переопределяет размер шрифта только для холста: навбар и панель остаются в системном размере
    func applyContentSizeCategory(_ category: UIContentSizeCategory?) {
        overrideContentSizeCategory(category, forChild: canvasController)
    }

    /// Ширина холста: по экрану или фиксированная (тогда с пунктирной рамкой).
    /// Компонент не пересоздаётся — меняются только констрейнты.
    func applyWidth(_ option: PageWidthOption) {
        let canvas: UIView = canvasController.view
        canvasWidthConstraint?.isActive = false
        let constraint = option.width.map { canvas.widthAnchor.constraint(equalToConstant: $0) }
            ?? canvas.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        // ниже required: компонент с жёсткой шириной больше холста расширяет его
        constraint.priority = .required - 1
        constraint.isActive = true
        canvasWidthConstraint = constraint
        canvasController.showsFrame = option.width != nil
        centerHorizontally()
    }

    /// Холст шире экрана: показываем его середину, где лежит компонент
    func centerHorizontally() {
        guard didInitialCentering else {
            return
        }
        view.layoutIfNeeded()
        scrollView.contentOffset.x = max(0, (scrollView.contentSize.width - scrollView.bounds.width) / 2)
    }

    func configureGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapOnView))
        tapGesture.delegate = self
        view.addGestureRecognizer(tapGesture)
    }

    /// Создаёт компонент под выбранным на панели размером шрифта: трейты холста переопределены,
    /// а на время создания подменён и `UITraitCollection.current`
    func showContent() {
        let config = selectedIndex.map { page.presets[$0].config } ?? page.preferredConfig
        UIContentSizeCategory.traits(traitCollection, with: settings.contentSizeCategory).performAsCurrent {
            canvasController.setContent(config(canvasController).loadView())
        }
    }

    /// Проверка, меняется ли размер текущего пресета с Dynamic Type; результат — пометкой в шапке
    func checkDynamicType() {
        let key = selectedIndex ?? -1
        guard Playbook.shared.checksDynamicType, view.window != nil, dynamicTypeResults[key] == nil else {
            return
        }
        let config = selectedIndex.map { page.presets[$0].config } ?? page.preferredConfig
        let width = scrollView.bounds.width > 0 ? scrollView.bounds.width : view.bounds.width
        dynamicTypeProbe.check(provider: config,
                               categories: Playbook.shared.dynamicTypeCheckRange,
                               width: width) { [weak self] scales in
            guard let self else {
                return
            }
            self.dynamicTypeResults[key] = scales
            guard (self.selectedIndex ?? -1) == key else {
                return
            }
            UIView.animate(withDuration: AnimationTime.small) {
                self.updateHeader()
                self.view.layoutIfNeeded()
            }
        }
    }

    func selectPreset(at index: Int) {
        guard page.presets.indices.contains(index), index != selectedIndex else {
            return
        }
        selectedIndex = index
        updateHeader()
        showContent()
        checkDynamicType()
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
            tags: page.presets.indices.map { page.presetTags(at: $0) },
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
