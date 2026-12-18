//
//  PlaybookNavigator.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import UIKit

/// Навигация внутри иерархии плейбука.
///
/// В отличие от глобального `UIApplication.rootView`, обход начинается от корня плейбука,
/// поэтому работает и когда плейбук показан в отдельном окне поверх приложения.
final class PlaybookNavigator {

    // MARK: - Properties

    /// Корневой контроллер плейбука, `nil` — плейбук не запущен
    weak var rootController: UITabBarController?

    /// Верхний контроллер иерархии плейбука.
    ///
    /// Если плейбук не показан, обход идёт от корня key-окна приложения.
    var topViewController: UIViewController? {
        guard let rootController, rootController.view.window != nil else {
            return UIApplication.topViewController()
        }
        return UIApplication.topViewController(rootController)
    }

    // MARK: - Methods

    func push(_ controller: UIViewController, animated: Bool = true) {
        let navigationController = topViewController?.navigationController
            ?? rootController?.selectedViewController as? UINavigationController
        navigationController?.pushViewController(controller, animated: animated)
    }

    func present(_ controller: UIViewController, animated: Bool = true) {
        topViewController?.present(controller, animated: animated)
    }

    /// Закрывает верхний модально показанный экран
    func dismissTop(animated: Bool = true) {
        topViewController?.dismiss(animated: animated)
    }

}
