import UIKit

final class NewAssetViewController: UIViewController {

    // MARK: - State
    private var capturedImages: [UIImage] = []
    private let maxPhotos = 4

    // MARK: - Subviews
    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let cameraPlaceholder: UIButton = {
        let config = UIImage.SymbolConfiguration(pointSize: 36, weight: .light)
        let img = UIImage(systemName: "camera.fill", withConfiguration: config)
        var btn = UIButton(type: .system)
        btn.setImage(img, for: .normal)
        btn.backgroundColor = UIColor.secondarySystemBackground
        btn.tintColor = .systemGray2
        btn.layer.cornerRadius = 12
        btn.layer.masksToBounds = true
        return btn
    }()

    private let photoStrip: UIScrollView = {
        let sv = UIScrollView()
        sv.showsHorizontalScrollIndicator = false
        sv.isHidden = true
        return sv
    }()
    private let photoStack: UIStackView = {
        let sv = UIStackView()
        sv.axis = .horizontal
        sv.spacing = 8
        sv.alignment = .center
        return sv
    }()

    private let nsnField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "e.g. 1005-01-234-5678"
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .allCharacters
        tf.autocorrectionType = .no
        tf.font = UIFont.monospacedSystemFont(ofSize: 16, weight: .regular)
        tf.returnKeyType = .done
        return tf
    }()

    private let conditionControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: Constants.Condition.allCases.map { $0.rawValue })
        sc.selectedSegmentIndex = 0
        return sc
    }()

    private let notesField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Optional"
        tf.borderStyle = .roundedRect
        tf.returnKeyType = .done
        return tf
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "New Asset"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancel)
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Save", style: .done, target: self, action: #selector(save)
        )
        setupLayout()
        cameraPlaceholder.addTarget(self, action: #selector(addPhoto), for: .touchUpInside)
        nsnField.delegate = self
        notesField.delegate = self
    }

    // MARK: - Layout

    private func setupLayout() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false

        photoStrip.addSubview(photoStack)
        photoStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            photoStack.topAnchor.constraint(equalTo: photoStrip.topAnchor),
            photoStack.leadingAnchor.constraint(equalTo: photoStrip.leadingAnchor),
            photoStack.trailingAnchor.constraint(equalTo: photoStrip.trailingAnchor),
            photoStack.bottomAnchor.constraint(equalTo: photoStrip.bottomAnchor),
            photoStack.heightAnchor.constraint(equalTo: photoStrip.heightAnchor),
        ])

        let photoLabel = sectionLabel("PHOTOS")
        let nsnLabel   = sectionLabel("NSN / LSN")
        let condLabel  = sectionLabel("CONDITION")
        let notesLabel = sectionLabel("NOTES")

        [photoLabel, cameraPlaceholder, photoStrip,
         nsnLabel, nsnField,
         condLabel, conditionControl,
         notesLabel, notesField].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            photoLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            photoLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),

            cameraPlaceholder.topAnchor.constraint(equalTo: photoLabel.bottomAnchor, constant: 8),
            cameraPlaceholder.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            cameraPlaceholder.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            cameraPlaceholder.heightAnchor.constraint(equalToConstant: 120),

            photoStrip.topAnchor.constraint(equalTo: photoLabel.bottomAnchor, constant: 8),
            photoStrip.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            photoStrip.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            photoStrip.heightAnchor.constraint(equalToConstant: 100),

            nsnLabel.topAnchor.constraint(equalTo: cameraPlaceholder.bottomAnchor, constant: 28),
            nsnLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),

            nsnField.topAnchor.constraint(equalTo: nsnLabel.bottomAnchor, constant: 8),
            nsnField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            nsnField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            condLabel.topAnchor.constraint(equalTo: nsnField.bottomAnchor, constant: 28),
            condLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),

            conditionControl.topAnchor.constraint(equalTo: condLabel.bottomAnchor, constant: 8),
            conditionControl.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            conditionControl.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            notesLabel.topAnchor.constraint(equalTo: conditionControl.bottomAnchor, constant: 28),
            notesLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),

            notesField.topAnchor.constraint(equalTo: notesLabel.bottomAnchor, constant: 8),
            notesField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            notesField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            notesField.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40),
        ])
    }

    private func sectionLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        l.textColor = .secondaryLabel
        return l
    }

    // MARK: - Photo strip update

    private func refreshPhotoStrip() {
        photoStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        for (index, image) in capturedImages.enumerated() {
            let container = UIView()
            container.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                container.widthAnchor.constraint(equalToConstant: 80),
                container.heightAnchor.constraint(equalToConstant: 80),
            ])

            let iv = UIImageView(image: image)
            iv.contentMode = .scaleAspectFill
            iv.layer.cornerRadius = 8
            iv.layer.masksToBounds = true
            iv.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(iv)
            NSLayoutConstraint.activate([
                iv.topAnchor.constraint(equalTo: container.topAnchor),
                iv.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                iv.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                iv.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            ])

            let removeBtn = UIButton(type: .system)
            removeBtn.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
            removeBtn.tintColor = .white
            removeBtn.tag = index
            removeBtn.translatesAutoresizingMaskIntoConstraints = false
            removeBtn.addTarget(self, action: #selector(removePhoto(_:)), for: .touchUpInside)
            container.addSubview(removeBtn)
            NSLayoutConstraint.activate([
                removeBtn.topAnchor.constraint(equalTo: container.topAnchor, constant: 2),
                removeBtn.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -2),
                removeBtn.widthAnchor.constraint(equalToConstant: 22),
                removeBtn.heightAnchor.constraint(equalToConstant: 22),
            ])

            photoStack.addArrangedSubview(container)
        }

        if capturedImages.count < maxPhotos {
            let addBtn = UIButton(type: .system)
            addBtn.setImage(UIImage(systemName: "plus.circle.fill"), for: .normal)
            addBtn.tintColor = Constants.Colors.accent
            addBtn.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                addBtn.widthAnchor.constraint(equalToConstant: 44),
                addBtn.heightAnchor.constraint(equalToConstant: 44),
            ])
            addBtn.addTarget(self, action: #selector(addPhoto), for: .touchUpInside)
            photoStack.addArrangedSubview(addBtn)
        }

        let hasPhotos = !capturedImages.isEmpty
        cameraPlaceholder.isHidden = hasPhotos
        photoStrip.isHidden = !hasPhotos

        // Keep nsnLabel anchored to whichever is visible
        if let nsnLabel = contentView.subviews.first(where: { ($0 as? UILabel)?.text == "NSN / LSN" }) {
            nsnLabel.translatesAutoresizingMaskIntoConstraints = false
        }
    }

    // MARK: - Actions

    @objc private func addPhoto() {
        guard capturedImages.count < maxPhotos else { return }
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera)
            ? .camera : .photoLibrary
        present(picker, animated: true)
    }

    @objc private func removePhoto(_ sender: UIButton) {
        capturedImages.remove(at: sender.tag)
        refreshPhotoStrip()
    }

    @objc private func save() {
        let nsn = (nsnField.text ?? "").trimmingCharacters(in: .whitespaces)
        guard !nsn.isEmpty else {
            let alert = UIAlertController(
                title: "NSN Required",
                message: "Please enter a National Stock Number.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        let condition = Constants.Condition.allCases[conditionControl.selectedSegmentIndex].rawValue
        let notes = (notesField.text ?? "").trimmingCharacters(in: .whitespaces)
        AssetDittoManager.shared.insertAsset(nsn: nsn, condition: condition, notes: notes, images: capturedImages)
        dismiss(animated: true)
    }

    @objc private func cancel() { dismiss(animated: true) }
}

// MARK: - UIImagePickerControllerDelegate

extension NewAssetViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(
        _ picker: UIImagePickerController,
        didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
    ) {
        picker.dismiss(animated: true)
        guard let image = info[.originalImage] as? UIImage else { return }
        capturedImages.append(image)
        refreshPhotoStrip()
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}

// MARK: - UITextFieldDelegate

extension NewAssetViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
