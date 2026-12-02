# WEBtoCC

Write Lua scripts in your browser and pull them straight into ComputerCraft (CC: Tweaked).

**Website:** https://fleurmcgrgr-cpu.github.io/WEBtoCC/

## Setup

1. **On the website:** click **GitHub key** and paste a fine-grained token with
   *Contents: Read and write* on this repo only. (Stored only in your browser.)
2. **In ComputerCraft**, run once:
   ```
   wget https://raw.githubusercontent.com/fleurmcgrgr-cpu/WEBtoCC/main/webtocc.lua webtocc
   ```

## Use

Write a script on the site → **Send to CC** (or Ctrl+S). Then in CC:

| Command | What it does |
|---|---|
| `webtocc list` | list every script on the site |
| `webtocc get <name>` | download a script |
| `webtocc run <name> [args]` | download and run it |
| `webtocc sync` | download all scripts |
| `webtocc update` | update the client |

Scripts live in [`scripts/`](scripts/). Downloads use the GitHub API, so edits show up instantly (no 5-minute raw cache).
