//
//  MainController.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import Combine
import SwiftUI

/// Хостинг главного экрана: кнопка поиска в навбаре, на время поиска навбар скрывается
final class MainController: PlaybookHostingController<MainScreen> {

    // MARK: - PlaybookOwnScreen

    override var managesNavigationBarVisibility: Bool {
        true
    }

    // MARK: - Private Properties

    private let model: MainScreenModel
    private var searchSubscription: AnyCancellable?

    // MARK: - Initialization

    init(model: MainScreenModel,
         onPageSelect: @escaping (_ page: PlaybookPage, _ presetIndex: Int?) -> Void,
         onChapterSelect: @escaping (ChapterModel) -> Void) {
        self.model = model
        super.init(title: StringsConfig.mainTabTitle,
                   rootView: MainScreen(model: model,
                                        onPageSelect: onPageSelect,
                                        onChapterSelect: onChapterSelect))
    }

    @available(*, unavailable)
    @MainActor required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController

    override func viewDidLoad() {
        super.viewDidLoad()
        addRightBarButton(.init(style: .search, selector: #selector(startSearch)))
        searchSubscription = model.$isSearching
            .removeDuplicates()
            .sink { [weak self] isSearching in
                self?.navigationController?.setNavigationBarHidden(isSearching, animated: true)
            }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(model.isSearching, animated: animated)
    }

}

// MARK: - Actions

private extension MainController {

    @objc
    func startSearch() {
        model.startSearch()
    }

}
