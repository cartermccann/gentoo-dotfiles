# gentoo-dotfiles

Gentoo + **Hyprland** (the "Auseklis" session) for **atlas** (Surface Laptop Studio).
Cobalt-on-near-black glass · switchable themes · fast-in/soft-out animations · SUPER-centric keys.

Authored to be cloned onto a freshly-installed Gentoo base and run with one script.

---

## What you get

| Layer | Pieces |
|-------|--------|
| **Compositor** | Hyprland from `::hyproverlay` (Lua config, `config/hypr/hyprland.lua`) |
| **Desktop** | Auseklis: waybar · fuzzel · swaync · swayosd · awww wallpaper · hyprlock · hypridle · hyprsunset · grimblast/satty · cliphist · ly login |
| **Terminals** | ghostty (default) · alacritty |
| **Audio** | PipeWire + WirePlumber + pavucontrol |
| **Bluetooth** | bluez + blueman |
| **Langs** | rust · go · zig · node · (bun/deno/uv via installers) · python |
| **CLI** | ripgrep, fd, eza, bat, zoxide, yazi, lazygit, just, atuin, … |
| **Multiplexer** | tmux (`config/tmux`) — C-a prefix, Alt-layer nav, wl-copy yanks, no plugin manager |
| **AI CLIs** | claude-code · codex · opencode · herdr |
| **Flatpak apps** | Zen · Spotify · Blanket  (Beeper + Helium: AppImage only) |
| **Portage apps** | Obsidian · 1Password (+`op`) · Slack · OBS  (`./install.sh apps`, all optional) |
| **Fonts** | **Geist** for UI (waybar/fuzzel/swaync) · JetBrainsMono Nerd Font for terminals and icons |
| **Shell** | fish + starship (themed cobalt prompt) + atuin + zoxide + direnv + fzf |
| **Editor** | neovim + LazyVim (`config/nvim`) with the theme-aware `atlas` colourscheme |
| **Dictation** | Parakeet TDT 0.6B via sherpa-onnx -> wtype  (`Super+Alt+L`) |

---

## Prerequisites (already done during the Gentoo install)

- Booted Gentoo base, GRUB, working **Wi-Fi** (`wlp242s0`)
- `elogind` + `dbus` + `seatd` present
- `doas` configured (`permit persist :wheel`), user in `wheel`

## Install

```bash
git clone https://github.com/cartermccann/gentoo-dotfiles ~/gentoo-dotfiles
cd ~/gentoo-dotfiles
./install.sh              # all phases, in order
# or preview first:
./install.sh --dry-run
# or a single layer:
./install.sh dotfiles
```

Phases (`./install.sh --list`):

1. **packages** – emerge the desktop stack, CLI tools, langs, audio, bluetooth; enable GURU; write keyword/USE overrides; enable services (needs `doas`)
2. **flatpaks** – Zen, Spotify, Blanket (`--user` scope)
3. **apps** – Obsidian, 1Password + `op`, Slack, OBS from portage. Entirely
   optional: nothing else in the repo depends on it, and skipping it leaves a
   complete desktop. Split out from `packages` for exactly that reason
4. **ai** – claude-code, codex, opencode, herdr + bun/deno/uv
5. **dotfiles** – symlink `config/*` into `~/.config` (nvim and tmux included), set fish as shell;
   link the `NoDisplay` stubs in `share/applications` that hide terminal apps and
   duplicates from the launcher
6. **fonts** – fetch **Geist** (the UI typeface) from upstream into
   `~/.local/share/fonts`; it is not in the Gentoo tree
7. **theme** – install the `atlas-theme` switcher and apply the default (cobalt)

Then install the login manager and (optionally) the bootloader — both separate,
deliberate steps:

```bash
doas bash bin/setup-ly       # login manager (see below for the Manifest workaround)
doas bash bin/setup-limine   # bootloader, installed ALONGSIDE grub
```

### Bootloader (Limine)

`bin/setup-limine` installs Limine **next to GRUB, never over it** — GRUB's EFI
binary, its NVRAM entry and the kernels in `/boot` on btrfs are all left alone. The
first run arms `efibootmgr --bootnext`, a **one-shot** boot: if Limine fails, the next
reboot returns to GRUB by itself with nothing to undo. Promote it only once you've
seen it work.

