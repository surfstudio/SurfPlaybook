# Changelog

## 2.0.0

### Breaking changes

- **изменено** минимальная версия iOS поднята до 16 (SPM, CocoaPods), удалены ветвления `#available` / `@available` и legacy-код для iOS < 16
- **изменено** снимки для превью компонентов создаются асинхронно: `PlaybookContainer.makeSnapshot()` заменен на `makeSnapshot(with:)` с completion-замыканием (**breaking** для собственных реализаций `PlaybookContainer`), готовые снимки хранятся в кэше `PlaybookSnapshotsCache`, ячейки страниц обновляют превью по мере готовности снимков
- **изменено** `TableViewCellContainer(width:)`, `CollectionViewCellContainer(..., width:)` и пресеты `tableCell:`/`collectionCell:`: `width` опционален, по умолчанию `nil` — ширина холста экрана страницы (раньше `UIScreen.main.bounds.width`)
- **изменено** в замыкание `PlaybookContainerProvider` на экране страницы передаётся дочерний контроллер холста вместо самого экрана
- **удалены** внутренние `BaseCoordinator`, `MainRouter`, MVP-модули, шаблоны Generamba и цели `make coordinator/screen/alert`
- **удалено** внутреннее расширение `UIViewController.hostSwiftUIView(view:)`

### Декларативный DSL

- **добавлен** декларативный DSL на `resultBuilder`: `PlaybookBuilder`, `PlaybookPreset`, `PlaybookPage(_:description:presets:)`, `PlaybookChapter(_:pages:)`, `Playbook.add(chapters:)`; поддерживаются `if`/`else`, `switch`, `for`, `#available`, старые страницы можно использовать внутри DSL
- **добавлены** инициализаторы `PlaybookPage(name:description:presets:...)` для пресетов из `CaseIterable`-перечислений (варианты `swiftUI:`, `view:`, `container:`), `title` по умолчанию = `rawValue` для `String`-перечислений
- **добавлен** параметр `preview:` в DSL и `CaseIterable`-инициализаторах `PlaybookPage`: превью страницы можно задать отдельно от пресетов, как раньше через `config`
- **добавлены** опции `ViewContainer`: `sizing` (`PlaybookSizing`: `.intrinsic`, `.fixed`, `.fillWidth`), `insets`, `backgroundColor`; `init(_:width:height:)` сохранен
- **изменено** `SUIViewContainer` больше не требует `parent`: `UIHostingController` встраивается в ближайший контроллер при попадании в окно и отсоединяется при уходе из него; `init(parent:...)` сохранен, `parent` стал необязательным
- **исправлено** накопление дочерних `UIHostingController` у экрана страницы при переключении пресетов

### Flow-координаторы

- **добавлен** DSL для flow-координаторов: `PlaybookFlow` (запуск с верхним контроллером, `PlaybookFlow.retaining` с удержанием координатора), `PlaybookFlowGroup`, `Playbook.addFlows {}`
- **добавлен** параметр `onRelease` у `PlaybookFlow.retaining`: вызывается с удерживаемым объектом при следующем запуске пункта, `Playbook.clear()` и `Playbook.dismiss()`; тип объекта выводится из замыкания запуска

### Показ и закрытие плейбука

- **добавлены** `Playbook.show(in:animated:onClose:)` и `Playbook.dismiss(animated:)`: показ плейбука в отдельном окне поверх приложения с кнопкой закрытия на корневых экранах вкладок
- **добавлен** метод `Playbook.clear()`, очищающий главы, UIKit-страницы и flow-координаторы: применимо, если Playbook встроен прямо в приложение (например, в Debug-экран)
- **добавлены** настройки `Playbook.hidesNavigationBarForExternalScreens` и `hidesTabBarForExternalScreens` (по умолчанию выключены): скрывают навбар и таб-бар плейбука над экранами приложения, запушенными из flow-координаторов
- **изменено** навигация плейбука больше не опирается на key-окно приложения; `start(from:)` использует переданное окно

