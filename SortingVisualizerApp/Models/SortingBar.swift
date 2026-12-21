import Foundation

enum BarState {
    case unsorted, comparing, sorted, merging, completed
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
