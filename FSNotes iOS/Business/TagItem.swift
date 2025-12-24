//
//  TagItem.swift
//  FSNotes iOS
//
//  Created for hierarchical tag display in iOS sidebar.
//

import Foundation

/// Represents a tag in a hierarchical tree structure.
/// Tags like "work/projects/2024" are split into parent-child relationships.
class TagItem {
    /// Display name (last component): "2024"
    var name: String

    /// Full tag path: "work/projects/2024"
    var fullPath: String

    /// Nesting depth: 0 for root, 1 for first level, etc.
    var depth: Int

    /// Whether children are visible
    var isExpanded: Bool

    /// Child tags
    var children: [TagItem]

    /// Parent tag (weak to avoid retain cycles)
    weak var parent: TagItem?

    init(name: String, fullPath: String, depth: Int, isExpanded: Bool = true) {
        self.name = name
        self.fullPath = fullPath
        self.depth = depth
        self.isExpanded = isExpanded
        self.children = []
    }

    /// Whether this tag has children
    var hasChildren: Bool {
        return !children.isEmpty
    }

    /// Build a hierarchical tree from a flat list of tag strings.
    ///
    /// Example input: ["work/projects/2024", "work/meetings", "personal"]
    /// Returns a tree:
    /// - work (depth 0)
    ///   - projects (depth 1)
    ///     - 2024 (depth 2)
    ///   - meetings (depth 1)
    /// - personal (depth 0)
    ///
    /// - Parameter tags: Flat list of tag strings (may contain "/" for hierarchy)
    /// - Parameter expandedTags: Set of fullPaths that should be expanded
    /// - Returns: Array of root-level TagItems
    static func buildHierarchy(from tags: [String], expandedTags: Set<String> = []) -> [TagItem] {
        var rootItems: [TagItem] = []
        var pathToItem: [String: TagItem] = [:]

        // Sort tags to ensure parents are created before children
        let sortedTags = tags.sorted()

        for tag in sortedTags {
            let components = tag.components(separatedBy: "/")
            var currentPath = ""
            var parentItem: TagItem? = nil

            for (index, component) in components.enumerated() {
                if currentPath.isEmpty {
                    currentPath = component
                } else {
                    currentPath += "/" + component
                }

                // Check if this path already exists
                if let existingItem = pathToItem[currentPath] {
                    parentItem = existingItem
                    continue
                }

                // Create new item
                let isExpanded = expandedTags.isEmpty || expandedTags.contains(currentPath)
                let item = TagItem(
                    name: component,
                    fullPath: currentPath,
                    depth: index,
                    isExpanded: isExpanded
                )

                pathToItem[currentPath] = item

                if let parent = parentItem {
                    item.parent = parent
                    parent.children.append(item)
                } else {
                    rootItems.append(item)
                }

                parentItem = item
            }
        }

        return rootItems
    }

    /// Flatten the tree into an array, optionally hiding collapsed branches.
    ///
    /// - Parameter expandedOnly: If true, only include children of expanded nodes
    /// - Returns: Flat array of TagItems in display order
    func flattened(expandedOnly: Bool = true) -> [TagItem] {
        var result: [TagItem] = [self]

        if !expandedOnly || isExpanded {
            for child in children {
                result.append(contentsOf: child.flattened(expandedOnly: expandedOnly))
            }
        }

        return result
    }

    /// Flatten multiple root items
    static func flattenAll(_ roots: [TagItem], expandedOnly: Bool = true) -> [TagItem] {
        var result: [TagItem] = []
        for root in roots {
            result.append(contentsOf: root.flattened(expandedOnly: expandedOnly))
        }
        return result
    }

    /// Get all descendant full paths (for filtering notes by parent tag)
    func allDescendantPaths() -> [String] {
        var paths = [fullPath]
        for child in children {
            paths.append(contentsOf: child.allDescendantPaths())
        }
        return paths
    }
}
