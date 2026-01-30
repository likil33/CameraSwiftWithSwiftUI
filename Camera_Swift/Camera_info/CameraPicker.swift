//
//  CameraPicker.swift
//  Camera_Swift
//
//  Created by Koneti Santhosh on 30/01/26.
//

import UIKit
import PhotosUI
import AVFoundation


protocol ImagePickerManagerDelegate: AnyObject {
    func imagePickerManager(_ manager: ImagePickerManager, didSelect images: [UIImage])
    func imagePickerManagerDidCancel(_ manager: ImagePickerManager)
}

final class ImagePickerManager: NSObject {

    private weak var presentationController: UIViewController?
    private weak var delegate: ImagePickerManagerDelegate?
    private let selectionLimit: Int

    init(
        presentationController: UIViewController,
        delegate: ImagePickerManagerDelegate,
        selectionLimit: Int = 1
    ) {
        self.presentationController = presentationController
        self.delegate = delegate
        self.selectionLimit = selectionLimit
    }

    // MARK: - Options
    func presentImagePickerOptions() {
        let alert = UIAlertController(title: "Select Image", message: nil, preferredStyle: .actionSheet)

        alert.addAction(UIAlertAction(title: "Camera", style: .default) { _ in
            self.presentCamera()
        })

        alert.addAction(UIAlertAction(title: "Gallery", style: .default) { _ in
            self.presentGallery()
        })

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
            self.delegate?.imagePickerManagerDidCancel(self)
        })

        presentationController?.present(alert, animated: true)
    }

    // MARK: - Camera (Custom)
    private func presentCamera() {
        let cameraVC = CameraViewController()
        cameraVC.selectionLimit = selectionLimit
        cameraVC.delegate = self
        cameraVC.modalPresentationStyle = .fullScreen
        presentationController?.present(cameraVC, animated: true)
    }

    // MARK: - Gallery
    private func presentGallery() {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.filter = .images
        config.selectionLimit = selectionLimit

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        presentationController?.present(picker, animated: true)
    }
}


extension ImagePickerManager: PHPickerViewControllerDelegate {

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)

        var images: [UIImage] = []
        let group = DispatchGroup()

        for result in results {
            if result.itemProvider.canLoadObject(ofClass: UIImage.self) {
                group.enter()
                result.itemProvider.loadObject(ofClass: UIImage.self) { object, _ in
                    if let image = object as? UIImage {
                        images.append(image)
                    }
                    group.leave()
                }
            }
        }

        group.notify(queue: .main) {
            if images.isEmpty {
                self.delegate?.imagePickerManagerDidCancel(self)
            } else {
                self.delegate?.imagePickerManager(self, didSelect: images)
            }
        }
    }
}

extension ImagePickerManager: CameraViewControllerDelegate {

    func cameraViewController(_ controller: CameraViewController, didCapture images: [UIImage]) {
        delegate?.imagePickerManager(self, didSelect: images)
    }
}







//reduce size
class ImageConstant {
    static func setimagePropotional(_ originalImage:UIImage) -> UIImage {
        
        if originalImage.pngData()?.count ?? 0 < 13000000 {
            return originalImage
        }
        else {
            let targetSize = CGSize(width: 1600, height: 1600)  // Set your desired size here
            let scaledImage = ImageConstant.scaleImageProportionally(image: originalImage, targetSize: targetSize)
            let imageView = UIImageView(image: scaledImage)
            return scaledImage
        }
    }
    
    static func scaleImageProportionally(image: UIImage, targetSize: CGSize) -> UIImage {
        let originalSize = image.size
        
        // Calculate the aspect ratios of the original and target sizes
        let aspectRatioWidth = targetSize.width / originalSize.width
        let aspectRatioHeight = targetSize.height / originalSize.height
        
        // Use the smaller aspect ratio to ensure the image fits within the target size
        let scaleFactor = min(aspectRatioWidth, aspectRatioHeight)
        
        // Calculate the scaled size
        let scaledSize = CGSize(width: originalSize.width * scaleFactor, height: originalSize.height * scaleFactor)
        
        // Create a graphics context and draw the scaled image
        UIGraphicsBeginImageContextWithOptions(scaledSize, false, 0.0)
        image.draw(in: CGRect(origin: .zero, size: scaledSize))
        let scaledImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return scaledImage ?? image // Return the scaled image or the original if scaling fails
    }
}
