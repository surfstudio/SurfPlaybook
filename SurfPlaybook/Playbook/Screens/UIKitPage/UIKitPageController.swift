//
//  UIKitPageController.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import UIKit

/// Экран `PlaybookUIKitPage`: таблица, которую заполняет `viewModel` страницы
final class UIKitPageController: UIViewController, PlaybookOwnScreen {

    // MARK: - Private Properties

    private let page: PlaybookUIKitPage
    /// Держим view model, пока жив экран: она может быть делегатом/источником данных таблицы
    private let viewModel: UIKitPageViewModel
    private let tableView = UITableView(frame: .zero, style: .plain)

    // MARK: - Initialization

    init(page: PlaybookUIKitPage) {
        self.page = page
        self.viewModel = page.viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = page.name
        addRightBarButton(themeToggleBarItem)
        view.backgroundColor = Colors.Main.background

        tableView.apply(style: .default)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        viewModel.setup(with: tableView)
    }

}
