import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)
let grid = text.split(whereSeparator: \.isNewline).map { Array($0) }
let height = grid.count
let width = grid[0].count
let cellCount = height * width

enum Direction: Int, CaseIterable {
    case up, down, left, right

    var rowStep: Int { [-1, 1, 0, 0][rawValue] }
    var columnStep: Int { [0, 0, -1, 1][rawValue] }
    var opposite: Direction { [.down, .up, .right, .left][rawValue] }
}

struct Tile {
    let symbol: Character
    let openings: [Direction]
    let printTime: Int
}

let tiles = [
    Tile(symbol: "|", openings: [.up, .down], printTime: 2),
    Tile(symbol: "-", openings: [.left, .right], printTime: 3),
    Tile(symbol: "F", openings: [.down, .right], printTime: 5),
    Tile(symbol: "7", openings: [.down, .left], printTime: 7),
    Tile(symbol: "L", openings: [.up, .right], printTime: 11),
    Tile(symbol: "J", openings: [.up, .left], printTime: 13),
]
let allTilesMask = (1 << tiles.count) - 1

var tilesOpening = [Int](repeating: 0, count: 4)
for direction in Direction.allCases {
    for (tileIndex, tile) in tiles.enumerated() where tile.openings.contains(direction) {
        tilesOpening[direction.rawValue] |= 1 << tileIndex
    }
}

var isObstruction = [Bool](repeating: false, count: cellCount)
var initialMasks = [Int](repeating: 0, count: cellCount)
var traceCount = 0

for row in 0..<height {
    for column in 0..<width {
        let cell = row * width + column
        let symbol = grid[row][column]
        if symbol == "#" {
            isObstruction[cell] = true
            continue
        }
        traceCount += 1
        if symbol == "." {
            initialMasks[cell] = allTilesMask
        } else {
            initialMasks[cell] = 1 << tiles.firstIndex { $0.symbol == symbol }!
        }
    }
}

var neighborTable = [Int](repeating: -1, count: cellCount * 4)
for row in 0..<height {
    for column in 0..<width {
        for direction in Direction.allCases {
            let neighborRow = row + direction.rowStep
            let neighborColumn = column + direction.columnStep
            let inside = neighborRow >= 0 && neighborRow < height && neighborColumn >= 0 && neighborColumn < width
            if inside && !isObstruction[neighborRow * width + neighborColumn] {
                neighborTable[(row * width + column) * 4 + direction.rawValue] = neighborRow * width + neighborColumn
            }
        }
    }
}

func neighbor(of cell: Int, _ direction: Direction) -> Int? {
    let value = neighborTable[cell * 4 + direction.rawValue]
    return value >= 0 ? value : nil
}

func isDecided(_ mask: Int) -> Bool {
    mask.nonzeroBitCount == 1
}

func tileIndex(of mask: Int) -> Int {
    mask.trailingZeroBitCount
}

func narrowByNeighbors(_ masks: inout [Int]) -> Bool {
    var changed = true
    while changed {
        changed = false
        for cell in 0..<cellCount where !isObstruction[cell] {
            var mask = masks[cell]
            for direction in Direction.allCases {
                var canConnect = false
                var mustConnect = false
                if let other = neighbor(of: cell, direction) {
                    let connectingBack = masks[other] & tilesOpening[direction.opposite.rawValue]
                    canConnect = connectingBack != 0
                    mustConnect = connectingBack == masks[other]
                }
                if !canConnect { mask &= ~tilesOpening[direction.rawValue] }
                if mustConnect { mask &= tilesOpening[direction.rawValue] }
            }
            if mask == 0 { return false }
            if mask != masks[cell] {
                masks[cell] = mask
                changed = true
            }
        }
    }
    return true
}

func hasClosedLoopMissingTraces(_ masks: [Int]) -> Bool {
    var visited = [Bool](repeating: false, count: cellCount)
    for start in 0..<cellCount where !isObstruction[start] && !visited[start] && isDecided(masks[start]) {
        visited[start] = true
        var loopLength = 1
        var closed = false

        for firstDirection in tiles[tileIndex(of: masks[start])].openings {
            var current = start
            var direction = firstDirection
            while true {
                guard let next = neighbor(of: current, direction), isDecided(masks[next]) else { break }
                if next == start { closed = true; break }
                if visited[next] { break }
                visited[next] = true
                loopLength += 1
                current = next
                let cameFrom = direction.opposite
                direction = tiles[tileIndex(of: masks[next])].openings.first { $0 != cameFrom }!
            }
            if closed { break }
        }
        if closed && loopLength != traceCount { return true }
    }
    return false
}

func solve(_ startingMasks: [Int]) -> [Int]? {
    var masks = startingMasks
    guard narrowByNeighbors(&masks), !hasClosedLoopMissingTraces(masks) else { return nil }

    var cellToGuess: Int?
    var fewestOptions = Int.max
    for cell in 0..<cellCount where !isObstruction[cell] {
        let options = masks[cell].nonzeroBitCount
        if options > 1 && options < fewestOptions {
            fewestOptions = options
            cellToGuess = cell
        }
    }
    guard let guessCell = cellToGuess else { return masks }

    for tileIndex in 0..<tiles.count where masks[guessCell] & (1 << tileIndex) != 0 {
        var guess = masks
        guess[guessCell] = 1 << tileIndex
        if let solution = solve(guess) { return solution }
    }
    return nil
}

guard let solution = solve(initialMasks) else {
    print("no solution")
    exit(1)
}

var totalPrintTime = 0
for row in 0..<height {
    for column in 0..<width where !isObstruction[row * width + column] {
        let tile = tiles[tileIndex(of: solution[row * width + column])]
        let positionFactor = 1 + row + 1000 * column
        totalPrintTime += tile.printTime * positionFactor
    }
}
print(totalPrintTime)
