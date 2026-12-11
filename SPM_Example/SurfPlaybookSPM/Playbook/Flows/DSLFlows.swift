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

            // Запуск с удержанием координатора до следующего старта
            PlaybookFlow.retaining("Retained coordinator") { top in
                let coordinator = DemoFlowCoordinator()
                coordinator.start(in: top)
                return coordinator
            }

            // Группа с циклом и вложенной группой
            PlaybookFlowGroup("Colors") {
                for color in DemoColor.allCases {
                    PlaybookFlow(color.rawValue) { top in
                        DemoFlowCoordinator(color: color.color).start(in: top)
                    }
                }
                PlaybookFlowGroup("Nested") {
                    PlaybookFlow("Gray") { top in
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
