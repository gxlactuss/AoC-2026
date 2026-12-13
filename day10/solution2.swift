import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)
let regions = text.components(separatedBy: "\n\n")
    .map { $0.split(whereSeparator: \.isNewline).map { Array($0) } }
    .filter { !$0.isEmpty }

enum Direction: Int, CaseIterable {
    case up, down, left, right

    var movesTowardLowerIndex: Bool { self == .up || self == .left }
}

struct Maze {
    let width: Int
    let height: Int
    var isWall: [Bool]
    var isShelter: [Bool]
    var startingRobots: [Int]
    var distanceToNearestShelter: [Int]

    init(_ grid: [[Character]]) {
        height = grid.count
        width = grid[0].count
        isWall = [Bool](repeating: false, count: width * height)
        isShelter = [Bool](repeating: false, count: width * height)
        startingRobots = []
        distanceToNearestShelter = [Int](repeating: -1, count: width * height)

        for row in 0..<height {
            for column in 0..<width {
                let cell = row * width + column
                switch grid[row][column] {
                case "#": isWall[cell] = true
                case "S": isShelter[cell] = true
                case "@": startingRobots.append(cell)
                default: break
                }
            }
        }
        startingRobots.sort()
        fillDistancesToShelters()
    }

    func offset(_ direction: Direction) -> Int {
        switch direction {
        case .up: return -width
        case .down: return width
        case .left: return -1
        case .right: return 1
        }
    }

    mutating func fillDistancesToShelters() {
        var queue: [Int] = []
        for cell in 0..<(width * height) where isShelter[cell] {
            distanceToNearestShelter[cell] = 0
            queue.append(cell)
        }
        var head = 0
        while head < queue.count {
            let current = queue[head]
            head += 1
            for direction in Direction.allCases {
                let next = current + offset(direction)
                let inside = next >= 0 && next < width * height
                if inside && !isWall[next] && distanceToNearestShelter[next] < 0 {
                    distanceToNearestShelter[next] = distanceToNearestShelter[current] + 1
                    queue.append(next)
                }
            }
        }
    }

    func isSolved(_ robots: [Int]) -> Bool {
        robots.allSatisfy { isShelter[$0] }
    }

    func lowerBound(_ robots: [Int]) -> Int? {
        var farthest = 0
        for robot in robots {
            let distance = distanceToNearestShelter[robot]
            if distance < 0 { return nil }
            farthest = max(farthest, distance)
        }
        return farthest
    }

    func moved(_ robots: [Int], _ direction: Direction) -> [Int] {
        var result = robots
        var occupied = Set(robots)
        let order = direction.movesTowardLowerIndex ? Array(result.indices) : Array(result.indices.reversed())
        for index in order {
            let current = result[index]
            let target = current + offset(direction)
            if !isWall[target] && !occupied.contains(target) {
                occupied.remove(current)
                occupied.insert(target)
                result[index] = target
            }
        }
        return result.sorted()
    }

    func fewestInstructions() -> Int {
        guard let startEstimate = lowerBound(startingRobots) else { return -1 }

        var bestCost: [[Int]: Int] = [startingRobots: 0]
        var queueByEstimate: [[[Int]]] = []

        func enqueue(_ robots: [Int], estimate: Int) {
            while queueByEstimate.count <= estimate { queueByEstimate.append([]) }
            queueByEstimate[estimate].append(robots)
        }

        enqueue(startingRobots, estimate: startEstimate)
        var estimate = startEstimate

        while estimate < queueByEstimate.count {
            while let robots = queueByEstimate[estimate].popLast() {
                let cost = bestCost[robots]!
                guard let remaining = lowerBound(robots), cost + remaining == estimate else { continue }
                if isSolved(robots) { return cost }

                for direction in Direction.allCases {
                    let next = moved(robots, direction)
                    guard let nextRemaining = lowerBound(next) else { continue }
                    if let known = bestCost[next], known <= cost + 1 { continue }
                    bestCost[next] = cost + 1
                    enqueue(next, estimate: cost + 1 + nextRemaining)
                }
            }
            estimate += 1
        }
        return -1
    }
}

var product = 1
for grid in regions {
    let instructions = Maze(grid).fewestInstructions()
    print(instructions)
    product *= instructions
}
print(product)
