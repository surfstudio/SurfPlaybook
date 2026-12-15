//
//  StringsConfig.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 28.04.2021.
//  Copyright © 2021 Surf. All rights reserved.
//

/**
 Используемые тексты внутри playbook-а

 На данный момент имеется локализация для русского и английского языков

 Изменять тексты необходимо перед вызывом
 ```
 Playbook.shared.start(from: window)
 ```
*/
public enum StringsConfig {
    public static var mainTabTitle = L10n.TabBar.Main.title
    public static var uiKitTabTitle = L10n.TabBar.UIKit.title
    public static var flowsTabTitle = L10n.TabBar.Flows.title
    public static var settingsTabTitle = L10n.TabBar.Settings.title

    public static var searchBarPlaceholder = L10n.Main.SearchBar.placeholder
    public static var emptySearchMessage = L10n.Main.EmptySearch.message
    public static var emptyStateMessage = L10n.Main.EmptyState.message
    public static var showAllTitle = L10n.Main.ShowAll.title

    /// Подпись системного размера шрифта на панели экрана страницы
    public static var pageToolsSystemSize = L10n.Page.Tools.systemSize
    /// Ширина холста по экрану на панели экрана страницы
    public static var pageToolsAutoWidth = L10n.Page.Tools.autoWidth
    /// Произвольная ширина холста на панели экрана страницы
    public static var pageToolsCustomWidth = L10n.Page.Tools.customWidth
    /// Подпись перед названием текущего пресета в шапке страницы
    public static var pagePresetCaption = L10n.Page.Header.preset
    /// Пометка в шапке страницы: размер компонента одинаковый при двух категориях Dynamic Type
    /// (аргументы — короткие названия категорий, например «L» и «AX3»)
    public static var pageDynamicTypeFixed: (_ small: String, _ large: String) -> String = {
        L10n.Page.DynamicType.fixed($0, $1)
    }

    public static var coloredBackgroundName = L10n.Settings.ColoredBackground.name

    public static var cancel = L10n.Common.Titles.cancel
    public static var done = L10n.Common.Titles.done
}
