import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try String(contentsOfFile: path, encoding: .utf8)

let grid = text.split(separator: "\n").filter { !$0.allSatisfy(\.isWhitespace) }.map { Array($0) }

struct Point: Hashable {
    let x: Int
    let y: Int
}

func countSquares() -> Int {
    let h = grid.count
    let w = grid.first?.count ?? 0
    var n = 0
    for r in 0..<h {
        for c in 0..<w where grid[r][c] == "#" {
            let maxK = min(h - r, w - c)
            if maxK < 2 { continue }
            for k in 1..<maxK where grid[r][c + k] == "#" && grid[r + k][c] == "#" && grid[r + k][c + k] == "#" {
                n += 1
            }
        }
    }
    return n
}

func countRotated() -> Int {
    var trees = Set<Point>()
    for (y, row) in grid.enumerated() {
        for (x, ch) in row.enumerated() where ch == "#" {
            trees.insert(Point(x: x, y: y))
        }
    }
    var n = 0
    for p in trees {
        for q in trees {
            let a = q.x - p.x
            let b = q.y - p.y
            if a > 0 && b >= 0 {
                if trees.contains(Point(x: q.x - b, y: q.y + a)) && trees.contains(Point(x: p.x - b, y: p.y + a)) {
                    n += 1
                }
            }
        }
    }
    return n
}

print("Part 1:", countSquares())
print("Part 2:", countRotated())
