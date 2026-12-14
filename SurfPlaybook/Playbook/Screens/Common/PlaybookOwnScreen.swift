//
//  PlaybookOwnScreen.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import UIKit

/// Маркер собственных экранов плейбука.
///
/// Всё остальное в навигационном стеке плейбука считается экраном приложения,
/// запушенным из flow-координатора (см. `Playbook.hidesNavigationBarForExternalScreens`).
protocol PlaybookOwnScreen: UIViewController {
    /// Экран сам управляет видимостью навбара (например, скрывает его на время поиска)
    var managesNavigationBarVisibility: Bool { get }
}

extension PlaybookOwnScreen {

    var managesNavigationBarVisibility: Bool {
        false
    }

}
