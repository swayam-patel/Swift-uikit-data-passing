// ClosureListViewController.swift
//
// PATTERN: PROPERTY AND CLOSURE
// The modern UIKit approach for programmatic navigation.
// More lightweight than the delegate pattern — no protocol,
// no conformance, no separate delegate property.
// The callback sits right next to the navigation code.
//
// FORWARD:  Item set as a property before pushing.
// BACKWARD: Closure assigned before pushing fires when the user saves.

import UIKit

final class ClosureListViewController: UITableViewController {

    private var items = Item.samples

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Property and Closure"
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

        let detail = ClosureDetailViewController()

        // ── FORWARD PASSING ──────────────────────────────────────────────────
        detail.item = items[indexPath.row]

        // ── BACKWARD PASSING ─────────────────────────────────────────────────
        // The closure lives here, right at the call site.
        // You can see exactly what happens on save without jumping elsewhere.
        //
        // [weak self] is required because:
        //   - The list holds the detail (navigation stack)
        //   - The detail holds this closure (stored property)
        //   - This closure captures the list
        //   → Without [weak self]: cycle, neither is ever released
        detail.onSave = { [weak self] updatedItem in
            self?.items[indexPath.row] = updatedItem
            self?.tableView.reloadRows(at: [indexPath], with: .automatic)
        }

        navigationController?.pushViewController(detail, animated: true)
    }
}
