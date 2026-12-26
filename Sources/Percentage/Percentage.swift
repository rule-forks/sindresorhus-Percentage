public import Foundation
import Percent

public struct Percentage: Hashable, Codable, Sendable {
    public let rawValue: Double

    fileprivate init(_ value: Percent) {
        self.rawValue = value.rawValue
    }

    public init(_ percentage: some BinaryFloatingPoint) {
        self.init(Percent(percentage))
    }

    public init(_ percentage: some BinaryInteger) {
        self.init(Percent(percentage))
    }

    public init(fraction: Double) {
        self.init(Percent(fraction: fraction))
    }
}

extension Percentage {
    public static func random(in range: ClosedRange<Self>) -> Self {
        do throws(Percent.Error) {
            return self.init(try Percent.random(in: range.lowerBound.value...range.upperBound.value))
        } catch {
            preconditionFailure("a range without a finite width has no uniform distribution")
        }
    }

    public static func from(
        _ value: some BinaryInteger,
        of total: some BinaryInteger
    ) -> Self {
        guard total != 0 else {
            return self.init(0)
        }

        return self.init(Percent(Double(value), of: Double(total)))
    }

    public static func from(
        _ value: some BinaryFloatingPoint,
        of total: some BinaryFloatingPoint
    ) -> Self {
        guard total != 0 else {
            return self.init(0)
        }

        return self.init(Percent(Double(value), of: Double(total)))
    }

    public func originalValueBeforeIncrease(
        finalValue: some BinaryFloatingPoint
    ) -> Double {
        value.original(increased: Double(finalValue))
    }

    public func originalValueBeforeIncrease(
        finalValue: some BinaryInteger
    ) -> Double {
        value.original(increased: Double(finalValue))
    }

    public func originalValueBeforeDecrease(
        finalValue: some BinaryFloatingPoint
    ) -> Double {
        guard fraction < 1 else {
            return .infinity
        }

        return value.original(decreased: Double(finalValue))
    }

    public func originalValueBeforeDecrease(
        finalValue: some BinaryInteger
    ) -> Double {
        guard fraction < 1 else {
            return .infinity
        }

        return value.original(decreased: Double(finalValue))
    }

    public func isPercentOf(_ value: some BinaryFloatingPoint) -> Double {
        guard fraction != 0 else {
            return .infinity
        }

        return self.value.whole(part: Double(value))
    }

    public func isPercentOf(_ value: some BinaryInteger) -> Double {
        guard fraction != 0 else {
            return .infinity
        }

        return self.value.whole(part: Double(value))
    }

    public func clamped(to range: ClosedRange<Self>) -> Self {
        return if self < range.lowerBound {
            range.lowerBound
        } else if self > range.upperBound {
            range.upperBound
        } else {
            self
        }
    }

    public static func change<T: BinaryInteger>(
        from originalValue: T,
        to newValue: T
    ) -> Self {
        guard originalValue != 0 else {
            if newValue == 0 {
                return self.init(0)
            }

            return self.init(Double.infinity)
        }

        return self.init(Percent(from: originalValue, to: newValue))
    }

    public static func change(
        from originalValue: some BinaryFloatingPoint,
        to newValue: some BinaryFloatingPoint
    ) -> Self {
        guard originalValue != 0 else {
            if newValue == 0 {
                return self.init(0)
            }
            return self.init(Double.infinity)
        }

        return self.init(Percent(from: Double(originalValue), to: Double(newValue)))
    }

    public func formatted(decimalPlaces: Int, locale: Locale = .current) -> String {
        fraction.formatted(
            .percent
                .precision(.fractionLength(decimalPlaces))
                .locale(locale)
        )
    }
}

@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension Percentage {
    public func formatted<F: FormatStyle>(
        _ style: F
    ) -> F.FormatOutput where F.FormatInput == Double {
        style.format(fraction)
    }
}

extension BinaryInteger {
    public func increased(by percentage: Percentage) -> Self {
        self + percentage.of(self)
    }

    public func decreased(by percentage: Percentage) -> Self {
        self - percentage.of(self)
    }
}

extension BinaryFloatingPoint {
    public func increased(by percentage: Percentage) -> Self {
        percentage.value.increasing(self)
    }

    public func decreased(by percentage: Percentage) -> Self {
        percentage.value.decreasing(self)
    }
}

extension Percentage: RawRepresentable {
    public init(rawValue: Double) {
        self.rawValue = rawValue
    }
}

extension Percentage: Comparable {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.value < rhs.value
    }
}

extension Percentage: CustomStringConvertible {
    public var description: String {
        formatted(decimalPlaces: 2)
    }
}

// swiftlint:disable static_operator
prefix operator -

public prefix func - (percentage: Percentage) -> Percentage {
    Percentage(-percentage.value)
}

postfix operator %

public postfix func % (value: Int) -> Percentage {
    Percentage(Double(value))
}

public postfix func % (value: some BinaryFloatingPoint) -> Percentage {
    Percentage(Double(value))
}
// swiftlint:enable static_operator

extension Percentage: ExpressibleByFloatLiteral {
    @_disfavoredOverload
    public init(floatLiteral value: Double) {
        self.init(rawValue: value)
    }
}

extension Percentage: ExpressibleByIntegerLiteral {
    @_disfavoredOverload
    public init(integerLiteral value: Double) {
        self.init(rawValue: value)
    }
}

extension Percentage: Numeric {
    public typealias Magnitude = Double.Magnitude

    public static var zero: Self { 0 }

    public static func + (lhs: Self, rhs: Self) -> Self {
        self.init(lhs.value + rhs.value)
    }

