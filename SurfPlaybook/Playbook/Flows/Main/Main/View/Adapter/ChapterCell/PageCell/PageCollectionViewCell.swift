//
//  PageCollectionViewCell.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 19.04.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

final class PageCollectionViewCell: UICollectionViewCell {

    // MARK: - Constants

    private enum Constants {
        static let cornerRadius: CGFloat = 12
    }

    // MARK: - IBOutlets

    @IBOutlet private weak var containerView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var snapshotImageView: UIImageView!
    @IBOutlet private weak var includePresetsImageView: UIImageView!

    // MARK: - Private Properties

    private var model: PageModel?
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()

    // MARK: - UICollectionView

    override func awakeFromNib() {
        super.awakeFromNib()
        configureAppearance()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        NotificationCenter.default.removeObserver(self)
        model = nil
        loadingIndicator.stopAnimating()
        snapshotImageView.image = nil
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        containerView.layer.shadowPath = UIBezierPath(
            roundedRect: containerView.bounds,
            cornerRadius: Constants.cornerRadius
        ).cgPath
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: AnimationTime.tiny, delay: 0, options: .allowUserInteraction) {
                if self.isHighlighted {
                    self.contentView.alpha = 0.5
                    self.contentView.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
                } else {
                    self.contentView.alpha = 1
                    self.contentView.transform = CGAffineTransform.identity
                }
            }
        }
    }

    // MARK: - Methods

    func configure(with model: PageModel) {
        titleLabel.text = model.name
        titleLabel.apply(style: .textRegular14Black)
        includePresetsImageView.isHidden = model.playbookPage.presets.count <= 1

        self.model = model

        NotificationCenter.default.removeObserver(self)

        if PlaybookSnapshotsCache.shared.contains(page: model.playbookPage) {
            loadingIndicator.stopAnimating()
            setImage(PlaybookSnapshotsCache.shared.get(page: model.playbookPage))
        } else {
            setImage(nil)
            loadingIndicator.startAnimating()
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(tryUpdateImage),
                name: PlaybookSnapshotsCache.didUpdateNotification,
                object: nil
            )
            PlaybookSnapshotsCache.shared.add(page: model.playbookPage)
        }
    }

}

// MARK: - Private Methods

private extension PageCollectionViewCell {

    func configureAppearance() {
        contentView.clipsToBounds = false
        contentView.backgroundColor = Colors.Main.background
        clipsToBounds = false
        backgroundColor = .clear

        snapshotImageView.contentMode = .scaleAspectFit
        containerView.layer.cornerRadius = Constants.cornerRadius
        containerView.backgroundColor = Colors.Main.background

        includePresetsImageView.contentMode = .scaleAspectFit
        includePresetsImageView.image = Resources.Assets.Icons.fire.image

        configureLoadingIndicator()
        configureShadow()
    }

    func configureLoadingIndicator() {
        snapshotImageView.addSubview(loadingIndicator)
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: snapshotImageView.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: snapshotImageView.centerYAnchor)
        ])
    }

    func configureShadow() {
        containerView.layer.shadowColor = Colors.Main.shadow.cgColor
        containerView.layer.shadowRadius = 4
        containerView.layer.shadowOpacity = 1
        containerView.layer.shadowOffset = .init(width: 0, height: 2)
    }

    func setImage(_ image: UIImage?) {
        guard let image else {
            snapshotImageView.image = nil
            return
        }

        if
            image.size.width > snapshotImageView.bounds.size.width
                || image.size.height > snapshotImageView.bounds.size.height {
            snapshotImageView.contentMode = .scaleAspectFit
        } else {
            snapshotImageView.contentMode = .center
        }
        snapshotImageView.image = image
    }

    @objc
    func tryUpdateImage() {
        guard
            let page = model?.playbookPage,
            PlaybookSnapshotsCache.shared.contains(page: page)
        else {
            return
        }
        loadingIndicator.stopAnimating()
        setImage(PlaybookSnapshotsCache.shared.get(page: page))
        NotificationCenter.default.removeObserver(self)
    }

}
