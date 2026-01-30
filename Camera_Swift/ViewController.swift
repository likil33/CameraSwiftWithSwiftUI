//
//  ViewController.swift
//  Camera_Swift
//
//  Created by Koneti Santhosh on 30/01/26.
//

import UIKit
import SwiftUI


class ViewController: UIViewController {
    
    private var imagePickerManager: ImagePickerManager!
    var selectedImages = [UIImage()]
    
    // Source - https://stackoverflow.com/a/73440335
    // Posted by Chithian
    // Retrieved 2026-01-30, License - CC BY-SA 4.0

    lazy var cameraBtn: UIButton = {
        let cameraBtn = UIButton(frame: CGRect(x: 20, y: 20, width: 200, height: 60))
        cameraBtn.translatesAutoresizingMaskIntoConstraints = false
        cameraBtn.setTitle("Camera", for: .normal)
        cameraBtn.layer.cornerRadius = 6.0
        cameraBtn.layer.borderWidth = 2
        cameraBtn.layer.borderColor = UIColor.red.cgColor
        cameraBtn.setTitleColor(.systemBlue, for: .normal)

        //Action for  UIButton
        cameraBtn.addTarget(self, action: #selector(cameraTapped), for: .touchUpInside)

        return cameraBtn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(cameraBtn)
    }

    func displayImages() {
        let swiftUIView = FullImageViewer(images: selectedImages)
        // Wrap it in a UIHostingController
        let hostingController = UIHostingController(rootView: swiftUIView)
        // Present it
        hostingController.modalPresentationStyle = .fullScreen
        self.present(hostingController, animated: true, completion: nil)
    }
}

extension ViewController: ImagePickerManagerDelegate {
    
    
    @objc func cameraTapped() {
        imagePickerManager = ImagePickerManager(
            presentationController: self,
            delegate: self,
            selectionLimit: 3
        )
        imagePickerManager.presentImagePickerOptions()
    }
    
    func imagePickerManager(_ manager: ImagePickerManager, didSelect images: [UIImage]) {
        print("Selected images:", images.count)
        DispatchQueue.main.async {
            if images.count > 0 {
                for img in images {
                    self.selectedImages.append((ImageConstant.setimagePropotional(img)))
                }
                
                self.displayImages()
            }
        }
    }
    
    func imagePickerManagerDidCancel(_ manager: ImagePickerManager) {
        print("Cancelled")
    }

}
