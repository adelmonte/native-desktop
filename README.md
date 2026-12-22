# native-desktop

The desktop of the native distribution: niri, panel, launcher, terminal and the
programs around them, with the settings they start with.

Two packages come out of `package.build`:

- `native-desktop`: only dependencies, the programs.
- `native-desktop-defaults`: the settings.

| Directory | Goes to | For |
|-----------|---------|-----|
| `system/` | `/` | Programs that read a system-wide file. Updates reach everyone who has no file of their own. |
| `skel/` | `/etc/skel` | Programs that only read `~/.config`. Copied once, when a user is made. |
| `live/` | not packaged | The live session: `live/setup ROOT` makes the user `live` in an installed root. |

System-wide: niri (`/etc/niri/config.kdl`), fish
(`/usr/share/fish/vendor_conf.d/native-desktop.fish`), screenlock, fontconfig,
GSettings defaults, the portal choice and the session's services
(`/usr/lib/supervisor/user/`). Which services are enabled is per user, so that's in `skel/`.

In `skel/`: panel, launcher favourites, terminal, file-browser-tui, idle-daemon,
notification-daemon, music-tui, xdg-desktop-portal-plain, GTK's `settings.ini`.

## Change something as a user

- niri: `~/.config/niri/config.kdl` with `include "/etc/niri/config.kdl"` and your changes below it.
- fish: `~/.config/fish/` as always; an empty `conf.d/native-desktop.fish` there turns all of this off.
- services: `svctrl enable|disable <name>`.
- wallpaper: `wallpaper img <file>`. The first one is `/usr/share/backgrounds/native/default.*`, or a plain colour without it.

## Release

Tag `v<version>`, then next to `package.build`:

    git archive --prefix=native-desktop-<version>/ v<version> | gzip -n > native-desktop-<version>.tar.gz

and put its sha256 in `package.build`.

GPL-3.0-or-later. The fish prompt and three plugins are MIT, see `licenses/`.
