# Herdr terminals and panes

This applies only inside herdr (`$HC_TERMINAL_ID` is set); otherwise ignore this file.

Herdr has two parts. Do not conclude a window feature is missing from one of them:

- `hc` (herdr-core, on the machine Claude runs on) starts, messages, reads and ends terminals. It does not arrange the window.
- `herdr-app` (the app on the Mac) owns spaces, tabs and panes. It is not on the PC.

Full manuals: `hc --skill`, and `herdr-app --skill` run on the Mac.

## Show a new terminal in the person's window from the PC

A terminal started with `hc` stays hidden until it carries the app's labels:

```sh
hc get "$HC_TERMINAL_ID"      # your own herdr.space and herdr.tab labels
hc run --bg --name <name> --label herdr.space=<space> --label herdr.tab=<tab> claude
hc label <t> herdr.space=<space> herdr.tab=<tab>   # show one already running
```

- Same space and tab as yours: it appears as a pane in your tab (tested 2026-11-30).
- `herdr.space` alone: the app opens it in a new tab in that space (tested 2026-12-14). Use this when the person asks for a tab: a pane next to yours is hard to read.
- Removing `herdr.tab` from a terminal already shown does not move it to its own tab; it stays a pane (tested 2026-12-14). Pick the labels at `hc run`.
- Left/right/down placement needs `herdr-app do pane.split`, which only runs on the Mac.
- The app adds a `where` label once it shows a terminal: check it with `hc get <t>`.
- Create visible terminals only when asked. Background workers stay unlabelled.

## Talk to it

`hc send <t> "<text>"`, `hc wait <t>`, `hc read <t>`, `hc kill <t>`.

A terminal started from yours is your child and ends when you end. `--no-parent` or `--outlive-parent` keeps it running.
