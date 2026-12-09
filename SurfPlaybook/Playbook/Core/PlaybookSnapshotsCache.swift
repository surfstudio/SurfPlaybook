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
final class PlaybookSnapshotsCache {

    // MARK: - Shared

    static let shared = PlaybookSnapshotsCache()

    static let didUpdateNotification = Notification.Name("playbook-snapshots-updated")

    // MARK: - Private Properties

    /// Кэш снапшотов
    private var snapshots: [String: UIImage?] = [:] {
        didSet {
            NotificationCenter.default.post(
                name: Self.didUpdateNotification,
                object: nil
            )
        }
    }

    // MARK: - Internal Methods

    func add(pages: [PlaybookPage]) {
        for page in pages {
            add(page: page)
        }
    }

    func add(page: PlaybookPage) {
        page.config(nil).makeSnapshot { [weak self] snapshot in
            // `makeSnapshot(with:)` публичный, completion может прийти с любого потока
            let save: () -> Void = {
                self?.snapshots[page.snapshotKey] = snapshot
            }
            if Thread.isMainThread {
                save()
            } else {
                DispatchQueue.main.async(execute: save)
            }
        }
    }

    func get(page: PlaybookPage) -> UIImage? {
        dispatchPrecondition(condition: .onQueue(.main))
        return snapshots[page.snapshotKey] ?? .init()
    }

}

// MARK: - Private Extensions

private extension PlaybookPage {

    var snapshotKey: String {
        "\(name)-\(description)"
    }

}
