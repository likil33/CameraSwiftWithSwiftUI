//
//  ImageGridView.swift
//  Inreach
//
//  Created by Koneti Santhosh on 07/01/26.
//  Copyright © 2026 Genpact. All rights reserved.
//

import SwiftUI

struct ImageGridView: View {
    let images:[UIImage]
    //= ["image1", "image2", "image3", "image4","image1", "image2", "image3", "image4"]
    let gridSpacing: CGFloat = 1
    var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: gridSpacing), count: 3)
    }
    
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedIndex:Int = 0
    @State private var showViewer = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: columns, spacing: gridSpacing) {
                    ForEach(images.indices, id: \.self) { index in
                        Image(uiImage: images[index])
                            .resizable()
                            .scaledToFill()
                            .frame(minWidth: 0, maxWidth: .infinity)
                            .aspectRatio(1, contentMode: .fill)
                            .clipped()
                            .cornerRadius(8)
                            .onTapGesture {
                                selectedIndex = index
                                showViewer = true
                            }
                    }
                }
                //.padding(.horizontal, gridSpacing)
                .padding()
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.gray)
                            .font(.title3)
                    }
                }
            }
        }
        .fullScreenCover(isPresented:$showViewer) {
            FullImageViewer(
                images: images
               // selectedIndex: $selectedIndex,
              //  isPresented: $showViewer
            )
        }
    }
}
