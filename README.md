# native-desktop

The desktop of the native distribution: compositor, panel, launcher, terminal and the
programs around them, with the settings they start with.

Six packages come out of `package.build`:

- `native-desktop`: only dependencies, the programs.
- `native-desktop-defaults`: the settings.
- `native-desktop-icons`: Tela's folders in Nord blue, over Papirus.
- `native-desktop-themes`, optional: brings Nordic and Simp1e in, see Themes.
- `native-backgrounds`: the wallpapers.
- `native-desktop-firefox`, optional: Firefox in the look of the desktop.

| Directory | Goes to | For |
|-----------|---------|-----|
| `system/` | `/` | Programs that read a system-wide file. Updates reach everyone who has no file of their own. |
| `skel/` | `/etc/skel` | Programs that only read `~/.config`. Copied once, when a user is made. |
| `tiles/` | `/etc/skel/.config/terminal/background.png` | The terminal's background, one period of a honeycomb, rendered at build time. |
| `icons/` | `/usr/share/icons` | The icon themes, only in `native-desktop-icons`. |
| `themes/` | `/usr/share/glib-2.0/schemas` | The GTK theme's name, only in `native-desktop-themes`. |
| `firefox/` | `/usr` | The Firefox look, see below. |
| `live/` | not packaged | The live session: `live/setup ROOT` makes the user `live` in an installed root. |

System-wide: compositor and niri (`/etc/niri/config.kdl`), fish
(`/usr/share/fish/vendor_conf.d/native-desktop.fish`), screenlock, fontconfig,
GSettings defaults, the portal choice and the session's services
(`/usr/lib/supervisor/user/`). Which services are enabled is per user, so that's in `skel/`.

In `skel/`: `niri/config.kdl` with nothing but the `include` of that file, panel, launcher favourites, terminal, file-browser-tui, idle-daemon,
notification-daemon, music-tui, xdg-desktop-portal-plain, GTK's `settings.ini`.

## The compositor

`native-desktop-session` starts `compositor`, which reads niri's config and draws with
Vulkan. Where that finds no graphics card with Vulkan 1.3, it starts niri instead, with
the same config. `/usr/lib/native-desktop/msg` is `compositor msg` or `niri msg`,
whichever runs. To always have niri, put `niri --session` in place of
`native-desktop-session` in `~/.bash_profile`.

## Change something as a user

- windows, shortcuts, screens: `~/.config/niri/config.kdl`, below its `include "/etc/niri/config.kdl"`.
- fish: `~/.config/fish/` as always; an empty `conf.d/native-desktop.fish` there turns all of this off.
- more than one screen: Super+Ctrl+Left/Right goes to the next one, with Shift the column comes along.
- services: `svctrl enable|disable <name>`.
- wallpaper: `wallpaper img <file>`. The first one is `/usr/share/backgrounds/native/default.*`, or a plain colour without it.

## Themes

The icons are `Tela-nord-dark` from `native-desktop-icons`: Tela's folders, everything
else from `Papirus-Dark`. The cursors are a theme of the desktop's own,
`native-desktop-cursors`. It holds no pictures, only what to inherit: Simp1e
(`Simp1e-Mix-Dark`), then Adwaita. So installing or removing Simp1e needs no change to a
setting; programs pick it up when they start.
GTK has no such list: `native-desktop-themes` sets `Nordic-bluish-accent`, and without
that package GTK programs have their own dark look.

## Firefox

`native-desktop-firefox` is Lepton with native's own rules in `native.css` on top.
Firefox's autoconfig (`/usr/lib/firefox/native-desktop-firefox.cfg`) gives a new
profile, at its first start, a `chrome/` directory with two files that import the
sheets in `/usr/share/native-desktop-firefox`. Used profiles are left alone.

- Your own rules: below the import in the profile's `chrome/userChrome.css`.
- Without the look: delete the profile's `chrome/`, or set
  `toolkit.legacyUserProfileCustomizations.stylesheets` to false in `about:config`.
- Without the package, the import finds nothing and Firefox looks as it always does.
- Firefox reads one autoconfig file: a machine with its own `general.config.filename`
  has to choose.

## Release

Tag `v<version>`, then next to `package.build`:

    git archive --prefix=native-desktop-<version>/ v<version> | gzip -n > native-desktop-<version>.tar.gz

and put its sha256 in `package.build`.

GPL-3.0-or-later. The fish prompt and three plugins are MIT, see `licenses/`.
`firefox/` is MPL-2.0 and MIT, see `firefox/NOTICE`. `icons/` is GPL-3.0-only, see `icons/CREDITS`.
