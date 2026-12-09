# Lock Clock

A minimal date and digital clock at the top of the Omarchy lock screen, drawn
with the active theme's font, colors, and spacing.

![Lock Clock on the Omarchy lock screen](preview.png)

## What it adds

Compared with the built-in `omarchy.lock`, while you are locked you get:

- A large digital clock at the top center, using the active theme's monospace
  family and `Style.font` scale.
- The current date and weekday beneath it, localized through the Omarchy
  language and region settings.
- A soft top scrim and a light text shadow so the clock stays legible on light
  wallpapers without turning into a card.

Everything else is Omarchy's lock screen: the same blurred wallpaper, password
field, separate password and fingerprint PAM flows, failure handling, wake
handling, and theme integration. No authentication code was changed.

The time follows the locale's short time format (24-hour for `zh-CN`,
12-hour with AM/PM for `en-US`), and the date follows the locale's long date
format with the weekday placed beside the date.

## Requirements

- Omarchy 4.6.0 or newer (Quickshell plugin system).
- No external packages or services.

The bundled lock files are from Omarchy 4.6.0. See [Updating](#updating) after a
major Omarchy release.

## Install

```bash
omarchy plugin add https://github.com/Braudel-S/omarchy-lock-clock.git --enable
omarchy restart shell
```

Enabling this plugin disables the built-in `omarchy.lock`, because only one
session-lock service can run at a time. Check it with:

```bash
omarchy plugin list | grep -E 'lock-clock|omarchy.lock'
```

If `omarchy.lock` is still enabled, disable it and restart the shell:

```bash
omarchy plugin disable omarchy.lock
omarchy restart shell
```

Test the lock with your lock keybinding before relying on it.

## Customize

Edit the plugin's own view, then restart the shell:

```bash
$EDITOR ~/.config/omarchy/plugins/io.github.braudel-s.lock-clock/LockView.qml
omarchy restart shell
```

The file has three knobs at the top of the clock block:

- `anchors.topMargin` — how far the clock sits from the top edge.
- `font.pixelSize: Math.round(Commons.Style.font.display * 3.5)` — the clock
  size. It scales with the theme's base font size.
- The scrim's `0.82` / `0.62` alphas — how strongly the top fades into the
  wallpaper.

The date and time always follow the active Omarchy language and theme, so no
per-theme configuration is needed.

## Remove

```bash
omarchy plugin remove io.github.braudel-s.lock-clock
omarchy restart shell
```

Removing the plugin restores `omarchy.lock` if it was enabled when the clone
was removed. If the stock lock is still off, re-enable it:

```bash
omarchy plugin enable omarchy.lock
omarchy restart shell
```

The plugin writes nothing outside its own folder.

## Updating

```bash
omarchy plugin update io.github.braudel-s.lock-clock
omarchy restart shell
```

`FingerprintModel.js`, `poster.sh`, and `StockLockView.qml` are bundled copies
of Omarchy's lock plugin from 4.6.0. `Service.qml` is the same file with one
change: `backgroundService` is `null`, because a third-party plugin cannot look
up `omarchy.background`. `LockView.qml` is this plugin's own file and extends
`StockLockView`.

After a major Omarchy update, compare the bundled stock files with the installed
ones and sync any fixes:

```bash
diff -u /usr/share/omarchy/shell/plugins/lock/LockView.qml \
  ~/.config/omarchy/plugins/io.github.braudel-s.lock-clock/StockLockView.qml
diff -u /usr/share/omarchy/shell/plugins/lock/Service.qml \
  ~/.config/omarchy/plugins/io.github.braudel-s.lock-clock/Service.qml
```

The `Service.qml` diff should contain only the `backgroundService` change. If
the lock stops loading, check the shell log:

```bash
journalctl --user -b | grep -i 'lock-clock\|braudel'
```

## Security note

This is a lock screen: it stands between a locked session and your desktop.
Omarchy plugins run unsandboxed. The password and fingerprint flows are
inherited from Omarchy's lock plugin and were not modified, but read
`LockView.qml`, `StockLockView.qml`, and `Service.qml` before installing.

## License

MIT. Lock Clock is a derivative work of the Omarchy lock plugin by David
Heinemeier Hansson (https://github.com/omacom/omarchy), redistributed under the
MIT License. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
