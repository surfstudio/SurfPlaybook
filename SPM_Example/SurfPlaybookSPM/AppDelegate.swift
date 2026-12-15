//
//  AppDelegate.swift
//  SurfPlaybookSPM
//
//  Created by Александр Чаусов on 30.04.2021.
//

import UIKit
import SurfPlaybook

@UIApplicationMain
final class AppDelegate: UIResponder, UIApplicationDelegate {

    // MARK: - UIApplicationDelegate

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Playbook.shared
            .add(chapter: TestChapter().build())
            .add { DSLChapter.build() }
            .add { PageScreenChapter.build() }
            .add(uiKitPage: TestUIKitPage())

        DSLFlows.register(in: Playbook.shared)

        // Экраны приложения, запушенные из flow, со своей кнопкой «назад»: навбар и таб-бар плейбука скрываем
        Playbook.shared.hidesNavigationBarForExternalScreens = true
        Playbook.shared.hidesTabBarForExternalScreens = true

        return true
    }

}

// MARK: - UIWindowSceneDelegate

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    // MARK: - Properties

    var window: UIWindow?

    // MARK: - UIWindowSceneDelegate

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else {
            return
        }
        window = UIWindow(windowScene: windowScene)
        // Плейбук встроен в приложение: открывается поверх него в отдельном окне.
        // Для полноэкранного режима вместо этого вызовите `Playbook.shared.start(from: window)`.
        window?.rootViewController = HostViewController()
        window?.makeKeyAndVisible()
    }

}

// MARK: - Host

/// Имитация экрана приложения, из которого открывается плейбук
private final class HostViewController: UIViewController {

    private var closeCount = 0
    private let statusLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        statusLabel.text = "Playbook closed: 0"
        statusLabel.accessibilityIdentifier = "host.status"
        let openButton = UIButton(configuration: .filled(), primaryAction: UIAction(title: "Open Playbook") { [weak self] _ in
            self?.openPlaybook()
        })
        openButton.accessibilityIdentifier = "host.open"

        let stack = UIStackView(arrangedSubviews: [statusLabel, openButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // при первом запуске сразу открываем плейбук
        if closeCount == 0 {
            openPlaybook()
        }
    }

    private func openPlaybook() {
        Playbook.shared.show(in: view.window?.windowScene) { [weak self] in
            guard let self else {
                return
            }
            self.closeCount += 1
            self.statusLabel.text = "Playbook closed: \(self.closeCount)"
            print("[Host] Playbook onClose")
        }
    }

}
