# OpenGather

**A free, open-source gather → sell job for FiveM.** Drop it in, point it at any spots on your map, and players can collect materials and sell them for cash. Built clean, built fast, and free forever (MIT).

`ESX` · `QBCore` · `Qbox` · optional `ox_target` / `ox_lib` · **~0.00–0.02ms idle**

---

## Why this exists
Most free gathering scripts are unoptimized and unmaintained. OpenGather is the opposite: a small, **performance-first**, server-authoritative resource that's genuinely pleasant to read and reskin. Use it as-is, or treat it as a clean starting point for your own jobs.

## Features
- **Config-driven** — reskin into recycling, fishing, mining, fruit-picking, herb-gathering, etc. by editing one file.
- **Per-zone loot tables** — each spot drops different materials at different odds.
- **Dynamic sell prices** — the yard buys each material in a configurable price range.
- **Server-authoritative + anti-cheat** — cooldowns, loot rolls, and payouts all live server-side, and the server re-checks the player's real position before paying. A modded client gets nothing.
- **Performance-first** — cached natives, a slow filter thread + a fast draw thread, localized hot paths. Idles at near-zero on resmon.
- **Multi-framework** — ESX, QBCore, Qbox via a tiny bridge. Adding a framework means editing one file.
- **Optional** ox_target (eye-targeting, auto-falls back to markers) and ox_lib (progress bar).
- **Zero required dependencies** in its default config.

## Install
1. Drop the `OpenGather` folder into `resources/`.
2. Add `ensure OpenGather` to `server.cfg` (after your framework).

## Test it in 60 seconds (no dependencies)
1. Keep `Config.UseItems = false` (quick-test mode — counts tracked server-side, no item needed).
2. Keep `Config.UseTarget = false` (markers + **E**).
3. Set `Config.Framework` to `'esx'` or `'qb'`.
4. Replace the example coords in `Config.CollectZones` / `Config.SellPoint` with spots on your map.
5. Start the server, walk to a yellow marker, press **E** to search, fill up, walk to the green marker, press **E** to sell.

## Go live with real items
1. Register `scrap_metal`, `copper`, `aluminum` in your framework / inventory (ESX items table or `ox_inventory` items.lua).
2. Set `Config.UseItems = true`.
3. For RP servers: `Config.RequireJob = true` + a `Config.JobName`.

> Built against standard ESX/QBCore item functions, which work in most `ox_inventory` setups — verify against yours before going live.

## Performance notes
- Player ped/coords are cached on a 250ms thread instead of read every frame.
- A slow thread (500ms) builds a tiny list of nearby points; a fast thread only draws/handles input while something is nearby, and idles at 500ms otherwise.
- Hot-path natives are localized; distance uses vector math (`#(a - b)`).
- Check it yourself: `resmon` in F8 — it should sit at essentially 0 when you're away from the zones.

## License
MIT — use it, fork it, ship it, sell servers with it. No attribution required (but appreciated).

---

### More from ClawForge
OpenGather is free. **ClawForge** — a Total Badass Inc. studio — also builds deeper paid systems on the same performance and anti-cheat standards, starting with a full interdependent player-business **economy**.

- 🐙 GitHub: github.com/ClawForge
- 💬 Discord: `[link coming soon]`
- 🛒 Store: `[link coming soon]`
