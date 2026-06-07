// InitInjectionListViewController.swift
//
// PATTERN: INITIALISER INJECTION
// The cleanest forward-passing pattern. The detail controller cannot
// be created without the data it needs — the compiler enforces this.
//
// FORWARD:  Item passed directly in the detail controller's init.
//           No optionals. No timing issues.
// BACKWARD: Closure passed in init fires when the user saves.

import UIKit

final class InitInjectionListViewController: UITableViewController {

    private var items = Item.samples

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Initialiser Injection"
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

        // ── FORWARD PASSING ──────────────────────────────────────────────────
        // The detail controller is created with the item directly in its init.
        // It is impossible to create it without providing the data.
        // No optional unwrapping needed inside the detail controller.
        let detail = InitInjectionDetailViewController(item: items[indexPath.row]) { [weak self] updatedItem in

            // ── BACKWARD PASSING ─────────────────────────────────────────────
            // This closure fires when the user taps Save.
            // [weak self] prevents a retain cycle — see AntiPatterns in the README.
            self?.items[indexPath.row] = updatedItem
            self?.tableView.reloadRows(at: [indexPath], with: .automatic)
        }

        navigationController?.pushViewController(detail, animated: true)
    }
}
