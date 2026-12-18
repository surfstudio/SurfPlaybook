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
    private let frameLayer = CAShapeLayer()

    // MARK: - Properties

    /// Показывать пунктирную рамку по краю холста — при симуляции ширины экрана
    var showsFrame = false {
        didSet {
            frameLayer.isHidden = !showsFrame
        }
    }

    // MARK: - UIViewController

    override func loadView() {
        let canvas = UIView()
        canvas.backgroundColor = .clear
        view = canvas
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        frameLayer.fillColor = nil
        frameLayer.lineWidth = 1
        frameLayer.lineDashPattern = [4, 4]
        frameLayer.isHidden = true
        // рамка поверх компонента, но не перехватывает касания: слой, а не view
        frameLayer.zPosition = 1
        view.layer.addSublayer(frameLayer)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // рамка рисуется чуть снаружи холста, чтобы не перекрывать край компонента
        frameLayer.frame = view.bounds
        frameLayer.path = UIBezierPath(rect: view.bounds.insetBy(dx: -1, dy: -1)).cgPath
        frameLayer.strokeColor = Colors.Main.active.resolvedColor(with: traitCollection).cgColor
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        // цвет слоя не обновляется сам при смене темы
        frameLayer.strokeColor = Colors.Main.active.resolvedColor(with: traitCollection).cgColor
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

    /// Размер компонента на холсте
    var contentSize: CGSize {
        contentView?.bounds.size ?? .zero
    }

    /// Находится ли касание внутри компонента
    func containsContent(_ view: UIView?) -> Bool {
        guard let contentView, let view else {
            return false
        }
        return view.isDescendant(of: contentView)
    }

}

// MARK: - Content size category override

extension UIViewController {

    /// Переопределяет размер шрифта для дочернего контроллера, `nil` — снимает переопределение
    func overrideContentSizeCategory(_ category: UIContentSizeCategory?, forChild child: UIViewController) {
        if #available(iOS 17.0, *) {
            if let category {
                child.traitOverrides.preferredContentSizeCategory = category
            } else {
                child.traitOverrides.remove(UITraitPreferredContentSizeCategory.self)
            }
        } else {
            setOverrideTraitCollection(category.map { UITraitCollection(preferredContentSizeCategory: $0) },
                                       forChild: child)
        }
    }

}

// MARK: - UIContentSizeCategory

extension UIContentSizeCategory {

    /// Короткое название для панели и пометок: XS…XXXL, AX1…AX5
    var playbookShortTitle: String {
        switch self {
        case .extraSmall: return "XS"
        case .small: return "S"
        case .medium: return "M"
        case .large: return "L"
        case .extraLarge: return "XL"
        case .extraExtraLarge: return "XXL"
        case .extraExtraExtraLarge: return "XXXL"
        case .accessibilityMedium: return "AX1"
        case .accessibilityLarge: return "AX2"
        case .accessibilityExtraLarge: return "AX3"
        case .accessibilityExtraExtraLarge: return "AX4"
        case .accessibilityExtraExtraExtraLarge: return "AX5"
        default: return rawValue
        }
    }

    /// Трейты `base` с подменённым размером шрифта, `nil` — без подмены
    static func traits(_ base: UITraitCollection, with category: UIContentSizeCategory?) -> UITraitCollection {
        guard let category else {
            return base
        }
        return UITraitCollection(traitsFrom: [base, UITraitCollection(preferredContentSizeCategory: category)])
    }

}
