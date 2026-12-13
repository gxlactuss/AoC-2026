import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "day6_input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)

var adj: [Int: Set<Int>] = [:]
for line in text.split(whereSeparator: \.isNewline) {
    let p = line.split(separator: "-")
    guard p.count == 2, let a = Int(p[0].trimmingCharacters(in: .whitespaces)) else { continue }
    adj[a, default: []].insert(a) ; adj[a]!.remove(a)
    for s in p[1].split(separator: ",") {
        let b = Int(s.trimmingCharacters(in: .whitespaces))!
        adj[a, default: []].insert(b)
        adj[b, default: []].insert(a)
    }
}

func bfs(_ s: Int) -> [Int: Int] {
    var d = [s: 0], q = [s], i = 0
    while i < q.count {
        let u = q[i]; i += 1
        for v in adj[u]! where d[v] == nil { d[v] = d[u]! + 1; q.append(v) }
    }
    return d
}

let n = Int(Double(adj.count).squareRoot().rounded())
let corners = adj.keys.filter { adj[$0]!.count == 2 }
let c1 = corners[0]
let d1 = bfs(c1)
let c2 = corners.first { d1[$0] == n - 1 }!
let d2 = bfs(c2)
let mid = n / 2
var pos: [Int: (Int, Int)] = [:]
for v in adj.keys {
    let x = (d1[v]! - d2[v]! + n - 1) / 2
    let y = (d1[v]! + d2[v]! - (n - 1)) / 2
    pos[v] = (x, y)
    if x == mid && y == mid { print(v) }
}


let args = CommandLine.arguments
let query = args.count > 2 ? Int(args[2])! : 2026
let t = args.count > 8 ? args[3...8].map { Int($0)! } : [47, 30, 29, 59, 56, 35]
let targets = [(t[0], t[1]), (t[2], t[3]), (t[4], t[5])]

for swap in [false, true] {
    for sx in [1, -1] {
        for sy in [1, -1] {
            func m(_ p: (Int, Int)) -> (Int, Int) {
                let (a, b) = swap ? (p.1, p.0) : p
                return (sx * a, sy * b)
            }
            let m1 = m(pos[1]!)
            let dx = targets[0].0 - m1.0, dy = targets[0].1 - m1.1
            let ok = (1...2).allSatisfy { i in
                let q = m(pos[i + 1]!)
                return (q.0 + dx, q.1 + dy) == targets[i]
            }
            if ok {
                let q = m(pos[query]!)
                print("\(q.0 + dx),\(q.1 + dy)")
            }
        }
    }
}
