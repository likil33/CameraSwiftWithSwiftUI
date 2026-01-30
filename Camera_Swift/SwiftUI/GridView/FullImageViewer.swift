//
//  FullImageViewer.swift
//  Inreach
//
//  Created by Koneti Santhosh on 07/01/26.
//  Copyright © 2026 Genpact. All rights reserved.
//

import SwiftUI

struct FullImageViewer: View {
    let images : [UIImage]
    
//    @Binding var selectedIndex:Int
//    @Binding var isPresented:Bool
    
    @State private var selectedIndex:Int = 0
    @State private var isPresented = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            
            TabView(selection: $selectedIndex) {
                ForEach(images.indices, id: \.self) { index in
                    Image(uiImage:images[index])
                        .resizable()
                        .scaledToFit()
                        .tag(index)
                        .ignoresSafeArea()
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
            
            //close button
            Button {
                //isPresented = false
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.white)
                    .padding()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
        }
    }
}
