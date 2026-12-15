//
//  DynamicTypeProbe.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 15.12.2026.
//

import UIKit

/// Проверяет, меняется ли размер компонента вместе с Dynamic Type.
///
/// Создаёт отдельный экземпляр компонента в невидимом холсте за правым краем экрана,
/// измеряет его при размере шрифта L и AX3 и сравнивает. Одинаково работает для UIKit и SwiftUI:
/// холст — дочерний контроллер в окне, поэтому трейты доходят и до `UIHostingController`.
///
/// Размер не меняется и у компонентов без текста (иконки, индикаторы), и у компонентов
/// с фиксированным размером — результат информационный, а не ошибка.
final class DynamicTypeProbe {

    // MARK: - Constants

    private enum Constants {
        static let smallCategory: UIContentSizeCategory = .large
        static let largeCategory: UIContentSizeCategory = .accessibilityExtraLarge
        /// SwiftUI обновляет размер после смены трейтов не сразу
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
    ///   - width: ширина холста для измерения
    ///   - completion: `true` — размер меняется вместе с Dynamic Type
    func check(provider: @escaping PlaybookContainerProvider,
               width: CGFloat,
               completion: @escaping (Bool) -> Void) {
        cancel()
        guard let host, host.isViewLoaded else {
            return
        }
        generation += 1
        let current = generation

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

        host.overrideContentSizeCategory(Constants.smallCategory, forChild: canvas)
        canvas.setContent(provider(canvas).loadView())

        measure(generation: current) { [weak self] small in
            guard let self, let host = self.host, let canvas = self.canvas else {
                return
            }
            host.overrideContentSizeCategory(Constants.largeCategory, forChild: canvas)
            self.measure(generation: current) { [weak self] large in
                let scales = abs(small.width - large.width) > Constants.tolerance
                    || abs(small.height - large.height) > Constants.tolerance
                self?.cancel()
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

    func measure(generation: Int, completion: @escaping (CGSize) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + Constants.settleDelay) { [weak self] in
            guard let self, self.generation == generation, let canvas = self.canvas else {
                return
            }
            canvas.view.superview?.layoutIfNeeded()
            completion(canvas.contentSize)
        }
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
