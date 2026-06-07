// InitInjectionDetailViewController.swift

import UIKit

final class InitInjectionDetailViewController: UIViewController {

    // ── Both are constants — they are set once, in init, and never change ────
    private var item: Item
    private let onSave: (Item) -> Void

    private let titleField = UITextField()
    private let notesField = UITextView()

    // ── DESIGNATED INIT ──────────────────────────────────────────────────────
    // The compiler will not allow this controller to be created without
    // an item and a save callback. No optional properties needed.
    init(item: Item, onSave: @escaping (Item) -> Void) {
        self.item   = item
        self.onSave = onSave
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("Use init(item:onSave:)") }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = item.title
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .save, target: self, action: #selector(saveTapped)
        )
        setupLayout()
        populateFields()
    }

    // MARK: - Actions

    @objc private func saveTapped() {
        let updated = Item(
            id:    item.id,
            title: titleField.text?.trimmingCharacters(in: .whitespaces) ?? item.title,
            notes: notesField.text?.trimmingCharacters(in: .whitespaces) ?? item.notes
        )
        // ── BACKWARD PASSING ─────────────────────────────────────────────────
        onSave(updated)
        navigationController?.popViewController(animated: true)
    }

    // MARK: - Layout

    private func populateFields() {
        titleField.text = item.title
        notesField.text = item.notes
    }

    private func setupLayout() {
        let titleLabel = makeLabel("Title")
        let notesLabel = makeLabel("Notes")

        titleField.borderStyle     = .roundedRect
        titleField.font            = .systemFont(ofSize: 16)
        titleField.returnKeyType   = .next

        notesField.layer.borderColor  = UIColor.systemGray4.cgColor
        notesField.layer.borderWidth  = 1
        notesField.layer.cornerRadius = 8
        notesField.font               = .systemFont(ofSize: 16)
        notesField.isScrollEnabled    = false

        let stack = UIStackView(arrangedSubviews: [titleLabel, titleField, notesLabel, notesField])
        stack.axis      = .vertical
        stack.spacing   = 8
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
