import Foundation

enum BarState: CaseIterable {
    case unsorted, comparing, merging, sorted, completed
}

struct SortingBar: Identifiable {
    let id: UUID
    var value: Int
    var state: BarState = .unsorted

    init(id: UUID = UUID(), value: Int, state: BarState = .unsorted) {
        self.id = id
        self.value = value
        self.state = state
    }
}
