import SwiftUI
import PhotosUI
import UIKit
import ImageIO

struct PhotoPickerView: View {
    @Binding var data: Data?
    @State private var selection: PhotosPickerItem?
    @State private var error = ""
    var body: some View {
        VStack {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 140)
                Button("Remove Photo", role: .destructive) { self.data = nil; selection = nil }
            }
            PhotosPicker(selection: $selection, matching: .images) { Label("Choose Photo", systemImage: "photo") }
            if !error.isEmpty { Text(error).foregroundStyle(.red) }
        }.task(id: selection) {
            guard let selection else { return }
            do {
                guard let raw = try await selection.loadTransferable(type: Data.self),
                      let source = CGImageSourceCreateWithData(raw as CFData, nil),
                      let thumb = CGImageSourceCreateThumbnailAtIndex(source, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: 1000, kCGImageSourceCreateThumbnailWithTransform: true] as CFDictionary),
                      let compressed = UIImage(cgImage: thumb).jpegData(compressionQuality: 0.75) else { error = "Unable to read photo."; return }
                guard !Task.isCancelled else { return }
                data = compressed; error = ""
            } catch { if !Task.isCancelled { self.error = error.localizedDescription } }
        }
    }
}

struct GearPhotoView: View {
    let item: GearItem
    var body: some View {
        if let data = item.imageData, let image = UIImage(data: data) {
            Image(uiImage: image).resizable().scaledToFit()
        } else { Image(item.category.assetName).resizable().scaledToFit() }
    }
}
