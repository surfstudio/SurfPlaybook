//
//  MainCoordinator.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 15/04/2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

/// Навигация вкладки с главами и страницами компонентов
final class MainCoordinator {

    // MARK: - Private Properties

    private let navigator: PlaybookNavigator

    // MARK: - Initialization

    init(navigator: PlaybookNavigator) {
        self.navigator = navigator
    }

    // MARK: - Methods

    func makeRoot() -> UIViewController {
        let (view, output) = MainModuleConfigurator().configure()
        output.onPageShow = { [weak self] page, preset in
            self?.showPlaybookPage(page, initialPreset: preset)
        }
        output.onChapterShow = { [weak self] chapter in
            self?.showPlaybookChapter(chapter)
        }
        return view
    }

}

// MARK: - Private Methods

private extension MainCoordinator {

    func showPlaybookChapter(_ chapter: ChapterModel) {
        let (view, output) = ChapterModuleConfigurator().configure(chapter: chapter)
        output.onPageShow = { [weak self] page, preset in
            self?.showPlaybookPage(page, initialPreset: preset)
        }
        navigator.push(view)
    }

    func showPlaybookPage(_ page: PlaybookPage, initialPreset: StringRepresentable? = nil) {
        let index = initialPreset.flatMap { preset in
            page.presets.firstIndex { $0.preset.title == preset.title }
        }
        navigator.push(PageController(page: page, initialPresetIndex: index))
    }

}
