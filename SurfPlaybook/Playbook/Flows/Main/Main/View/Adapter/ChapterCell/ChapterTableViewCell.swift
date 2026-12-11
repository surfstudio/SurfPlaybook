//
//  ChapterTableViewCell.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 19.04.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

final class ChapterTableViewCell: UITableViewCell {

    // MARK: - Constants

    private enum Constants {
        static let itemSize: CGSize = .init(width: 168, height: 209)
        static let sectionInset: UIEdgeInsets = .init(top: 0, left: 8, bottom: 0, right: 8)
        static let interItemSpace: CGFloat = 0
    }

    // MARK: - IBOutlets

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var showChapterButton: CommonButton!
    @IBOutlet private weak var collectionView: UICollectionView!

    // MARK: - Properties

    var onPageSelect: ((_ page: PageModel, _ preset: StringRepresentable?) -> Void)?
    var onChapterSelect: EmptyClosure?
    var onScrollOffsetChange: Closure<CGPoint>?

    // MARK: - Private Properties

    private var pages: [PageModel] = []
    private var isRestoringContentOffset = false

    // MARK: - UITableViewCell

    override func awakeFromNib() {
        super.awakeFromNib()
        configureAppearance()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onPageSelect = nil
        onChapterSelect = nil
        onScrollOffsetChange = nil
    }

    // MARK: - Methods

    func configure(with model: ChapterModel, contentOffset: CGPoint = .zero) {
        titleLabel.text = model.name
        titleLabel.apply(style: .displayHeavy24Black)
        pages = model.pages

        // Флаг, чтобы программная установка offset не триггерила scrollViewDidScroll(_:)
        isRestoringContentOffset = true
        defer {
            isRestoringContentOffset = false
        }

        collectionView.reloadData()
        collectionView.layoutIfNeeded()

        let maxOffsetX = max(0, collectionView.contentSize.width - collectionView.bounds.width)
        let clampedX = min(max(0, contentOffset.x), maxOffsetX)
        collectionView.setContentOffset(CGPoint(x: clampedX, y: 0), animated: false)
    }

}

// MARK: - Private Methods

private extension ChapterTableViewCell {

    func configureAppearance() {
        selectionStyle = .none
        contentView.backgroundColor = Colors.Main.background
        ocnfigureButton()
        configureCollectionView()
        configureCollectionViewLayout()
    }

    func ocnfigureButton() {
        let arrowImage = Resources.Assets.Icons.rightArrow.image.mask(with: Colors.Text.active)
        showChapterButton.semanticContentAttribute = .forceRightToLeft
        showChapterButton.setTitle(StringsConfig.showAllTitle, for: .normal)
        showChapterButton.setImage(arrowImage, for: .normal)
        showChapterButton.setImage(arrowImage.mask(with: 0.5), for: .highlighted)
        showChapterButton.apply(style: .textActive)
        showChapterButton.imageEdgeInsets = .init(top: 2, left: 0, bottom: 0, right: 0)
    }

    func configureCollectionView() {
        collectionView.backgroundColor = Colors.Main.background
        collectionView.decelerationRate = .fast
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.registerNib(PageCollectionViewCell.self)
        collectionView.clipsToBounds = false
        collectionView.alwaysBounceHorizontal = true
    }

    func configureCollectionViewLayout() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = Constants.itemSize
        layout.sectionInset = Constants.sectionInset
        layout.minimumLineSpacing = Constants.interItemSpace
        layout.minimumInteritemSpacing = 0
        collectionView?.setCollectionViewLayout(layout, animated: false)
    }

}

// MARK: - UICollectionViewDataSource

extension ChapterTableViewCell: UICollectionViewDataSource {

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

extension ChapterTableViewCell: UICollectionViewDelegate {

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
        guard let indexPath = indexPaths.first, let page = pages[safe: indexPath.row] else {
            return nil
        }
        return PageCollectionViewCell.makePresetsContextMenu(for: page) { [weak self] page, preset in
            self?.onPageSelect?(page, preset)
        }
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

// MARK: - Actions

private extension ChapterTableViewCell {

    @IBAction func openChapter(_ sender: Any) {
        onChapterSelect?()
    }

}
