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
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/FunkitShell.xcframework.zip",
    checksum: "5c7767019b93c7ab4de0fc7812d678bb54081f438751139faa6a68595e5b1d6f"
  ),
  .binaryTarget(
    name: "ExpoBrownfield",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/ExpoBrownfield.xcframework.zip",
    checksum: "d1c131ea88eb1f904d60742ec9be9e5c457f65ee1cfb11293a78922b05be1b53"
  ),
  .binaryTarget(
    name: "ExpoFileSystem",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/ExpoFileSystem.xcframework.zip",
    checksum: "8a57c2f53084b62e422b29a594f89af871c8112c329dc0a135a4a267ea2db2b6"
  ),
  .binaryTarget(
    name: "ExpoFont",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/ExpoFont.xcframework.zip",
    checksum: "a5e01f5882e98d3ff7d4a45acac69a0da7e5ea4b1bd72f083a0ac80640bde27e"
  ),
  .binaryTarget(
    name: "ExpoModulesCore",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/ExpoModulesCore.xcframework.zip",
    checksum: "b6058cf2503bdfcb4e0c757fb54f8b3b717a03cee4511659b621d025dafd169e"
  ),
  .binaryTarget(
    name: "ExpoModulesJSI",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/ExpoModulesJSI.xcframework.zip",
    checksum: "ea90af33f62662d92928e9672494d973d68fe366ae5015be8e2d67a37943a00a"
  ),
  .binaryTarget(
    name: "ExpoModulesWorklets",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/ExpoModulesWorklets.xcframework.zip",
    checksum: "b2bb306413d3bb667792c2c8143ad695159b370bc6e2737ba99f08870b1cdbae"
  ),
  .binaryTarget(
    name: "Funkit",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/Funkit.xcframework.zip",
    checksum: "3da5c178b8abb267c7f8142bef443ff353d386ba968b07aad86d64b9fe8d32f7"
  ),
  .binaryTarget(
    name: "IdensicMobileSDK",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/IdensicMobileSDK.xcframework.zip",
    checksum: "609fce75ca371fe528d256a40d1d3aed6ed4f254e7e4340803a37764be6df841"
  ),
  .binaryTarget(
    name: "React",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/React.xcframework.zip",
    checksum: "1dc67c1ad69e4cec25f4d09bc122b83506cf23b93d77c10d96d27b91ca7eb474"
  ),
  .binaryTarget(
    name: "ReactNativeDependencies",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/ReactNativeDependencies.xcframework.zip",
    checksum: "7647212e707fa8055ebd8664170db5796e35d93dc74faef39c09e27528f29bec"
  ),
  .binaryTarget(
    name: "hermesvm",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.12/hermesvm.xcframework.zip",
    checksum: "8e093066350364424570bd41e40585a95073bebf3da70876dd533af37aa041b9"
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
