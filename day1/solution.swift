import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try String(contentsOfFile: path, encoding: .utf8)
let ids = text.split(whereSeparator: \.isWhitespace).map { Int($0)! }

var counts: [Int: Int] = [:]
for id in ids {
    counts[id, default: 0] += 1
}
let idsByCount = counts.sorted { $0.value > $1.value }.map(\.key)

func product(_ values: ArraySlice<Int>) -> Int {
    values.reduce(1, *)
}

print("Part 1:", product(idsByCount.prefix(3)))
print("Part 2:", product(idsByCount.suffix(3)))
