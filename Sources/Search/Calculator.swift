import Foundation

// Sums typed in the address field: "2+2=" offers "2+2 = 4", and Return
// copies the 4. Worked out here, on this Mac, from the typed characters
// alone: nothing is sent anywhere and nothing is kept.
//
// Only an expression that ends in "=" is read as a sum, so an address, a
// phone number or a search ("3-4", "2020", "1/2 cup of flour") never has
// Return taken from it.

enum Calculator {
    /// The sum a typed line asks for, as "2+2 = 4", with the answer alone
    /// for the clipboard; nil for anything that isn't a finished sum.
    static func answer(for typed: String) -> (line: String, value: String)? {
        let trimmed = typed.trimmingCharacters(in: .whitespaces)
        guard trimmed.hasSuffix("="), trimmed.count > 1 else { return nil }
        let sum = String(trimmed.dropLast()).trimmingCharacters(in: .whitespaces)
        guard sum.contains(where: \.isNumber), let result = evaluate(sum), result.isFinite else { return nil }
        let value = format(result)
        return ("\(sum) = \(value)", value)
    }

    /// +, -, *, /, ^ and %, brackets, decimals and a leading minus; "x" and
    /// "×" for times, "÷" for divided by. Nil for anything else.
    static func evaluate(_ sum: String) -> Double? {
        var parser = Parser(Array(sum.replacingOccurrences(of: " ", with: "")))
        guard let value = parser.expression(), parser.atEnd else { return nil }
        return value
    }

    /// Ten significant digits, so 0.1 + 0.2 reads 0.3, and no ".0".
    static func format(_ value: Double) -> String {
        if value == value.rounded(), abs(value) < 1e15 { return String(Int64(value)) }
        let text = String(format: "%.10g", value)
        return text == "-0" ? "0" : text
    }

    private struct Parser {
        let chars: [Character]
        var at = 0
        init(_ chars: [Character]) { self.chars = chars }

        var atEnd: Bool { at >= chars.count }
        private var next: Character? { at < chars.count ? chars[at] : nil }

        mutating func expression() -> Double? {
            guard var left = term() else { return nil }
            while let op = next, op == "+" || op == "-" {
                at += 1
                guard let right = term() else { return nil }
                left = op == "+" ? left + right : left - right
            }
            return left
        }

        private mutating func term() -> Double? {
            guard var left = power() else { return nil }
            while let op = next, "*/x×÷%".contains(op) {
                at += 1
                guard let right = power() else { return nil }
                switch op {
                case "/", "÷":
                    guard right != 0 else { return nil }
                    left /= right
                case "%":
                    guard right != 0 else { return nil }
                    left = left.truncatingRemainder(dividingBy: right)
                default: left *= right
                }
            }
            return left
        }

        private mutating func power() -> Double? {
            guard let base = unary() else { return nil }
            guard next == "^" else { return base }
            at += 1
            // Right to left: 2^3^2 is 2^9.
            guard let exponent = power() else { return nil }
            return pow(base, exponent)
        }

        private mutating func unary() -> Double? {
            if next == "-" { at += 1; return unary().map { -$0 } }
            if next == "+" { at += 1; return unary() }
            return atom()
        }

        private mutating func atom() -> Double? {
            if next == "(" {
                at += 1
                guard let inner = expression(), next == ")" else { return nil }
                at += 1
                return inner
            }
            let start = at
            var dots = 0
            while let c = next, c.isASCII, c.isNumber || c == "." {
                if c == "." { dots += 1 }
                at += 1
            }
            guard at > start, dots <= 1 else { return nil }
            return Double(String(chars[start..<at]))
        }
    }
}
