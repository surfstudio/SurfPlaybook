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

        enum PresetsBadge {
            static let height: CGFloat = 20
            static let inset: CGFloat = 8
            static let horizontalPadding: CGFloat = 6
        }
    }

    // MARK: - IBOutlets

    @IBOutlet private weak var containerView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var snapshotImageView: UIImageView!

    // MARK: - Subviews

    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()

    private let presetsBadgeView: UIView = {
        let view = UIView()
        view.backgroundColor = Colors.Main.active
        view.clipsToBounds = true
        view.layer.cornerRadius = Constants.PresetsBadge.height / 2
        view.layer.cornerCurve = .continuous
        view.isUserInteractionEnabled = false
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let presetsCountLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 11, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Private Properties

    private var model: PageModel?

    // MARK: - UICollectionViewCell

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
        presetsBadgeView.isHidden = true
        presetsCountLabel.text = nil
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

    // MARK: - Properties

    var contextMenuTargetedPreview: UITargetedPreview {
        let parameters = UIPreviewParameters()
        parameters.backgroundColor = .clear
        parameters.visiblePath = UIBezierPath(
            roundedRect: containerView.bounds,
            cornerRadius: Constants.cornerRadius
        )
        return UITargetedPreview(view: containerView, parameters: parameters)
    }

    // MARK: - Methods

    static func makePresetsContextMenu(
        for page: PageModel,
        onPresetSelect: @escaping (PageModel, StringRepresentable) -> Void
    ) -> UIContextMenuConfiguration? {
        guard page.playbookPage.presets.count > 1 else {
            return nil
        }
        return UIContextMenuConfiguration(
            identifier: nil,
            previewProvider: nil,
            actionProvider: { _ in
                let actions = page.playbookPage.presets.map { item in
                    UIAction(title: item.preset.title) { _ in
                        onPresetSelect(page, item.preset)
                    }
                }
                return UIMenu(title: page.name, children: actions)
            }
        )
    }

    func configure(with model: PageModel) {
        titleLabel.text = model.name
        titleLabel.apply(style: .textRegular14Black)

        let presetsCount = model.playbookPage.presets.count
        presetsBadgeView.isHidden = presetsCount <= 1
        presetsCountLabel.text = presetsCount > 1 ? "\(presetsCount)" : nil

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

        configureLoadingIndicator()
        configurePresetsBadge()
        configureShadow()
    }

    func configureLoadingIndicator() {
        snapshotImageView.addSubview(loadingIndicator)
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: snapshotImageView.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: snapshotImageView.centerYAnchor)
        ])
    }

    func configurePresetsBadge() {
        containerView.addSubview(presetsBadgeView)
        presetsBadgeView.addSubview(presetsCountLabel)

        NSLayoutConstraint.activate([
            presetsBadgeView.topAnchor.constraint(
                equalTo: containerView.topAnchor,
                constant: Constants.PresetsBadge.inset
            ),
            presetsBadgeView.trailingAnchor.constraint(
                equalTo: containerView.trailingAnchor,
                constant: -Constants.PresetsBadge.inset
            ),
            presetsBadgeView.heightAnchor.constraint(equalToConstant: Constants.PresetsBadge.height),
            presetsBadgeView.widthAnchor.constraint(greaterThanOrEqualToConstant: Constants.PresetsBadge.height),
            presetsCountLabel.leadingAnchor.constraint(
                equalTo: presetsBadgeView.leadingAnchor,
                constant: Constants.PresetsBadge.horizontalPadding
            ),
            presetsCountLabel.trailingAnchor.constraint(
                equalTo: presetsBadgeView.trailingAnchor,
                constant: -Constants.PresetsBadge.horizontalPadding
            ),
            presetsCountLabel.centerYAnchor.constraint(equalTo: presetsBadgeView.centerYAnchor)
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
