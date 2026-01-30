//
//  CameraViewController.swift
//  Camera_Swift
//
//  Created by Koneti Santhosh on 30/01/26.
//

import Foundation
import UIKit
import AVFoundation

protocol CameraViewControllerDelegate: AnyObject {
    func cameraViewController(_ controller: CameraViewController, didCapture images: [UIImage])
}

final class CameraViewController: UIViewController {

    weak var delegate: CameraViewControllerDelegate?
    var selectionLimit: Int = 3

    private let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "camera.session.queue")

    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var capturedImages: [UIImage] = []

    private let shutterButton = UIButton()
    private let doneButton = UIButton()
    private let cancelButton = UIButton()
    private let countLabel = UILabel()

    private var previewCollectionView: UICollectionView!

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupCamera()
        setupUI()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        sessionQueue.async {
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }

    // MARK: - Camera Setup
    private func setupCamera() {
        sessionQueue.async {
            self.session.beginConfiguration()
            self.session.sessionPreset = .photo

            guard
                let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                let input = try? AVCaptureDeviceInput(device: device),
                self.session.canAddInput(input)
            else { return }

            self.session.addInput(input)

            if self.session.canAddOutput(self.output) {
                self.session.addOutput(self.output)
            }

            self.session.commitConfiguration()
            self.session.startRunning()
        }

        previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = view.bounds
        view.layer.insertSublayer(previewLayer, at: 0)
    }

    // MARK: - UI
    private func setupUI() {

        // Cancel
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)

        // Done
        doneButton.setTitle("Done", for: .normal)
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)

        // Counter
        countLabel.textColor = .white
        countLabel.font = .boldSystemFont(ofSize: 16)
        updateCount()

        // Shutter
        shutterButton.backgroundColor = .white
        shutterButton.layer.cornerRadius = 35
        shutterButton.addTarget(self, action: #selector(capturePhoto), for: .touchUpInside)

        // Preview Collection
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 60, height: 60)
        layout.minimumLineSpacing = 8

        previewCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        previewCollectionView.backgroundColor = .clear
        previewCollectionView.dataSource = self
        previewCollectionView.delegate = self
        previewCollectionView.register(PreviewCell.self, forCellWithReuseIdentifier: "PreviewCell")

        [cancelButton, doneButton, countLabel, shutterButton, previewCollectionView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        NSLayoutConstraint.activate([
            cancelButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            cancelButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),

            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            doneButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),

            countLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            countLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),

            shutterButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            shutterButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            shutterButton.widthAnchor.constraint(equalToConstant: 70),
            shutterButton.heightAnchor.constraint(equalToConstant: 70),

            previewCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            previewCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            previewCollectionView.bottomAnchor.constraint(equalTo: shutterButton.topAnchor, constant: -15),
            previewCollectionView.heightAnchor.constraint(equalToConstant: 70)
        ])
    }

    // MARK: - Actions
    @objc private func capturePhoto() {
        guard capturedImages.count < selectionLimit else { return }
        animateShutter()
        output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
    }

    @objc private func doneTapped() {
        guard !capturedImages.isEmpty else { return }
        delegate?.cameraViewController(self, didCapture: capturedImages)
        dismiss(animated: true)
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    private func updateCount() {
        countLabel.text = "\(capturedImages.count)/\(selectionLimit)"
        shutterButton.isEnabled = capturedImages.count < selectionLimit
        shutterButton.alpha = shutterButton.isEnabled ? 1 : 0.4
    }

    private func animateShutter() {
        let flash = UIView(frame: view.bounds)
        flash.backgroundColor = .white
        flash.alpha = 0
        view.addSubview(flash)

        UIView.animate(withDuration: 0.1, animations: {
            flash.alpha = 1
        }) { _ in
            UIView.animate(withDuration: 0.2, animations: {
                flash.alpha = 0
            }) { _ in
                flash.removeFromSuperview()
            }
        }
    }
}


extension CameraViewController: AVCapturePhotoCaptureDelegate {

    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        guard
            let data = photo.fileDataRepresentation(),
            let image = UIImage(data: data)
        else { return }

        capturedImages.append(image)
        previewCollectionView.reloadData()
        updateCount()
    }
}


final class PreviewCell: UICollectionViewCell {

    let imageView = UIImageView()
    let removeButton = UIButton(type: .custom)

    override init(frame: CGRect) {
        super.init(frame: frame)

        imageView.frame = contentView.bounds
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 6
        contentView.addSubview(imageView)

        removeButton.setTitle("✕", for: .normal)
        removeButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        removeButton.layer.cornerRadius = 10
        removeButton.frame = CGRect(x: 38, y: -5, width: 20, height: 20)
        contentView.addSubview(removeButton)
    }

    required init?(coder: NSCoder) {
        fatalError()
    }
}


extension CameraViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        capturedImages.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "PreviewCell",
            for: indexPath
        ) as! PreviewCell

        cell.imageView.image = capturedImages[indexPath.item]
        cell.removeButton.tag = indexPath.item
        cell.removeButton.addTarget(self, action: #selector(removeImage(_:)), for: .touchUpInside)
        return cell
    }

    @objc private func removeImage(_ sender: UIButton) {
        capturedImages.remove(at: sender.tag)
        previewCollectionView.reloadData()
        updateCount()
    }
}
