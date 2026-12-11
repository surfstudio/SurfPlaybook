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
            .add(uiKitPage: TestUIKitPage())

        DSLFlows.register(in: Playbook.shared)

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
        window?.rootViewController = UIViewController()
        window?.makeKeyAndVisible()

        Playbook.shared.start(from: window)
    }

}
