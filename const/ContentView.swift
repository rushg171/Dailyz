//
//  ContentView.swift
//  const
//
//  Created by Rushabh Gothi on 22/07/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        Text("YOUR DAILYZ")
            .padding()
            .font(.title)
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity, alignment: .leading)
            .border(.black, width: 1)
        
        ScrollView {
            LazyVGrid(
                    columns: [GridItem(.flexible()),GridItem(.flexible())],
                    alignment: .leading
                ){
                    MyTExtView()
                        .border(.black, width: 1)
                        .padding()
                    MyTExtView()
                        .padding()
                    MyTExtView()
                        .padding()
                    MyTExtView()
                        .padding()
                    MyTExtView()
                        .padding()
                }
                .border(.black, width: 1)
                .padding()
        }
        
    }
}

struct MyTExtView: View {
    var body: some View {
        Text("NEW TEXT!")
    }
}

#Preview {
    ContentView()
}
