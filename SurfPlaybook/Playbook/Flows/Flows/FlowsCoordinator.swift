//
//  FlowsCoordinator.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 15/04/2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

/// Навигация вкладки flow-координаторов
final class FlowsCoordinator {

    // MARK: - Private Properties

    private let navigator: PlaybookNavigator

    // MARK: - Initialization

    init(navigator: PlaybookNavigator) {
        self.navigator = navigator
    }

    // MARK: - Methods

    func makeRoot() -> UIViewController {
        makeFlows(title: nil, coordinators: Playbook.shared.flowCoordinators)
    }

}

// MARK: - Private Methods

private extension FlowsCoordinator {

    func makeFlows(title: String?, coordinators: [PlaybookFlowCoordinator]) -> UIViewController {
        let (view, output) = FlowsModuleConfigurator().configure(title: title, coordinators: coordinators)
        output.onFlowsShow = { [weak self] payload in
            guard let self else {
                return
            }
            self.navigator.push(self.makeFlows(title: payload.title, coordinators: payload.coordinators))
        }
        return view
    }

}
