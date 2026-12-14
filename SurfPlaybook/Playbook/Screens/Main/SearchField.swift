//
//  SearchField.swift
//  SurfPlaybook
//
//  Created by Nikita Korobeinikov on 14.12.2026.
//

import SwiftUI

/// Поле поиска главного экрана.
///
/// Своё поле вместо `.searchable`, чтобы применялись цвета `ColorsConfig.SearchBar`.
struct SearchField: View {

    // MARK: - Properties

    @Binding var text: String
    let onCancel: () -> Void

    @FocusState private var isFocused: Bool

    // MARK: - View

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 10) {
                Image(uiImage: Resources.Assets.Icons.search.image.withRenderingMode(.alwaysTemplate))
                    .resizable()
                    .frame(width: 16, height: 16)
                    .foregroundColor(PlaybookColor.active)
                TextField("", text: $text, prompt: placeholder)
                    .font(.system(size: 17))
                    .foregroundColor(Color(uiColor: Colors.SearchBar.text))
                    .tint(Color(uiColor: Colors.SearchBar.tint))
                    .focused($isFocused)
                    .submitLabel(.search)
                    .onSubmit { isFocused = false }
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .accessibilityIdentifier("main.search")
                if !text.isEmpty {
                    Button {
                        text = ""
                    } label: {
                        Image(uiImage: Resources.Assets.Icons.clear.image)
                    }
                    .accessibilityLabel("Clear")
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 36)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(uiColor: Colors.SearchBar.container))
            )

            Button(StringsConfig.cancel) {
                isFocused = false
                onCancel()
            }
            .font(.system(size: 17))
            .foregroundColor(PlaybookColor.textSecond)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .onAppear {
            isFocused = true
        }
    }

}

// MARK: - Private

private extension SearchField {

    var placeholder: Text {
        Text(StringsConfig.searchBarPlaceholder)
            .foregroundColor(Color(uiColor: Colors.SearchBar.placeholder))
    }

}
