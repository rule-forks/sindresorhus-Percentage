import Foundation
import Percentage
import Testing

struct `Percentage Fork Tests` {
    @Test func `a number scales a percentage and is not read as a percentage`() {
        #expect(10% * 2 == 20%)
        #expect(3 * 50% == 150%)
        #expect(100% / 4 == 25%)
        var value = 10%
        value *= 3
        #expect(value == 30%)
    }

    @Test func `two percentages multiply and divide as fractions`() {
        #expect(50% * 50% == 25%)
        #expect(20% / 10% == 200%)
        var value = 50%
        value *= 50%
        #expect(value == 25%)
    }

    @Test func `generic numeric code multiplies percentages as fractions`() {
        func square<Value: Numeric>(_ value: Value) -> Value { value * value }
        #expect(square(50%) == 25%)
    }

    @Test func `a percentage is stored as one number`() throws {
        let data = try JSONEncoder().encode([12.5%])
        #expect(String(decoding: data, as: UTF8.self) == "[12.5]")
        #expect(try JSONDecoder().decode([Percentage].self, from: data) == [12.5%])
    }

    @Test func `the share questions keep the answers of the original`() {
        #expect(50%.of(201) == 100)
        #expect(Percentage.from(1, of: 0) == 0%)
        #expect(Percentage.change(from: 0, to: -5).rawValue == .infinity)
        #expect(150%.originalValueBeforeDecrease(finalValue: 10) == .infinity)
        #expect(0%.isPercentOf(10) == .infinity)
    }
}
