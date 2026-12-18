//
//  Playbook.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 15.04.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

/// Основной класс для всей механики playbook-а.
///
/// Обращение к нему должно всегда идти через singltone `shared`.
/// Концепт следующий: как книга содержит главы, которые состоят из страниц,
/// так и playbook состоит из chapters, которые состоят из pages.
///
/// Для инилиализации playbook-а необходимо:
/// - при старте приложения взять синглтон - Playbook.shared
/// - добавить к нему необходимые главы
/// - каждой главе соответствует группа каких-либо reuse-компонентов
/// - при инициализации главы - добавить в нее необходимые Pages
/// - каждой Page соответствует свой reuse-компонент
/// - после чего вызвать метод `start(from window: UIWindow?)`
public final class Playbook {

    // MARK: - Public Properties

    /// Вся работа с плейбуком должна вестись через данный singltone
    public static var shared = Playbook()

    /// Скрывать навбар плейбука над экранами приложения, которые flow-координаторы пушат в стек плейбука.
    ///
    /// Включите, если у экранов приложения своя кнопка «назад» и навбар плейбука над ними лишний.
    /// Над собственными экранами плейбука навбар возвращается при переходе назад, свайп «назад» работает.
    /// По умолчанию `false`.
    public var hidesNavigationBarForExternalScreens = false

    /// Автоматически помечать страницы и пресеты тегами `.swiftUI` / `.uiKit` по способу создания:
    /// `swiftUI:` — SwiftUI; `view:`, `tableCell:`, `collectionCell:` — UIKit; ячейки — ещё и `.cell`.
    /// Пресеты `container:` и страницы старого API (`config:`) автотег не получают.
    /// Ручной тег с тем же названием важнее автоматического. Задавайте до `start`/`show`. По умолчанию `true`.
    public var automaticFrameworkTags = true

    /// Проверять при открытии страницы, меняется ли размер компонента с Dynamic Type
    /// (категории — `dynamicTypeCheckRange`). Если не меняется — в шапке страницы появляется пометка.
    /// Для проверки создаются ещё два невидимых экземпляра компонента: выключите,
    /// если создание компонента имеет побочные эффекты. По умолчанию `true`.
    public var checksDynamicType = true

    /// Категории размера шрифта, между которыми сравнивается размер компонента при проверке Dynamic Type.
    /// Если приложение ограничивает Dynamic Type (например, `.large ... .extraLarge`), задайте тот же диапазон,
    /// иначе пометка будет ложной. По умолчанию `.large ... .accessibilityExtraLarge` (L и AX3).
    public var dynamicTypeCheckRange: ClosedRange<UIContentSizeCategory> = .large ... .accessibilityExtraLarge

    /// Скрывать таб-бар плейбука над экранами приложения, которые flow-координаторы пушат в стек плейбука
    /// (через `hidesBottomBarWhenPushed`). По умолчанию `false`.
    public var hidesTabBarForExternalScreens = false

    // MARK: - Properties

    private(set) var chapters: [PlaybookChapter] = []
    private(set) var uiKitPages: [PlaybookUIKitPage] = []
    private(set) var flowCoordinators: [PlaybookFlowCoordinator] = []

    /// Навигация внутри иерархии плейбука
    let navigator = PlaybookNavigator()

    // MARK: - Private Properties

    /// Корневой контроллер показанного плейбука
    private var rootController: PlaybookRootController?
    /// Собственное окно плейбука, если он показан через `show(in:onClose:)`
    private var window: UIWindow?
    /// Окно приложения, которое было key до показа плейбука
    private weak var previousKeyWindow: UIWindow?
    private var onClose: (() -> Void)?

    // MARK: - Public Methods

    /// Метод для показа плейбука
    ///
    /// При старте приложения требуется вызвать этот метод, передав ему соответствующее window,
    /// на котором будет показан playbook, предварительно заполнив его необходимыми компонентами.
    /// Плейбук становится корневым контроллером окна и не закрывается.
    /// Чтобы показать плейбук поверх приложения с возможностью закрыть его, используйте `show(in:onClose:)`.
    /// - Parameter window: окно, корневым контроллером которого станет плейбук.
    ///   Если `nil`, используется текущее key-окно.
    public func start(from window: UIWindow?) {
        guard let window = window ?? UIApplication.firstKeyWindow else {
            assertionFailure("Playbook.start(from:): не найдено окно для показа")
            return
        }
        let rootController = makeRootController(isClosable: false)
        self.rootController = rootController
        window.rootViewController = rootController
    }

