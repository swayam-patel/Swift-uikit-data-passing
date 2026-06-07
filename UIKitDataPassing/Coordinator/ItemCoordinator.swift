// ItemCoordinator.swift
//
// PATTERN: COORDINATOR
// The coordinator owns all navigation and data passing.
// Neither the list nor the detail controller knows the other exists.
// They only communicate with the coordinator — never with each other.
//
// This solves the coupling problem in patterns 1-3:
//   In those patterns the list creates and knows about the detail.
//   Here, neither controller knows what comes next — they just
//   report events and let the coordinator decide.

import UIKit

protocol Coordinator: AnyObject {
    var navigationController: UINavigationController { get }
    func start()
}

final class ItemCoordinator: Coordinator {

    let navigationController: UINavigationController

    // The coordinator is the single source of truth for the data.
    // View controllers receive copies — they do not own the array.
    private var items = Item.samples

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    // MARK: - Start

    func start() {
        let list = CoordinatorListViewController()

        // ── FORWARD: coordinator gives list its data ──────────────────────────
        list.items = items

        // ── The list reports events — coordinator decides what to do ──────────
        list.onItemSelected = { [weak self] index in
            self?.showDetail(for: index)
        }

        navigationController.pushViewController(list, animated: true)
    }

    // MARK: - Navigation

    private func showDetail(for index: Int) {
        let detail = CoordinatorDetailViewController()

        // ── FORWARD: coordinator passes the item to the detail ────────────────
        detail.item = items[index]

        // ── BACKWARD: coordinator receives the update and bridges the two ─────
        detail.onSave = { [weak self] updatedItem in
            guard let self else { return }

            // Update the coordinator's source of truth
            self.items[index] = updatedItem

            // Tell the list to refresh — it has no idea detail exists,
            // the coordinator is the bridge between them
            if let list = self.navigationController.viewControllers
                .first(where: { $0 is CoordinatorListViewController }) as? CoordinatorListViewController {
                list.items = self.items
                list.tableView.reloadRows(
                    at: [IndexPath(row: index, section: 0)],
                    with: .automatic
                )
            }
        }

        navigationController.pushViewController(detail, animated: true)
    }
}
