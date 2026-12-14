//
//  UIKitCoordinator.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 15/04/2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

/// Навигация вкладки UIKit-страниц
final class UIKitCoordinator {

    // MARK: - Private Properties

    private let navigator: PlaybookNavigator

    // MARK: - Initialization

    init(navigator: PlaybookNavigator) {
        self.navigator = navigator
    }

    // MARK: - Methods

    func makeRoot() -> UIViewController {
        let (view, output) = UIKitModuleConfigurator().configure()
        output.onPageOpen = { [weak self] page in
            self?.showKitPage(page: page)
        }
        return view
    }

}

// MARK: - Private Methods

private extension UIKitCoordinator {

    func showKitPage(page: PlaybookUIKitPage) {
        let (view, _) = UIKitPageModuleConfigurator().configure(page: page)
        navigator.push(view)
    }

}
