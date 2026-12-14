//
//  PlaybookRootController.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import UIKit

/// Корневой контроллер плейбука: таббар с навигационным стеком на каждую вкладку.
///
/// Корневой экран вкладки создаётся при первом её выборе.
final class PlaybookRootController: UITabBarController {

    // MARK: - Constants

    private enum Constants {
        static let titleFont = UIFont.systemFont(ofSize: 10, weight: .medium)
    }

    // MARK: - Private Properties

    private let assembly: PlaybookAssembly
    /// Если задано, на корневых экранах вкладок показывается кнопка закрытия
    private let onClose: (() -> Void)?

    // MARK: - Initialization

    init(assembly: PlaybookAssembly, onClose: (() -> Void)?) {
        self.assembly = assembly
        self.onClose = onClose
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController

    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        viewControllers = PlaybookTab.allCases.map(makeNavigationController(for:))
        configureAppearance()
        select(.main)
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        configureAppearance()
    }

}

// MARK: - UITabBarControllerDelegate

extension PlaybookRootController: UITabBarControllerDelegate {

    func tabBarController(_ tabBarController: UITabBarController,
                          shouldSelect viewController: UIViewController) -> Bool {
        // Отключаем новомодную [анимацию](https://medium.com/@adityaramadhan.biz/new-tabbar-transition-animation-in-ios-18-and-xcode-16-ea4b2c4d84d4)
        guard let fromView = selectedViewController?.view,
              let toView = viewController.view else {
            return false
        }
        if fromView != toView {
            UIView.transition(from: fromView,
                              to: toView,
                              duration: 0,
                              options: [.transitionCrossDissolve],
                              completion: nil)
        }
        return true
    }

    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        loadRootIfNeeded(in: viewController)
    }

}

// MARK: - Private Methods

private extension PlaybookRootController {

    func select(_ tab: PlaybookTab) {
        guard let controller = viewControllers?[safe: tab.rawValue] else {
            return
        }
        selectedIndex = tab.rawValue
        loadRootIfNeeded(in: controller)
    }

    func loadRootIfNeeded(in controller: UIViewController) {
        guard
            let navigationController = controller as? UINavigationController,
            navigationController.viewControllers.isEmpty,
            let tab = PlaybookTab(rawValue: controller.tabBarItem.tag)
        else {
            return
        }
        let root = assembly.makeRoot(for: tab)
        if let onClose {
            root.navigationItem.leftBarButtonItem = UIBarButtonItem(
                systemItem: .close,
                primaryAction: UIAction { _ in onClose() }
            )
        }
        navigationController.setViewControllers([root], animated: false)
    }

    func makeNavigationController(for tab: PlaybookTab) -> UINavigationController {
        let item = UITabBarItem(title: tab.title, image: tab.image, selectedImage: tab.selectedImage)
        item.tag = tab.rawValue
        let navigationController = tab.navigationController
        navigationController.tabBarItem = item
        return navigationController
    }

    func configureAppearance() {
        let backgroundImage = UIImage(color: Colors.TabBar.background)
        let shadowImage = UIImage(color: Colors.TabBar.separator,
                                  size: CGSize(width: 1, height: 1.0 / UIScreen.main.scale))

        let normalTitleAttributes: [NSAttributedString.Key: Any] = [
            .font: Constants.titleFont,
            .foregroundColor: Colors.TabBar.itemTint
        ]
        let selectedTitleAttributes: [NSAttributedString.Key: Any] = [
            .font: Constants.titleFont,
            .foregroundColor: Colors.TabBar.selectedItemTint
        ]

        let appearance = tabBar.standardAppearance.copy()
        appearance.backgroundImage = backgroundImage
        appearance.shadowImage = shadowImage
        appearance.stackedLayoutAppearance.normal.iconColor = Colors.TabBar.itemTint
        appearance.stackedLayoutAppearance.selected.iconColor = Colors.TabBar.selectedItemTint
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalTitleAttributes
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedTitleAttributes
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    }

}
