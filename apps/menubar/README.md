# Walrus menu-bar app

Shows mesh health from orca in the macOS menu bar, with quick actions.

## Two orcas, one icon

This Mac runs two orcas: the installed rc/stable one and a dev one (hot reload, possibly in
Docker) that can join and leave the mesh. The app holds a profile for each, **Installed**
and **Dev**, and polls both. The menu's profile switch picks the active one; the icon shows
the active profile's health, with a `DEV` badge while Dev is active, and quick actions
target the active profile.

Each profile has its own API address, peacock address and Keychain token (separate
Keychain accounts and defaults keys). Set them on the profile's tab in Settings. Dev has no
default address. "Dev: join mesh / leave mesh" shows only for Dev and stays disabled until
the generated orca client has that verb.

## App variants (for developing this app)

These are unrelated to the two orcas: Walrus Dev exists so a development build of the app
runs next to the installed app.

The variant is chosen at build time by `WALRUS_VARIANT` (read in `Package.swift`):

| Variant | Build | Bundle id | Menu-bar icon |
|---|---|---|---|
| Walrus | default | `me.scottkey.walrus.menubar` | dot |
| Walrus Dev | `WALRUS_VARIANT=dev` | `me.scottkey.walrus.menubar.dev` | hammer |

Each variant has its own Keychain service and UserDefaults suite (both named after the
bundle id), so the two apps run at once and never share tokens or settings; each holds its
own Installed and Dev profiles.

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
