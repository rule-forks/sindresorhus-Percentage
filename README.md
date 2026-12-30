# sindresorhus-Percentage

A fork of [sindresorhus/Percentage](https://github.com/sindresorhus/Percentage) 3.0.0: its API over rule.codes' packages. Not affiliated with sindresorhus.

The original is the work of sindresorhus, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of [Percentage](https://github.com/sindresorhus/Percentage) 3.0.0, over rule.codes.

Code that is written against Percentage builds against this package when its manifest changes the lines below. The module is still `Percentage`, and `10% * 2` is 20%.

| Percentage's name | What gives it here |
|---|---|
| `Percentage`, its fraction, `of` for floating-point values, sums, a percentage times or divided by a number, `increased(by:)` and `decreased(by:)` for floating-point values, `from`, `change`, `originalValueBeforeIncrease`, `originalValueBeforeDecrease`, `isPercentOf`, `random(in:)` | [percent](https://github.com/rule-codes/percent), rule.codes' percentage |
| `of` for integers, a percentage times or divided by a percentage, clamping, `description` and `formatted` | this package, as Percentage answers them; the text comes from Foundation |

```swift
// Percentage's package
.package(url: "https://github.com/sindresorhus/Percentage", from: "3.0.0")
.product(name: "Percentage", package: "Percentage")

// This fork
.package(url: "https://github.com/rule-forks/sindresorhus-Percentage", branch: "main")
.product(name: "Percentage", package: "sindresorhus-Percentage")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. A target that takes Percentage by the name `"Percentage"` alone also changes to `.product(…)` as above.

Where another dependency still takes the original, the root package also sets a mirror, with the original's URL exactly as that dependency writes it, `.git` included:

```sh
swift package config set-mirror --original https://github.com/sindresorhus/Percentage --mirror https://github.com/rule-forks/sindresorhus-Percentage
```

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27. No rule.codes package depends on this one.

The copy of Percentage's tests in this repository expects what Percentage 3.0.0's tests expect. It imports CoreGraphics and SwiftUI only where they exist, and leaves out the test of the SwiftUI overloads where SwiftUI does not exist, so that it compiles on Linux.

The operators for two percentages are declared here outside the type, over the protocol `Percentage.Operand`. With Swift 6.4 the original reads the number in `10% * 2`, `3 * 50%` and `100% / 4` as a percentage, so `10% * 2` is 0.2% and four of its tests fail. Here it is 20% and those tests pass. Code that writes `Percentage.*` or `Percentage./` for two percentages writes the operator alone.

`from`, `change`, `increased(by:)`, `decreased(by:)` and `originalValueBeforeIncrease` for floating-point values are computed as percent computes them, so a last digit can differ from the original's.

## What differs from Percentage 3.0.0

- missing `Percentage.*(_:_:)`: declared outside the type, so that a number beside a percentage stays a number
- missing `Percentage./(_:_:)`: declared outside the type, for the same reason
- added `*(_:_:)`: the product of two percentages
- added `/(_:_:)`: the quotient of two percentages
- added `Percentage.Operand`: what those two operators take
- added `Percentage.Operand.fraction`: what those two operators read
- added `Percentage`: conforms to `Percentage.Operand`

## Notice

The names, tests and code of Percentage are Sindre Sorhus', under the MIT licence in `LICENSE-MIT`.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
