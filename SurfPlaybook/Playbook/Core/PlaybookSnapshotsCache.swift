//
//  PlaybookSnapshotsCache.swift
//  Pods
//
//  Created by Nikita Korobeinikov on 16.04.2025.
//

import UIKit
import Combine

/// Кэш снапшотов страниц.
///
/// Работает только на главном потоке: чтение, запись и отправка
/// `snapshotReady` выполняются на main.
/// Готовность снимка публикуется по ключу страницы, а не через `ObservableObject`:
/// так обновляется только карточка этой страницы, а не все карточки сразу.
/// Генерация снапшотов откладывается в `RunLoop.Mode.default`, чтобы не нагружать
/// главный поток во время активного скролла.
final class PlaybookSnapshotsCache {

    // MARK: - Shared

    static let shared = PlaybookSnapshotsCache()

    // MARK: - Internal Properties

    /// Ключ страницы (`PlaybookPage.snapshotKey`), снимок которой только что сохранён в кэш
    let snapshotReady = PassthroughSubject<String, Never>()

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
                    self.snapshotReady.send(key)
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

// MARK: - PlaybookPage

extension PlaybookPage {

    /// Ключ снимка страницы в кэше
    var snapshotKey: String {
        "\(name)-\(description)"
    }

}
