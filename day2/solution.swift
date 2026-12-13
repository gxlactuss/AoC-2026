import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try String(contentsOfFile: path, encoding: .utf8)

let colorIndex: [Character: Int] = ["r": 0, "o": 1, "y": 2, "g": 3, "b": 4, "v": 5]
let program = text.compactMap { colorIndex[$0] }

func distance(from position: Int, to target: Int) -> Int {
    (target - position + 5) % 6 + 1
}

func part1() -> Int {
    var position = 0
    var total = 0
    for target in program {
        total += distance(from: position, to: target)
        position = target
    }
    return total
}

func part2() -> Int {
    var remaining = [Int](repeating: 0, count: 6)
    for color in program {
        remaining[color] += 1
    }

    var position = 0
    var total = 0
    for _ in program {
        let available = (0..<6).filter { remaining[$0] > 0 }
        let target = available.max { distance(from: position, to: $0) < distance(from: position, to: $1) }!
        total += distance(from: position, to: target)
        remaining[target] -= 1
        position = target
    }
    return total
}

print("Part 1:", part1())
print("Part 2:", part2())
