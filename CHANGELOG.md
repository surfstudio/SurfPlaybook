# Changelog

## Unreleased

- **добавлено** контекстное меню на карточках превью (главный экран и экран главы) для быстрого перехода сразу к выбранному пресету при `presets.count > 1`
- **улучшено** качество рендеринга превью SwiftUI-компонентов в `SUIViewContainer`: `ImageRenderer` использует нативный `displayScale` экрана вместо `1.0`
- **оптимизировано** создание превью и производительность скролла: снимки генерируются лениво по мере показа карточек (`PlaybookSnapshotsCache`), их рендер откладывается в `RunLoop.Mode.default` на время активного скролла, а для тени карточек `PageCollectionViewCell` задан `shadowPath`
- **добавлен** системный индикатор загрузки (`UIActivityIndicatorView`) в ячейку превью на время генерации снимка
- **изменено** иконка огонька в ячейке превью заменена на контрастный бейдж с количеством пресетов (при `presets.count > 1`)
- **исправлено** высота карусели в `ChapterTableViewCell` приведена в соответствие с высотой карточек (`209 pt`), а горизонтальная позиция скролла сохраняется и восстанавливается для каждой главы при переиспользовании ячеек

## 2.0.0-alpha

- **добавлена** кнопка смены темы (светлая / темная) в навбаре страниц компонентов `PlaybookPage` и `PlaybookUIKitPage`: переключает `overrideUserInterfaceStyle` у окон сцены на лету
- **добавлен** метод `Playbook.clear()`, очищающий главы, UIKit-страницы и flow-координаторы: применимо, если Playbook встроен прямо в приложение (например, в Debug-экран)
- **изменено** снимки для превью компонентов создаются асинхронно: `PlaybookContainer.makeSnapshot()` заменен на `makeSnapshot(with:)` с completion-замыканием (**breaking** для собственных реализаций `PlaybookContainer`), готовые снимки хранятся в кэше `PlaybookSnapshotsCache`, ячейки страниц обновляют превью по мере готовности снимков
- **изменено** минимальная версия iOS поднята до 16 (SPM, CocoaPods), удалены ветвления `#available` / `@available` и legacy-код для iOS < 16

## 1.6.0

- настроена автоматическая публикация docc документации при пуше в main
- **добавлен** `CollectionViewCellContainer` для добавления в Playbook ячеек `UICollectionViewCell` 
- **добавлен** `SUIViewContainer` для добавления в Playbook вьюшек на `SwiftUI`
- изменено безымянное замыкание конфигурации на `PlaybookContainerProvider`
- создан базовый протокол для контейнеров `PlaybookContainer`
- **новая фича** расширенный поиск по страницам и пресетам компонентов
- обновлен механизм снимков для превью
- исправлены замечания линтера, варнинги компилятора

## 1.5.0

- `CellConfigurable` протокол переименован на `PlaybookCellConfigurable`, чтобы исключить конфликт имен с протоколом из `RDDM` [#14](https://github.com/surfstudio/SurfPlaybook/pull/14)

## 1.4.0

- Поправлен код для TableViewCellContainer, теперь можно работать с отображением ячеек из SPM-пакетов [#13](https://github.com/surfstudio/SurfPlaybook/pull/13)

## 1.3.1

- Правки адаптации под iOS 15, убраны deprecated вызовы нативных библиотек [#12](https://github.com/surfstudio/SurfPlaybook/pull/12)

## 1.3.0

- Добавлена адаптация под iOS 15 [#11](https://github.com/surfstudio/SurfPlaybook/pull/11)

> закрыт issue [Black background of navigationBar in iOS 15](https://github.com/surfstudio/SurfPlaybook/issues/10)

## 1.2.2

- Интерфейс не изменился, новые фичи не добавились - просто проверка работоспособности либы и работы CI после переезда и правок в readme [#8](https://github.com/surfstudio/SurfPlaybook/pull/8)

## 1.2.1

- Отдельный экран для отображения всех компонентов из одной главы [#6](https://github.com/chausovSurfStudio/SurfPlaybook/pull/6)

## 1.2.0

- Появилась возможность в третьем табе с flow-координаторами реализовать вложенную структуру экранов [#4](https://github.com/chausovSurfStudio/SurfPlaybook/pull/4)

> Для корректной миграции обратите внимание на документацию к протоколу `PlaybookFlowCoordinator`

## 1.1.0

- Добавлена поддержка SPM [#2](https://github.com/chausovSurfStudio/SurfPlaybook/pull/2)

## 1.0.0

- Отображение UI-компонентов, поиск, детальный просмотр
- Возможность добавлять несколько состояний для одного UI-компонента
- Отображение контента для UIKit в табличных экранах
- Возможность задания точек входа на необходимые экраны через **Playbook**