```bash
doas bash bin/setup-limine              # install + arm the one-shot test
doas bash bin/setup-limine --default    # make it the default, after it boots clean
doas bash bin/setup-limine --revert     # remove it; GRUB untouched
PRUNE_DRY_RUN=1 doas bash bin/setup-limine   # show which dead NVRAM entries would go
```

Limine reads **FAT and ISO9660 only** (deliberate upstream policy), and this machine
keeps `/boot` on btrfs — so `system/kernel/postinst.d/95-limine.install` mirrors the
kernels onto the ESP and regenerates `limine.conf` on every kernel install. Gentoo's
`installkernel` has hooks for grub, systemd-boot, refind, efistub and uki but none for
limine; that file is the missing one. Colours come from the active atlas theme, so the
boot menu matches ly, waybar and neovim.

Then **reboot**. **ly** greets you → pick **Hyprland (Auseklis)** → log in.

---

## Keybinds (Super = Windows key)

| Key | Action | Key | Action |
|-----|--------|-----|--------|
| `Super+Return` | ghostty | `Super+Space` | app launcher (fuzzel) |
| `Super+Alt+Return` | ghostty in tmux `work` | `Super+Alt+Space` | Auseklis menu |
| `Super+Q` / `Super+W` | close window | `Super+Shift+E` | exit Hyprland |
| `Super+F` | maximize | `Super+Shift+F` | fullscreen |
| `Super+hjkl` / arrows | focus | `Super+T` | float toggle |
| `Super+S` | toggle split (dwindle) | `Super+grave` | scratchpad |
| `Super+V` | clipboard history | `Super+Shift+S` | region screenshot → satty |
| `Super+Ctrl+L` | lock (hyprlock) | `Super+Shift+X` | power menu |
| `Super+N` | notification center | `Super+Shift+W` | wallpaper picker |
| `Super+B` | toggle bar | `Super+Shift+R` | reload Hyprland |
| `Super+Alt+L` | dictation | `Super+Ctrl+N` | night light |
| `Super+O` | open a project | `Super+/` | keybinding cheatsheet |

Full map: `config/hypr/hyprland.lua`, or `Super+/` (`auseklis-keys`) on the
live desktop.

---

## Known gaps / things to verify

### The base-profile trap (read this first)

This system uses the **base 23.0 profile**, not `desktop`, so the binhost's USE
flags keep matching. The cost is that the profile enables **nothing**, and several
separate packages shipped broken because of it. The fixes live in
`system/portage/package.use/atlas`; they are listed here because the failures are
silent and the symptom never points at the cause:

| package | default | symptom |
|---------|---------|---------|
| `x11-terms/ghostty` | `-wayland` | `REQUIRED_USE any-of ( X wayland )`, won't build |
| `dev-cpp/gtkmm`, `xfce-base/*` | `-wayland -X` | same; blocks **waybar** and **thunar** |
| `sys-auth/seatd` | all backends off | **the compositor would not start at all** — libseat "No backend was able to open a seat" |
| `gui-apps/waybar` | `-tray -pulseaudio -network -backlight -mpris` | modules parse fine and silently never render |
| `x11-libs/gdk-pixbuf` | `-jpeg` | **any GTK app** fails to decode a jpg |
| `media-fonts/nerdfonts` | symbols-only | every config asking for JetBrainsMono silently falls back |

Everything below was found on the real atlas install and is already handled by the
installer; they are documented because they will bite again on a fresh machine.

- **CLI tool atoms** — the `packages` phase installs the tool list resiliently
  (tries each, reports misses). If it lists "unresolved tools", fix the atom with
  `emerge -s <name>` and add it.
- **herdr** — needs **Zig 0.15.2**, not the newest zig. Its vendored `libghostty-vt`
  `@compileError`s on 0.16 (`Dir.readFileAlloc` changed arity), so the ai phase puts
  `/opt/zig-bin-0.15.2` first on PATH for that one build. If it still fails, drop a
  release binary into `~/.local/bin`.
- **Helium browser** — not on Flathub (verified: `flatpak search helium` returns only a
  GTK theme). Grab the AppImage from `github.com/imputnet/helium-chromium/releases`.
