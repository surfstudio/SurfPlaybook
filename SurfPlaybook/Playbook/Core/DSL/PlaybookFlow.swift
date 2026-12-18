//
//  PlaybookFlow.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 11.12.2026.
//

import UIKit

/// Пункт меню на вкладке flow-координаторов, запускающий экран или flow приложения.
///
/// Готовая реализация `PlaybookFlowCoordinator` для декларативного описания:
/// ```
/// Playbook.shared.addFlows {
///     PlaybookFlow("Login") { top in
///         LoginFlowCoordinator().start(in: top)
///     }
///     PlaybookFlow.retaining("King Club") { top in
///         let coordinator = KingClubFlowCoordinator()
///         coordinator.start(in: top)
///         return coordinator
///     }
///     PlaybookFlowGroup("Toasts") {
///         for kind in ToastKind.allCases {
///             PlaybookFlow(kind.title) { _ in ToastsManager.shared.show(kind) }
///         }
///     }
/// }
/// ```
/// - В замыкание передаётся верхний контроллер текущей иерархии плейбука,
///   от которого можно показать экран (`present`/`push`/`start(in:)`).
/// - Вариант `PlaybookFlow.retaining(_:id:start:onRelease:)` удерживает возвращённый объект (например, координатор flow),
///   чтобы он не освободился сразу после старта. Удерживается только объект **последнего** запуска пункта
///   (в отличие от `addDependency` у координаторов): он освобождается при следующем запуске, `Playbook.clear()`
///   и `Playbook.dismiss()`, и в этот момент вызывается `onRelease`.
/// - Длинные замыкания запуска лучше выносить в функции: при ошибке типов компилятор
///   указывает на всё замыкание целиком, а не на конкретное выражение.
public final class PlaybookFlow: PlaybookFlowCoordinator {

    // MARK: - PlaybookFlowCoordinator

    public let id: String
    public let name: String
    public var type: FlowCoordinatorType {
        .coordinator(startBlock: { [weak self] in self?.start() })
    }

    // MARK: - Private Properties

    private let startBlock: (UIViewController) -> AnyObject?
    private let onRelease: ((AnyObject) -> Void)?
    private var retainedObject: AnyObject?

    // MARK: - Initialization

    /// Пункт меню, запускающий flow.
    ///
    /// - Parameters:
    ///   - name: название, будет отображено в UI
    ///   - id: уникальный идентификатор в рамках уровня меню, по умолчанию равен `name`.
    ///     Задайте явно, если название вычисляемое или может меняться.
    ///   - start: замыкание запуска, получает верхний контроллер текущей иерархии
    public convenience init(_ name: String,
                            id: String? = nil,
                            start: @escaping (_ top: UIViewController) -> Void) {
        self.init(name: name, id: id, startBlock: { top in
            start(top)
            return nil
        }, onRelease: nil)
    }

    /// Пункт меню, запускающий flow и удерживающий возвращённый объект.
    ///
    /// Объект (как правило, координатор flow) удерживается до следующего запуска этого пункта,
    /// `Playbook.clear()` или `Playbook.dismiss()`. В этот момент вызывается `onRelease`:
    /// ```
    /// PlaybookFlow.retaining("Purchase history", start: { top in
    ///     DI.push(scope: .purchaseHistory)
    ///     let coordinator = PurchaseHistoryCoordinator()
    ///     coordinator.start(in: top)
    ///     return coordinator
    /// }, onRelease: { _ in
    ///     DI.pop(scope: .purchaseHistory)
    /// })
    /// ```
    /// Это отдельная фабрика, а не перегрузка `init`: иначе однострочное замыкание,
    /// возвращающее объект (например, `@discardableResult start(in:)`), было бы неоднозначным.
    ///
    /// - Parameters:
    ///   - name: название, будет отображено в UI
    ///   - id: уникальный идентификатор в рамках уровня меню, по умолчанию равен `name`
    ///   - start: замыкание запуска, получает верхний контроллер и возвращает объект для удержания
    ///   - onRelease: вызывается с удерживаемым объектом перед его освобождением
    public static func retaining<Object: AnyObject>(_ name: String,
                                                    id: String? = nil,
                                                    start: @escaping (_ top: UIViewController) -> Object?,
                                                    onRelease: ((Object) -> Void)? = nil) -> PlaybookFlow {
        PlaybookFlow(name: name,
                     id: id,
                     startBlock: { start($0) },
                     onRelease: onRelease.map { onRelease in
                         { object in
                             if let object = object as? Object {
                                 onRelease(object)
                             }
                         }
                     })
    }

