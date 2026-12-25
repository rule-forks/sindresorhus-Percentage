extension Percentage {
    public protocol Operand {
        var fraction: Double { get }
    }
}

extension Percentage: Percentage.Operand {}

public func * <Value: Percentage.Operand>(lhs: Value, rhs: Value) -> Percentage {
    Percentage(fraction: lhs.fraction * rhs.fraction)
}

public func / <Value: Percentage.Operand>(lhs: Value, rhs: Value) -> Percentage {
    Percentage(fraction: lhs.fraction / rhs.fraction)
}
