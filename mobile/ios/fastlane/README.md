fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## iOS

### ios signing

```sh
[bundle exec] fastlane ios signing
```

Fetch or create the App Store signing cert + provisioning profile. Usage: fastlane ios signing [readonly:true]

### ios preflight

```sh
[bundle exec] fastlane ios preflight
```

Check a version/build can be uploaded, before spending time on a build. Usage: fastlane ios preflight version:1.0.0 build:2 lane:beta

### ios beta

```sh
[bundle exec] fastlane ios beta
```

Upload the pre-built IPA to TestFlight. Run `flutter build ipa` first.

### ios release

```sh
[bundle exec] fastlane ios release
```

Upload the pre-built IPA to App Store Connect (no auto-submit).

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
