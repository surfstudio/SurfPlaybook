//
//  ChapterViewController.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 20/05/2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

final class ChapterViewController: UIViewController {

    // MARK: - Constants

    private enum Constants {
        static let cellHeight: CGFloat = 209
        static let sectionInset: UIEdgeInsets = .init(top: 20, left: 8, bottom: 20, right: 8)
        static let lineSpacing: CGFloat = 8
    }

    // MARK: - IBOutlets

    @IBOutlet private weak var collectionView: UICollectionView!

    // MARK: - Properties

    var output: ChapterViewOutput?

    // MARK: - Private Properties

    private var adapter: ChapterAdapter?

    // MARK: - UIViewController

    override func viewDidLoad() {
        super.viewDidLoad()
        output?.viewLoaded()
    }

}

// MARK: - ChapterViewInput

extension ChapterViewController: ChapterViewInput {

    func setupInitialState(with chapter: ChapterModel) {
        configureAppearance(chapter: chapter)
        adapter?.update(with: chapter.pages)
    }

}

// MARK: - Appearance

private extension ChapterViewController {

    func configureAppearance(chapter: ChapterModel) {
        configureNavigationBar(title: chapter.name)
        configureCollectionView()
        configureAdapter()

        view.backgroundColor = Colors.Main.background
    }

    func configureNavigationBar(title: String) {
        navigationItem.title = title
    }

    func configureCollectionView() {
        collectionView.backgroundColor = Colors.Main.background
        collectionView.clipsToBounds = false
        collectionView.alwaysBounceVertical = true
    }

    func configureAdapter() {
        adapter = ChapterAdapter(collectionView: collectionView, layout: makeCollectionViewLayout())
        adapter?.onPageSelect = { [weak self] page, preset in
            self?.output?.showPage(page, preset: preset)
        }
    }

    func makeCollectionViewLayout() -> UICollectionViewLayout {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.itemSize = .init(width: appropriateCellWidth(), height: Constants.cellHeight)
        layout.sectionInset = Constants.sectionInset
        layout.minimumLineSpacing = Constants.lineSpacing
        layout.minimumInteritemSpacing = appropriateInterItemSpace()
        return layout
    }

    func appropriateCellWidth() -> CGFloat {
        let fixedSpaces = [
            appropriateInterItemSpace(),
            Constants.sectionInset.left,
            Constants.sectionInset.right
        ].reduce(0, +)
        let availableWidth = UIScreen.main.bounds.width - fixedSpaces
        return availableWidth / 2
    }

    func appropriateInterItemSpace() -> CGFloat {
        return UIScreen.main.bounds.width.truncatingRemainder(dividingBy: 2)
    }

}
