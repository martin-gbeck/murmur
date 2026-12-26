# Status

## Installing from a fresh copy (checked 2026-12-26)

Checked on an Apple Silicon Mac with macOS 27.2 and Swift 6.4.4:

- `packaging/build.sh` failed on Swift 6.4 because it expected the binary in `.build/arm64-apple-macosx/release`. It now asks SwiftPM for the folder.
- The build and the unit tests pass with full Xcode and with only the Command Line Tools. The build also passes from a copy flagged as a browser download.
- Not checked: a live dictation, and the Accessibility and microphone prompts. Those need a real key and someone at the Mac.

The v1.0.0 download on GitHub still uses models that OpenAI [shuts down](https://developers.openai.com/api/docs/deprecations): clean-up (`gpt-4o-mini`) on 14 January 2027, transcription (`gpt-4o-mini-transcribe`, `whisper-1`) on 26 February 2027. The code is at 1.1.0 and uses the new ones. Pushing the tag `v1.1.0` makes CI build and publish the new `Murmur.zip`.

## What a signed and notarized .dmg still needs

In order, from Apple's guides on [notarizing](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution), [its command line](https://developer.apple.com/documentation/security/customizing-the-notarization-workflow) and [packaging](https://developer.apple.com/documentation/xcode/packaging-mac-software-for-distribution):

1. **A Developer ID Application certificate**, with its private key in the keychain of the Mac that builds. It needs a paid Apple Developer membership, and the team's Account Holder creates it. An Apple Development certificate is not accepted.
2. **A signed app**: `SIGN_IDENTITY="Developer ID Application: …" ./packaging/build.sh`. The script already sets the hardened runtime, the timestamp and the microphone entitlement (`packaging/Murmur.entitlements`). This path has not been run with a real certificate.
3. **Notary login**, stored once: `xcrun notarytool store-credentials murmur`, with an app-specific password or an App Store Connect API key.
4. **A disk image step, not written yet**: put `Murmur.app` and a link to `/Applications` in a folder, make a UDZO `.dmg` with `hdiutil`, and sign it with the same certificate and `--timestamp`.
5. **Notarize and staple the `.dmg`**: `xcrun notarytool submit Murmur.dmg --keychain-profile murmur --wait`, then `xcrun stapler staple Murmur.dmg`.
6. **Open the download on a Mac that has never run Murmur**, then update the README: the Open Anyway steps go, and so does re-adding Accessibility after an update.

If CI should do this, `.github/workflows/ci.yml` has to import the certificate from a GitHub secret into a temporary keychain, set `SIGN_IDENTITY` for `build.sh`, run steps 4 and 5 with the notary login from another secret, and upload the `.dmg` instead of `Murmur.zip`.
