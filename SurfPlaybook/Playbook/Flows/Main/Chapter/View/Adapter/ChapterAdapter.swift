//
//  ChapterAdapter.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 27.05.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

final class ChapterAdapter: NSObject {

    // MARK: - Properties

    var onPageSelect: ((_ page: PageModel, _ preset: StringRepresentable?) -> Void)?
    var onScrollOffsetChange: Closure<CGPoint>?

    // MARK: - Private Properties

    private weak var collectionView: UICollectionView?
    private var pages: [PageModel] = []
    private var isRestoringContentOffset = false

    // MARK: - Initialization

    init(collectionView: UICollectionView, layout: UICollectionViewLayout) {
        super.init()

        self.collectionView = collectionView
        configureCollectionView(with: layout)
    }

    // MARK: - Methods

    func update(with pages: [PageModel], contentOffset: CGPoint? = nil) {
        self.pages = pages

        guard let contentOffset, let collectionView else {
            collectionView?.reloadData()
            return
        }

        // Флаг, чтобы программная установка offset не триггерила scrollViewDidScroll(_:)
        isRestoringContentOffset = true
        defer {
            isRestoringContentOffset = false
        }

        collectionView.reloadData()
        collectionView.layoutIfNeeded()

        let maxOffsetX = max(0, collectionView.contentSize.width - collectionView.bounds.width)
        let maxOffsetY = max(0, collectionView.contentSize.height - collectionView.bounds.height)
        let clampedOffset = CGPoint(
            x: min(max(0, contentOffset.x), maxOffsetX),
            y: min(max(0, contentOffset.y), maxOffsetY)
        )
        collectionView.setContentOffset(clampedOffset, animated: false)
    }

}

// MARK: - Configuration

private extension ChapterAdapter {

    func configureCollectionView(with layout: UICollectionViewLayout) {
        collectionView?.delegate = self
        collectionView?.dataSource = self
        collectionView?.registerNib(PageCollectionViewCell.self)
        collectionView?.setCollectionViewLayout(layout, animated: false)
    }

}

// MARK: - UICollectionViewDataSource

extension ChapterAdapter: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return pages.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(PageCollectionViewCell.self, indexPath: indexPath) else {
            return UICollectionViewCell()
        }
        let page = pages[indexPath.row]
        cell.configure(with: page)
        return cell
    }

}

// MARK: - UICollectionViewDelegate

extension ChapterAdapter: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {
        onPageSelect?(pages[indexPath.row], nil)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard !isRestoringContentOffset else {
            return
        }
        onScrollOffsetChange?(scrollView.contentOffset)
    }

    func collectionView(_ collectionView: UICollectionView,
                        contextMenuConfigurationForItemsAt indexPaths: [IndexPath],
                        point: CGPoint) -> UIContextMenuConfiguration? {
        guard
            let indexPath = indexPaths.first,
            let page = pages[safe: indexPath.row],
            page.playbookPage.presets.count > 1
        else {
            return nil
        }
        return UIContextMenuConfiguration(
            identifier: nil,
            previewProvider: nil,
            actionProvider: { [weak self] _ in
                let actions = page.playbookPage.presets.map { item in
                    UIAction(title: item.preset.title) { _ in
                        self?.onPageSelect?(page, item.preset)
                    }
                }
                return UIMenu(title: page.name, children: actions)
            }
        )
    }

    func collectionView(_ collectionView: UICollectionView,
                        contextMenuConfiguration configuration: UIContextMenuConfiguration,
                        highlightPreviewForItemAt indexPath: IndexPath) -> UITargetedPreview? {
        guard let cell = collectionView.cellForItem(at: indexPath) as? PageCollectionViewCell else {
            return nil
        }
        return cell.contextMenuTargetedPreview
    }

}
