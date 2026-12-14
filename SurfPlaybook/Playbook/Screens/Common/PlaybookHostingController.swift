//
//  PlaybookHostingController.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import SwiftUI

/// Хостинг SwiftUI-экрана плейбука внутри навигационного стека UIKit.
///
/// Навбар остаётся UIKit-овым (`navigationItem`), чтобы `push`/`present` от верхнего контроллера,
/// которые делают flow-координаторы приложений, работали как с обычным `UINavigationController`.
final class PlaybookHostingController<Content: View>: UIHostingController<Content> {

    init(title: String?, rootView: Content) {
        super.init(rootView: rootView)
        navigationItem.title = title
    }

    @available(*, unavailable)
    @MainActor required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Colors.Main.background
    }

}
