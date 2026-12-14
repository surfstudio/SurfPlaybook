//
//  DSLFlows.swift
//  SurfPlaybookSPM
//
//  Created by Nikita Korobeinikov on 11.12.2026.
//

import SurfPlaybook
import UIKit

/// Демонстрация декларативного описания flow-координаторов.
enum DSLFlows {

    static func register(in playbook: Playbook) {
        playbook.addFlows {
            // Простой запуск: показываем экран от верхнего контроллера
            PlaybookFlow("Alert") { top in
                let alert = UIAlertController(title: "Playbook", message: "Flow из DSL", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                top.present(alert, animated: true)
            }

            // Push в навигационный стек плейбука от верхнего контроллера
            PlaybookFlow("Push") { top in
                let controller = UIViewController()
                controller.title = "Pushed"
                controller.view.backgroundColor = .systemTeal
                top.navigationController?.pushViewController(controller, animated: true)
            }

            // Запуск с удержанием координатора до следующего старта, clear() или dismiss()
            PlaybookFlow.retaining("Retained coordinator", start: { top in
                let coordinator = DemoFlowCoordinator()
                coordinator.start(in: top)
                return coordinator
            }, onRelease: { coordinator in
                coordinator.finish()
            })

            // Группа с циклом и вложенной группой
            PlaybookFlowGroup("Colors") {
                for color in DemoColor.allCases {
                    PlaybookFlow(color.rawValue) { top in
                        DemoFlowCoordinator(color: color.color).start(in: top)
                    }
                }
                PlaybookFlowGroup("Nested") {
                    // удержание без onRelease, однострочное замыкание
                    PlaybookFlow.retaining("Gray") { top in
                        DemoFlowCoordinator(color: .systemGray).start(in: top)
                    }
                }
            }
        }
    }

}

// MARK: - Demo

private enum DemoColor: String, CaseIterable {
    case red = "Red"
    case green = "Green"

    var color: UIColor {
        switch self {
        case .red: return .systemRed
        case .green: return .systemGreen
        }
    }
}

/// Имитация координатора приложения, которого нужно удерживать на время flow
private final class DemoFlowCoordinator {

    private let color: UIColor

    init(color: UIColor = .systemBlue) {
        self.color = color
    }

    deinit {
        print("[DSLFlows] DemoFlowCoordinator deinit")
    }

    /// Вызывается из `onRelease`: здесь приложение снимает DI-скоупы, подписки и т.п.
    func finish() {
        print("[DSLFlows] DemoFlowCoordinator finish (onRelease)")
    }

    @discardableResult
    func start(in top: UIViewController) -> DemoFlowCoordinator {
        let controller = UIViewController()
        controller.view.backgroundColor = color
        let close = UIButton(configuration: .filled(), primaryAction: UIAction(title: "Close") { [weak controller] _ in
            controller?.dismiss(animated: true)
        })
        close.translatesAutoresizingMaskIntoConstraints = false
        controller.view.addSubview(close)
        NSLayoutConstraint.activate([
            close.centerXAnchor.constraint(equalTo: controller.view.centerXAnchor),
            close.centerYAnchor.constraint(equalTo: controller.view.centerYAnchor)
        ])
        top.present(controller, animated: true)
        return self
    }

}
