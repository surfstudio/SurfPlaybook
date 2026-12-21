//
//  ViewContainer.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 27.04.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import UIKit

/// Способ определения размера компонента внутри `ViewContainer`.
public enum PlaybookSizing: Equatable {
    /// Размер определяется собственным контентом компонента (intrinsic content size / констрейнты)
    case intrinsic
    /// Фиксированный размер. `nil` по оси означает размер по контенту.
    case fixed(width: CGFloat?, height: CGFloat?)
    /// Компонент растягивается на всю ширину экрана страницы (по safe area).
    /// Высота - по контенту либо фиксированная.
    case fillWidth(height: CGFloat? = nil)
}

/// Реализация `PlaybookContainer`, для компонентов типа `UIView`.
public class ViewContainer<View: UIView>: UIView {

    // MARK: - Private Properties

    private let view: View
    private let sizing: PlaybookSizing
    private let insets: UIEdgeInsets

    /// Ширина для `.fillWidth`, когда контейнер ещё не добавлен в иерархию (например, при снимке)
    private lazy var fallbackWidthConstraint = widthAnchor.constraint(equalToConstant: UIScreen.main.bounds.width)
    private var superviewWidthConstraint: NSLayoutConstraint?

    // MARK: - Initialization

    /// Создание контейнера для обычных UIView внутри плейбука.
    ///
    /// - Parameters:
    ///   - view: экземпляр UIView или его наследник, который требуется поместить в контейнер
    ///   - sizing: способ определения размера компонента, по умолчанию `.intrinsic`
    ///   - insets: отступы компонента от краёв контейнера
    ///   - backgroundColor: цвет фона контейнера,
    ///     по умолчанию - основной цвет фона плейбука `ColorsConfig.Main.background`
    public init(_ view: View,
                sizing: PlaybookSizing = .intrinsic,
                insets: UIEdgeInsets = .zero,
                backgroundColor: UIColor? = ColorsConfig.Main.background) {
        self.view = view
        self.sizing = sizing
        self.insets = insets
        super.init(frame: .zero)
        self.backgroundColor = backgroundColor
    }

    /// Создание контейнера для обычных UIView внутри плейбука.
    ///
    /// - Parameters:
    ///   - view: экземпляр UIView или его наследник, который требуется поместить в контейнер
    ///   - width: Предполагаемая ширины view,
    ///     при передаче nil - view будет растягиваться под размер собственного контента.
    ///   - height: Предполагаемая высота view,
    ///     при передаче nil - view будет растягиваться под размер собственного контента.
    public convenience init(_ view: View, width: CGFloat?, height: CGFloat?) {
        let sizing: PlaybookSizing = width == nil && height == nil
            ? .intrinsic
            : .fixed(width: width, height: height)
        self.init(view, sizing: sizing)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIView

    public override func didMoveToSuperview() {
        super.didMoveToSuperview()
        guard case .fillWidth = sizing else {
            return
        }
        superviewWidthConstraint?.isActive = false
        superviewWidthConstraint = nil
        guard let superview = superview else {
            fallbackWidthConstraint.isActive = true
            return
        }
        fallbackWidthConstraint.isActive = false
        let constraint = widthAnchor.constraint(equalTo: superview.safeAreaLayoutGuide.widthAnchor)
        constraint.isActive = true
        superviewWidthConstraint = constraint
    }

}

// MARK: - PlaybookContainer

extension ViewContainer: PlaybookContainer {

    public func loadView() -> UIView {
        guard view.superview !== self else {
            return self
        }

        translatesAutoresizingMaskIntoConstraints = false
        view.translatesAutoresizingMaskIntoConstraints = false

        addSubview(view)

        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: topAnchor, constant: insets.top),
            view.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -insets.bottom),
            view.leadingAnchor.constraint(equalTo: leadingAnchor, constant: insets.left),
            view.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -insets.right)
        ])

        switch sizing {
        case .intrinsic:
            break
        case let .fixed(width, height):
            activateSize(width: width, height: height)
        case let .fillWidth(height):
            activateSize(width: nil, height: height)
            if superview == nil {
                fallbackWidthConstraint.isActive = true
            }
        }

        return self
    }

}

// MARK: - Private Methods

private extension ViewContainer {

    func activateSize(width: CGFloat?, height: CGFloat?) {
        if let width = width {
            view.widthAnchor.constraint(equalToConstant: width).isActive = true
        }
        if let height = height {
            view.heightAnchor.constraint(equalToConstant: height).isActive = true
        }
    }

}
