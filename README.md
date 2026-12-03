# Funkit for iOS

Fun deposits and withdrawals in a native iOS app, with no React Native in the
host. This package ships Funkit as prebuilt frameworks.

## Requirements

| | |
| --- | --- |
| iOS | 17.0+ |
| Xcode | The version that built the release, or newer (see the release notes) |
| Stripe rail (optional) | stripe-ios 26.13.0 up to, not including, 27.0.0 |

## Install

```swift
dependencies: [
  .package(url: "https://github.com/fun-xyz/funkit-ios", exact: "<version>")
],
targets: [
  .target(name: "YourApp", dependencies: [
    .product(name: "Funkit", package: "funkit-ios"),
    // Only with the Stripe rail.
    .product(name: "FunkitStripe", package: "funkit-ios"),
  ])
]
```

`Funkit` and the runtime frameworks it links are XCFrameworks that
download from `sdk-cdn.fun.xyz`; Xcode embeds and signs them with your app.
`FunkitStripe` is source, because it compiles against your app's own
stripe-ios.

## Verify the binaries

Fun signs each XCFramework it builds with its Apple Distribution identity,
`Apple Distribution: The Fun Group Inc. (4YX7USBGCA)`. The current certificate
expires on 2027-11-11, and later releases are signed with its renewal from the
same team. Each signature is timestamped, so a release still verifies after
its certificate expires.
That includes `React` and `ReactNativeDependencies`. Up to 0.1.0-rc.12 they
kept React's self-signed "React Org" signature. Xcode remembers a framework's
signer, so it may ask you once to accept Fun as their new signer. Each
release also carries a GitHub build provenance attestation and a CycloneDX
SBOM, next to its zips:

```sh
v=<version>
base=https://sdk-cdn.fun.xyz/funkit-swift/$v
curl -fsSL --remote-name-all $base/{SHA256SUMS,attestation.sigstore.json,Funkit.xcframework.zip}
gh attestation verify SHA256SUMS --bundle attestation.sigstore.json \
  --repo fun-xyz/funkit \
  --signer-workflow fun-xyz/funkit/.github/workflows/release-funkit-swift.yml \
  --source-ref refs/tags/funkit-swift@$v
shasum -a 256 --ignore-missing -c SHA256SUMS
ditto -x -k Funkit.xcframework.zip . && codesign --verify --strict Funkit.xcframework
codesign -dvv Funkit.xcframework 2>&1 | grep TeamIdentifier  # TeamIdentifier=4YX7USBGCA
```

The SBOM, `sbom.cdx.json`, lists every XCFramework with its zip's SHA-256,
the CocoaPods and npm packages inside them, and the Swift packages this
package declares. Check it the same way:

```sh
curl -fsSL --remote-name-all $base/{sbom.cdx.json,sbom.sigstore.json}
gh attestation verify sbom.cdx.json --bundle attestation.sigstore.json \
  --repo fun-xyz/funkit \
  --signer-workflow fun-xyz/funkit/.github/workflows/release-funkit-swift.yml \
  --source-ref refs/tags/funkit-swift@$v
gh attestation verify Funkit.xcframework.zip --bundle sbom.sigstore.json \
  --predicate-type https://cyclonedx.org/bom \
  --repo fun-xyz/funkit \
  --signer-workflow fun-xyz/funkit/.github/workflows/release-funkit-swift.yml \
  --source-ref refs/tags/funkit-swift@$v
```

Versions up to 0.1.0-rc.9 were built in another repository. For those, pass
`--repo fun-xyz/funkit-swift`,
`--signer-workflow fun-xyz/funkit-swift/.github/workflows/release.yml` and
`--source-ref refs/tags/$v` instead.

It needs the GitHub CLI 2.102.0 or later, but no GitHub account. Offline,
add `--custom-trusted-root trusted_root.jsonl`, saved earlier with
`gh attestation trusted-root > trusted_root.jsonl`.

## Crash symbols for React

Fun strips the local symbols from `React` and `ReactNativeDependencies`.
Without their dSYMs, a crash report or LLDB shows React's private functions
as unnamed frames. React Native publishes the dSYMs on Maven Central. The
release's SBOM names the React Native version to download:

```sh
v=<version>
curl -fsSLO https://sdk-cdn.fun.xyz/funkit-swift/$v/sbom.cdx.json
rn=$(jq -r '.components[] | select(."bom-ref" == "xcframework:React") | .version' sbom.cdx.json)
maven=https://repo1.maven.org/maven2/com/facebook/react/react-native-artifacts/$rn/react-native-artifacts-$rn
curl -fsSLO $maven-reactnative-core-dSYM-release.tar.gz          # React
curl -fsSLO $maven-reactnative-dependencies-dSYM-release.tar.gz  # ReactNativeDependencies
mkdir core deps
tar -xzf react-native-artifacts-$rn-reactnative-core-dSYM-release.tar.gz -C core
tar -xzf react-native-artifacts-$rn-reactnative-dependencies-dSYM-release.tar.gz -C deps
```

Each archive has one `.dSYM` per slice, under the slice's name. Check that
the device slice's UUIDs match the frameworks your app ships:

```sh
dwarfdump --uuid core/ios-arm64/React.framework.dSYM
dwarfdump --uuid YourApp.app/Frameworks/React.framework/React
dwarfdump --uuid deps/ios-arm64/ReactNativeDependencies.framework.dSYM
dwarfdump --uuid YourApp.app/Frameworks/ReactNativeDependencies.framework/ReactNativeDependencies
```

Then upload those dSYMs to your crash reporter, the same way as your app's
own.

## Switching over outcomes

`Funkit` is built with library evolution, so later versions may add
cases to its enums. Add `@unknown default` to every `switch` over one:

```swift
switch try await funkit.deposit(depositConfig) {
case .submitted(let orderID, _): log(orderID) // not settled: credit from your webhook
case .closed: break
@unknown default: break
}
```

The integration guide covers configuration, presenting the flows, the
Stripe rail and the entitlements each provider needs.
