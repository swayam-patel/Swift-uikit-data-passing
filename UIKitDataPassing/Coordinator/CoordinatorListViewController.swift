// CoordinatorListViewController.swift
// Intentionally thin — displays data and reports events.
// Has no knowledge of what happens after a row is tapped.

import UIKit

final class CoordinatorListViewController: UITableViewController {

    // Set by the coordinator, not hardcoded
    var items: [Item] = []
    var onItemSelected: ((Int) -> Void)?
    var coordinator: Coordinator?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Coordinator"
        navigationItem.largeTitleDisplayMode = .never
        tableView.register(ItemCell.self, forCellReuseIdentifier: ItemCell.reuseID)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
    }

    // MARK: - UITableViewDataSource

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ItemCell.reuseID, for: indexPath) as! ItemCell
        cell.configure(with: items[indexPath.row])
        return cell
    }

    // MARK: - UITableViewDelegate

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        // Just reports the index — knows nothing about what comes next
        onItemSelected?(indexPath.row)
    }
}