### Экран компонента

- **добавлен** скролл на экране компонента: высокие и широкие компоненты прокручиваются, узкие центрируются; убран обязательный отступ 50pt сверху
- **добавлена** панель внизу экрана компонента: размер шрифта (Dynamic Type XS…AX5) только для компонента и симуляция ширины холста (320 / 375 / 393 / 430 / своя 280…1024pt); настройки живут до перезапуска
- при смене размера шрифта на панели компонент пересоздаётся под новым `UITraitCollection.current` — подхватываются шрифты, читающие категорию только при создании
- **добавлена** шапка экрана компонента: `PlaybookPage.description` теперь отображается, плюс теги и подпись текущего пресета («Пресет: …»)
- **добавлена** проверка Dynamic Type на экране компонента: два невидимых экземпляра, созданные при меньшей и большей категории `Playbook.dynamicTypeCheckRange` (по умолчанию L…AX3), сравниваются по размеру, при совпадении в шапке пометка «Размер одинаковый при L и AX3»; отключается `Playbook.checksDynamicType = false`
- **добавлена** кнопка смены темы (светлая / темная) в навбаре страниц компонентов `PlaybookPage` и `PlaybookUIKitPage`: переключает `overrideUserInterfaceStyle` у окон сцены на лету

### Теги

- **добавлены** теги страниц и пресетов: `PlaybookTag`, `PlaybookTagged`, `PlaybookPage.tags`, параметр `tags:` в DSL, `CaseIterable`-инитах и `PlaybookPreset`; чипы на карточках, в шапке, списке пресетов и контекстном меню; фильтр по тегам на главном экране, поиск по тегам
- **добавлены** автотеги `.swiftUI` / `.uiKit` по способу создания пресета или страницы (`swiftUI:` / `view:`, `tableCell:`, `collectionCell:`); `container:` и старый API без автотега; ручной тег с тем же названием важнее; отключаются `Playbook.automaticFrameworkTags = false`
- **добавлен** автотег `.cell` для пресетов `tableCell:` / `collectionCell:`
- **добавлены** теги UIKit-страниц: `PlaybookUIKitPage.tags` (по умолчанию пусто), чипы и фильтр в списке UIKit-страниц

### Главный экран и превью

- **добавлено** контекстное меню на карточках превью (главный экран и экран главы) для быстрого перехода сразу к выбранному пресету при `presets.count > 1`
- **изменено** иконка огонька в ячейке превью заменена на контрастный бейдж с количеством пресетов (при `presets.count > 1`)
- **добавлен** системный индикатор загрузки (`UIActivityIndicatorView`) в ячейку превью на время генерации снимка
- **оптимизировано** создание превью и производительность скролла: снимки генерируются лениво по мере показа карточек (`PlaybookSnapshotsCache`), их рендер откладывается в `RunLoop.Mode.default` на время активного скролла, а для тени карточек `PageCollectionViewCell` задан `shadowPath`
- **оптимизировано** готовность снимка обновляет только карточку своей страницы, а не все карточки превью
- **улучшено** качество рендеринга превью SwiftUI-компонентов в `SUIViewContainer`: `ImageRenderer` использует нативный `displayScale` экрана вместо `1.0`
- **исправлено** высота карусели в `ChapterTableViewCell` приведена в соответствие с высотой карточек (`209 pt`), а горизонтальная позиция скролла сохраняется и восстанавливается для каждой главы при переиспользовании ячеек
- **исправлено** вечный индикатор загрузки у карточек превью после поиска: у страниц стабильная идентичность вместо позиции в карусели

### Внутреннее устройство

- **изменено** внутренние экраны переписаны без MVP, Generamba и XIB: главная, глава, настройки, списки UIKit-страниц и flow — на SwiftUI, страница компонента и UIKit-страница — программные `UIViewController`; выбор пресета — шит со списком вместо `UIPickerView`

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