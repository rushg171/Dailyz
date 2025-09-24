//
//  ThemePickerView.swift
//  const
//
//  Created by Rushabh Gothi on 26/07/25.
//

import SwiftUI
import ThemeKit

struct ThemePickerView: View {
    @Binding var selection: Theme
    var body: some View {
        Picker("Theme", selection: $selection){
            ForEach(Theme.allCases) { theme in
                ThemeView(theme: theme)
                    .tag(theme)
            }
        }
        .pickerStyle(.navigationLink)
    }
}

#Preview {
    @Previewable @State var theme = Theme.periwinkle
    ThemePickerView(selection: $theme)
}
