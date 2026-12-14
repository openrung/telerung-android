# TeleRung

**TeleRung** is an **unofficial** Telegram client for Android that shows the
[OpenRung SDK](https://github.com/openrung/openrung-sdk) in a real app. It is
[Telegram Android 13.4.6](https://github.com/DrKLO/Telegram/commit/4a0740dc2a41e53bbb563eee9dafdcf3999bb8d7)
with the SDK added. It is not made or endorsed by Telegram.

Telegram connects directly while it can. When the direct connection to
Telegram's data centers fails, the SDK carries those connections through an
OpenRung relay. Nothing else on the device changes: no VPN, no permission.

> [!NOTE]
> Use a test account. A relay sees which Telegram data center a connection
> goes to, and when, but not its content. Read the SDK's
> [privacy notes](https://github.com/openrung/openrung-sdk#what-the-sdk-sends)
> before you use it. Calls, push notifications and links you open may use
> other connections.

## What was changed

- [`ConnectionsManager.java`](../TMessagesProj/src/main/java/org/telegram/tgnet/ConnectionsManager.java):
  starts the SDK and gives its loopback proxy to Telegram's network layer. A
  proxy the user configures in Telegram still takes priority; if the SDK
  cannot start, Telegram connects directly.
- [`telegram.go`](telegram.go), [`hosts.patch`](hosts.patch): Telegram connects
  to its data centers by IP address, which the stock SDK never relays. This
  build adds one reserved declaration, `telegram-dc.invalid`, that matches a
  fixed copy of [Telegram's published address ranges](https://core.telegram.org/resources/cidr.txt).
  [`build-sdk.sh`](build-sdk.sh) applies it to SDK 0.3.3 while building.
- The app's name, icon, package (`org.telegram.messenger.telerung`) and API
  credentials are its own. It has no Firebase project, no update checks and no
  in-app purchases.

## Build

JDK 17, Go 1.26, Android SDK 36 with build tools 36, CMake 3.22.1, and NDKs
27.3.13750724 (client), 28.2.13676358 (Media3) and 29.0.14206865 (SDK). Clone
[openrung-sdk](https://github.com/openrung/openrung-sdk) next to this checkout,
or set `OPENRUNG_SDK` to it.

```sh
git submodule update --init --depth 1 --jobs 6
./openrung/build-sdk.sh                         # SDK AAR with the Telegram patch
./gradlew :TMessagesProj_App:assembleAfatDebug  # debug build
```

A release build needs your own `api_id` and `api_hash` from
[my.telegram.org](https://my.telegram.org/apps) in
`~/.config/openrung/telegram-beta/telegram.properties`, and a signing key;
see [`build-release.sh`](build-release.sh).

## License

GPL-2.0-or-later, like Telegram for Android. The files in this directory are
MPL-2.0. The SDK is MPL-2.0 and carries the notices in its
[`THIRD_PARTY_NOTICES.md`](https://github.com/openrung/openrung-sdk/blob/main/THIRD_PARTY_NOTICES.md).
