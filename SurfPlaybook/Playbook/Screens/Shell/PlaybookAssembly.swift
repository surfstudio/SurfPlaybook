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

    // MARK: - Initialization

    init(navigator: PlaybookNavigator) {
        self.navigator = navigator
    }

    // MARK: - Methods

    func makeRoot(for tab: PlaybookTab) -> UIViewController {
        switch tab {
        case .main:
            return makeMain()
        case .uiKit:
            return makeUIKitPages()
        case .flows:
            return makeFlows(title: StringsConfig.flowsTabTitle, coordinators: Playbook.shared.flowCoordinators)
        case .settings:
            return PlaybookHostingController(title: StringsConfig.settingsTabTitle,
                                             rootView: SettingsScreen(settings: .shared))
        }
    }

}

// MARK: - Main

private extension PlaybookAssembly {

    func makeMain() -> UIViewController {
        MainController(
            model: MainScreenModel(chapters: Playbook.shared.chapters),
            onPageSelect: { [weak self] page, presetIndex in
                self?.showPage(page, presetIndex: presetIndex)
            },
            onChapterSelect: { [weak self] chapter in
                self?.showChapter(chapter)
            }
        )
    }

    func showChapter(_ chapter: ChapterModel) {
        let screen = ChapterScreen(chapter: chapter) { [weak self] page, presetIndex in
            self?.showPage(page, presetIndex: presetIndex)
        }
        navigator.push(PlaybookHostingController(title: chapter.name, rootView: screen))
    }

    func showPage(_ page: PlaybookPage, presetIndex: Int?) {
        navigator.push(PageController(page: page, initialPresetIndex: presetIndex))
    }

}

// MARK: - UIKit

private extension PlaybookAssembly {

    func makeUIKitPages() -> UIViewController {
        let items = Playbook.shared.uiKitPages.map { page in
            MenuItem(id: page.id, title: page.name, tags: page.tags) { [weak self] in
                self?.navigator.push(UIKitPageController(page: page))
            }
        }
        return PlaybookHostingController(title: StringsConfig.uiKitTabTitle, rootView: MenuListScreen(items: items))
    }

}

// MARK: - Flows

private extension PlaybookAssembly {

    func makeFlows(title: String, coordinators: [PlaybookFlowCoordinator]) -> UIViewController {
        let items = coordinators.map { coordinator in
            MenuItem(id: coordinator.id, title: coordinator.name) { [weak self] in
                self?.select(coordinator)
            }
        }
        return PlaybookHostingController(title: title, rootView: MenuListScreen(items: items))
    }

    func select(_ coordinator: PlaybookFlowCoordinator) {
        switch coordinator.type {
        case .coordinator(let startBlock):
            startBlock()
        case .node(let coordinators):
            navigator.push(makeFlows(title: coordinator.name, coordinators: coordinators))
        }
    }

}
