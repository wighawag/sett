<div align="center">
<a href="https://github.com/wighawag/sett"><img alt="Sett" src="https://raw.githubusercontent.com/wighawag/sett/main/media/preview.png" width="640" /></a>
</div>

# Sett

A small Android app for joining [Tunnet](https://github.com/tunnetio/core) Direct networks from your phone: an encrypted peer-to-peer mesh built on [iroh](https://github.com/n0-computer/iroh), with no account and no coordination server. Join by invite code, see your mesh IP and peers, ping them, connect and disconnect.

Sett is an independent client. It is not affiliated with or endorsed by the Tunnet project; it uses tunnetio/core's Android library (`core/android`), pinned by the `core` submodule, for the VPN host, the Keystore handling and the agent itself. This repository holds only the UI.

## Use

1. On a machine already in a Tunnet Direct network: `tunnet invite <network>`.
2. Paste the code into Sett and tap **Start and join**. Grant VPN consent, and local network access if asked (without it, peers are reached through relays only).
3. Once connected, peers appear with their state and path (direct or relay). **Ping** sends ICMP over the mesh.

Always-on VPN works through Android settings. An explicit Disconnect stays disconnected. Android runs one VPN at a time.

## Build

Prerequisites:

- JDK 17 or newer
- Android SDK with `platforms;android-37.0` and NDK `30.0.16248370`
- `cargo-ndk` 4.1.2 (`cargo install cargo-ndk --version 4.1.2 --locked`)
- Rust targets `aarch64-linux-android` and `x86_64-linux-android`

Set `ANDROID_HOME` (and leave `ANDROID_SDK_ROOT` unset or equal to it) or `sdk.dir` in `local.properties`.

```sh
git clone --recurse-submodules https://github.com/wighawag/sett
cd sett
./gradlew :app:assembleDebug -Ptunnet.abis=arm64-v8a   # phone only; omit for arm64 + x86_64
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

The agent is built with the Rust release profile. Expect several minutes per ABI for a cold build. Tests and lint: `./gradlew :app:testDebugUnitTest :app:lintDebug`.

To move to a newer core: `git -C core fetch --tags && git -C core checkout <tag>`, then commit the submodule.

## Release

`scripts/release.sh <version>` builds the signed release APK and publishes it as a GitHub release. It reads the signing configuration from `release.env.local` (never committed):

```sh
ANDROID_KEYSTORE_PATH=/path/to/release.jks
ANDROID_KEYSTORE_PASSWORD=...
ANDROID_KEY_ALIAS=...
ANDROID_KEY_PASSWORD=...
```

## License

AGPL-3.0-only. tunnetio/core, in `core/`, is under its own licenses (MPL-2.0 and Apache-2.0).
