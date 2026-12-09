# Veshell-Style Layout for Noctalia + Umbriel

A minimal, drop-in Noctalia v5 configuration and companion Luau plugin that recreates the **Veshell** desktop shell chrome on **Umbriel**:

- **48px left vertical rail** with a flush `48 × 48px` top-left corner launcher block, zero-gap `48 × 48px` workspace tiles (active-only highlight + `3px` right-edge accent strip), and flush `48 × 48px` hover boxes on the bottom utility icons (`notifications`, `control-center`, `session`).
- **48px top bar** starting flush at `x = 48` with full-height `48px` square window tabs for the active workspace (focused window highlighted top-to-bottom with a `3px` bottom accent bar and close `×` button) and right-aligned status widgets (`media`, `tray`, `network`, `bluetooth`, `volume`, `clock`).

## Requirements

- **Noctalia v5** with plugin API ≥ 54 (`barWidget.render`, `noctalia.compositor.subscribe`, `noctalia.umbriel.action`)
- **Umbriel** compositor (the plugin uses Umbriel's native IPC event stream and typed actions; no external polling or shell commands)
- A **Nerd Font** (default: `FiraCode Nerd Font Propo`) if you use Nerd Font glyphs as Umbriel workspace names, plus `Roboto` (or any sans-serif font you prefer)

## Installation

1. Copy the plugin into your Noctalia plugins directory:

   ```sh
   mkdir -p ~/.local/share/noctalia/plugins
   cp -r plugins/veshell-workspaces ~/.local/share/noctalia/plugins/
   ```

2. Copy `config.toml` into your Noctalia config directory:

   ```sh
   mkdir -p ~/.config/noctalia
   cp config.toml ~/.config/noctalia/config.toml
   ```

   *(To test without touching your main Noctalia setup, launch with isolated `NOCTALIA_CONFIG_HOME` and `NOCTALIA_STATE_HOME` environment variables.)*

3. Reload or restart Noctalia:

   ```sh
   noctalia msg config-reload
   ```

> **Note:** Noctalia layers GUI state from `~/.local/state/noctalia/settings.toml` on top of `config.toml`. If you previously customized `[bar.left]`, `[bar.top]`, or widget scales in the GUI, remove those overrides from `settings.toml` so `config.toml` takes effect.

## Customization

- **Corner launcher icon:** By default `[widget.launcher]` uses the built-in `compass` glyph. To use a distro logo or custom SVG instead, uncomment `custom_image` and `custom_image_colorize` in `config.toml`.
- **Workspace icons:** In your Umbriel config, assign single Nerd Font glyphs (or short labels) to your workspaces, e.g.:
  ```toml
  workspaces = ["", "", "", "", "", "", "", "", ""]
  ```
- **Font family:** Change `font_family` in `config.toml` and `fontFamily` in `plugins/veshell-workspaces/widget.luau` to match your installed Nerd Font.
- **Active workspace accent edge:** In `plugins/veshell-workspaces/widget.luau`, the `3px` `accentFill` box is placed on the right edge of each tile. Swap the first and third children of the tile `ui.row` to move it to the left edge.

## Credits & Acknowledgements

This layout and companion plugin are built on top of and inspired by the following open-source projects:

- **[Noctalia](https://github.com/noctalia-dev/noctalia)** by the Noctalia Authors (MIT License) — desktop shell, bar engine, declarative `ui.*` plugin framework, and native compositor event subscription API.
- **[Umbriel](https://github.com/noctalia-dev/umbriel)** by the Umbriel Authors (MIT License) — Wayland compositor, scrolling workspace strip, and typed IPC event/action protocol.
- **[Veshell](https://github.com/free-explorers/veshell)** by the Free Explorers / Veshell Authors (GPL-3.0) — visual and spatial layout inspiration (48px corner launcher block, vertical workspace rail, and full-height top window tab strip). All configuration and Luau plugin code in this repository is written from scratch for Noctalia and Umbriel.

## License

All files in this repository are released under the **MIT No Attribution (MIT-0)** license — see [LICENSE](LICENSE). You are free to use, copy, modify, merge, publish, and distribute them for any purpose without restriction.

