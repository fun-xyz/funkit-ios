// swift-tools-version: 6.0
// Funkit as binaries: the package clients add. The release copies this
// directory to the public repository, with FunkitStripe's source in place of
// the symlink.
//
// Funkit ships compiled, with library evolution, from
// scripts/build-xcframework.sh. FunkitStripe ships as source: it compiles
// against the host's own stripe-ios, which SPM builds without library
// evolution, so a prebuilt copy would break on the host's next Stripe update.
import PackageDescription

// BEGIN BINARY TARGETS
let shellFrameworks: [Target] = [
  .binaryTarget(
    name: "FunkitShell",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/FunkitShell.xcframework.zip",
    checksum: "f2f7a6f77bc0ce9c57839a9e33e6103ddb44f43a904ef875ac023d3375c08ac6"
  ),
  .binaryTarget(
    name: "ExpoBrownfield",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/ExpoBrownfield.xcframework.zip",
    checksum: "2f129106c40d0305e716d8cb89dcd0ee3399c2a166e86be6969e16e29bef9c71"
  ),
  .binaryTarget(
    name: "ExpoFileSystem",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/ExpoFileSystem.xcframework.zip",
    checksum: "84cc90ee1487701f944144ffd26018b2097db1dfc6c96a20de4fd1ec1adfc297"
  ),
  .binaryTarget(
    name: "ExpoFont",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/ExpoFont.xcframework.zip",
    checksum: "88d7f525d015ae161455bee2c0b54c248be2844f49d34dbafaf4831b009d99b6"
  ),
  .binaryTarget(
    name: "ExpoModulesCore",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/ExpoModulesCore.xcframework.zip",
    checksum: "7e64c1fcc9bb17ec6406a9326e5b776e81d3e771ef931fd08624aa892f83c6b1"
  ),
  .binaryTarget(
    name: "ExpoModulesJSI",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/ExpoModulesJSI.xcframework.zip",
    checksum: "99584fe72becf120b6558be0a4bf25fa19581354be997828db2dc2d0a149c313"
  ),
  .binaryTarget(
    name: "ExpoModulesWorklets",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/ExpoModulesWorklets.xcframework.zip",
    checksum: "3c4842bb0c17c01e47b6531817d97051296e4a950da277bb929745dc7ed822cf"
  ),
  .binaryTarget(
    name: "Funkit",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/Funkit.xcframework.zip",
    checksum: "ebb0f5eeb97131f5501fb4b01e7972dc4a49720768c5cb604b8f06c1997d0cea"
  ),
  .binaryTarget(
    name: "IdensicMobileSDK",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/IdensicMobileSDK.xcframework.zip",
    checksum: "492620b351cf5797e04acbcdec902b3c0b7d9431786e2c2ab78ef4d435f7bc01"
  ),
  .binaryTarget(
    name: "React",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/React.xcframework.zip",
    checksum: "78305bf6925d97809e00b0a2b600f708690c9c5f207c39818e4750b9a9958740"
  ),
  .binaryTarget(
    name: "ReactNativeDependencies",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/ReactNativeDependencies.xcframework.zip",
    checksum: "d098a530d48e12599e13441982ad5b54a9c1bbd855b464f8a08b2e4a5d440295"
  ),
  .binaryTarget(
    name: "hermesvm",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.14/hermesvm.xcframework.zip",
    checksum: "2cbc2046833c2adcc5fef19402b9ae531d2fd1cc8800ffa57d39ebca0d08383d"
  ),
]
// END BINARY TARGETS

/// Funkit and the runtime frameworks it links. A host must embed every
/// one, so both products carry them all.
let runtime: [Target.Dependency] = shellFrameworks.map { .target(name: $0.name) }

let package = Package(
  name: "funkit-ios",
  platforms: [.iOS(.v17)],
  products: [
    .library(name: "Funkit", targets: shellFrameworks.map(\.name)),
    .library(name: "FunkitStripe", targets: ["FunkitStripe"]),
  ],
  dependencies: [
    // Keep in step with the range in fun-xyz/funkit-swift's Package.swift.
    .package(url: "https://github.com/stripe/stripe-ios-spm", "26.13.0"..<"27.0.0")
  ],
  targets: shellFrameworks + [
    .target(
      name: "FunkitStripe",
      dependencies: runtime + [
        .product(name: "StripeCryptoOnramp", package: "stripe-ios-spm"),
        .product(name: "StripePaymentSheet", package: "stripe-ios-spm"),
        .product(name: "StripeApplePay", package: "stripe-ios-spm"),
      ],
      swiftSettings: [.swiftLanguageMode(.v5)]
    )
  ]
)
