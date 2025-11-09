//
//  ContentView.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        HomeViewRedesigned()
            .preferredColorScheme(.light)
            .ignoresSafeArea(.all)
    }
}

#Preview {
    ContentView()
}
