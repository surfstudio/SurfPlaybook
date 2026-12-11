//
//  MainAdapter.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 19.04.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

final class MainAdapter: NSObject {

    // MARK: - Private Properties

    private weak var tableView: UITableView?
    private var models: [ChapterModel] = []
    private var contentOffsets: [String: CGPoint] = [:]

    // MARK: - Properties

    var onPageSelect: ((_ page: PageModel, _ preset: StringRepresentable?) -> Void)?
    var onChapterSelect: Closure<ChapterModel>?

    // MARK: - Initialization

    init(tableView: UITableView) {
        self.tableView = tableView
        super.init()

        tableView.registerNib(ChapterTableViewCell.self)
        tableView.dataSource = self
    }

    // MARK: - Methods

    func fill(with models: [ChapterModel]) {
        self.models = models
        tableView?.reloadData()
    }

}

// MARK: - UITableViewDataSource

extension MainAdapter: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return models.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard
            let model = models[safe: indexPath.row],
            let cell = tableView.dequeueReusableCell(ChapterTableViewCell.self, indexPath: indexPath)
        else {
            return UITableViewCell()
        }
        let savedOffset = contentOffsets[model.name] ?? .zero
        cell.configure(with: model, contentOffset: savedOffset)
        cell.onPageSelect = { [weak self] page, preset in
            self?.onPageSelect?(page, preset)
        }
        cell.onChapterSelect = { [weak self] in
            self?.onChapterSelect?(model)
        }
        cell.onScrollOffsetChange = { [weak self] offset in
            self?.contentOffsets[model.name] = offset
        }
        return cell
    }

}
