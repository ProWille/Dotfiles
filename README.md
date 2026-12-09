# Hyprland + Noctalia Dotfiles

Personal configuration for Hyprland (Lua config) + Noctalia desktop,
tested on Arch-based distributions (CachyOS, EndeavourOS).

![Desktop](docs/screenshots/desktop.webp)

## Features

- Hyprland Lua config (0.55+) with split module files
- Noctalia shell: bar, dock, lock screen, idle (dim → lock → lock-and-suspend)
- Host-aware monitor presets — same repo, multiple machines
- Themed kitty, fastfetch, VSCode (workspace Lua LSP stubs)
- Shell prompt (powerlevel10k) with customised git/tool segments

## Screenshots

![Terminal](docs/screenshots/terminal.webp)
![Lock screen](docs/screenshots/lockscreen.png)

*Lock screen clock uses the optional `The Last Shuriken` font — see [Fonts](#fonts) for how to install it.*

| Screen | Image |
|--------|-------|
| Desktop | [desktop.webp](docs/screenshots/desktop.webp) |
| Home (overview) | [home.webp](docs/screenshots/home.webp) |
| App launcher | [app-launcher.webp](docs/screenshots/app-launcher.webp) |
| System monitor | [system-monitor.webp](docs/screenshots/system-monitor.webp) |
| VSCode | [vscode.webp](docs/screenshots/vscode.webp) |

## Prerequisites

Install the following on an Arch-based system first. Names may vary between
distros; this list reflects CachyOS / EndeavourOS repositories.

**Core**

| Package | Purpose |
|---------|---------|
| `hyprland` | Wayland compositor (Lua config requires **0.55+**) |
| `noctalia` | Shell / bar / dock / lock screen / idle daemon |
| `kitty` | Terminal emulator |
| `hyprlauncher` | Application launcher (Bound to SUPER+R) |
| `dolphin` | File manager |
| `firefox` | Web browser |
| `easyeffects` | System-wide audio effects |
| `xorg-xrandr` | xrandr used at autostart for primary output |
| `playerctl` | Media key handling |
| `zsh` | Default shell; used by `install.sh` (Oh My Zsh setup) and `.zshrc` |
| `eza` | Modern `ls` replacement used in aliases |
| `fastfetch` | System fetch shown at shell start |
| `git` | Required to clone Oh My Zsh / theme / plugins during install |

**Fonts / cursors**

The lock screen clock uses the `The Last Shuriken` font, which is **free for
personal use only** — not freely redistributable — so it is **not shipped in
this repo**. Install it manually: download the zip from
[dafont.com/the-last-shuriken.font](https://www.dafont.com/the-last-shuriken.font),
extract it, and move `The Last Shuriken.ttf` into `~/.local/share/fonts/`,
then refresh the cache:

```sh
fc-cache -f
```

`install.sh` deploys any `.ttf` files you drop into `fonts/`. Without the
font, the clock falls back to `sans-serif` (fontconfig resolves it, e.g. Noto
Sans) and everything still works.

Cursor theme: `bibata-cursor-theme` is **not in the official repos** (AUR /
chaotic-aur only). If you want `Bibata-Modern-Ice` the config references, install
it manually after setup, e.g. `paru -S bibata-cursor-theme`. Without it, Hyprland
falls back to a default cursor — everything still works.

**Optional**

| Package | Purpose |
|---------|---------|
| `hyprpolkitagent` | Polkit UI |
| `vulkan-radeon`, `libva-mesa-driver` (installed automatically on AMD systems) | AMD GPUs |
| `vulkan-intel`, `intel-media-driver` (installed automatically on Intel systems) | Intel GPUs (Gen8+; older ones need `libva-intel-driver`) |
| `nvidia-utils` (installed automatically on NVIDIA systems) | NVIDIA GPUs |

## Setup

Clone the repository and copy each path to its target.
All commands below assume `$HOME` points to your user home.

```sh
git clone git@github.com:ProWille/Dotfiles.git ~/Dotfiles
cd ~/Dotfiles
```

### Quick start (recommended)

```sh
bash install.sh
```

The installer:

1. checks for required packages and optionally installs any that are missing
   (`paru` or `yay` if present, otherwise `pacman`);
2. detects whether this is a laptop or a desktop from the display hardware
   (any `eDP-*` / `LVDS-*` connector => laptop) and writes `~/.config/machine`;
3. detects display-class GPUs via `lspci` and adds the matching packages
   (NVIDIA: `nvidia-utils`, plus it uncomments the NVIDIA env vars in the
   deployed `hypr/modules/env.lua`; AMD: `vulkan-radeon` + `libva-mesa-driver`;
   Intel: `vulkan-intel` + `intel-media-driver`). Only NVIDIA needs env vars —
   AMD and Intel are mesa and auto-detect;
4. backs up any existing target files to `.bak-<timestamp>` and deploys the
   configs;
5. sets up the shell stack if missing: clones Oh My Zsh to `~/.oh-my-zsh`
   plus the powerlevel10k theme and the `zsh-autosuggestions`,
   `zsh-syntax-highlighting`, and `zsh-completions` plugins (all skip-if-present,
   so re-runs are a no-op). `.zshrc` is still deployed from the repo — the raw
   Oh My Zsh clone does **not** replace it.

Flags:

| Flag | Effect |
|------|--------|
| `--dry-run` | print what would happen without changing anything |
| `--no-backup` | overwrite existing files without backing them up |
| `--skip-deps` | don't check or install packages |
| `--with-gitconfig` | also deploy `~/.gitconfig` |
| `--openrgb-startup=NAME` | apply OpenRGB profile NAME at session start (default: `Zones` on desktops, disabled on laptops) |
| `--openrgb-exit=NAME` | apply OpenRGB profile NAME on logout/reboot/shutdown (default: `Default` on desktops, disabled on laptops) |
| `--yes` | skip the first-run confirmation prompt |

The installer checks for required packages and optionally installs any that are
missing (`paru` or `yay` if present, otherwise `pacman`). It only prompts if
something is missing; system packages already present are left alone.

Backup note: any existing target file is moved to `.bak-<timestamp>` before it
is replaced, so a mis-setup is one rename away from restore. Run
`--dry-run` first on a machine you want to be extra sure about.

The manual steps below remain if you prefer to deploy piece by piece.

### VSCode (workspace)

The `.vscode/settings.json` in the repo root points the Lua extension at
Hyprland's shipped stubs (`/usr/share/hypr/stubs`) so editing `hypr/**/*.lua`
gets autocompletion. It lives in the workspace only — nothing to install.

### Hyprland config

```sh
cp -a hypr ~/.config/hypr
```

This deploys `hyprland.lua`, all `modules/*.lua` (including `host.lua`),
`hypridle.conf`, and a bootstrap copy of `noctalia.lua`. `noctalia.lua` is a
generated color-theme file: a copy is shipped so a fresh machine can boot
Hyprland before Noctalia has ever run (`hyprland.lua` requires it via
`pcall`), and Noctalia regenerates it at runtime — a newer Noctalia version
may overwrite it with a slightly different palette. `hyprtoolkit.conf` is also
Noctalia-generated but is not required at boot, so nothing requires it to
exist; it is shipped anyway so the live color template is reproduced.

#### Qt theming

`modules/env.lua` sets `QT_QPA_PLATFORMTHEME=qt6ct`. It cannot be `kde`, because
that platform theme ships as `KDEPlasmaPlatformTheme6.so` from
`plasma-integration`, which this setup does not install. It is deliberately not
`hyprqt6engine` either: since Qt 6.12, `QFactoryLoader` **silently ignores** any
QPA platform theme whose major.minor version differs from the running Qt ("QPA
plugins must match Qt Major.Minor"), and `hyprqt6engine-git` is an AUR build
pinned to a specific Qt minor. After the 6.12 update it stopped loading and every
Qt app fell back to Qt's built-in light palette. `qt6ct-kde` is a repo package
rebuilt with each Qt release, so it keeps loading across minor bumps.

`qt6ct.conf` is qt6ct's own config; `install.sh` deploys it to
`~/.config/qt6ct/qt6ct.conf`. Two things about it are easy to get wrong, both
recorded as comments in the file:

- `color_scheme_path` must be an absolute path, so the repo copy carries an
  `@@HOME@@` placeholder that `install.sh` substitutes after deploying it (Qt
  expands neither `~` nor `$HOME` here).
- `custom_palette=true` is required. Without it qt6ct applies no palette and Qt
  falls back to light even though a colour scheme is set.

It points at `~/.config/qt6ct/colors/noctalia.conf`, which is Noctalia's own
`qt` builtin template output. That path is fixed rather than per-palette, so the
file is rewritten in place on every theme change and the config follows along
automatically.

`hypr/hyprqt6engine.conf` is retained from the previous engine but is no longer
read by anything (nothing sets `QT_QPA_PLATFORMTHEME=hyprqt6engine` now); it is
kept pending cleanup.

**Do not install `kvantum`.** It registers a Qt style that paints with its own
palette and discards the one qt6ct loads, which renders every Qt app flat grey
even though the config is correct. If Qt apps look wrong, check
`pacman -Q kvantum` first:

```sh
sudo pacman -Rs kvantum   # orphaned once Plasma is gone; nothing requires it
```

A `~`-prefixed `color_scheme_path`, `custom_palette` left false, or Kvantum
installed all produce the same symptom: a correct-looking config and light apps.

#### Audio devices

`SUPER + O` cycles WirePlumber's default output (headset → HDMI → receiver,
wrapping) and pops a Noctalia notification naming the new device; `SUPER + I`
does the same for mics. Both go through `scripts/switch-audio-device.sh`.

EasyEffects sits in the middle of that graph — apps stream into `easyeffects_sink`
— but its filter chain always ends at the *default* sink, so `wpctl set-default`
carries the EQ/convolver chain along with everything else. The script only ever
changes the default, never EasyEffects' own settings.

### Noctalia config

`noctalia/config.toml` is a **template**: monitor names and lock-screen widget
coordinates are machine-specific and are filled in by `install.sh` (it uses the
same laptop/pc detection as `host.lua`). The placeholder tokens are:

| Token | Meaning |
|-------|---------|
| `@@MAIN@@` | lock-screen monitor(s) + widget output |
| `@@CB_CX@@` / `@@CB_CY@@` | clock_big center |
| `@@CD_CX@@` / `@@CD_CY@@` | clock_date center |
| `@@LB_CX@@` / `@@LB_CY@@` / `@@LB_W@@` | login_box center + width |
| `@@OPENRGB_LOGOUT@@` | Noctalia hook command run at logout/reboot/shutdown |

For the Noctalia hooks, `@@OPENRGB_LOGOUT@@` is additionally filled in by
`install.sh`: it becomes `openrgb --nodetect --profile NAME`, defaulting to
`--openrgb-exit` (`Default` on desktops), or the no-op `true` when no exit
profile is set. `scripts/startup.sh` likewise has a `@@ORGB_STARTUP@@`
placeholder rendered from `--openrgb-startup` (`Zones` on desktops). On a
laptop both profiles are forced empty, so the hooks render to `true` and the
startup script skips OpenRGB entirely.

If you deploy manually, substitute them yourself, e.g. for a laptop:

```sh
sed -e 's|@@MAIN@@|eDP-1|' -e 's|@@CB_CX@@|960.0|' -e 's|@@CB_CY@@|470.0|' \
    -e 's|@@CD_CX@@|960.0|' -e 's|@@CD_CY@@|600.0|' \
    -e 's|@@LB_CX@@|960.0|' -e 's|@@LB_CY@@|898.0|' -e 's|@@LB_W@@|720.0|' \
    noctalia/config.toml > ~/.config/noctalia/config.toml
```

(prefer `install.sh` — it picks the right values automatically)

Also copy:

```sh
mkdir -p ~/.config/noctalia
cp noctalia/lockscreen-bg.png ~/.config/noctalia/lockscreen-bg.png
```

`noctalia/settings.toml` is **not shipped** (it's auto-generated per machine);
the Settings UI writes it to `~/.local/state/noctalia/settings.toml`.

### Theme (palette)

The palette lives in a `[theme]` block in the deployed `config.toml`:

```toml
[theme]
source = "community"
community_palette = "Catppuccin Mocha Maroon"
builtin = "Tokyo-Night"      # fallback if the community palette can't be fetched
mode = "dark"
wallpaper_scheme = "m3-content"
```

The base colours come from the **named palette**, not the wallpaper — the
palette is cached under `~/.local/state/noctalia/community-palettes/` on first
use. `wallpaper_scheme` only affects wallpaper-derived widgets.

**This block is a default, not an override.** Noctalia writes whatever palette
you pick in its UI into `~/.local/state/noctalia/settings.toml`, and that file
is merged *on top of* `config.toml`. So a machine that has already chosen a
theme keeps its own.

**To match this theme on another machine that is already set up**, use the CLI
rather than editing `config.toml`:

```bash
noctalia msg color-scheme-set community "Catppuccin Mocha Maroon"
noctalia msg templates-apply          # regenerate kitty/hyprtoolkit/btop/cava etc.
noctalia msg color-scheme-get         # verify: community Catppuccin Mocha Maroon
```

`templates-apply` rewrites the generated theme files listed below. It is **not**
side-effect-free, but it does not touch `fastfetch/config.jsonc`: the fastfetch
community template is *not* in `theme.templates.community_ids`, and
`template_apply_service.cpp` only iterates the ids in that list, so its
`apply.sh` hook never runs. `fastfetch/config.jsonc` is therefore entirely
hand-owned. The template is still cached under
`~/.local/state/noctalia/community-templates/fastfetch/` — if you ever add
`fastfetch` to `community_ids`, its hook will start deep-merging the theme's
`logo` and `display` blocks into the config (`jq -s '.[0] * .[1]'`) and
overwrite the logo colour. Remove the id again before running
`templates-apply` if you want to keep the colours below.

There is no CLI verb for the wallpaper — set that in the Noctalia UI. The
palette is fetched automatically, so only the image needs transferring.

### Fonts

The `The Last Shuriken` lock screen clock font is **not shipped** — its
personal-use-only licence doesn't allow redistribution (see the Fonts note in
[Prerequisites](#prerequisites)). `install.sh` only deploys fonts when you add
your own `.ttf` files to `fonts/`. To install the clock font manually:

```sh
mkdir -p ~/.local/share/fonts
# dafont delivers a zip — extract it first; the file inside is literally
# named "The Last Shuriken.ttf" (spaces!), so quote the path:
mv ~/Downloads/The\ Last\ Shuriken.ttf ~/.local/share/fonts/
fc-cache -f
# verify it's picked up:
fc-match "The Last Shuriken"
```

### Kitty, fastfetch, shell

```sh
mkdir -p ~/.config/kitty ~/.config/fastfetch
cp kitty/* ~/.config/kitty/
cp fastfetch/*.jsonc fastfetch/*.txt ~/.config/fastfetch/
cp .zshrc .p10k.zsh ~/.zshrc  # watch for existing .zshrc — back up first
```

The `.p10k.zsh` is a large generated file; place it in `~/.p10k.zsh`.

The shell config also assumes Oh My Zsh plus the powerlevel10k theme and
plugins are installed — see step 4 of the installer, or set them up manually:

```sh
git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  ~/.oh-my-zsh/custom/themes/powerlevel10k
git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
  ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting \
  ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
git clone --depth=1 https://github.com/zsh-users/zsh-completions \
  ~/.oh-my-zsh/custom/plugins/zsh-completions
```

### Git config (optional)

```sh
cp .gitconfig ~/.gitconfig
```

Adjust `user.name` / `user.email` to your own values.

## Host detection

`hypr/modules/host.lua` resolves which monitor layout and workspace map to
use. Detection order:

1. `~/.config/machine` — if present, its first line names the preset (e.g.
   `pc` or `laptop`).
2. DRM scan — any `eDP-*` / `LVDS-*` connector means a built-in display
   panel, so `laptop`. No hostname matching is used.
3. Fallback — `pc` preset.

`install.sh` runs the same scan (in shell) and writes `~/.config/machine`
automatically. If `io.popen` is unavailable inside Hyprland's Lua runtime,
`host.lua` degrades to the marker / `pc` fallback instead of failing.

Two presets ship out of the box:

| Preset | Monitors | Workspaces |
|--------|----------|------------|
| **pc** | DP-1 (2560x1440@180), DP-2 (1920x1080@144), HDMI-A-1 (1920x1080@60) | 1–8 → DP-1, 9 → DP-2, 10 → HDMI-A-1 |
| **laptop** | eDP-1 (1920x1080@60), HDMI-A-1 (2560x1440@60) | 1–9 → eDP-1, 10 → HDMI-A-1 |

To add your own machine:

1. Create a marker file:
   ```sh
   echo pc > ~/.config/machine
   ```
2. Or define a new entry in the `PRESETS` table in `host.lua`.

If you change monitor names, update `hypr/modules/monitors.lua`,
`rules.lua`, `input.lua`, and `autostart.lua` (or have them pulled from
the preset — they already are).

## What's not tracked

These files are generated by Noctalia's theme/applying logic on first run and
are machine-specific; they are not versioned (see `.gitignore`):

| File / dir | Deploy target |
|------------|---------------|
| `noctalia/settings.toml` | `~/.local/state/noctalia/settings.toml` |
| `fuzzel/` | `~/.config/fuzzel/` |
| `yazi/` | `~/.config/yazi/` |
| `gtk-3.0/`, `gtk-4.0/` | `~/.config/gtk-3.0/`, `~/.config/gtk-4.0/` |

### Generated, but tracked

Noctalia rewrites these at runtime, so expect them to show as modified after a
theme switch. They are committed so a fresh install reproduces the current
look; re-copy from the live path to resync.

| File | Deploy target |
|------|---------------|
| `hypr/noctalia.lua` | `~/.config/hypr/noctalia.lua` |
| `hypr/hyprtoolkit.conf` | `~/.config/hypr/hyprtoolkit.conf` |
| `hypr/hyprqt6engine.conf` (`@@HOME@@` substituted; unused, see [Qt theming](#qt-theming)) | `~/.config/hypr/hyprqt6engine.conf` |
| `qt6ct.conf` (`@@HOME@@` substituted) | `~/.config/qt6ct/qt6ct.conf` |
| `kitty/themes/noctalia.conf` | `~/.config/kitty/themes/noctalia.conf` |
| `fastfetch/themes/noctalia.jsonc` (inert) | `~/.config/fastfetch/themes/noctalia.jsonc` |
| `fastfetch/config.jsonc` | `~/.config/fastfetch/config.jsonc` |

`hypr/noctalia.lua` is also a bootstrap: Hyprland boots on a fresh machine
because the file ships with the repo rather than being generated on first run.

`hypr/hyprqt6engine.conf` is retained from the previous platform theme and is no
longer read; `qt6ct.conf` is now the active Qt platform-theme config. Both are
hand-maintained and carry an `@@HOME@@` placeholder that `install.sh`
substitutes — see [Qt theming](#qt-theming).

`fastfetch/config.jsonc` is fully hand-maintained — see the `templates-apply`
note above for why the template never touches it. Keys are coloured per section,
values are a single teal, and the logo is a second teal:

| Element | Colour | Catppuccin Mocha role |
|---------|--------|-----------------------|
| SYSTEM keys | `#f38ba8` | red |
| DESKTOP keys | `#89b4f4` | blue |
| HARDWARE keys | `#bf94e4` | mauve |
| all module values (`outputColor`) | `#00d0b8` | — (not a palette colour) |
| logo (`logo.color.1`) | `#94e2d5` | — (not a palette colour) |

The section headers are `custom` modules using truecolor escapes rather than
the generic `31m`/`34m`/`35m` codes, which rendered as flat ANSI and did not
match the pastel keys.

A second `logo.color.2` would have no effect: it only applies to ASCII art
containing `%c1`/`%c2` markers, and `ascii_wolf.txt` has none, so fastfetch
paints every line with `color.1`. A second tone would require embedding raw SGR
escapes in the art file, and those carry forward — once a line switches, every
line after it stays switched, making it a split point rather than a highlight.

Note for anyone re-enabling the fastfetch template: its hook nudges
`logo.color` channels down to 99 when all three are ≥100, working around a
fastfetch bug where a 16-character truecolor SGR string is dropped silently
(verified against 2.66.0; on 2.69.0 it appears to be fixed). The teal sidesteps
that path anyway, since its red channel is 0.

## Tests

`tests/brightness-target.sh` exercises `scripts/brightness-target.sh` against
the real `ddcutil` and `noctalia` binaries. Run it from anywhere:

```bash
./tests/brightness-target.sh
```

The DDC fallback target is per host: `scripts/brightness-target.sh` reads the
machine marker `~/.config/machine` (written by `install.sh`; `laptop` →
`eDP-1`, `pc` → `DP-1`), and the test derives the same value. The wrapper reads
the focused output from `hyprctl activeworkspace`, so it needs no `jq`. To
exercise the fallback, the test forces focus to an output the wrapper cannot
drive: `HDMI-A-1` on the PC (its TV has no DDC/CI) and a nonexistent connector
on the laptop (whose `HDMI-A-1` is DDC-capable). On hardware where the fallback
panel is unreachable over DDC the brightness assertions report `SKIP` rather
than a misleading pass or fail, though the argument-validation tests still run.

`ddcutil` is an unreliable oracle on this panel — a write sometimes fails to
land inside the read window — so a "did not dim" assertion is retried a few
times before it is reported as a failure. A pass still requires an observed
decrease *and* a clean exit *and* no leaked error text.

## Notes

- Idle behaviour: Noctalia dims at 5 min, locks at 10 min, locks-and-suspends
  at 15 min. All configured in `noctalia/config.toml`.
- The lock screen clock font is `The Last Shuriken` — optional, personal-use
  licence, not shipped (see the Fonts section). If you change it, update the
  font family in `noctalia/config.toml` (under
  `[lockscreen_widgets.widget.clock_*]`); a missing family falls back to
  `sans-serif`, so nothing breaks.
- The NVIDIA env vars in `hypr/modules/env.lua` are commented out by default;
  `install.sh` uncomments them when it finds an NVIDIA display device. AMD
  (`radeonsi`) and Intel (`iris`/`iHD`) are mesa and need no env vars. After
  a GPU swap, re-run `install.sh` — it redeploys `env.lua` and installs the
  matching packages.
- Session startup extras — OpenRGB and EasyEffects — are launched from
  `~/.local/bin/startup.sh`, which Noctalia runs once via its `started` hook
  (`[hooks]` in `noctalia/config.toml`). On desktops, OpenRGB starts with its
  SDK server enabled and applies the `Zones` profile; the same Noctalia hooks
  apply the `Default` profile at logout/reboot/shutdown via `openrgb
  --nodetect` (no rescan — it connects to the running server). OpenRGB is
  desktop-only: `install.sh` disables both profiles on laptops and the startup
  script checks `~/.config/machine`, so a laptop never launches it. Both apps
  are optional: the startup script skips either silently when not installed,
  and the hooks degrade to `true` if the exit profile is cleared.

## License

MIT — see [LICENSE](LICENSE). Your configs and scripts are yours; third-party
bundled assets (fonts, themes, images) remain under their original licenses.
