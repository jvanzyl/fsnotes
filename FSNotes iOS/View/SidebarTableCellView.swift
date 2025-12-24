//
//  SidebarTableCellView.swift
//  FSNotes iOS
//
//  Created by Oleksandr Glushchenko on 5/5/18.
//  Copyright © 2018 Oleksandr Glushchenko. All rights reserved.
//

import UIKit

class SidebarTableCellView: UITableViewCell {
    @IBOutlet weak var icon: UIImageView!
    @IBOutlet weak var label: UILabel!
    @IBOutlet weak var labelConstraint: NSLayoutConstraint!

    public var sidebarItem: SidebarItem?

    /// Disclosure button for hierarchical tags (lazy created)
    private var disclosureButton: UIButton?

    /// Callback for when disclosure button is tapped
    public var onDisclosureTapped: (() -> Void)?

    /// Base left constraint value (before depth indentation)
    private let baseIndent: CGFloat = 11

    /// Indentation per depth level
    private let depthIndent: CGFloat = 16

    func configure(sidebarItem: SidebarItem) {
        self.sidebarItem = sidebarItem

        self.icon.constraints[1].constant = 21
        icon.image = sidebarItem.icon

        var font = UIFont.systemFont(ofSize: 15)

        if sidebarItem.type == .Project ||
            sidebarItem.type == .ProjectEncryptedLocked ||
            sidebarItem.type == .ProjectEncryptedUnlocked ||
            sidebarItem.type == .Tag {
            font = UIFont.systemFont(ofSize: 14)
        }

        let fontMetrics = UIFontMetrics(forTextStyle: .title3)
        font = fontMetrics.scaledFont(for: font)

        label.font = font
        label.text = sidebarItem.name

        // Apply hierarchical tag indentation
        if sidebarItem.type == .Tag {
            let depthOffset = CGFloat(sidebarItem.tagDepth) * depthIndent
            self.labelConstraint.constant = baseIndent + depthOffset

            // Show disclosure indicator for parent tags
            configureDisclosure(hasChildren: sidebarItem.tagHasChildren,
                                isExpanded: sidebarItem.tagIsExpanded)
        } else {
            self.labelConstraint.constant = baseIndent
            hideDisclosure()
        }
    }

    /// Configure disclosure button visibility and state
    private func configureDisclosure(hasChildren: Bool, isExpanded: Bool) {
        if hasChildren {
            if disclosureButton == nil {
                createDisclosureButton()
            }
            disclosureButton?.isHidden = false

            // Update chevron direction
            let chevronName = isExpanded ? "chevron.down" : "chevron.right"
            let config = UIImage.SymbolConfiguration(pointSize: 10, weight: .medium)
            let chevronImage = UIImage(systemName: chevronName, withConfiguration: config)
            disclosureButton?.setImage(chevronImage, for: .normal)
        } else {
            hideDisclosure()
        }
    }

    /// Create the disclosure button
    private func createDisclosureButton() {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.tintColor = .secondaryLabel
        button.addTarget(self, action: #selector(disclosureTapped), for: .touchUpInside)

        contentView.addSubview(button)

        NSLayoutConstraint.activate([
            button.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            button.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            button.widthAnchor.constraint(equalToConstant: 24),
            button.heightAnchor.constraint(equalToConstant: 24)
        ])

        disclosureButton = button
    }

    /// Hide the disclosure button
    private func hideDisclosure() {
        disclosureButton?.isHidden = true
    }

    @objc private func disclosureTapped() {
        onDisclosureTapped?()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onDisclosureTapped = nil
        hideDisclosure()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.selectedBackgroundView?.backgroundColor = UIColor.currentSidebarCell
        self.selectedBackgroundView?.frame = CGRect(x: 0, y: 0, width: 5, height: 40)
    }
}