    /// Показывает плейбук в отдельном окне поверх приложения.
    ///
    /// На корневом экране каждой вкладки появляется кнопка закрытия, которая вызывает `dismiss(animated:)`.
    /// Повторный вызов, пока плейбук показан, ничего не делает.
    /// ```
    /// Playbook.shared.show(onClose: { print("playbook closed") })
    /// ```
    /// - Parameters:
    ///   - scene: сцена, в которой создаётся окно. По умолчанию — сцена текущего key-окна.
    ///   - animated: показать с анимацией
    ///   - onClose: вызывается после закрытия плейбука
    public func show(in scene: UIWindowScene? = nil,
                     animated: Bool = true,
                     onClose: (() -> Void)? = nil) {
        guard window == nil else {
            return
        }
        guard let scene = scene ?? UIApplication.firstKeyWindow?.windowScene ?? UIApplication.activeWindowScene else {
            assertionFailure("Playbook.show(in:onClose:): не найдена сцена для показа")
            return
        }

        let rootController = makeRootController(isClosable: true)
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .normal + 1
        window.rootViewController = rootController

        self.rootController = rootController
        self.window = window
        self.onClose = onClose
        previousKeyWindow = scene.windows.first { $0.isKeyWindow }

        window.makeKeyAndVisible()
        guard animated else {
            return
        }
        window.transform = CGAffineTransform(translationX: 0, y: window.bounds.height)
        UIView.animate(withDuration: AnimationTime.default, delay: 0, options: .curveEaseOut) {
            window.transform = .identity
        }
    }

    /// Закрывает плейбук, показанный через `show(in:onClose:)`.
    ///
    /// Объекты, удерживаемые `PlaybookFlow.retaining`, освобождаются (с вызовом `onRelease`),
    /// после чего вызывается `onClose`.
    /// - Parameter animated: закрыть с анимацией
    public func dismiss(animated: Bool = true) {
        guard let window else {
            return
        }
        releaseRetainedFlows()

        let finish = { [weak self] in
            window.isHidden = true
            self?.rootController = nil
            self?.window = nil
            self?.previousKeyWindow?.makeKey()
            let onClose = self?.onClose
            self?.onClose = nil
            onClose?()
        }
        // модальные экраны flow закрываем вместе с окном, иначе они останутся висеть в иерархии
        rootController?.presentedViewController?.dismiss(animated: false)

        guard animated else {
            finish()
            return
        }
        UIView.animate(withDuration: AnimationTime.default, delay: 0, options: .curveEaseIn, animations: {
            window.transform = CGAffineTransform(translationX: 0, y: window.bounds.height)
        }, completion: { _ in
            finish()
        })
    }

    /// Метод для добавления соответствующих глав с reuse-компонентами в playbook
    ///
    /// Каждой главе будет соответствовать карусель на главном экране со страницами из этой главы.
    @discardableResult
    public func add(chapter: PlaybookChapter) -> Playbook {
        chapters.append(chapter)
        return self
    }

    /// Метод для добавления страницы для UIKIt-а
    ///
    /// Каждой странице будет соответствовать свой пункт меню на вкладке приложения про UIKit.
    /// Более подробно можно прочесть в документации к `PlaybookUIKitPage`
    @discardableResult
    public func add(uiKitPage: PlaybookUIKitPage) -> Playbook {
        uiKitPages.append(uiKitPage)
        return self
    }

    /// Метод для добавления абстрактного координатора,
    /// позволяющего показать экран или запустить целый flow приложения
    ///
    /// Каждому добавленному экземпляру `PlaybookFlowCoordinator` будет соответствовать свой пункт меню
    /// на соответствующей вкладке приложения.
    /// `PlaybookFlowCoordinator` позволяет запустить экран
    /// или целый flow экранов вашего приложения в рамках playbook-а.
    /// Более подробно можно прочесть в документации к `PlaybookFlowCoordinator`
    @discardableResult
    public func add(flowCoordinator: PlaybookFlowCoordinator) -> Playbook {
        flowCoordinators.append(flowCoordinator)
        return self
    }

    /// Очищает все страницы и координаторы
    ///
    /// Объекты, удерживаемые `PlaybookFlow.retaining`, освобождаются с вызовом `onRelease`.
    /// - Note: Применимо, если вы встраиваете Playbook прямо в приложение.
    ///  Например, в Debug экран.
    public func clear() {
        releaseRetainedFlows()
        chapters.removeAll()
        uiKitPages.removeAll()
        flowCoordinators.removeAll()
    }

}

// MARK: - Private Methods

private extension Playbook {

    func makeRootController(isClosable: Bool) -> PlaybookRootController {
        let controller = PlaybookRootController(
            assembly: PlaybookAssembly(navigator: navigator),
            onClose: isClosable ? { [weak self] in self?.dismiss() } : nil
        )
        navigator.rootController = controller
        return controller
    }

    /// Освобождает объекты всех `PlaybookFlow.retaining`, включая вложенные в группы
    func releaseRetainedFlows() {
        func release(_ coordinators: [PlaybookFlowCoordinator]) {
            for coordinator in coordinators {
                if let flow = coordinator as? PlaybookFlow {
                    flow.releaseRetained()
                } else if case .node(let nested) = coordinator.type {
                    release(nested)
                }
            }
        }
        release(flowCoordinators)
    }

}
