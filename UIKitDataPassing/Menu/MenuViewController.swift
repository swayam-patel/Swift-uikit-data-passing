// MenuViewController.swift
// The entry point of the app.
// Lists all four patterns — tap one to see it running live.

import UIKit

final class MenuViewController: UITableViewController {

    // Each entry describes a pattern and knows how to launch it
    private struct PatternEntry {
        let title: String
        let subtitle: String
        let launch: (UINavigationController) -> Void
    }
    
    // Stored strongly — coordinators are not retained by the navigation stack
    // and will be deallocated immediately if not held here.
    private var coordinator: ItemCoordinator?

    private lazy var patterns: [PatternEntry] = [
        PatternEntry(
            title: "Initialiser Injection",
            subtitle: "Forward via init · Backward via closure"
        ) { nav in
            nav.pushViewController(InitInjectionListViewController(), animated: true)
        },

        PatternEntry(
            title: "Segue and Delegate",
            subtitle: "Forward via property · Backward via delegate"
        ) { nav in
            nav.pushViewController(SegueListViewController(), animated: true)
        },

        PatternEntry(
            title: "Property and Closure",
            subtitle: "Forward via property · Backward via closure"
        ) { nav in
            nav.pushViewController(ClosureListViewController(), animated: true)
        },

        PatternEntry(
            title: "Coordinator",
            subtitle: "Navigation owned by a coordinator · Controllers decoupled"
        ) { [weak self] nav in
            let coordinator = ItemCoordinator(navigationController: nav)
            self?.coordinator = coordinator
            coordinator.start()
        }
    ]

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIKit Data Passing"
        tableView.register(PatternCell.self, forCellReuseIdentifier: PatternCell.reuseID)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 64
    }

    // MARK: - UITableViewDataSource

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        patterns.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell    = tableView.dequeueReusableCell(withIdentifier: PatternCell.reuseID, for: indexPath) as! PatternCell
        let pattern = patterns[indexPath.row]
        cell.configure(number: indexPath.row + 1, title: pattern.title, subtitle: pattern.subtitle)
        return cell
    }

    // MARK: - UITableViewDelegate

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let nav = navigationController else { return }
        patterns[indexPath.row].launch(nav)
    }
}

// MARK: - PatternCell

private final class PatternCell: UITableViewCell {

    static let reuseID = "PatternCell"

    private let numberLabel   = UILabel()
    private let titleLabel    = UILabel()
    private let subtitleLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        accessoryType = .disclosureIndicator
        setupLayout()
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(number: Int, title: String, subtitle: String) {
        numberLabel.text   = "\(number)"
        titleLabel.text    = title
        subtitleLabel.text = subtitle
    }

    private func setupLayout() {
        // Number badge
        numberLabel.font          = .systemFont(ofSize: 15, weight: .semibold)
        numberLabel.textColor     = .white
        numberLabel.textAlignment = .center
        numberLabel.backgroundColor = .systemBlue
        numberLabel.layer.cornerRadius = 14
        numberLabel.layer.masksToBounds = true
        numberLabel.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font          = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        subtitleLabel.font          = .systemFont(ofSize: 13)
        subtitleLabel.textColor     = .secondaryLabel
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textStack.axis    = .vertical
        textStack.spacing = 3
        textStack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(numberLabel)
        contentView.addSubview(textStack)

        NSLayoutConstraint.activate([
            numberLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            numberLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            numberLabel.widthAnchor.constraint(equalToConstant: 28),
            numberLabel.heightAnchor.constraint(equalToConstant: 28),

            textStack.leadingAnchor.constraint(equalTo: numberLabel.trailingAnchor, constant: 14),
            textStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            textStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            textStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
        ])
    }
}
