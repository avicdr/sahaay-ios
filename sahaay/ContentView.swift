//
//  ContentView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        AppRouter()
    }
}

// Kept opt-in because some command-line Xcode installations cannot load the
// Previews macro plugin. Enable SAHAAY_ENABLE_PREVIEWS in a local preview-only
// configuration to restore canvas previews without affecting app builds/tests.
#if SAHAAY_ENABLE_PREVIEWS
#Preview {
    ContentView()
}
#endif
