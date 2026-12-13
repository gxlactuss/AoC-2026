import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)

let itemNumber = 2026

enum Operation {
    case add(Int)
    case subtractAccumulatorFrom(Int)
}

enum Condition {
    case accumulatorBelow(Int)
    case accumulatorAbove(Int)

    func isMet(by accumulator: Int) -> Bool {
        switch self {
        case .accumulatorBelow(let limit): return accumulator < limit
        case .accumulatorAbove(let limit): return accumulator > limit
        }
    }
}

struct Instruction {
    let operation: Operation
    let condition: Condition?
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

    var condition: Condition?
    if let ifIndex = words.firstIndex(of: "if") {
        let limit = Int(words[ifIndex + 3])!
        condition = words[ifIndex + 2] == "<" ? .accumulatorBelow(limit) : .accumulatorAbove(limit)
    }
    return Instruction(operation: operation, condition: condition)
}

let program = text.split(whereSeparator: \.isNewline).compactMap(parseInstruction)

var accumulator = itemNumber
for instruction in program {
    if let condition = instruction.condition, !condition.isMet(by: accumulator) { continue }
    switch instruction.operation {
    case .add(let value): accumulator += value
    case .subtractAccumulatorFrom(let value): accumulator = value - accumulator
    }
}
print(accumulator)
