# Walrus menu-bar app

Shows mesh health from orca in the macOS menu bar, with quick actions.

## Variants

The variant is chosen at build time by `WALRUS_VARIANT` (read in `Package.swift`):

| Variant | Build | Bundle id | Menu-bar icon |
|---|---|---|---|
| Walrus | default | `me.scottkey.walrus.menubar` | dot |
| Walrus Dev | `WALRUS_VARIANT=dev` | `me.scottkey.walrus.menubar.dev` | hammer + `DEV` |

Each variant has its own Keychain service and UserDefaults suite (both named after the
bundle id), so the two run at once and each needs its own API token and server address.
Set them in each app's Settings.

## Install

```sh
make install
```

Builds release, assembles `~/Applications/Walrus.app` (ad-hoc signed, no Developer ID),
adds it as a login item through System Events, and launches it. If macOS refuses the
login-item request, add Walrus in System Settings > General > Login Items.

## Develop next to it

```sh
make dev
```

Builds debug as Walrus Dev into `.build/dev-variant`, wraps it in `Walrus Dev.app` there,
and runs it in the foreground. Rerunning rebuilds and replaces the previous dev process;
the installed Walrus keeps running. The two variants use separate build directories, so
neither invalidates the other's cache.

## Test

```sh
make test
```
