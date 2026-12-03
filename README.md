# uconsole-keys

One shortcut list for the ClockworkPi uConsole that works on **labwc, Hyprland, sway, i3 and Openbox**.

The uConsole keyboard has no real Super key (Cmd only works as Fn+Cmd), so this makes **Alt** the main modifier, gives you a ready-made set of shortcuts, and adds a popup that lists all of them. You edit one neutral file, and the tool writes the right config for whichever window manager you run.

## Install

```bash
git clone https://github.com/SHOUSEWIL6128/uconsole-keys.git
cd uconsole-keys
bash install.sh
```

The installer detects your window manager. If it can't, or you want to be explicit:

```bash
bash install.sh --wm labwc          # labwc, hyprland, sway, i3 or openbox
bash install.sh --mod SUPER         # use another main modifier (default ALT)
```

Check what's running with `echo $XDG_CURRENT_DESKTOP`.

On Raspberry Pi OS Trixie and images based on it (including Rex's uConsole images), the default is **labwc**.

## Use

Press **Alt+F1** (or **Alt+/**) for the shortcut list, or run `uconsole-keys list` in a terminal.

| Keys | Action |
|---|---|
| Alt+Return | Terminal |
| Alt+Space | App launcher |
| Alt+B / Alt+E | Browser / file manager |
| Alt+Q | Close window |
| Alt+F | Fullscreen |
| Alt+Tab | Next window |
| Alt+1..4 | Workspaces (add Shift to send a window) |
| Alt+Arrows | Focus (Shift moves, Ctrl resizes) |
| Alt+= / Alt+- | Volume |
| Alt+[ / Alt+] | Brightness |
| Alt+P | Screenshot region to clipboard |
| Alt+Shift+R | Reload window manager config |

The full list is in `shortcuts.conf` and in the popup.

## Customize

Edit `~/.config/uconsole-keys/shortcuts.conf`, then run `uconsole-keys apply`.

```
KEYS | ACTION | DESCRIPTION | ARGUMENT
Mod+G | exec | Open gqrx | gqrx
```

- **Actions:** `exec`, `exec-repeat` (repeats while held), `close`, `fullscreen`, `float`, `next-window`, `focus`, `move`, `resize`, `workspace`, `sendto`, `reload`, `exit`
- **`Mod`** is your main modifier. Change it with `uconsole-keys apply --mod SUPER`.
- **Default apps** (`terminal`, `launcher`, `browser`, `files`) can be `auto`, which picks the first installed app from a list, or any command you choose.
- `uconsole-keys check` lists apps your shortcuts need that aren't installed.

## Popup too big or too small?

The shortcut popup size is set in `shortcuts.conf`:

```
popup_width = 50
popup_lines = 8
popup_font  = monospace:size=10
```

Lower `popup_lines` and the font size for a small screen, then run `uconsole-keys apply`. Use the arrow keys or Page Up/Down to scroll the list.

## Commands

| Command | What it does |
|---|---|
| `uconsole-keys apply` | Generate and install the config for your window manager |
| `uconsole-keys apply --dry-run` | Print the generated config without changing anything |
| `uconsole-keys remove` | Take the generated shortcuts back out |
| `uconsole-keys list` / `show` | Print the shortcuts / open the popup |
| `uconsole-keys check` | Report missing apps |
| `uconsole-keys detect` | Show the detected window manager |
| `bash install.sh --uninstall` | Remove everything the installer added |

## How it changes your config

Nothing is overwritten. A one-time backup is saved as `<file>.uck-backup` before the first edit.

- **labwc / Openbox:** a marked block is added inside `<keyboard>` in `rc.xml` (Openbox uses `lxde-pi-rc.xml` if present). Re-running replaces that block, and the generated binds come last so they win over earlier ones.
- **Hyprland / sway / i3:** a separate `uconsole-keys.conf` is written, and one `source` or `include` line is added to your main config.

## Window manager notes

| | labwc | Openbox | Hyprland | sway / i3 |
|---|---|---|---|---|
| Focus left/right/up/down | cycles windows | cycles windows | directional | directional |
| Move window | to screen edge | to screen edge | moves | moves |
| Resize | yes | yes | yes | yes |
| Toggle floating | maximizes | maximizes | floats | floats |
| Workspaces | 4 by default | per config | unlimited | unlimited |

labwc and Openbox have no directional focus, so the arrow keys cycle windows instead. labwc has 4 workspaces by default, which is why shortcuts stop at 4.

## Screenshots

`Alt+P` and `Alt+Shift+P` use `grim` and `slurp` (Wayland). Install them with `sudo apt install grim slurp wl-clipboard`.

## Adding a window manager

Write a `gen_<name>(items, mod)` function in `bin/uconsole-keys` that turns the parsed shortcut list into that window manager's syntax, then add it to `WMS`, `paths()`, `detect()` and the reload table in `cmd_apply`. Pull requests welcome.

## Requirements

Python 3 and a window manager from the list above. For the popup, one of fuzzel, wofi, bemenu or rofi (otherwise it falls back to a terminal with `less`).

## License

MIT

