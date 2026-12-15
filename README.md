# SurfPlaybook

[![GitHubActions Build Status](https://github.com/surfstudio/SurfPlaybook/workflows/CI/badge.svg)](https://github.com/surfstudio/SurfPlaybook/actions)
[![CocoaPods Version](https://img.shields.io/cocoapods/v/SurfPlaybook.svg?style=flat)](https://cocoapods.org/pods/SurfPlaybook)
[![SPM Compatible](https://img.shields.io/badge/SPM-compatible-blue.svg)](https://github.com/apple/swift-package-manager)

iOS framework for Playbook

[![SurfPlaybook](https://i.ibb.co/DY0GQ1F/1026.png)](https://github.com/surfstudio/SurfPlaybook)

![Документация](https://surfstudio.github.io/SurfPlaybook/documentation/surfplaybook)

## About

Библиотека для быстрого и легкого построения playbook-а проекта, который бы включал в себя его основные UI-компоненты,
а также, при необходимости, давал бы возможность быстрого доступа к его основным экранам.

## Screenshots

![SurfPlaubookScreenshots](https://i.ibb.co/Dfzw28m/Group-5765.png)

## Installation

#### CocoaPods:

Добавьте в свой Podfile следующую строку, затем запустите `pod install`

```ruby
pod 'SurfPlaybook'
```

#### Swift Package Manager

- В XCode пройдите в `File > Swift Packages > Add Package Dependency`
- Введите URL репозитория `https://github.com/surfstudio/SurfPlaybook.git`

## Features

При создании библиотеки преследовались следующие цели: создать площадку для тестирования и наглядного отображения всех переиспользуемых компонентов проекта

- что могло бы помочь как при проектировании новых фич
- так и при взаимодействии с дизайн-отделом
- облегчило бы вход новых разработчиков в проект
- и ускорило бы разработку

Для этого были реализованы следующие фичи:

- **Chapters-Page** - система глав и страниц, как в настоящей книге, где каждой главе соответствует набор UI-компонентов, объединенных по смыслу общим принаком,
а каждой странице - непосредственно сам UI-компонент
- общее отображение всех UI-компонентов, поиск по названию, фильтр по тегам, а также детальный просмотр компонента
  с проверкой Dynamic Type и разной ширины экрана
- возможность задать набор различных состояний для одного UI-компонента и возможность переключения между ними при его детальном просмотре
- **UIKit Pages** - механика для построения полноценного UIKit-а проекта, где вам будет дана возможность заполнить табличные экраны необходимыми именно вам данными,
для, например, отображения цветовой палитры приложения, или же для отображения всех доступных стилей кнопок
- **Flow Coordinators** - возможность задать точку входа на любой экран приложения, или же получить возможность подключить тестовый экран-playground
для тестирования новых UI-компонентов в процессе их разработки
- возможность кастомизации цветовой палитры и текстов playbook-а

## Example

Все вышеперечисленное можно увидеть в Example-проекте. Для его корректного запуска и конфигурации скачайте репозиторий и выполните команду `make init` перед тем как его запустить.

## Usage

Доступ к playbook осуществляется через singleton

```swift
Playbook.shared
```

Дальнейшая работа с ним заключается в двух шагах

```swift
func application(_ application: UIApplication,
                 didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    window = UIWindow(frame: UIScreen.main.bounds)
    window?.rootViewController = UIViewController()
    window?.makeKeyAndVisible()

    // 1
    Playbook.shared
        .add(chapter: ControlsChapter().build())
        .add(uiKitPage: ColorsUIKitPage())
        .add(flowCoordinator: AuthFlowCoordinator())

    // 2
    Playbook.shared.start(from: self.window)
    return true
}
```
 

1. Заполнить playbook необходимыми вам данными
2. Запустить playbook, передав в качестве параметра `KeyAndVisible`-window, в рамках которого отображается приложение

При необходимости - перед шагом `[2]` можно изменить цветовую палитру playbook-а и вшитые в него тексты на подходящие именно вам (для этого предусмотрены `ColorsConfig` и `StringsConfig`).

### Показ поверх приложения

Если плейбук встроен в приложение (например, открывается из Debug-экрана), покажите его в отдельном окне поверх приложения:

```swift
Playbook.shared.show(onClose: {
    // плейбук закрыт: окно скрыто, удерживаемые flow освобождены
})

// закрыть программно
Playbook.shared.dismiss()
```

- на корневом экране каждой вкладки появляется кнопка закрытия, своё окно и кнопки делать не нужно;
- `show(in:)` принимает сцену; по умолчанию используется сцена текущего key-окна. После закрытия key-окном снова становится окно приложения;
- `start(from:)` по-прежнему делает плейбук корневым контроллером переданного окна (полноэкранный режим без закрытия).

Flow-координаторы пушат экраны приложения в навигационный стек плейбука. Если у этих экранов своя кнопка «назад»,
навбар и таб-бар плейбука над ними можно скрыть:

```swift
Playbook.shared.hidesNavigationBarForExternalScreens = true // навбар плейбука только над его собственными экранами
Playbook.shared.hidesTabBarForExternalScreens = true        // hidesBottomBarWhenPushed для экранов приложения
```

При возврате к экранам плейбука навбар появляется снова, свайп «назад» работает и при скрытом навбаре.

### Декларативное описание страниц

Главы, страницы и пресеты можно описывать декларативно, через `PlaybookBuilder`:

```swift
Playbook.shared.add {
    PlaybookChapter("Controls") {
        PlaybookPage("PinView", description: "Горизонтальные пины") {
            for count in [4, 6, 8] {
                PlaybookPreset("\(count) pins", swiftUI: { PinView(count: count) })   // SwiftUI
            }
            PlaybookPreset("UIKit", sizing: .fillWidth(), view: { LegacyPinView() })  // UIView
            PlaybookPreset("Cell", tableCell: PinCell.self, configure: { cell, _ in   // UITableViewCell
                cell.configure(count: 4)
            })
        }
        existingPage // PlaybookPage, созданная старым API
    }
}
```

- внутри блоков поддерживаются `if`/`else`, `switch`, `for ... in`, `if #available` и вставка массивов;
- компонент создаётся лениво, только при показе страницы или снятии превью;
- превью строится по первому пресету, при единственном пресете кнопка выбора пресетов не показывается;
- для превью можно задать отдельную конфигурацию, не попадающую в список пресетов (например, без анимации):
  `PlaybookPage("Loader", preview: PlaybookPreset("preview", swiftUI: { Loader(isAnimating: false) })) { ... }`,
  название такого пресета не используется;
- названия пресетов внутри страницы и страниц внутри главы должны быть уникальны (проверяется в DEBUG);
- варианты пресета: `swiftUI:`, `view:`, `tableCell:`, `collectionCell:` и `container:` для произвольного `PlaybookContainer`;
- метку замыкания лучше писать явно: так все пресеты в блоке выглядят единообразно, а компилятору проще выбрать перегрузку
  (для SwiftUI trailing closure `PlaybookPreset("A") { PinView() }` тоже работает);
- `sizing`, `insets` и размеры задаются у каждого пресета отдельно.

Если пресеты описаны `CaseIterable`-перечислением, можно обойтись без билдера:

```swift
enum PinPreset: String, CaseIterable, StringRepresentable { // title = rawValue
    case four = "4 pins", six = "6 pins"
}

PlaybookPage(name: "PinView", presets: PinPreset.self, swiftUI: { preset in
    switch preset {
    case .four: PinView(count: 4)
    case .six: PinView(count: 6)
    }
})
```

Аналогично есть варианты `view:` (`UIView`, оборачивается в `ViewContainer`) и `container:` (произвольный `PlaybookContainer`).
Отдельное превью задаётся тем же параметром `preview:`, что и в DSL.
Параметры `sizing`/`insets` (для `view:`) и `width`/`height` (для `swiftUI:`) здесь общие для всех пресетов страницы.
Если пресетам нужны разные размеры - используйте DSL или `container:`.

#### SwiftUI-замыкание и `@ViewBuilder`

Замыкание `swiftUI:` - это `@ViewBuilder`, поэтому `switch` по пресету не нужно оборачивать в `Group {}`.
Но есть два ограничения SwiftUI:

- модификаторы нельзя навесить на `switch` напрямую - вынесите его в `@ViewBuilder`-функцию:

```swift
PlaybookPage(name: "OrderItem", presets: OrderItemPreset.self, swiftUI: { preset in
    makeView(for: preset)
        .padding()
        .fixedSize(horizontal: false, vertical: true)
})

@ViewBuilder
static func makeView(for preset: OrderItemPreset) -> some View {
    switch preset { ... }
}
```

- императивные вызовы, возвращающие `Void` (например, настройка модели), внутри `@ViewBuilder` недопустимы.
  Добавьте явный `return` - тогда замыкание становится обычным и builder к нему не применяется:

```swift
PlaybookPage(name: "Menu", presets: MenuPreset.self, swiftUI: { preset in
    let model = MenuModel()
    model.configure(for: preset)
    return MenuView(model: model)
})
```

#### Контейнеры

`SUIViewContainer` больше не требует `parent`: hosting-контроллер встраивается в родительский контроллер автоматически.

`ViewContainer` поддерживает `sizing`, `insets` и `backgroundColor`:

- `.intrinsic` - размер по контенту;
- `.fixed(width:height:)` - фиксированный размер (`nil` по оси - по контенту);
- `.fillWidth(height:)` - ширина холста экрана страницы по safe area (в том числе симулируемая ширина, см. ниже).
  В отличие от `width: UIScreen.main.bounds.width`, корректно работает в ландшафте и на iPad;
  при снятии превью (без superview) используется ширина экрана.

`TableViewCellContainer(width:)`, `CollectionViewCellContainer(..., width:)` и пресеты `tableCell:`/`collectionCell:`
при `width: nil` (по умолчанию) так же растягиваются по ширине холста.

### Теги

Страницы и отдельные пресеты можно пометить тегами. Теги видны на карточках, в шапке экрана страницы,
в списке пресетов и контекстном меню, а на главном экране по ним работает фильтр (страница видна,
если хоть один выбранный тег есть у неё или у любого её пресета) и поиск.

```swift
PlaybookPage("Button", tags: [.uiKit]) {
    PlaybookPreset("Primary", view: { PrimaryButton() })
    PlaybookPreset("Primary 2.0", tags: [.new, "UIKit 2.0"], view: { PrimaryButton(style: .v2) })
}

// CaseIterable-перечисление помечает отдельные кейсы через PlaybookTagged
enum ButtonPreset: String, CaseIterable, StringRepresentable, PlaybookTagged {
    case primary, primaryNew
    var tags: [PlaybookTag] { self == .primaryNew ? [.new] : [] }
}
```

- готовые теги: `.uiKit`, `.swiftUI`, `.new`, `.deprecated`; свой — строкой или `PlaybookTag("Beta", color: .systemPurple)`;
- **автотеги**: пресеты и страницы, созданные через `swiftUI:`, получают `.swiftUI`, через `view:` / `tableCell:` /
  `collectionCell:` — `.uiKit`, ячейки дополнительно — `.cell`. Пресеты `container:` и страницы старого API (`config:`) автотег не получают — пометьте вручную.
  Тег отражает обёртку: UIView с `UIHostingController` внутри будет UIKit, `UIViewRepresentable` в `swiftUI:` — SwiftUI.
  На карточке автотеги идут после ручных. Отключить: `Playbook.shared.automaticFrameworkTags = false` до `start`/`show`;
- теги сравниваются по названию;
- у страницы старого API — `page.tags = [...]`;
- у UIKit-страницы (`PlaybookUIKitPage`) — свойство `var tags: [PlaybookTag]` (по умолчанию пусто); чипы и фильтр
  в списке UIKit-страниц;
- если фильтр совпал только с тегом пресета, страница открывается сразу на этом пресете.

### Экран компонента

- Компонент лежит в scroll view: высокие и широкие компоненты прокручиваются, узкие центрируются.
  Компонент с жёсткой шириной больше экрана расширяет холст (горизонтальный скролл),
  компонент с intrinsic-шириной сжимается до ширины холста.
- В шапке — теги, `description` страницы и подпись «Пресет: …» (переключаются пресеты кнопкой в навбаре).
- Панель внизу (тап разворачивает):
  - **размер шрифта** XS…AX5 — переопределяет Dynamic Type только для компонента. При смене размера компонент
    создаётся заново (состояние сбрасывается) под новым `UITraitCollection.current`, поэтому подхватываются и шрифты,
    которые читают категорию один раз при создании;
  - **ширина холста** — по экрану, 320 / 375 / 393 / 430 или своя (280…1024pt), с пунктирной рамкой.
    По ней тянутся `.fillWidth` и ячейки без `width`.
  - Настройки действуют на все страницы до перезапуска приложения.
- **Проверка Dynamic Type**: при открытии страницы и смене пресета создаются два невидимых экземпляра компонента —
  при меньшей и большей категории из `Playbook.shared.dynamicTypeCheckRange` (по умолчанию `.large ... .accessibilityExtraLarge`,
  то есть L и AX3). Если размеры совпали, в шапке пометка «Размер одинаковый при L и AX3».
  Если приложение ограничивает Dynamic Type, задайте свой диапазон, например `.large ... .extraLarge`.
  Это подсказка, а не ошибка: так же отмечаются компоненты без текста и с фиксированным размером.
  Если создание компонента имеет побочные эффекты, отключите: `Playbook.shared.checksDynamicType = false`.
- В замыкание `config` / `container:` передаётся контроллер холста (дочерний для экрана страницы).

### Декларативное описание flow-координаторов

Пункты вкладки flow-координаторов можно описывать без отдельного типа на каждый пункт:

```swift
Playbook.shared.addFlows {
    PlaybookFlow("Login") { top in
        LoginFlowCoordinator().start(in: top)
    }
    PlaybookFlow.retaining("King Club") { top in
        let coordinator = KingClubFlowCoordinator()
        coordinator.start(in: top)
        return coordinator           // удерживается до следующего запуска пункта
    }
    PlaybookFlow.retaining("Purchase history", start: startPurchaseHistory, onRelease: { coordinator in
        coordinator.finish()         // например, снять DI-скоупы, которые открыл старт
    })
    PlaybookFlowGroup("Toasts") {
        for kind in ToastKind.allCases {
            PlaybookFlow(kind.title, id: "toast-\(kind)") { _ in ToastsManager.shared.show(kind) }
        }
    }
    LegacyDemoCoordinator()          // любая реализация PlaybookFlowCoordinator
}
```

- в замыкание запуска передаётся верхний контроллер текущей иерархии плейбука;
- `PlaybookFlow.retaining` удерживает возвращённый объект (например, координатор flow), чтобы он не освободился сразу после старта.
  Удерживается только объект **последнего** запуска пункта (в отличие от `addDependency` у координаторов):
  он освобождается при следующем запуске, `Playbook.clear()` и `Playbook.dismiss()`, и в этот момент вызывается `onRelease`;
- длинные замыкания запуска выносите в функции (как `startPurchaseHistory` выше): при ошибке типов компилятор
  указывает на всё замыкание целиком, а не на конкретное выражение;
- `id` по умолчанию равен названию; задайте его явно, если название вычисляемое или может меняться.
  `id` должен быть уникален в рамках уровня меню (проверяется в DEBUG);
- внутри блоков поддерживаются `if`/`else`, `switch`, `for ... in`, `if #available` и вставка массивов, группы могут быть вложены.

## Changelog

Список всех изменений можно посмотреть в этом [файле](./CHANGELOG.md).

## License

[MIT License](./LICENSE)