- **Beeper** — no Flathub app-id exists at all. Download the Linux AppImage from
  `beeper.com/download`.
- **Monitors** — `config/hypr/hyprland.lua` declares eDP-1 at **60 Hz + scale 1.5**
  plus this desk's two DP outputs, and a `preferred/auto` fallback for anything
  else. Adjust the `hl.monitor` lines for a different desk.
- **Login manager is `ly`.** Install it with `doas bash bin/setup-ly` — it is
  deliberately NOT in the `packages` phase, because it needs a workaround and
  that should be an explicit, auditable step rather than something the installer
  does quietly.

  **Why ly needs a workaround:** GURU's Manifest no longer matches what Codeberg
  serves. Codeberg builds archive tarballs on demand and the gzip output is not
  byte-reproducible, so verification fails (`Filesize does not match recorded
  size — Got: 146988  Expected: 147223`). The `404` portage prints first is only
  `distfiles.gentoo.org`, which does not mirror GURU distfiles; upstream itself
  returns 200. All three GURU versions (1.3.2/1.4.0/1.4.1) fail identically.
  `bin/setup-ly` re-digests the ebuild — which means the integrity check no
  longer proves anything about the contents — and `emerge --sync guru` wipes it,
  so it must be redone after each sync. Worth filing upstream at GURU.

  ly does real 24-bit colour (`0xSSRRGGBB` with `full_color = true`), so it
  renders the actual cobalt `#3b6bff` on the box border, over a cobalt→navy→black
  `colormix` shader. Config: `system/ly/config.ini`.

  **tty2 conflict:** ly's init script hardcodes `TTY="tty2"` and runs
  `agetty -nl /usr/bin/ly tty2`, while Gentoo's `/etc/inittab` line `c2` also
  respawns a plain agetty there. Both fight for the terminal and the greeter
  flickers or respawn-loops. `bin/setup-ly` comments out `c2` only.

  **Recovery:** `c1` and `c3`–`c6` are left alone, so if ly fails to come up
  `Ctrl+Alt+F1` still gives a console, and `~/.local/bin/auseklis-hypr-session`
  starts the desktop directly.
- **waybar `on-click` never runs a shell.** waybar launches these through
  `Glib::spawn_command_line_async`, which splits the string into argv itself, so a
  leading `~` is passed through literally, the path does not exist, and the click
  silently does nothing — no error anywhere. Any command starting with `~` must be
  wrapped: `sh -c ~/.config/...`. This killed the power chip and volume mute.
- **fish** — a starter `config.fish` is included (starship/zoxide/atuin + aliases).
  Port the rest of your kronos fish functions when you want them.

## Theme system

`atlas-theme` is an Omarchy-style unified switcher: one palette
(`themes/<name>/colors.sh`) is rendered into every app's colors and reloaded live.

```bash
atlas-theme            # fuzzel picker
atlas-theme toggle     # cobalt <-> cobalt-light
atlas-theme set nord   # apply by name
atlas-theme list       # cobalt · cobalt-light · tokyo-night · nord · gruvbox · everforest · kanagawa
```

Design idiom: cobalt accent on near-black glass, with a ChatGPT-clean light mode as
the counterweight. Switching retints waybar,
ghostty, alacritty, swaync, starship and **neovim** together. The
Auseklis bar and notification center carry their own palette
(`config/auseklis/*/_auseklis.css`), and the wallpaper belongs to awww, so
atlas-theme leaves both alone.

Neovim is themed the same way starship is: a tracked colourscheme
(`config/nvim/colors/atlas.lua`) plus a generated palette. Every syntax role is
derived from the theme's own 16 colours using VS Code Dark+ semantics, so a new
theme needs no editor work at all. A running nvim watches the generated palette and
re-sources itself, so it recolours mid-session like the bar does.

**Add a theme** — drop a `themes/<name>/colors.sh` defining the palette
(`GROUND/BASE/SURFACE/TEXT/ACCENT` + the 16 terminal colors `T0..T15`); it appears
in the picker automatically. Seven ship today: Cobalt (+ light), Tokyo Night, Nord,
Gruvbox, Everforest, Kanagawa.

> The `theme.*` files that appear inside `config/*/` are generated by the switcher
> and git-ignored — the source of truth is `themes/*/colors.sh`.

---