    public static func += (lhs: inout Self, rhs: Self) {
        lhs = lhs + rhs
    }

    public static func - (lhs: Self, rhs: Self) -> Self {
        self.init(lhs.value - rhs.value)
    }

    public static func -= (lhs: inout Self, rhs: Self) {
        lhs = lhs - rhs
    }

    @_disfavoredOverload
    public static func *= (lhs: inout Self, rhs: Self) {
        lhs = lhs * rhs
    }

    public var magnitude: Magnitude { rawValue.magnitude }

    public init?(exactly source: some BinaryInteger) {
        guard let value = Double(exactly: source) else {
            return nil
        }

        self.init(value)
    }
}

extension Percentage {
    public static func * (lhs: Self, rhs: Int) -> Self {
        self.init(lhs.value * rhs)
    }

    public static func * (lhs: Int, rhs: Self) -> Self {
        self.init(lhs * rhs.value)
    }

    public static func * (lhs: Self, rhs: Double) -> Self {
        self.init(lhs.value * rhs)
    }

    public static func * (lhs: Double, rhs: Self) -> Self {
        self.init(lhs * rhs.value)
    }

    public static func * (lhs: Self, rhs: some BinaryInteger) -> Self {
        self.init(lhs.value * rhs)
    }

    public static func * (lhs: some BinaryInteger, rhs: Self) -> Self {
        self.init(lhs * rhs.value)
    }

    public static func * (lhs: Self, rhs: some BinaryFloatingPoint) -> Self {
        self.init(lhs.value * rhs)
    }

    public static func * (lhs: some BinaryFloatingPoint, rhs: Self) -> Self {
        self.init(lhs * rhs.value)
    }

    public static func *= (lhs: inout Self, rhs: Int) {
        lhs = lhs * rhs
    }

    public static func *= (lhs: inout Self, rhs: Double) {
        lhs = lhs * rhs
    }

    public static func *= (lhs: inout Self, rhs: some BinaryInteger) {
        lhs = lhs * rhs
    }

    public static func *= (lhs: inout Self, rhs: some BinaryFloatingPoint) {
        lhs = lhs * rhs
    }

    @_disfavoredOverload
    public static func /= (lhs: inout Self, rhs: Self) {
        lhs = lhs / rhs
    }

    public static func / (lhs: Self, rhs: Int) -> Self {
        self.init(lhs.value / rhs)
    }

    public static func / (lhs: Self, rhs: Double) -> Self {
        self.init(lhs.value / rhs)
    }

    public static func / (lhs: Self, rhs: some BinaryInteger) -> Self {
        self.init(lhs.value / rhs)
    }

    public static func / (lhs: Self, rhs: some BinaryFloatingPoint) -> Self {
        self.init(lhs.value / rhs)
    }

    public static func /= (lhs: inout Self, rhs: Int) {
        lhs = lhs / rhs
    }

    public static func /= (lhs: inout Self, rhs: Double) {
        lhs = lhs / rhs
    }

    public static func /= (lhs: inout Self, rhs: some BinaryInteger) {
        lhs = lhs / rhs
    }

    public static func /= (lhs: inout Self, rhs: some BinaryFloatingPoint) {
        lhs = lhs / rhs
    }
}

#if canImport(SwiftUI)
    public import SwiftUI

    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    extension View {
        @inlinable
        public func opacity(_ percentage: Percentage) -> some View {
            opacity(percentage.fraction)
        }

        @inlinable
        public func brightness(_ percentage: Percentage) -> some View {
            brightness(percentage.fraction)
        }

        @inlinable
        public func contrast(_ percentage: Percentage) -> some View {
            contrast(percentage.fraction)
        }

        @inlinable
        public func saturation(_ percentage: Percentage) -> some View {
            saturation(percentage.fraction)
        }

        @inlinable
        public func grayscale(_ percentage: Percentage) -> some View {
            grayscale(percentage.fraction)
        }
    }

    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    extension Color {
        @inlinable
        public func opacity(_ percentage: Percentage) -> Color {
            opacity(percentage.fraction)
        }
    }

    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
    extension ShapeStyle {
        @inlinable
        public func opacity(_ percentage: Percentage) -> some ShapeStyle {
            opacity(percentage.fraction)
        }
    }
#endif

#if canImport(UIKit)
    public import UIKit

    extension UIColor {
        @inlinable
        public func withAlphaComponent(_ percentage: Percentage) -> UIColor {
            withAlphaComponent(percentage.fraction)
        }
    }
#endif

#if canImport(AppKit) && !targetEnvironment(macCatalyst)
    public import AppKit

    extension NSColor {
        @inlinable
        public func withAlphaComponent(_ percentage: Percentage) -> NSColor {
            withAlphaComponent(percentage.fraction)
        }
    }
#endif

extension Percentage {

    fileprivate var value: Percent { Percent(rawValue: rawValue) }

    public var fraction: Double { value.fraction }

    public var clampedZeroToHundred: Self {
        if rawValue > 100 {
            100%
        } else if rawValue < 0 {
            0%
        } else {
            self
        }
    }

    public var isWithinStandardRange: Bool {
        rawValue >= 0 && rawValue <= 100
    }

    public func of<Value: BinaryInteger>(_ value: Value) -> Value {
        value * Value(rawValue.rounded()) / 100
    }

    public func of<ReturnValue: BinaryFloatingPoint>(
        _ value: some BinaryInteger
    ) -> ReturnValue {
        self.value.of(value)
    }

    public func of<Value: BinaryFloatingPoint>(_ value: Value) -> Value {
        self.value.of(value)
    }
}
