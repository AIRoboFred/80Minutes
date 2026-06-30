import Foundation

enum WalkState: Equatable {
    case dormant
    case countdown(secondsRemaining: Int)
    case snoozed(secondsRemaining: Int)
    case overdue(secondsElapsed: Int)
    case walking(secondsElapsed: Int)

    var timeValue: Int {
        switch self {
        case .dormant:                       return 0
        case .countdown(let s):              return s
        case .snoozed(let s):               return s
        case .overdue(let s):               return s
        case .walking(let s):               return s
        }
    }

    var isOverdue: Bool {
        if case .overdue = self { return true }
        return false
    }

    var isWalking: Bool {
        if case .walking = self { return true }
        return false
    }
}
