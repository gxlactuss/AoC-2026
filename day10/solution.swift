import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)
let regions = text.components(separatedBy: "\n\n")
    .map { $0.split(whereSeparator: \.isNewline).map { Array($0) } }
    .filter { !$0.isEmpty }

let unreachableCost = 1_000_000
let steps = [(-1, 0), (1, 0), (0, -1), (0, 1)]

struct Position {
    let row: Int
    let column: Int
}

func positions(of symbol: Character, in grid: [[Character]]) -> [Position] {
    var found: [Position] = []
    for row in 0..<grid.count {
        for column in 0..<grid[row].count where grid[row][column] == symbol {
            found.append(Position(row: row, column: column))
        }
    }
    return found
}

func distances(from start: Position, in grid: [[Character]]) -> [[Int]] {
    var distance = [[Int]](repeating: [Int](repeating: -1, count: grid[0].count), count: grid.count)
    distance[start.row][start.column] = 0
    var queue = [start]
    var head = 0
    while head < queue.count {
        let current = queue[head]
        head += 1
        for (rowStep, columnStep) in steps {
            let row = current.row + rowStep
            let column = current.column + columnStep
            let inside = row >= 0 && row < grid.count && column >= 0 && column < grid[row].count
            if inside && grid[row][column] != "#" && distance[row][column] < 0 {
                distance[row][column] = distance[current.row][current.column] + 1
                queue.append(Position(row: row, column: column))
            }
        }
    }
    return distance
}

func minimumAssignmentCost(_ cost: [[Int]]) -> Int {
    let rows = cost.count
    let columns = cost[0].count
    var rowPotential = [Int](repeating: 0, count: rows + 1)
    var columnPotential = [Int](repeating: 0, count: columns + 1)
    var rowOfColumn = [Int](repeating: 0, count: columns + 1)
    var previousColumn = [Int](repeating: 0, count: columns + 1)

    for row in 1...rows {
        rowOfColumn[0] = row
        var currentColumn = 0
        var slack = [Int](repeating: Int.max, count: columns + 1)
        var visited = [Bool](repeating: false, count: columns + 1)

        repeat {
            visited[currentColumn] = true
            let currentRow = rowOfColumn[currentColumn]
            var smallestSlack = Int.max
            var nextColumn = 0
            for column in 1...columns where !visited[column] {
                let reducedCost = cost[currentRow - 1][column - 1] - rowPotential[currentRow] - columnPotential[column]
                if reducedCost < slack[column] {
                    slack[column] = reducedCost
                    previousColumn[column] = currentColumn
                }
                if slack[column] < smallestSlack {
                    smallestSlack = slack[column]
                    nextColumn = column
                }
            }
            for column in 0...columns {
                if visited[column] {
                    rowPotential[rowOfColumn[column]] += smallestSlack
                    columnPotential[column] -= smallestSlack
                } else {
                    slack[column] -= smallestSlack
                }
            }
            currentColumn = nextColumn
        } while rowOfColumn[currentColumn] != 0

        repeat {
            let previous = previousColumn[currentColumn]
            rowOfColumn[currentColumn] = rowOfColumn[previous]
            currentColumn = previous
        } while currentColumn != 0
    }
    return -columnPotential[0]
}

func fewestInstructions(for grid: [[Character]]) -> Int {
    let robots = positions(of: "@", in: grid)
    let shelters = positions(of: "S", in: grid)
    let costs = robots.map { robot -> [Int] in
        let distance = distances(from: robot, in: grid)
        return shelters.map { shelter in
            let stepCount = distance[shelter.row][shelter.column]
            return stepCount < 0 ? unreachableCost : stepCount
        }
    }
    return minimumAssignmentCost(costs)
}

var product = 1
for grid in regions {
    let instructions = fewestInstructions(for: grid)
    print(grid.reduce(0) { $0 + $1.filter { $0 == "@" }.count }, "robots", instructions)
    product *= instructions
}
print(product)
