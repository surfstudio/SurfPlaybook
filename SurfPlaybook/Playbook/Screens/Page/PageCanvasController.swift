//
//  PageCanvasController.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 15.12.2026.
//

import UIKit

/// Холст экрана страницы: дочерний контроллер, во `view` которого встраивается компонент.
///
/// Отдельный контроллер нужен, чтобы переопределять трейты (Dynamic Type) только для компонента,
/// не затрагивая навбар и элементы управления экрана. `SUIViewContainer` находит его как ближайший
/// контроллер по responder chain, поэтому SwiftUI-компоненты тоже получают переопределённые трейты.
final class PageCanvasController: UIViewController {

    // MARK: - Private Properties

    private var contentView: UIView?

    // MARK: - UIViewController

    override func loadView() {
        let canvas = UIView()
        canvas.backgroundColor = .clear
        view = canvas
    }

    // MARK: - Methods

    /// Заменяет компонент на холсте.
    ///
    /// Компонент центрируется по горизонтали и не выходит за края холста: если ширина компонента
    /// жёстко задана и больше холста, холст расширяется (его целевая ширина имеет приоритет ниже required).
    func setContent(_ newContentView: UIView) {
        contentView?.removeFromSuperview()
        contentView = newContentView
        newContentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(newContentView)

        // ширину для `.fillWidth` задаёт сам `ViewContainer` по safeArea супервью — то есть по холсту
        NSLayoutConstraint.activate([
            newContentView.topAnchor.constraint(equalTo: view.topAnchor),
            newContentView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            newContentView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            newContentView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor)
        ])
    }

    /// Находится ли касание внутри компонента
    func containsContent(_ view: UIView?) -> Bool {
        guard let contentView, let view else {
            return false
        }
        return view.isDescendant(of: contentView)
    }

}
