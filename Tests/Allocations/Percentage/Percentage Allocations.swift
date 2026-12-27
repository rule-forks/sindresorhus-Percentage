#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import Percentage
    import Testing

    extension Allocations {
        @Test
        func `a percentage in a format style`() {
            let percentage = Percentage(12.5)
            let style = FloatingPointFormatStyle<Double>.Percent()
            Self.record("Percentage.formatted(_:)", expected: 1) {
                Benchmark.consume(percentage.formatted(style))
            }
        }
    }
#endif
