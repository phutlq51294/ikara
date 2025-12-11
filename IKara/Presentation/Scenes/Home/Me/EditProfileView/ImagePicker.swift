//
//  ImagePicker.swift
//  IKara
//
//  Created by MTDU on 25/6/25.
//

import SwiftUI
import UIKit

struct ImagePicker: UIViewControllerRepresentable {
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) { 
            self.parent = parent 
        }
        
        func imagePickerController(
            _ picker: UIImagePickerController, 
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let image = info[.originalImage] as? UIImage {
                parent.onImagePicked(image)
                print("Đã chọn ảnh từ ImagePicker")
            } else {
                print("Không thể lấy ảnh từ ImagePicker")
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            print("Người dùng hủy chọn ảnh")
            parent.presentationMode.wrappedValue.dismiss()
        }
    }

    @Environment(\.presentationMode)
    var presentationMode
    var sourceType: UIImagePickerController.SourceType = .photoLibrary
    var onImagePicked: (UIImage) -> Void

    func makeCoordinator() -> Coordinator { 
        Coordinator(self) 
    }
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = sourceType
        
        picker.allowsEditing = false
        picker.mediaTypes = ["public.image"]
        
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context _: Context) {}
}
