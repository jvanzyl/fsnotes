//
//  TagItemTests.swift
//  FSNotesCore iOSTests
//
//  Unit tests for TagItem hierarchy building and flattening.
//

import XCTest
@testable import FSNotes_iOS

class TagItemTests: XCTestCase {

    // MARK: - Build Hierarchy Tests

    func testBuildHierarchy_EmptyInput() {
        let tags: [String] = []
        let hierarchy = TagItem.buildHierarchy(from: tags)
        XCTAssertTrue(hierarchy.isEmpty)
    }

    func testBuildHierarchy_SingleFlatTag() {
        let tags = ["work"]
        let hierarchy = TagItem.buildHierarchy(from: tags)

        XCTAssertEqual(hierarchy.count, 1)
        XCTAssertEqual(hierarchy[0].name, "work")
        XCTAssertEqual(hierarchy[0].fullPath, "work")
        XCTAssertEqual(hierarchy[0].depth, 0)
        XCTAssertTrue(hierarchy[0].children.isEmpty)
    }

    func testBuildHierarchy_MultipleFlatTags() {
        let tags = ["work", "personal", "todo"]
        let hierarchy = TagItem.buildHierarchy(from: tags)

        XCTAssertEqual(hierarchy.count, 3)
        XCTAssertEqual(hierarchy[0].name, "personal")  // sorted
        XCTAssertEqual(hierarchy[1].name, "todo")
        XCTAssertEqual(hierarchy[2].name, "work")
    }

    func testBuildHierarchy_SingleNestedTag() {
        let tags = ["work/projects/2024"]
        let hierarchy = TagItem.buildHierarchy(from: tags)

        XCTAssertEqual(hierarchy.count, 1)

        let work = hierarchy[0]
        XCTAssertEqual(work.name, "work")
        XCTAssertEqual(work.fullPath, "work")
        XCTAssertEqual(work.depth, 0)
        XCTAssertEqual(work.children.count, 1)

        let projects = work.children[0]
        XCTAssertEqual(projects.name, "projects")
        XCTAssertEqual(projects.fullPath, "work/projects")
        XCTAssertEqual(projects.depth, 1)
        XCTAssertEqual(projects.children.count, 1)

        let year = projects.children[0]
        XCTAssertEqual(year.name, "2024")
        XCTAssertEqual(year.fullPath, "work/projects/2024")
        XCTAssertEqual(year.depth, 2)
        XCTAssertTrue(year.children.isEmpty)
    }

    func testBuildHierarchy_MultipleNestedTags_SharedParent() {
        let tags = ["work/projects/2024", "work/meetings"]
        let hierarchy = TagItem.buildHierarchy(from: tags)

        XCTAssertEqual(hierarchy.count, 1)

        let work = hierarchy[0]
        XCTAssertEqual(work.name, "work")
        XCTAssertEqual(work.children.count, 2)

        // Children sorted: meetings, projects
        XCTAssertEqual(work.children[0].name, "meetings")
        XCTAssertEqual(work.children[1].name, "projects")

        let projects = work.children[1]
        XCTAssertEqual(projects.children.count, 1)
        XCTAssertEqual(projects.children[0].name, "2024")
    }

    func testBuildHierarchy_ParentRelationships() {
        let tags = ["work/projects"]
        let hierarchy = TagItem.buildHierarchy(from: tags)

        let work = hierarchy[0]
        let projects = work.children[0]

        XCTAssertNil(work.parent)
        XCTAssertIdentical(projects.parent, work)
    }

    func testBuildHierarchy_HasChildren() {
        let tags = ["work/projects"]
        let hierarchy = TagItem.buildHierarchy(from: tags)

        XCTAssertTrue(hierarchy[0].hasChildren)
        XCTAssertFalse(hierarchy[0].children[0].hasChildren)
    }

    // MARK: - Flatten Tests

    func testFlatten_SingleItem() {
        let tags = ["work"]
        let hierarchy = TagItem.buildHierarchy(from: tags)
        let flat = TagItem.flattenAll(hierarchy)

        XCTAssertEqual(flat.count, 1)
        XCTAssertEqual(flat[0].name, "work")
    }

