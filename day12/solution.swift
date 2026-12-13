import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let expansionLevels = CommandLine.arguments.count > 2 ? Int(CommandLine.arguments[2])! : 9
let text = try! String(contentsOfFile: path, encoding: .utf8)

enum Side: Int, CaseIterable {
    case up, down, left, right
}

struct Port: Hashable {
    let side: Side
    let index: Int
}

struct Node: Hashable {
    let row: Int
    let column: Int
    let port: Port
}

typealias PortDistances = [Port: [Port: Int]]

var recursiveLayouts: [Character: [[Character]]] = [:]
var mundaneLayouts: [Character: [[Character]]] = [:]

for block in text.components(separatedBy: "Room \"").dropFirst() {
    let name = block.first!
    let body = block.components(separatedBy: ":\n").dropFirst().joined(separator: ":\n")
    let grids = body.components(separatedBy: "\n\n")
        .map { $0.split(whereSeparator: \.isNewline).map { Array($0) } }
        .filter { !$0.isEmpty }
    recursiveLayouts[name] = grids[0]
    mundaneLayouts[name] = grids[1]
}

let roomSize = recursiveLayouts["T"]!.count
let doorIndex = roomSize / 2

func distancesBetweenDoors(of layout: [[Character]]) -> PortDistances {
    let doorCells: [Side: (row: Int, column: Int)] = [
        .up: (0, doorIndex),
        .down: (roomSize - 1, doorIndex),
        .left: (doorIndex, 0),
        .right: (doorIndex, roomSize - 1),
    ]
    var result: PortDistances = [:]

    for (startSide, startCell) in doorCells {
        var distance = [[Int]](repeating: [Int](repeating: -1, count: roomSize), count: roomSize)
        distance[startCell.row][startCell.column] = 0
        var queue = [startCell]
        var head = 0
        while head < queue.count {
            let (row, column) = queue[head]
            head += 1
            for (rowStep, columnStep) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                let nextRow = row + rowStep
                let nextColumn = column + columnStep
                let inside = nextRow >= 0 && nextRow < roomSize && nextColumn >= 0 && nextColumn < roomSize
                if inside && layout[nextRow][nextColumn] == "." && distance[nextRow][nextColumn] < 0 {
                    distance[nextRow][nextColumn] = distance[row][column] + 1
                    queue.append((nextRow, nextColumn))
                }
            }
        }

        var reachable: [Port: Int] = [:]
        for (endSide, endCell) in doorCells where distance[endCell.row][endCell.column] >= 0 {
            reachable[Port(side: endSide, index: 0)] = distance[endCell.row][endCell.column]
        }
        if reachable.count > 1 {
            result[Port(side: startSide, index: 0)] = reachable
        }
    }
    return result
}

struct MinHeap {
    private var items: [(cost: Int, node: Node)] = []

    mutating func push(_ item: (cost: Int, node: Node)) {
        items.append(item)
        var child = items.count - 1
        while child > 0 {
            let parent = (child - 1) / 2
            if items[parent].cost <= items[child].cost { break }
            items.swapAt(parent, child)
            child = parent
        }
    }

    mutating func pop() -> (cost: Int, node: Node)? {
        guard !items.isEmpty else { return nil }
        let top = items[0]
        let last = items.removeLast()
        if !items.isEmpty {
            items[0] = last
            var parent = 0
            while true {
                let left = 2 * parent + 1
                let right = left + 1
                var smallest = parent
                if left < items.count && items[left].cost < items[smallest].cost { smallest = left }
                if right < items.count && items[right].cost < items[smallest].cost { smallest = right }
                if smallest == parent { break }
                items.swapAt(parent, smallest)
                parent = smallest
            }
        }
        return top
    }
}

func distancesBetweenBorderPorts(
    of roomName: Character,
    childDistances: [Character: PortDistances],
    childSpan: Int
) -> PortDistances {
    let layout = recursiveLayouts[roomName]!
    let lastIndex = roomSize - 1

    func roomDistances(atRow row: Int, column: Int) -> PortDistances {
        childDistances[layout[row][column]]!
    }

    func isLivePort(_ node: Node) -> Bool {
        roomDistances(atRow: node.row, column: node.column)[node.port] != nil
    }

    var borderPorts: [Node: Port] = [:]
    for row in 0..<roomSize {
        for column in 0..<roomSize {
            for port in roomDistances(atRow: row, column: column).keys {
                let node = Node(row: row, column: column, port: port)
                switch port.side {
                case .left where column == 0:
                    borderPorts[node] = Port(side: .left, index: row * childSpan + port.index)
                case .right where column == lastIndex:
                    borderPorts[node] = Port(side: .right, index: row * childSpan + port.index)
                case .up where row == 0:
                    borderPorts[node] = Port(side: .up, index: column * childSpan + port.index)
                case .down where row == lastIndex:
                    borderPorts[node] = Port(side: .down, index: column * childSpan + port.index)
                default:
                    break
                }
            }
        }
    }

    func neighbors(of node: Node) -> [(node: Node, cost: Int)] {
        var result: [(node: Node, cost: Int)] = []
        let sameRoom = roomDistances(atRow: node.row, column: node.column)[node.port]!
        for (otherPort, cost) in sameRoom where otherPort != node.port {
            result.append((Node(row: node.row, column: node.column, port: otherPort), cost))
        }

        let crossing: (row: Int, column: Int, side: Side)?
        switch node.port.side {
        case .right where node.column < lastIndex: crossing = (node.row, node.column + 1, .left)
        case .left where node.column > 0: crossing = (node.row, node.column - 1, .right)
        case .down where node.row < lastIndex: crossing = (node.row + 1, node.column, .up)
        case .up where node.row > 0: crossing = (node.row - 1, node.column, .down)
        default: crossing = nil
        }
        if let crossing {
            let across = Node(row: crossing.row, column: crossing.column, port: Port(side: crossing.side, index: node.port.index))
            result.append((across, 1))
        }
        return result
    }

    var result: PortDistances = [:]
    for (source, sourcePort) in borderPorts {
        var distance: [Node: Int] = [source: 0]
        var heap = MinHeap()
        heap.push((0, source))

        while let (cost, node) = heap.pop() {
            if cost > distance[node]! { continue }
            for (next, stepCost) in neighbors(of: node) where isLivePort(next) {
                let newCost = cost + stepCost
                if let known = distance[next], known <= newCost { continue }
                distance[next] = newCost
                heap.push((newCost, next))
            }
        }

        var reachable: [Port: Int] = [:]
        for (node, cost) in distance {
            if let port = borderPorts[node] { reachable[port] = cost }
        }
        if reachable.count > 1 { result[sourcePort] = reachable }
    }
    return result
}

var currentDistances: [Character: PortDistances] = [:]
for (name, layout) in mundaneLayouts {
    currentDistances[name] = distancesBetweenDoors(of: layout)
}

var span = 1
for _ in 1...expansionLevels {
    var nextDistances: [Character: PortDistances] = [:]
    for name in recursiveLayouts.keys {
        nextDistances[name] = distancesBetweenBorderPorts(of: name, childDistances: currentDistances, childSpan: span)
    }
    currentDistances = nextDistances
    span *= roomSize
}

var fewestSteps = Int.max
for (startPort, reachable) in currentDistances["T"]! where startPort.side == .left {
    for (endPort, steps) in reachable where endPort.side == .right {
        fewestSteps = min(fewestSteps, steps)
    }
}
print(fewestSteps)
