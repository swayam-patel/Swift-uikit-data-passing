// SegueListViewController.swift
//
// PATTERN: SEGUE AND DELEGATE
// The classic storyboard UIKit pattern. If you're working in an
// existing codebase that uses storyboards, this is what you'll encounter.
//
// FORWARD:  Item set as an optional property in prepare(for:).
//           Arrives after init() but before viewDidLoad().
// BACKWARD: List conforms to the delegate protocol and receives
//           the updated item when the user saves.

import UIKit

final class SegueListViewController: UITableViewController {

    private var items = Item.samples

    // Defined as a constant to avoid stringly-typed bugs.
    // In a storyboard project this matches the segue identifier you set in IB.
    private let showDetailSegue = "ShowDetail"

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Segue and Delegate"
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
        // In a storyboard project a segue would fire automatically.
        // Here we simulate it by calling prepare(for:) manually.
        let detail = SegueDetailViewController()
        prepare(forDetail: detail, at: indexPath)
        navigationController?.pushViewController(detail, animated: true)
    }

    // MARK: - Forward Passing (simulates prepare(for:segue:))

    // In a storyboard project this would be:
    //   override func prepare(for segue: UIStoryboardSegue, sender: Any?) { ... }
    private func prepare(forDetail detail: SegueDetailViewController, at indexPath: IndexPath) {

        // ── FORWARD PASSING ──────────────────────────────────────────────────
        // The property is optional because it arrives after init().
        // The risk: if you forget to set it, it crashes at runtime —
        // there is no compiler warning. This is the main weakness of this pattern.
        detail.item            = items[indexPath.row]
        detail.sourceIndexPath = indexPath

        // ── BACKWARD SETUP ───────────────────────────────────────────────────
        // Set ourselves as the delegate so we receive the callback.
        // Must be weak — see DetailViewControllerDelegate.swift.
        detail.delegate = self
    }
}

// MARK: - DetailViewControllerDelegate (Backward Passing)

extension SegueListViewController: DetailViewControllerDelegate {
    func detailViewController(_ controller: SegueDetailViewController, didSave item: Item) {
        guard let indexPath = controller.sourceIndexPath else { return }

        // ── BACKWARD PASSING ─────────────────────────────────────────────────
        items[indexPath.row] = item
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
}
