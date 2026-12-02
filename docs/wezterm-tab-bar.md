# The wezterm tab bar

This document describes how the tab bar of this configuration is built and
which parts of it depend on wezterm internals.

## Equal tab widths are implemented by hand

wezterm's built-in tab bar does **not** divide the tab bar into equally wide
tabs. The "fancy" tab bar (`tab_bar_style = "fancy"`) only sets an upper
bound per tab:

```rust
// wezterm-gui/src/termwindow/render/fancy_tab_bar.rs
let max_tab_width = ((self.dimensions.pixel_width as f32 / num_tabs)
    - (1.5 * metrics.cell_size.width as f32)).max(0.);
...
elem.max_width = Some(Dimension::Pixels(max_tab_width));
```

The actual width still follows the content of the title, so a tab with a short
title stays short. This configuration therefore keeps
`use_fancy_tab_bar = false` and implements the equal division itself in
`home/emulator/wezterm/wezterm/tab.lua`.

The implementation pads the title returned by the `format-tab-title` callback
with spaces up to the target width, so the tab occupies that many cells. The
target width is the number of columns of the whole tab bar divided evenly
among the tabs, with the remainder going to the first ones (so the widths can
differ by one column when the bar is not divisible by the number of tabs).

## The cells at the right end of the bar

wezterm reserves cells at the right end of the tab bar that it never draws
anything into:

```rust
// wezterm-gui/src/tabbar.rs
let available_cells =
    title_width.saturating_sub(number_of_tabs.saturating_sub(1) + new_tab.len());
```

- `number_of_tabs - 1`: one cell per tab boundary (the separators, which the
  new tab bar does not draw either)
- `new_tab.len()`: the length of the new tab button, which is `" + "` (three
  cells) by default and is subtracted **even when
  `show_new_tab_button_in_tab_bar` is false**

When the tab widths are derived from `available_cells`, the tabs leave
`(number_of_tabs - 1) + len(new_tab)` cells uncovered at the right end of the
bar. Those cells are filled with the tab bar background colour, while the tabs
themselves use a different background colour, so the leftover shows up as a
block with a different colour — with a transparent window it is mostly the
wallpaper showing through.

The width of that block therefore grows by one cell per additional tab.

## Dependency on wezterm internals

wezterm calls `format-tab-title` twice for every tab:

1. the **measuring pass**: all tabs are measured, with
   `max_width = config.tab_max_width` (set to `TAB_MAX_WIDTH = 999` here)
2. the **layout pass**: all tabs are laid out, with `max_width` = the maximum
   width per tab

| wezterm | `max_width` in the layout pass |
| --- | --- |
| before 2026-11-20 | the natural length of the title |
| since 2026-11-20 | `tab_max_width`, i.e. 999 when there is enough space |

The change is in `wezterm-gui/src/tabbar.rs`:

```rust
let tab_title = compute_tab_title(..., hover,
-    tab_title_len,      // before: the natural length of the title
+    tab_width_max,      // since 2026-11-20: the width limit per tab
);
```

Before that change the two passes could be told apart by comparing
`max_width` with the length of the title. Afterwards both passes get 999, so
the passes are told apart by their **order** instead: wezterm measures all tabs
first and then lays them all out, so the tab index wrapping back to the first
tab marks the start of the next pass.

### Why the measuring pass has to return the short title

wezterm derives the maximum tab width from the measured lengths:

```rust
let tab_width_max = if config.use_fancy_tab_bar || available_cells >= titles_len {
    usize::MAX
} else {
    available_cells / number_of_tabs      // ← the tabs get clamped here
}.min(config.tab_max_width);
```

`titles_len` is the sum of the lengths of the titles that the measuring pass
returned. When the measuring pass returns the *padded* titles, `titles_len` is
the full width of the bar, so `available_cells < titles_len` and every tab is
clamped to `available_cells / number_of_tabs` — which is exactly what leaves
the block of uncovered cells at the right end.

When the measuring pass returns the **short** title instead, `titles_len` is
small, `available_cells >= titles_len` holds and `tab_width_max` stays at
`tab_max_width`. The layout pass can then pad the tabs so that they fill the
whole bar, and there is no leftover at all.

The layout pass only shrinks the target when `max_width` is a real limit.
`max_width` is not a limit when it is `tab_max_width` (999 means "no limit")
or when it equals the measured length of that very title (which is what the
layout pass received before 2026-11-20).

## Timeline of the behaviour in this configuration

| wezterm | Result |
| --- | --- |
| 2026-10-26 / 2026-11-08 | equal tabs (the last working system was system-45) |
| 2026-11-20 | tabs sized by their content (wezterm was upgraded together with the switch to the nixpkgs unstable branch) |

The phase detection relies on the call order, so it works with both the old
and the new meaning of `max_width`.

## Self check and graceful degradation

The equalization depends on `wezterm.GLOBAL.cols`, the number of columns of
the whole tab bar. It is computed in `update_cols` from the pixel dimensions
of the window and of the active pane, and is refreshed on the
`window-config-reloaded` and `window-resized` events.

Both of these rely on wezterm internals and fail silently, so there is a self
check:

- `update_cols` verifies that the computed number of columns is positive and
  not smaller than the pane's columns (the window is at least as wide as the
  pane). If not, it logs an error and clears `GLOBAL.cols`.
- `format-tab-title` logs an error once when `GLOBAL.cols` is missing and
  falls back to "no padding", which is wezterm's default behaviour of sizing
  the tabs by their content. It does not pad to a made up width.

So a broken assumption shows up in the log instead of silently producing a tab
bar that only fills the left hand side.

## Verifying the layout

wezterm computes the tab widths like this (simplified from
`wezterm-gui/src/tabbar.rs`):

```
titles_len    = sum of the lengths of all tab titles
available     = title_width - (number_of_tabs - 1) - length of the new tab button
tab_width_max = if available >= titles_len then tab_max_width
                else available / number_of_tabs
```

Each tab is finally rendered with `min(title_length, tab_width_max)` cells.

To check a change, simulate those three steps together with the
`format-tab-title` callback and compare the resulting widths. The scenario
that matters is that all tabs end up with the same width (up to the one cell
that the remainder distribution may produce), that their sum does not exceed
the width of the tab bar, and that no cells are left over at the right end.

