//
//  BaseNavigationController.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 15.04.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

/// Базовый UINavigationController для всех кейсов, кроме контроллеров в стеке tabBar'а
final class BaseNavigationController: UINavigationController {

    // MARK: - Constants

    private enum Constants {
        static let titleFont = UIFont.systemFont(ofSize: 17, weight: .semibold)
    }

    // MARK: - UIViewController

    override func viewDidLoad() {
        super.viewDidLoad()
        configureAppearance()
        self.delegate = self
        // Свайп «назад» должен работать и при скрытом навбаре (экраны приложения со своей кнопкой «назад»)
        interactivePopGestureRecognizer?.delegate = self
    }

    // MARK: - UINavigationController

    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        if Playbook.shared.hidesTabBarForExternalScreens, !(viewController is PlaybookOwnScreen) {
            viewController.hidesBottomBarWhenPushed = true
        }
        super.pushViewController(viewController, animated: animated)
    }

}

// MARK: - Private Methods

private extension BaseNavigationController {

    /// Показывает навбар над экранами плейбука и скрывает над экранами приложения,
    /// если включено `Playbook.hidesNavigationBarForExternalScreens`
    func updateNavigationBarVisibility(for viewController: UIViewController, animated: Bool) {
        guard Playbook.shared.hidesNavigationBarForExternalScreens else {
            return
        }
        guard let ownScreen = viewController as? PlaybookOwnScreen else {
            setNavigationBarHidden(true, animated: animated)
            return
        }
        if !ownScreen.managesNavigationBarVisibility {
            setNavigationBarHidden(false, animated: animated)
        }
    }

    func configureAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = Colors.NavigationBar.background
        appearance.titleTextAttributes = [.foregroundColor: Colors.NavigationBar.text,
                                          .font: Constants.titleFont]
        appearance.shadowColor = .clear

        let backImage = Resources.Assets.Icons.backArrow.image
        appearance.setBackIndicatorImage(backImage, transitionMaskImage: backImage)

        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.tintColor = Colors.NavigationBar.tint
    }

}

// MARK: - UINavigationControllerDelegate

extension BaseNavigationController: UINavigationControllerDelegate {

    func navigationController(_ navigationController: UINavigationController,
                              willShow viewController: UIViewController,
                              animated: Bool) {
        // убираем слово "назад" из кнопки со стрелкой
        // настраиваем имя экрана в списке, который открывается по лонгтапу по стрелке навбара
        let title = navigationController.topViewController?.navigationItem.title?.normalized()
            ?? navigationController.topViewController?.navigationItem.backButtonTitle
        navigationController.topViewController?.navigationItem.backButtonTitle = title
        navigationController.topViewController?.navigationItem.backButtonDisplayMode = .minimal

        updateNavigationBarVisibility(for: viewController, animated: animated)
        // При отмене интерактивного «назад» остаётся прежний экран: возвращаем навбар под него
        transitionCoordinator?.notifyWhenInteractionChanges { [weak self] context in
            guard context.isCancelled, let self, let top = self.topViewController else {
                return
            }
            self.updateNavigationBarVisibility(for: top, animated: false)
        }
    }

    func navigationController(_ navigationController: UINavigationController,
                              didShow viewController: UIViewController,
                              animated: Bool) {
        updateNavigationBarVisibility(for: viewController, animated: false)
    }

}

// MARK: - UIGestureRecognizerDelegate

extension BaseNavigationController: UIGestureRecognizerDelegate {

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === interactivePopGestureRecognizer else {
            return true
        }
        return viewControllers.count > 1 && transitionCoordinator == nil
    }

}
