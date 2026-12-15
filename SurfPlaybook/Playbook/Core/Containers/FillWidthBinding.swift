//
//  FillWidthBinding.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 15.12.2026.
//

import UIKit

/// Привязывает ширину контейнера к ширине супервью (по safe area),
/// а пока контейнер вне иерархии (например, при снимке превью) — к ширине экрана.
///
/// На экране страницы супервью — холст, поэтому контейнер следует за симулируемой шириной.
/// `update()` нужно вызывать из `didMoveToSuperview()` и при первичной настройке контейнера.
final class FillWidthBinding {

    // MARK: - Private Properties

    private unowned let view: UIView
    private lazy var fallbackConstraint = view.widthAnchor.constraint(equalToConstant: UIScreen.main.bounds.width)
    private var superviewConstraint: NSLayoutConstraint?

    // MARK: - Initialization

    init(view: UIView) {
        self.view = view
    }

    // MARK: - Methods

    func update() {
        superviewConstraint?.isActive = false
        superviewConstraint = nil
        guard let superview = view.superview else {
            fallbackConstraint.isActive = true
            return
        }
        fallbackConstraint.isActive = false
        let constraint = view.widthAnchor.constraint(equalTo: superview.safeAreaLayoutGuide.widthAnchor)
        constraint.isActive = true
        superviewConstraint = constraint
    }

}
