import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "day5_input.txt"
let text = try! String(contentsOfFile: path, encoding: .utf8)

enum Op {
    case append(String), mul(Int), div(Int), replace(String, String), oct, bksp
}


var ops: [Op] = []
let re = try! NSRegularExpression(pattern: "\\[([^\\]]+)\\]")
for m in re.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
    let t = String(text[Range(m.range(at: 1), in: text)!])
    if t == "oct" { ops.append(.oct) }
    else if t == "bksp" { ops.append(.bksp) }
    else if t.hasPrefix("*") { ops.append(.mul(Int(t.dropFirst())!)) }
    else if t.hasPrefix("/") { ops.append(.div(Int(t.dropFirst())!)) }
    else if t.contains("->") {
        let p = t.components(separatedBy: "->")
        ops.append(.replace(p[0], p[1]))
    } else { ops.append(.append(t)) }
}

func apply(_ op: Op, _ v: Int) -> Int? {
    switch op {
    case .append(let a):
        return v == 0 ? Int(a) : Int(String(v) + a)
    case .mul(let a):
        let (r, o) = v.multipliedReportingOverflow(by: a)
        return o ? nil : r
    case .div(let a):
        return a == 0 ? nil : v / a
    case .replace(let a, let b):
        return Int(String(v).replacingOccurrences(of: a, with: b))
    case .oct:
        return Int(String(v, radix: 8))
    case .bksp:
        let s = String(v)
        return s.count <= 1 ? 0 : Int(s.dropLast())
    }
}

var seen: Set<Int> = [0]
var frontier: Set<Int> = [0]
for _ in 0..<3 {
    var next: Set<Int> = []
    for v in frontier {
        for op in ops {
            if let r = apply(op, v) { next.insert(r) }
        }
    }
    seen.formUnion(next)
    frontier = next
}
print(seen.reduce(0, +))


var seen2: Set<Int> = [0]
var stack = [0]
while let v = stack.popLast() {
    for op in ops {
        if let r = apply(op, v), r <= 9999, seen2.insert(r).inserted { stack.append(r) }
    }
}
print(seen2.reduce(0, +))
