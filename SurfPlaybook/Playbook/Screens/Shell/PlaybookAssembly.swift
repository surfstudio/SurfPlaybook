//
//  PlaybookAssembly.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import UIKit

/// Создаёт корневые экраны вкладок плейбука и держит их зависимости.
final class PlaybookAssembly {

    // MARK: - Private Properties

    private let navigator: PlaybookNavigator
    /// Координаторы вкладок живут, пока жив корневой контроллер плейбука
    private var tabCoordinators: [PlaybookTab: AnyObject] = [:]

    // MARK: - Initialization

    init(navigator: PlaybookNavigator) {
        self.navigator = navigator
    }

    // MARK: - Methods

    func makeRoot(for tab: PlaybookTab) -> UIViewController {
        switch tab {
        case .main:
            let coordinator = MainCoordinator(navigator: navigator)
            tabCoordinators[tab] = coordinator
            return coordinator.makeRoot()
        case .uiKit:
            let coordinator = UIKitCoordinator(navigator: navigator)
            tabCoordinators[tab] = coordinator
            return coordinator.makeRoot()
        case .flows:
            let coordinator = FlowsCoordinator(navigator: navigator)
            tabCoordinators[tab] = coordinator
            return coordinator.makeRoot()
        case .settings:
            return PlaybookHostingController(title: StringsConfig.settingsTabTitle,
                                             rootView: SettingsScreen(settings: .shared))
        }
    }

}
