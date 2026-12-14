//
//  PagePresenter.swift
//  SurfPlaybook
//
//  Created by Александр Чаусов on 22/04/2021.
//  Copyright © 2021 Surf. All rights reserved.
//

import Combine
import Foundation

final class PagePresenter: PageModuleOutput {

    // MARK: - PageModuleOutput

    var onPresetsOpen: Closure<OptionSelectorConfig>?

    // MARK: - Properties

    weak var view: PageViewInput?

    // MARK: - Private Properties

    private let page: PlaybookPage
    private let settings: PlaybookSettingsStore
    private var settingsSubscription: AnyCancellable?
    private var selectedPreset: StringRepresentable?

    // MARK: - Initialization

    init(page: PlaybookPage,
         initialPreset: StringRepresentable? = nil,
         settings: PlaybookSettingsStore) {
        self.page = page
        self.selectedPreset = initialPreset
        self.settings = settings
    }

}

// MARK: - PageModuleInput

extension PagePresenter: PageModuleInput {
}

// MARK: - OptionSelectorHandler

extension PagePresenter: OptionSelectorHandler {

    func selectOption(_ option: StringRepresentable, input: OptionSelectorModuleInput) {
        view?.showPreset(option, for: page)
        selectedPreset = option
        input.closeSelector()
    }

}

// MARK: - PageViewOutput

extension PagePresenter: PageViewOutput {

    func viewLoaded() {
        view?.setupInitialState(with: page, preset: selectedPreset)
        settingsSubscription = settings.$isColoredBackground.sink { [weak self] isColored in
            self?.view?.updateBackgroundAppearance(isColored: isColored)
        }
    }

    func showPresets() {
        guard !page.presets.isEmpty else {
            return
        }
        let config = OptionSelectorConfig(title: page.name,
                                          values: page.presets.map { $0.preset },
                                          selectedValue: selectedPreset)
        onPresetsOpen?(config)
    }

}
