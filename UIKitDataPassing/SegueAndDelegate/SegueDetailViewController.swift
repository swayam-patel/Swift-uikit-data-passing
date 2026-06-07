// SegueDetailViewController.swift

import UIKit

final class SegueDetailViewController: UIViewController {

    // ── FORWARD: optional because it arrives after init, before viewDidLoad ──
    // In storyboard code you'd often see `var item: Item!` (implicitly unwrapped).
    // Both are a smell — there's no compile-time safety. Compare with
    // InitInjectionDetailViewController where item is a non-optional constant.
    var item: Item?
    var sourceIndexPath: IndexPath?

    // ── BACKWARD: weak to break the retain cycle ──────────────────────────
    // List → Detail: strong (navigation stack holds it)
    // Detail → List via delegate: MUST be weak
    // Without weak, neither controller is ever released.
    weak var delegate: DetailViewControllerDelegate?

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
        // ── BACKWARD PASSING ─────────────────────────────────────────────────
        delegate?.detailViewController(self, didSave: updated)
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
