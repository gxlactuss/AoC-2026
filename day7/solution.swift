import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)

struct Equation {
    var coefficients: [Int: Double]
    var rhsX: Double
    var rhsY: Double
}

var locationIndex: [String: Int] = [:]

func index(of name: Substring) -> Int {
    if let existing = locationIndex[String(name)] { return existing }
    let newIndex = locationIndex.count
    locationIndex[String(name)] = newIndex
    return newIndex
}

func parseCoordinates(_ text: Substring) -> (x: Double, y: Double) {
    let parts = text.split(separator: ",").map { Double($0)! }
    return (parts[0], parts[1])
}

func parseEquations(_ text: String) -> [Equation] {
    var equations: [Equation] = []
    for line in text.split(whereSeparator: \.isNewline) {
        let words = line.split(separator: " ")
        guard words.count >= 4 else { continue }
        let target = index(of: words[0])
        switch words[2] {
        case "at":
            let point = parseCoordinates(words[3])
            equations.append(Equation(coefficients: [target: 1], rhsX: point.x, rhsY: point.y))
        case "between":
            let first = index(of: words[3])
            let second = index(of: words[5])
            equations.append(Equation(coefficients: [target: 2, first: -1, second: -1], rhsX: 0, rhsY: 0))
        default:
            let offset = parseCoordinates(words[2])
            let origin = index(of: words[4])
            equations.append(Equation(coefficients: [target: 1, origin: -1], rhsX: offset.x, rhsY: offset.y))
        }
    }
    return equations
}

let equations = parseEquations(text)
let variableCount = locationIndex.count
let columnCount = variableCount + 2

var matrix = equations.map { equation -> [Double] in
    var row = [Double](repeating: 0, count: columnCount)
    for (variable, coefficient) in equation.coefficients { row[variable] += coefficient }
    row[variableCount] = equation.rhsX
    row[variableCount + 1] = equation.rhsY
    return row
}

let pivotTolerance = 1e-9
let eliminationTolerance = 1e-12
var pivotRowOfColumn: [Int: Int] = [:]
var nextRow = 0

for column in 0..<variableCount where nextRow < matrix.count {
    var bestRow = nextRow
    for row in nextRow..<matrix.count where abs(matrix[row][column]) > abs(matrix[bestRow][column]) {
        bestRow = row
    }
    if abs(matrix[bestRow][column]) < pivotTolerance { continue }

    matrix.swapAt(nextRow, bestRow)
    let pivot = matrix[nextRow][column]
    for c in 0..<columnCount { matrix[nextRow][c] /= pivot }

    for row in 0..<matrix.count where row != nextRow && abs(matrix[row][column]) > eliminationTolerance {
        let factor = matrix[row][column]
        for c in 0..<columnCount { matrix[row][c] -= factor * matrix[nextRow][c] }
    }
    pivotRowOfColumn[column] = nextRow
    nextRow += 1
}

func coordinates(of name: String) -> String {
    guard let column = locationIndex[name], let row = pivotRowOfColumn[column] else {
        return "undetermined"
    }
    for other in 0..<variableCount where other != column && pivotRowOfColumn[other] == nil {
        if abs(matrix[row][other]) > pivotTolerance { return "undetermined" }
    }
    let x = Int(matrix[row][variableCount].rounded())
    let y = Int(matrix[row][variableCount + 1].rounded())
    return "\(x),\(y)"
}

print("SHOVEL:", coordinates(of: "SHOVEL"))
print("X:", coordinates(of: "X"))
