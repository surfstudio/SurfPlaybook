//
//  DynamicTypeProbe.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 15.12.2026.
//

import UIKit

/// Проверяет, меняется ли размер компонента вместе с Dynamic Type.
///
/// Создаёт по свежему экземпляру компонента для каждой из двух категорий
/// (`Playbook.dynamicTypeCheckRange`, по умолчанию L и AX3) в невидимом холсте за правым краем экрана
/// и сравнивает их размеры. Каждый экземпляр создаётся уже под своей категорией — переопределены и трейты
/// холста, и `UITraitCollection.current`, — поэтому учитываются и шрифты, которые реагируют на смену трейтов,
/// и шрифты, которые читаются один раз при создании компонента.
/// Холст — дочерний контроллер в окне, поэтому трейты доходят и до `UIHostingController`.
///
/// Размер не меняется и у компонентов без текста (иконки, индикаторы), и у компонентов
/// с фиксированным размером — результат информационный, а не ошибка.
final class DynamicTypeProbe {

    // MARK: - Constants

    private enum Constants {
        /// SwiftUI обновляет размер после встраивания не сразу
        static let settleDelay: TimeInterval = 0.15
        static let tolerance: CGFloat = 0.5
    }

    // MARK: - Private Properties

    private weak var host: UIViewController?
    private var canvas: PageCanvasController?
    /// Номер текущей проверки: результат устаревшей проверки отбрасывается
    private var generation = 0

    // MARK: - Initialization

    init(host: UIViewController) {
        self.host = host
    }

    deinit {
        let canvas = canvas
        DispatchQueue.main.async {
            Self.remove(canvas)
        }
    }

    // MARK: - Methods

    /// - Parameters:
    ///   - provider: конфигурация компонента (пресет)
    ///   - categories: меньшая и большая категории для сравнения
    ///   - width: ширина холста для измерения
    ///   - completion: `true` — размер меняется вместе с Dynamic Type
    func check(provider: @escaping PlaybookContainerProvider,
               categories: ClosedRange<UIContentSizeCategory>,
               width: CGFloat,
               completion: @escaping (Bool) -> Void) {
        cancel()
        generation += 1
        let current = generation

        measure(provider: provider,
                category: categories.lowerBound,
                width: width,
                generation: current) { [weak self] small in
            self?.measure(provider: provider,
                          category: categories.upperBound,
                          width: width,
                          generation: current) { large in
                let scales = abs(small.width - large.width) > Constants.tolerance
                    || abs(small.height - large.height) > Constants.tolerance
                completion(scales)
            }
        }
    }

    /// Отменяет текущую проверку и убирает невидимый холст
    func cancel() {
        generation += 1
        Self.remove(canvas)
        canvas = nil
    }

}

// MARK: - Private Methods

private extension DynamicTypeProbe {

    /// Создаёт экземпляр компонента под категорией, измеряет его и убирает
    func measure(provider: @escaping PlaybookContainerProvider,
                 category: UIContentSizeCategory,
                 width: CGFloat,
                 generation: Int,
                 completion: @escaping (CGSize) -> Void) {
        guard let host, host.isViewLoaded, self.generation == generation else {
            return
        }
        let canvas = makeCanvas(in: host, width: width)
        host.overrideContentSizeCategory(category, forChild: canvas)
        UIContentSizeCategory.traits(host.traitCollection, with: category).performAsCurrent {
            canvas.setContent(provider(canvas).loadView())
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + Constants.settleDelay) { [weak self] in
            guard let self, self.generation == generation, self.canvas === canvas else {
                return
            }
            canvas.view.superview?.layoutIfNeeded()
            let size = canvas.contentSize
            Self.remove(canvas)
            self.canvas = nil
            completion(size)
        }
    }

    func makeCanvas(in host: UIViewController, width: CGFloat) -> PageCanvasController {
        let canvas = PageCanvasController()
        host.addChild(canvas)
        let canvasView: UIView = canvas.view
        canvasView.alpha = 0
        canvasView.isUserInteractionEnabled = false
        canvasView.accessibilityElementsHidden = true
        canvasView.translatesAutoresizingMaskIntoConstraints = false
        host.view.insertSubview(canvasView, at: 0)
        NSLayoutConstraint.activate([
            // за правым краем: в окне (иначе SwiftUI не встроится), но не виден
            canvasView.leadingAnchor.constraint(equalTo: host.view.trailingAnchor, constant: 100),
            canvasView.topAnchor.constraint(equalTo: host.view.topAnchor),
            canvasView.widthAnchor.constraint(equalToConstant: width)
        ])
        canvas.didMove(toParent: host)
        self.canvas = canvas
        return canvas
    }

    static func remove(_ canvas: PageCanvasController?) {
        guard let canvas else {
            return
        }
        canvas.willMove(toParent: nil)
        canvas.view.removeFromSuperview()
        canvas.removeFromParent()
    }

}
