//
//  SUIViewContainer.swift
//  Pods
//
//  Created by Nikita Korobeinikov on 23.01.2025.
//

import UIKit
import SwiftUI

/// Реализация `PlaybookContainer`, для компонентов типа `SwiftUI.View`.
///
/// `UIHostingController` создаётся при `loadView()`, а встраивается
/// в родительский контроллер автоматически, когда контейнер попадает в окно
/// (родитель ищется по responder chain). При уходе из окна hosting-контроллер
/// отсоединяется от родителя, поэтому передавать `parent` не требуется.
public class SUIViewContainer<View: SwiftUI.View>: UIView {

    // MARK: - Private Properties

    private weak var explicitParent: UIViewController?
    private var hostingController: UIHostingController<View>?

    private let viewFactory: () -> View
    private let width: CGFloat?
    private let height: CGFloat?

    // MARK: - Initialization

    /// Создание контейнера для  SwiftUI.View внутри плейбука.
    ///
    /// - Parameters:
    ///   - width: Предполагаемая ширины view,
    ///     при передаче nil - view будет растягиваться под размер собственного контента.
    ///   - height: Предполагаемая высота view,
    ///     при передаче nil - view будет растягиваться под размер собственного контента.
    ///   - viewFactory: замыкание для создания `View`, который требуется поместить в контейнер
    public init(width: CGFloat? = nil,
                height: CGFloat? = nil,
                @ViewBuilder _ viewFactory: @escaping () -> View) {
        self.viewFactory = viewFactory
        self.width = width
        self.height = height
        super.init(frame: .zero)
        backgroundColor = .clear
    }

    /// Создание контейнера для  SwiftUI.View внутри плейбука.
    ///
    /// - Parameters:
    ///   - parent: Контроллер, в который будет встроен `UIHostingController`.
    ///     Необязателен: при `nil` родитель будет найден автоматически,
    ///     когда контейнер попадёт в иерархию view.
    ///   - width: Предполагаемая ширины view,
    ///     при передаче nil - view будет растягиваться под размер собственного контента.
    ///   - height: Предполагаемая высота view,
    ///     при передаче nil - view будет растягиваться под размер собственного контента.
    ///   - viewFactory: замыкание для создания `View`, который требуется поместить в контейнер
    public convenience init(parent: UIViewController?,
                            width: CGFloat? = nil,
                            height: CGFloat? = nil,
                            @ViewBuilder _ viewFactory: @escaping () -> View) {
        self.init(width: width, height: height, viewFactory)
        self.explicitParent = parent
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIView

    public override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            detachHostingController()
        } else {
            attachHostingController()
        }
    }

}

// MARK: - PlaybookContainer

extension SUIViewContainer: PlaybookContainer {

    public func loadView() -> UIView {
        guard hostingController == nil else {
            return self
        }

        let hostingController = UIHostingController(rootView: viewFactory())
        hostingController.sizingOptions = [.intrinsicContentSize]
        self.hostingController = hostingController

        let contentView: UIView = hostingController.view
        contentView.backgroundColor = .clear

        translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false

        addSubview(contentView)

        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: topAnchor),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])

        if let width = width {
            NSLayoutConstraint.activate([
                contentView.widthAnchor.constraint(equalToConstant: width)
            ])
        }

        if let height = height {
            NSLayoutConstraint.activate([
                contentView.heightAnchor.constraint(equalToConstant: height)
            ])
        }

        // контейнер может быть уже в окне, если loadView вызван повторно после добавления
        if window != nil {
            attachHostingController()
        }

        return self
    }

    public func makeSnapshot(with completion: @escaping (UIImage?) -> Void) {
        DispatchQueue.main.async { [completion] in
            completion(self.makeSnapshot())
        }
    }

    public func makeSnapshot() -> UIImage? {
        let renderer = ImageRenderer(content: viewFactory().padding(12))
        let displayScale = UIApplication.firstKeyWindow?.screen.scale ?? UITraitCollection.current.displayScale
        renderer.scale = displayScale > 0 ? displayScale : 1.0
        return renderer.uiImage
    }

}

// MARK: - Private Methods

private extension SUIViewContainer {

    func attachHostingController() {
        guard
            let hostingController = hostingController,
            hostingController.parent == nil,
            let parent = explicitParent ?? nearestViewController()
        else {
            return
        }
        parent.addChild(hostingController)
        hostingController.didMove(toParent: parent)
    }

    func detachHostingController() {
        guard let hostingController = hostingController, hostingController.parent != nil else {
            return
        }
        hostingController.willMove(toParent: nil)
        hostingController.removeFromParent()
    }

    /// Ближайший контроллер по responder chain, начиная с superview
    /// (сам hosting-контроллер, будучи next responder для своего view, исключается).
    func nearestViewController() -> UIViewController? {
        var responder: UIResponder? = superview
        while let current = responder {
            if let controller = current as? UIViewController {
                return controller
            }
            responder = current.next
        }
        return nil
    }

}