    func testFlatten_NestedAllExpanded() {
        let tags = ["work/projects/2024"]
        let hierarchy = TagItem.buildHierarchy(from: tags)
        let flat = TagItem.flattenAll(hierarchy, expandedOnly: true)

        XCTAssertEqual(flat.count, 3)
        XCTAssertEqual(flat[0].name, "work")
        XCTAssertEqual(flat[0].depth, 0)
        XCTAssertEqual(flat[1].name, "projects")
        XCTAssertEqual(flat[1].depth, 1)
        XCTAssertEqual(flat[2].name, "2024")
        XCTAssertEqual(flat[2].depth, 2)
    }

    func testFlatten_CollapsedHidesChildren() {
        let tags = ["work/projects/2024"]
        let hierarchy = TagItem.buildHierarchy(from: tags)

        // Collapse the root
        hierarchy[0].isExpanded = false

        let flat = TagItem.flattenAll(hierarchy, expandedOnly: true)

        XCTAssertEqual(flat.count, 1)
        XCTAssertEqual(flat[0].name, "work")
    }

    func testFlatten_PartiallyCollapsed() {
        let tags = ["work/projects/2024"]
        let hierarchy = TagItem.buildHierarchy(from: tags)

        // Collapse "projects" but keep "work" expanded
        hierarchy[0].children[0].isExpanded = false

        let flat = TagItem.flattenAll(hierarchy, expandedOnly: true)

        XCTAssertEqual(flat.count, 2)
        XCTAssertEqual(flat[0].name, "work")
        XCTAssertEqual(flat[1].name, "projects")
        // "2024" should be hidden
    }

    func testFlatten_ExpandedOnlyFalse() {
        let tags = ["work/projects"]
        let hierarchy = TagItem.buildHierarchy(from: tags)
        hierarchy[0].isExpanded = false

        let flat = TagItem.flattenAll(hierarchy, expandedOnly: false)

        // Should include all items regardless of expansion state
        XCTAssertEqual(flat.count, 2)
    }

    // MARK: - All Descendant Paths Tests

    func testAllDescendantPaths_LeafNode() {
        let tags = ["work"]
        let hierarchy = TagItem.buildHierarchy(from: tags)
        let paths = hierarchy[0].allDescendantPaths()

        XCTAssertEqual(paths, ["work"])
    }

    func testAllDescendantPaths_ParentNode() {
        let tags = ["work/projects/2024", "work/meetings"]
        let hierarchy = TagItem.buildHierarchy(from: tags)

        let workPaths = hierarchy[0].allDescendantPaths()

        XCTAssertTrue(workPaths.contains("work"))
        XCTAssertTrue(workPaths.contains("work/meetings"))
        XCTAssertTrue(workPaths.contains("work/projects"))
        XCTAssertTrue(workPaths.contains("work/projects/2024"))
        XCTAssertEqual(workPaths.count, 4)
    }

    // MARK: - Expansion State from Set

    func testBuildHierarchy_WithExpandedTags() {
        let tags = ["work/projects/2024"]
        let expandedTags: Set<String> = ["work"]  // Only work is expanded

        let hierarchy = TagItem.buildHierarchy(from: tags, expandedTags: expandedTags)

        XCTAssertTrue(hierarchy[0].isExpanded)  // work
        XCTAssertFalse(hierarchy[0].children[0].isExpanded)  // projects
        XCTAssertFalse(hierarchy[0].children[0].children[0].isExpanded)  // 2024
    }

    func testBuildHierarchy_EmptyExpandedTags_AllExpanded() {
        let tags = ["work/projects"]
        let hierarchy = TagItem.buildHierarchy(from: tags, expandedTags: [])

        // Empty set means all expanded (default state)
        XCTAssertTrue(hierarchy[0].isExpanded)
        XCTAssertTrue(hierarchy[0].children[0].isExpanded)
    }
}
