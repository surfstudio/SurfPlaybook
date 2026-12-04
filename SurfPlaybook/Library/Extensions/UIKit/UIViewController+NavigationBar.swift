//
//  UIViewController+NavigationBar.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 20.04.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

// MARK: - Nested Types

/// Модель для хранения связки "стиль иконки" и метода, который будет вызываться по тапу на нее
struct NavigationBarItemModel {
    let style: NavigationBarItemStyle
    let selector: Selector?
}

/// Доступные стили для кнопок в навбаре
enum NavigationBarItemStyle {
    case search
    case sort
    /// Кнопка смены темы, иконка показывает тему, на которую переключит тап
    case theme(isDark: Bool)

    var image: UIImage {
        switch self {
        case .search:
            return Resources.Assets.Icons.bigSearch.image
        case .sort:
            return Resources.Assets.Icons.sort.image
        case .theme(let isDark):
            guard #available(iOS 13.0, *) else {
                return UIImage()
            }
            return UIImage(systemName: isDark ? "sun.max" : "moon") ?? UIImage()
        }
    }

    /// Подпись для VoiceOver и UI-тестов, `nil` — системная по умолчанию
    var accessibilityLabel: String? {
        switch self {
        case .search, .sort:
            return nil
        case .theme:
            return "Toggle theme"
        }
    }
}

// MARK: - Methods for adding left/right buttonItems to navigationItem

extension UIViewController {

    @discardableResult
    func addLeftBarButton(_ item: NavigationBarItemModel, animated: Bool = false) -> UIBarButtonItem {
        let leftBarButtonItem = getBarButtonItem(by: item)
        navigationItem.setLeftBarButton(leftBarButtonItem, animated: animated)
        return leftBarButtonItem
    }

    @discardableResult
    func addLeftBarButtons(_ items: [NavigationBarItemModel], animated: Bool = false) -> [UIBarButtonItem] {
        let buttonItems = items.map { getBarButtonItem(by: $0) }
        navigationItem.setLeftBarButtonItems(buttonItems.isEmpty ? nil : buttonItems, animated: animated)
        return buttonItems
    }

    @discardableResult
    func addRightBarButton(_ item: NavigationBarItemModel, animated: Bool = false) -> UIBarButtonItem {
        let rightBarButtonItem = getBarButtonItem(by: item)
        navigationItem.setRightBarButton(rightBarButtonItem, animated: animated)
        return rightBarButtonItem
    }

    @discardableResult
    func addRightBarButtons(_ items: [NavigationBarItemModel], animated: Bool = false) -> [UIBarButtonItem] {
        let buttonItems = items.map { getBarButtonItem(by: $0) }
        navigationItem.setRightBarButtonItems(buttonItems.isEmpty ? nil : buttonItems, animated: animated)
        return buttonItems
    }

}

// MARK: - Theme toggle

extension UIViewController {

    /// Модель кнопки смены темы для навбара.
    ///
    /// Возвращает `nil` на iOS ниже 13, где нет темной темы.
    /// Тап переключает `overrideUserInterfaceStyle` у всех окон сцены
    /// между светлой и темной темой. Тема живет до перезапуска приложения.
    var themeToggleBarItem: NavigationBarItemModel? {
        guard #available(iOS 13.0, *) else {
            return nil
        }
        return .init(style: .theme(isDark: isDarkInterfaceStyle),
                     selector: #selector(playbookToggleInterfaceStyle(_:)))
    }

}

// MARK: - Theme toggle private methods

private extension UIViewController {

    @available(iOS 13.0, *)
    var isDarkInterfaceStyle: Bool {
        let window = view.window ?? UIApplication.firstKeyWindow
        return (window?.traitCollection ?? traitCollection).userInterfaceStyle == .dark
    }

    @available(iOS 13.0, *)
    @objc
    func playbookToggleInterfaceStyle(_ sender: UIBarButtonItem) {
        let isDark = !isDarkInterfaceStyle
        let windows = view.window?.windowScene?.windows ?? []
        windows.forEach { $0.overrideUserInterfaceStyle = isDark ? .dark : .light }
        sender.image = NavigationBarItemStyle.theme(isDark: isDark).image
    }

}

// MARK: - Fileprivate UIViewController extension

fileprivate extension UIViewController {

    func getBarButtonItem(by model: NavigationBarItemModel) -> UIBarButtonItem {
        let item = UIBarButtonItem(image: model.style.image,
                                   style: .plain,
                                   target: self,
                                   action: model.selector)
        if let accessibilityLabel = model.style.accessibilityLabel {
            item.accessibilityLabel = accessibilityLabel
        }
        return item
    }

}
