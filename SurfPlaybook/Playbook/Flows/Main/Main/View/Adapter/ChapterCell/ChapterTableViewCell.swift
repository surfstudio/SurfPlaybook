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

    private var adapter: ChapterAdapter?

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
        adapter?.update(with: model.pages, contentOffset: contentOffset)
    }

}

// MARK: - Private Methods

private extension ChapterTableViewCell {

    func configureAppearance() {
        selectionStyle = .none
        contentView.backgroundColor = Colors.Main.background
        ocnfigureButton()
        configureCollectionView()
        configureAdapter()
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
        collectionView.clipsToBounds = false
        collectionView.alwaysBounceHorizontal = true
    }

    func configureAdapter() {
        adapter = ChapterAdapter(collectionView: collectionView, layout: makeCollectionViewLayout())
        adapter?.onPageSelect = { [weak self] page, preset in
            self?.onPageSelect?(page, preset)
        }
        adapter?.onScrollOffsetChange = { [weak self] offset in
            self?.onScrollOffsetChange?(offset)
        }
    }

    func makeCollectionViewLayout() -> UICollectionViewLayout {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = Constants.itemSize
        layout.sectionInset = Constants.sectionInset
        layout.minimumLineSpacing = Constants.interItemSpace
        layout.minimumInteritemSpacing = 0
        return layout
    }

}

// MARK: - Actions

private extension ChapterTableViewCell {

    @IBAction func openChapter(_ sender: Any) {
        onChapterSelect?()
    }

}
