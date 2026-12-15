<div align="center">

<img src=".github/telerung.svg" width="128" alt="TeleRung app icon">

# TeleRung for Android

**An unofficial Telegram client, minimally modified to add the [OpenRung SDK](https://github.com/openrung/openrung-sdk).**

[![Download APK](https://img.shields.io/badge/Download-APK-10433B?logo=android&logoColor=white)](https://github.com/openrung/telerung-android/releases/latest)
[![OpenRung SDK 0.3.3](https://img.shields.io/badge/OpenRung%20SDK-0.3.3-1D8A4F)](https://github.com/openrung/openrung-sdk)
[![License: GPL-2.0-or-later](https://img.shields.io/badge/license-GPL--2.0--or--later-blue)](LICENSE)

[TeleRung for iOS](https://github.com/openrung/telerung-ios) · [WikiRung for Android](https://github.com/openrung/wikirung-android) · [WikiRung for iOS](https://github.com/openrung/wikirung-ios)

</div>

---

TeleRung is [Telegram for Android](https://github.com/DrKLO/Telegram) with one
addition: the OpenRung SDK. It shows what the SDK does in a real app: Telegram
connects directly while it can, and when the direct connection to Telegram's
data centers fails, the SDK carries those connections through an OpenRung relay.
No VPN, no extra permission, nothing else on the device changes.

```mermaid
flowchart LR
    app["TeleRung"] -- "direct" --> dc["Telegram"]
    app -. "if direct fails" .-> relay["OpenRung relay"] -.-> dc
```

## The integration

The SDK starts once and hands its loopback proxy to Telegram's network layer:

```java
OpenRungConfig config =
        new OpenRungConfig(Collections.singletonList("telegram-dc.invalid"));
if (OpenRung.start(context, config)) {
    OpenRungProxy proxy = OpenRung.getProxy();  // Telegram's default proxy
}
```

| File | Change |
| --- | --- |
| [`ConnectionsManager.java`](TMessagesProj/src/main/java/org/telegram/tgnet/ConnectionsManager.java) | Starts the SDK and gives its proxy to Telegram. A proxy the user sets in Telegram still wins; if the SDK cannot start, Telegram connects directly. |
| [`openrung/telegram.go`](openrung/telegram.go), [`openrung/hosts.patch`](openrung/hosts.patch) | Telegram reaches its data centers by IP address, so the build adds one declaration, `telegram-dc.invalid`, that matches [Telegram's published ranges](https://core.telegram.org/resources/cidr.txt). |

Everything else is what an unofficial client needs: its own name, icon, package
(`org.telegram.messenger.telerung`) and API credentials, with no Firebase,
update checks or in-app purchases.
[Integration notes and build instructions](openrung/README.md).

## Get it

- **Download:** [`TeleRung-arm64.apk`](https://github.com/openrung/telerung-android/releases/latest)
  for arm64 phones. Check it against the `.sha256` file next to it.
  It installs alongside Telegram.
- **Build:** see [the build instructions](openrung/README.md#build).

> [!NOTE]
> TeleRung is not made or endorsed by Telegram. Use a test account. A relay
> sees which Telegram data center a connection goes to, and when, but not its
> content. Read [what the SDK sends](https://github.com/openrung/openrung-sdk#what-the-sdk-sends)
> before you use it. Calls, push notifications and links you open may use
> other connections.

## License

GPL-2.0-or-later, like Telegram for Android. The files in [`openrung/`](openrung)
are MPL-2.0. The OpenRung SDK is MPL-2.0 and carries its own
[third-party notices](https://github.com/openrung/openrung-sdk/blob/main/THIRD_PARTY_NOTICES.md).
