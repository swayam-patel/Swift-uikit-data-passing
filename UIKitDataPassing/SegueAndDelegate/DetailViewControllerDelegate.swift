// DetailViewControllerDelegate.swift
// The delegate protocol lives in its own file because it is a
// standalone type — not owned by either the list or the detail controller.

import Foundation

protocol DetailViewControllerDelegate: AnyObject {
    func detailViewController(_ controller: SegueDetailViewController, didSave item: Item)
}