    private init(name: String,
                 id: String?,
                 startBlock: @escaping (UIViewController) -> AnyObject?,
                 onRelease: ((AnyObject) -> Void)?) {
        self.name = name
        self.id = id ?? name
        self.startBlock = startBlock
        self.onRelease = onRelease
    }

    // MARK: - Internal Methods

    /// Освобождает удерживаемый объект, предварительно вызвав `onRelease`
    func releaseRetained() {
        guard let object = retainedObject else {
            return
        }
        retainedObject = nil
        onRelease?(object)
    }

}

// MARK: - Private Methods

private extension PlaybookFlow {

    func start() {
        guard let top = Playbook.shared.navigator.topViewController else {
            assertionFailure("PlaybookFlow '\(name)': не удалось найти верхний контроллер")
            return
        }
        // объект предыдущего запуска освобождаем до старта нового,
        // чтобы `onRelease` (например, pop DI-скоупа) не затёр состояние нового запуска
        releaseRetained()
        retainedObject = startBlock(top)
    }

}

/// Группа пунктов меню на вкладке flow-координаторов.
///
/// При выборе открывается вложенный список. Группы могут быть вложены друг в друга.
/// ```
/// PlaybookFlowGroup("Bottom sheets") {
///     PlaybookFlow("Small") { top in ... }
///     PlaybookFlow("Large") { top in ... }
///     LegacyBottomSheetCoordinator() // любая реализация PlaybookFlowCoordinator
/// }
/// ```
public struct PlaybookFlowGroup: PlaybookFlowCoordinator {

    // MARK: - PlaybookFlowCoordinator

    public let id: String
    public let name: String
    public let type: FlowCoordinatorType

    // MARK: - Initialization

    /// - Parameters:
    ///   - name: название группы, будет отображено в UI
    ///   - id: уникальный идентификатор в рамках уровня меню, по умолчанию равен `name`
    ///   - flows: вложенные пункты меню
    public init(_ name: String,
                id: String? = nil,
                @PlaybookBuilder<PlaybookFlowCoordinator> flows: () -> [PlaybookFlowCoordinator]) {
        let flows = flows()
        PlaybookFlowGroup.assertUniqueIds(flows.map(\.id), scope: "PlaybookFlowGroup '\(name)'")
        self.name = name
        self.id = id ?? name
        self.type = .node(coordinators: flows)
    }

}

// MARK: - Internal

extension PlaybookFlowGroup {

    /// Выбор пункта меню идёт по `id`, поэтому в рамках одного уровня он должен быть уникален.
    static func assertUniqueIds(_ ids: [String], scope: String) {
        #if DEBUG
        var seen = Set<String>()
        let duplicates = ids.filter { !seen.insert($0).inserted }
        assert(duplicates.isEmpty, "\(scope): повторяющиеся id flow-координаторов \(duplicates)")
        #endif
    }

}

// MARK: - Playbook

public extension Playbook {

    /// Декларативное добавление flow-координаторов.
    ///
    /// ```
    /// Playbook.shared.addFlows {
    ///     PlaybookFlow("Login") { top in LoginFlowCoordinator().start(in: top) }
    ///     PlaybookFlowGroup("Toasts") { ... }
    ///     LegacyCoordinator()
    /// }
    /// ```
    @discardableResult
    func addFlows(@PlaybookBuilder<PlaybookFlowCoordinator> _ flows: () -> [PlaybookFlowCoordinator]) -> Playbook {
        let flows = flows()
        PlaybookFlowGroup.assertUniqueIds((flowCoordinators + flows).map(\.id), scope: "Playbook.addFlows")
        flows.forEach { add(flowCoordinator: $0) }
        return self
    }

}