## Glass / materials

Every surface is translucent over real compositor blur, set in the
`decoration` block of `config/hypr/hyprland.lua` (layer rules extend it to the
bar, launcher and notifications). The numbers there were carried over from the
Mango/scenefx era, where this idiom was first worked out.

Density is **not** uniform. Four materials, thin to dense, which is what produces
depth rather than one flat sheet everywhere:

| Surface | dark | light | role |
|---------|------|-------|------|
| waybar | 0.46 | 0.88 | thin — chrome over content |
| fuzzel | — | — | menu (Auseklis config) |
| swaync | 0.62 | 0.94 | popover |
| ghostty | 0.55 | — | window (holds code) |

Two rules that cost a day to find, and both are counter-intuitive:

**Blur radius is a trade, not a dial to max out.** More diffusion does improve
legibility over a busy backdrop — but it also averages the backdrop into flat
mush, and the surviving structure is the entire reason a surface reads as glass
rather than as grey paint. At radius 26 the desktop looked solid. It runs at 14.

**Light mode must be far denser than dark.** A dark surface at 45% over a bright
wallpaper still reads dark, because the dark base wins the blend. A *light*
surface at 45% becomes a bright wash carrying near-white text. Densities are
therefore emitted per-mode by `atlas-theme`, because GTK CSS can do
`alpha(@colour, 0.55)` but the `0.55` cannot itself be a variable.

Elements *inside* a material use a **tint** (`@mat-tint`), never their own alpha
over the desktop — two translucent layers multiply and the inner one goes murky.
In dark mode that tint is **black**, not white: the bar is thin enough to
composite light over bright sky, and dark-mode text is near-white, so a
lightening tint drove chip text toward white-on-white.

### Known limitation

`xray = true` means blur samples the **wallpaper**, not the windows stacked
behind a surface. It is the biggest NVIDIA performance lever, and the price is
that glass is only as interesting as the wallpaper.

---

## Layout

```
gentoo-dotfiles/
├── install.sh            # orchestrator  (--dry-run, --check, --harvest, --list)
├── lib/common.sh         # logging/TUI, doas, symlink + deploy helpers
├── phases/               # 10-packages · 20-flatpaks · 25-apps · 30-ai-tools · 40-dotfiles · 45-fonts · 50-theme
├── config/               # -> seeded into ~/.config  (hypr, auseklis, nvim, fish, ...)
├── home/                 # -> ~/.profile, ~/.bash_profile (PATH for bash logins)
├── system/               # -> copied into /etc          (root-owned, see below)
│   ├── portage/package.{use,accept_keywords}/atlas
│   ├── repos/auseklis-local/  # local overlay: pond-interface, vicinae-bin, acira-browser-bin
│   ├── wayland-sessions/auseklis.desktop  # the Ly entry -> auseklis-hypr-session
│   ├── ly/config.ini     # login manager (cobalt, 24-bit)
│   └── services.conf     # declarative <service> <runlevel>
├── bin/setup-ly          # installs ly (GURU Manifest workaround, documented)
├── share/applications/   # -> NoDisplay stubs, hide junk from the launcher
├── themes/<name>/colors.sh
├── bin/atlas-theme
├── bin/auseklis-*, hypr-*  # session helpers -> ~/.local/bin
├── config/nvim/          # LazyVim + the theme-aware `atlas` colourscheme
│   ├── colors/atlas.lua  #   tracked: roles -> ~300 highlight groups
│   └── lua/atlas/        #   roles.lua (derivation) · fallback.lua · lualine.lua
├── config/tmux/tmux.conf # colours are palette NAMES, so it rides the ghostty theme
├── config/fish/functions/ # autoloaded: dev · t (tmux) · gwa · gwr (worktrees)
└── dictation/            # Parakeet setup + transcribe + toggle
```

### Seeds, not symlinks

Since 2026-08-05 this repo is a one-time bootstrap: phases copy a file into
place only when it is absent, and the live system owns everything afterwards.
`./install.sh --harvest` pulls the live files back so the next fresh install
starts from current reality. Details: `docs/LAYOUT.md`.

`._cfg` files are worth checking: portage's autounmask leftovers can be **stale**, and
merging one blindly can revert newer config. Diff before `dispatch-conf`.
