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
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/FunkitShell.xcframework.zip",
    checksum: "5d81cb02b219e676bc7434944879df1622baa873589d923f6346b0ee38079827"
  ),
  .binaryTarget(
    name: "ExpoBrownfield",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/ExpoBrownfield.xcframework.zip",
    checksum: "441089a18a7b790e79c86241c4da7e2615531e5a1dcdde8b0141a4416e8f66a3"
  ),
  .binaryTarget(
    name: "ExpoFileSystem",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/ExpoFileSystem.xcframework.zip",
    checksum: "ceb27d02275da24ad31b311ec08236d62b913f517b8dc4861e4708ff15c7c7f4"
  ),
  .binaryTarget(
    name: "ExpoFont",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/ExpoFont.xcframework.zip",
    checksum: "05a34a192a3306d82f37b66d62da71b0c67c98b6386a33c622b97329d41da456"
  ),
  .binaryTarget(
    name: "ExpoModulesCore",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/ExpoModulesCore.xcframework.zip",
    checksum: "ff8c1a78c2aedaec46df5ecf28197afccf687e81318d1d9f8917e60967581210"
  ),
  .binaryTarget(
    name: "ExpoModulesJSI",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/ExpoModulesJSI.xcframework.zip",
    checksum: "58748cb732c1155bd97a41d9bd4df7ce275d9c69f828790c6cbfb56bff0596e0"
  ),
  .binaryTarget(
    name: "ExpoModulesWorklets",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/ExpoModulesWorklets.xcframework.zip",
    checksum: "56929f954d7fd4adb625ab3ef9fee0e9364bb47fee4cc1e0fc99203ce75a7a65"
  ),
  .binaryTarget(
    name: "Funkit",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/Funkit.xcframework.zip",
    checksum: "a268631a20476168b7a36ae412153b77c7f254ac5db044214836be44c00ad8f4"
  ),
  .binaryTarget(
    name: "IdensicMobileSDK",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/IdensicMobileSDK.xcframework.zip",
    checksum: "7519e44b81f9fec405e315167bfba94f5723971495dac3486ca4d1f818b46b10"
  ),
  .binaryTarget(
    name: "React",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/React.xcframework.zip",
    checksum: "e6f1f91ac66cf355e1ec3028b2f9316ecb4b9909eb83088fc3fda9978cf0cd45"
  ),
  .binaryTarget(
    name: "ReactNativeDependencies",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/ReactNativeDependencies.xcframework.zip",
    checksum: "008adaf1762190d11edd533821928be3b2c1d5adaf61d2f397107504164e326d"
  ),
  .binaryTarget(
    name: "hermesvm",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.13/hermesvm.xcframework.zip",
    checksum: "3bf68525ede299fb7bca713e658ace6fc10ddd4a4a46a805dda7d9572506029a"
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
