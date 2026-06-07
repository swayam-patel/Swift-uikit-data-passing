// CoordinatorDetailViewController.swift
// Intentionally thin — displays an item and reports when it is saved.
// Has no knowledge of the list controller or anything above it.

import UIKit

final class CoordinatorDetailViewController: UIViewController {

    var item: Item?
    var onSave: ((Item) -> Void)?

    private let titleField = UITextField()
    private let notesField = UITextView()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = item?.title ?? "Detail"
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .save, target: self, action: #selector(saveTapped)
        )
        setupLayout()
        populateFields()
    }

    // MARK: - Actions

    @objc private func saveTapped() {
        guard let original = item else { return }
        let updated = Item(
            id:    original.id,
            title: titleField.text?.trimmingCharacters(in: .whitespaces) ?? original.title,
            notes: notesField.text?.trimmingCharacters(in: .whitespaces) ?? original.notes
        )
        // Just reports the save — knows nothing about the list
        onSave?(updated)
        navigationController?.popViewController(animated: true)
    }

    // MARK: - Layout

    private func populateFields() {
        titleField.text = item?.title
        notesField.text = item?.notes
    }

    private func setupLayout() {
        let titleLabel = makeLabel("Title")
        let notesLabel = makeLabel("Notes")

        titleField.borderStyle   = .roundedRect
        titleField.font          = .systemFont(ofSize: 16)

        notesField.layer.borderColor  = UIColor.systemGray4.cgColor
        notesField.layer.borderWidth  = 1
        notesField.layer.cornerRadius = 8
        notesField.font               = .systemFont(ofSize: 16)
        notesField.isScrollEnabled    = false

        let stack = UIStackView(arrangedSubviews: [titleLabel, titleField, notesLabel, notesField])
        stack.axis    = .vertical
        stack.spacing = 8
        stack.setCustomSpacing(16, after: titleField)
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            notesField.heightAnchor.constraint(greaterThanOrEqualToConstant: 100),
        ])
    }

    private func makeLabel(_ text: String) -> UILabel {
        let label       = UILabel()
        label.text      = text
        label.font      = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = .secondaryLabel
        return label
    }
}
