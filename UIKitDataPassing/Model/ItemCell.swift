// ItemCell.swift
// Shared table view cell used by all four list controllers.
// Kept in Model/ since it is a pure UI representation of Item.

import UIKit

final class ItemCell: UITableViewCell {

    static let reuseID = "ItemCell"

    private let titleLabel = UILabel()
    private let notesLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        accessoryType = .disclosureIndicator
        setupLayout()
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(with item: Item) {
        titleLabel.text = item.title
        notesLabel.text = item.notes
    }

    private func setupLayout() {
        titleLabel.font          = .systemFont(ofSize: 16, weight: .medium)
        notesLabel.font          = .systemFont(ofSize: 13)
        notesLabel.textColor     = .secondaryLabel
        notesLabel.numberOfLines = 1

        let stack = UIStackView(arrangedSubviews: [titleLabel, notesLabel])
        stack.axis      = .vertical
        stack.spacing   = 3
        stack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
        ])
    }
}
