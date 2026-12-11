//
//  PlaybookSnapshotsCache.swift
//  Pods
//
//  Created by Nikita Korobeinikov on 16.04.2025.
//

import UIKit
import Foundation

/// Кэш снапшотов страниц.
///
/// Работает только на главном потоке: чтение, запись и отправка
/// `didUpdateNotification` выполняются на main.
/// Генерация снапшотов откладывается в `RunLoop.Mode.default`, чтобы не нагружать
/// главный поток во время активного скролла.
final class PlaybookSnapshotsCache {

    // MARK: - Shared

    static let shared = PlaybookSnapshotsCache()

    static let didUpdateNotification = Notification.Name("playbook-snapshots-updated")

    // MARK: - Private Properties

    /// Кэш снапшотов
    private var snapshots: [String: UIImage?] = [:]
    /// Ключи страниц, для которых рендер уже выполняется
    private var inProgressKeys: Set<String> = []

    // MARK: - Internal Methods

    func add(pages: [PlaybookPage]) {
        for page in pages {
            add(page: page)
        }
    }

    func add(page: PlaybookPage) {
        dispatchPrecondition(condition: .onQueue(.main))

        let key = page.snapshotKey
        guard !snapshots.keys.contains(key), !inProgressKeys.contains(key) else {
            return
        }
        inProgressKeys.insert(key)

        RunLoop.main.perform(inModes: [.default]) { [weak self] in
            guard self != nil else {
                return
            }
            page.previewConfig(nil).makeSnapshot { [weak self] snapshot in
                // `makeSnapshot(with:)` публичный, completion может прийти с любого потока
                let save: () -> Void = {
                    guard let self else {
                        return
                    }
                    self.inProgressKeys.remove(key)
                    self.snapshots.updateValue(snapshot, forKey: key)
                    NotificationCenter.default.post(
                        name: Self.didUpdateNotification,
                        object: nil
                    )
                }
                if Thread.isMainThread {
                    save()
                } else {
                    DispatchQueue.main.async(execute: save)
                }
            }
        }
    }

    func get(page: PlaybookPage) -> UIImage? {
        dispatchPrecondition(condition: .onQueue(.main))
        guard let image = snapshots[page.snapshotKey] else {
            return nil
        }
        return image
    }

    func contains(page: PlaybookPage) -> Bool {
        dispatchPrecondition(condition: .onQueue(.main))
        return snapshots.keys.contains(page.snapshotKey)
    }

}

// MARK: - Private Extensions

private extension PlaybookPage {

    var snapshotKey: String {
        "\(name)-\(description)"
    }

}
