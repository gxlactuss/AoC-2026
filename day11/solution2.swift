import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)

let itemNumber = 2026
let unbounded = Int.max / 4

struct Interval {
    var low: Int
    var high: Int
}

typealias IntervalSet = [Interval]

func normalized(_ intervals: IntervalSet) -> IntervalSet {
    var merged: IntervalSet = []
    for interval in intervals.sorted(by: { $0.low < $1.low }) where interval.low <= interval.high {
        if let last = merged.last, interval.low <= last.high + 1 {
            merged[merged.count - 1].high = max(last.high, interval.high)
        } else {
            merged.append(interval)
        }
    }
    return merged
}

func clipped(_ intervals: IntervalSet, to window: Interval) -> IntervalSet {
    normalized(intervals.map { Interval(low: max($0.low, window.low), high: min($0.high, window.high)) })
}

enum Operation {
    case add(Int)
    case subtractAccumulatorFrom(Int)

    func valuesBefore(_ results: IntervalSet) -> IntervalSet {
        switch self {
        case .add(let value):
            return normalized(results.map { Interval(low: $0.low - value, high: $0.high - value) })
        case .subtractAccumulatorFrom(let value):
            return normalized(results.map { Interval(low: value - $0.high, high: value - $0.low) })
        }
    }
}

struct Instruction {
    let operation: Operation
    let applies: Interval?

    var doesNotApply: Interval? {
        guard let applies else { return nil }
        if applies.low == -unbounded {
            return Interval(low: applies.high + 1, high: unbounded)
        }
        return Interval(low: -unbounded, high: applies.low - 1)
    }
}

func parseInstruction(_ line: Substring) -> Instruction? {
    let words = line.split(separator: " ").map(String.init)
    guard words.count >= 5 else { return nil }

    let operation: Operation
    if words[2] == "acc" {
        operation = .add(Int(words[4])!)
    } else {
        operation = .subtractAccumulatorFrom(Int(words[2])!)
    }

    var applies: Interval?
    if let ifIndex = words.firstIndex(of: "if") {
        let limit = Int(words[ifIndex + 3])!
        if words[ifIndex + 2] == "<" {
            applies = Interval(low: -unbounded, high: limit - 1)
        } else {
            applies = Interval(low: limit + 1, high: unbounded)
        }
    }
    return Instruction(operation: operation, applies: applies)
}

let program = text.split(whereSeparator: \.isNewline).compactMap(parseInstruction)

var startingValues: IntervalSet = [Interval(low: itemNumber, high: itemNumber)]
for instruction in program.reversed() {
    let ifExecuted = instruction.operation.valuesBefore(startingValues)
    guard let applies = instruction.applies, let skipped = instruction.doesNotApply else {
        startingValues = ifExecuted
        continue
    }
    let fromSkipping = clipped(startingValues, to: skipped)
    let fromExecuting = clipped(ifExecuted, to: applies)
    startingValues = normalized(fromSkipping + fromExecuting)
}

let count = startingValues.reduce(0) { $0 + $1.high - $1.low + 1 }
print(count)
