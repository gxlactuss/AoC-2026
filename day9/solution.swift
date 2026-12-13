import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)
let grid = text.split(whereSeparator: \.isNewline).map { Array($0) }
let height = grid.count
let width = grid[0].count

enum Direction: CaseIterable {
    case up, down, left, right

    var rowStep: Int {
        switch self {
        case .up: return -1
        case .down: return 1
        case .left, .right: return 0
        }
    }

    var columnStep: Int {
        switch self {
        case .left: return -1
        case .right: return 1
        case .up, .down: return 0
        }
    }

    var opposite: Direction {
        switch self {
        case .up: return .down
        case .down: return .up
        case .left: return .right
        case .right: return .left
        }
    }
}

enum Tile: Character, CaseIterable {
    case vertical = "|"
    case horizontal = "-"
    case cornerF = "F"
    case cornerSeven = "7"
    case cornerL = "L"
    case cornerJ = "J"

    var openings: Set<Direction> {
        switch self {
        case .vertical: return [.up, .down]
        case .horizontal: return [.left, .right]
        case .cornerF: return [.down, .right]
        case .cornerSeven: return [.down, .left]
        case .cornerL: return [.up, .right]
        case .cornerJ: return [.up, .left]
        }
    }

    var printTime: Int {
        switch self {
        case .vertical: return 2
        case .horizontal: return 3
        case .cornerF: return 5
        case .cornerSeven: return 7
        case .cornerL: return 11
        case .cornerJ: return 13
        }
    }
}

var possibleTiles = [[Set<Tile>]](repeating: [Set<Tile>](repeating: [], count: width), count: height)
for row in 0..<height {
    for column in 0..<width {
        let symbol = grid[row][column]
        if symbol == "." {
            possibleTiles[row][column] = Set(Tile.allCases)
        } else if let tile = Tile(rawValue: symbol) {
            possibleTiles[row][column] = [tile]
        }
    }
}

func isInside(_ row: Int, _ column: Int) -> Bool {
    row >= 0 && row < height && column >= 0 && column < width
}

func neighborConnection(row: Int, column: Int, direction: Direction) -> (canConnect: Bool, mustConnect: Bool) {
    let neighborRow = row + direction.rowStep
    let neighborColumn = column + direction.columnStep
    guard isInside(neighborRow, neighborColumn), !possibleTiles[neighborRow][neighborColumn].isEmpty else {
        return (false, false)
    }
    let neighborTiles = possibleTiles[neighborRow][neighborColumn]
    let connectingBack = neighborTiles.filter { $0.openings.contains(direction.opposite) }.count
    return (connectingBack > 0, connectingBack == neighborTiles.count)
}

var changed = true
while changed {
    changed = false
    for row in 0..<height {
        for column in 0..<width where grid[row][column] == "." {
            var connections: [Direction: (canConnect: Bool, mustConnect: Bool)] = [:]
            for direction in Direction.allCases {
                connections[direction] = neighborConnection(row: row, column: column, direction: direction)
            }
            let stillPossible = possibleTiles[row][column].filter { tile in
                Direction.allCases.allSatisfy { direction in
                    let connection = connections[direction]!
                    if tile.openings.contains(direction) {
                        return connection.canConnect
                    } else {
                        return !connection.mustConnect
                    }
                }
            }
            if stillPossible.count != possibleTiles[row][column].count {
                possibleTiles[row][column] = stillPossible
                changed = true
            }
        }
    }
}

var totalPrintTime = 0
for row in 0..<height {
    for column in 0..<width where possibleTiles[row][column].count == 1 {
        let tile = possibleTiles[row][column].first!
        let positionFactor = 1 + row + 1000 * column
        totalPrintTime += tile.printTime * positionFactor
    }
}
print(totalPrintTime)
