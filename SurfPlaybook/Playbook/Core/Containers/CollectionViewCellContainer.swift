//
//  CollectionViewCellContainer.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 23.01.2025.
//

import UIKit

typealias CollectionAdapter = UICollectionViewDelegate & UICollectionViewDataSource

public typealias PlaybookCollectionCell = UICollectionViewCell & PlaybookCellConfigurable

/// Реализация `PlaybookContainer`, для компонентов типа `UICollectionViewCell`.
public class CollectionViewCellContainer<Cell: PlaybookCollectionCell>: UIView, CollectionAdapter {

    // MARK: - Nested Types

    /// Typealias на замыкание, при определении которого
    /// вы должны сконфигурировать ячейку необходимыми данными
    public typealias CellConfigurator = (_ cell: Cell, _ tableView: UICollectionView) -> Void

    // MARK: - Private Properties

    private lazy var collectionView = PlaybookCollectionView(
        frame: .init(origin: .zero,
                     size: .init(width: width ?? UIScreen.main.bounds.width, height: containerHeight)),
        collectionViewLayout: makeCompositionalLayout()
    )

    private let configureCell: CellConfigurator
    private let itemSize: NSCollectionLayoutSize
    private let containerHeight: CGFloat
    /// Ширина контейнера, `nil` — по ширине холста экрана страницы
    private let width: CGFloat?
    private lazy var fillWidthBinding = FillWidthBinding(view: self)

    // MARK: - Initialization

    /// Создание контейнера для ячеек внутри плейбука.
    ///
    /// - Parameters:
    ///   - itemSize: Размер ячейки для `UICompositionalLayout`
    ///   - containerHeight: Высота всего контейнера.
    ///   Должна быть чуть больше ожидаемой высоты ячейки, чтобы не испортить снапшот.
    ///   - width: Ширина контейнера. При `nil` контейнер растягивается на ширину холста экрана страницы
    ///     (в том числе на симулируемую ширину), а для снимка превью — на ширину экрана.
    ///   - registerType: Тип регистрации ячейки  `CellRegisterType`
    ///   - configureCell: Замыкание, которое вызывается в методе `collectionView:cellForItemAt:`
    ///   , позволяет сконфигурировать контент ячейки.
    public init(itemSize: NSCollectionLayoutSize,
                containerHeight: CGFloat,
                width: CGFloat? = nil,
                registerType: CellRegisterType = .nib,
                configureCell: @escaping CellConfigurator) {
        self.containerHeight = containerHeight
        self.width = width
        self.itemSize = itemSize
        self.configureCell = configureCell
        super.init(frame: .zero)

        collectionView.backgroundColor = .clear
        collectionView.delegate = self
        collectionView.dataSource = self

        switch registerType {
        case .class:
            collectionView.register(Cell.self, forCellWithReuseIdentifier: Cell.identifier())
        case .nib:
            collectionView.registerNib(Cell.self, bundle: Cell.cellBundle() ?? Bundle.shared(for: Cell.self))
        }
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIView

    override public func didMoveToSuperview() {
        super.didMoveToSuperview()
        if width == nil {
            fillWidthBinding.update()
        }
    }

    // MARK: - UICollectionViewDataSource

    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 1
    }

    public func collectionView(_ collectionView: UICollectionView,
                               cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(Cell.self, indexPath: indexPath) else {
            return UICollectionViewCell()
        }
        configureCell(cell, collectionView)
        return cell
    }

}

// MARK: - PlaybookContainer

extension CollectionViewCellContainer: PlaybookContainer {

    public func loadView() -> UIView {
        translatesAutoresizingMaskIntoConstraints = false
        addSubview(collectionView)
        collectionView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor),
            collectionView.heightAnchor.constraint(equalToConstant: containerHeight),
            heightAnchor.constraint(greaterThanOrEqualToConstant: 1.0)
        ])
        if let width {
            widthAnchor.constraint(equalToConstant: width).isActive = true
        } else {
            fillWidthBinding.update()
        }

        return self
    }
}

// MARK: - UICollectionViewCompositionalLayoutDelegate

extension CollectionViewCellContainer: UICollectionViewCompositionalLayoutDelegate {

    public func sectionProvider(for section: Int) -> NSCollectionLayoutSection? {
        // Item
        let item = makeItem()

        // Для центрирования ячейки по центру
        item.edgeSpacing = NSCollectionLayoutEdgeSpacing(
            leading: .flexible(0),
            top: nil,
            trailing: .flexible(0),
            bottom: nil
        )

        // Main Group
        let nestedGroup = NSCollectionLayoutGroup.vertical(layoutSize: .init(widthDimension: .fractionalWidth(1),
                                                                             heightDimension: .fractionalHeight(1)),
                                                           subitems: [item])
        // Section
        let section = NSCollectionLayoutSection(group: nestedGroup)

        section.contentInsets = .init(top: 10, leading: 10, bottom: 10, trailing: 10)
        return section
    }

    func makeItem() -> NSCollectionLayoutItem {
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        return item
    }

}

/// Наследник `UICollectionView` для плейбука. Автоматически изменяет свой размер под contentSize.
private final class PlaybookCollectionView: UICollectionView {

    override var contentSize: CGSize {
        didSet {
            invalidateIntrinsicContentSize()
        }
    }

    override var intrinsicContentSize: CGSize {
        layoutIfNeeded()
        return CGSize(width: UIView.noIntrinsicMetric, height: contentSize.height)
    }

}
