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
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/FunkitShell.xcframework.zip",
    checksum: "ee36e083e0f0964c8653708b39534b033ba686768693a6e4fc14353489e3a467"
  ),
  .binaryTarget(
    name: "ExpoBrownfield",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/ExpoBrownfield.xcframework.zip",
    checksum: "dcfb99675b5636436e467cf95b446bdea4e56beb68069f01a6f071cde654b713"
  ),
  .binaryTarget(
    name: "ExpoFileSystem",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/ExpoFileSystem.xcframework.zip",
    checksum: "9851465c3e4ee3611ac4840c61d2c79a7a49d397a93547a0891c5a4a9be9f67e"
  ),
  .binaryTarget(
    name: "ExpoFont",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/ExpoFont.xcframework.zip",
    checksum: "513d0144b897fcdc36a296e9e4974803e17b9669244af76178965916f26ce488"
  ),
  .binaryTarget(
    name: "ExpoModulesCore",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/ExpoModulesCore.xcframework.zip",
    checksum: "47f307fdd09e2fc0f193c79c87e14008f819f45bb67ae2c1cd49bcbd089c03ff"
  ),
  .binaryTarget(
    name: "ExpoModulesJSI",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/ExpoModulesJSI.xcframework.zip",
    checksum: "10994c323b811a88473f848909a65269e85779de43774953940518025453c0d7"
  ),
  .binaryTarget(
    name: "ExpoModulesWorklets",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/ExpoModulesWorklets.xcframework.zip",
    checksum: "3ce8db2f9218778dd57a00a2c70431fcd595d6a400338cb8f546ad81911382c1"
  ),
  .binaryTarget(
    name: "Funkit",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/Funkit.xcframework.zip",
    checksum: "6d18c5628a866791dd3a47074cea1e8a7056c110ea64323c9ef682a90822c585"
  ),
  .binaryTarget(
    name: "IdensicMobileSDK",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/IdensicMobileSDK.xcframework.zip",
    checksum: "0a83a613873b3fabc9061180fd0171894ffa416aec0a9089cfb1989896e1b5e1"
  ),
  .binaryTarget(
    name: "React",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/React.xcframework.zip",
    checksum: "70a5ee6186f0420d8b16a50d6798c1e969c6d3e7c835ff969d1cc8d88ce40059"
  ),
  .binaryTarget(
    name: "ReactNativeDependencies",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/ReactNativeDependencies.xcframework.zip",
    checksum: "8269bbf360e8381940172384fbc5834f93e4a6f76b119544d6d22644d6e0eb55"
  ),
  .binaryTarget(
    name: "hermesvm",
    url: "https://sdk-cdn.fun.xyz/funkit-swift/0.1.0-rc.11/hermesvm.xcframework.zip",
    checksum: "a7821a35f4f286da3462015fb73cd4a4fc560edffabaec395d5941de13b91dfc"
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
