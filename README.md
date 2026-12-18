# WEFIX OPTIMIZER

**One-click Windows gaming optimizer — more FPS, lower ping, less bloat. Safe, reversible, with auto hardware detection and restore points.**

A single double-clickable `.cmd` that relaunches itself as an elevated PowerShell GUI. It scans your PC first, shows what's already done, and lets you apply the right tweaks for your hardware — or fix everything in one click. Built for low-end to high-end gaming PCs and laptops.

> Made by **WOLFIE** · © 2026 · Original work.

---

## Features

- **One-click optimize** — scan, auto-tune, or apply only what you select.
- **Auto hardware detection** — reads your CPU, RAM and GPU and picks the best profile (Potato / Low-End / Mid-Range / High-End / Laptop).
- **Read-only PC scan** — see a PC score and exactly what's already optimized vs still to do, before changing anything.
- **Always reversible** — a System Restore point and registry/service backups are made before any changes, and a one-click **Restore** undoes them.
- **Logs & crash logs** — every action is timestamped and saved to disk.
- **No installer, no bundled third-party tools** — one plain-text script you can read.

## What it does

| Category | Examples |
|---|---|
| Performance / FPS | High-performance power plan, Game Mode, GPU priority, visual effects, MSI mode |
| Network (ping / latency / packet loss) | TCP tuning, Nagle off, adapter power-saving off, fast DNS, throttling off |
| Game presets | Valorant, GTA V, FiveM and PUBG graphics + FPS-cap presets per profile |
| Keyboard + mouse latency | 1000 Hz guidance, CSRSS priority, USB power-saving off, sticky keys off |
| Cache cleaning | Windows temp / prefetch / crash dumps, and a separate FiveM cache cleaner |
| FiveM error fixes | Firewall allow rules, antivirus exclusions, cache/log/crash cleanup |
| 100% CPU usage fix | Telemetry, Superfetch and background service trims |
| Repair / health | DISM, SFC, CHKDSK, and Visual C++ / DirectX DLL fixes |
| Windows Update control | Pause updates, stop auto-restart, optional full block |
| Services & debloat | Backed-up, restorable service tweaks and safe app debloat |

## Supported games

**Valorant · GTA V · FiveM · PUBG**

## Requirements

- Windows 10 or Windows 11
- Administrator rights (the script requests elevation automatically)

## How to use

1. Download `WEFIX_OPTIMIZER.cmd`.
2. Double-click it and accept the Windows admin (UAC) prompt.
3. Click **Scan PC** to see what's already done.
4. Then either:
   - **Auto-Tune This PC** — applies the safe recommended tweaks for your spec, or
   - tick what you want and press **Apply Selected**.
5. Restart your PC when it's finished.

> Risky and advanced tweaks are **off by default** — tick them yourself only if you want them.

## Backups, logs & restore

Everything is saved to `Desktop\WEFIX_Backup`:

- `wefix_log.txt` — timestamped activity log
- `wefix_crashlog.txt` — errors (only if something goes wrong)
- `services_backup.json` and `.reg` files — for one-click Restore
- game settings `.bak` files

To undo changes, open the tool and press **Restore backup**, or roll back to the System Restore point Windows created.

## Safety

This tool changes Windows settings, services and the registry to improve gaming performance. A restore point and backups are always created first, and changes are reversible — but use it at your own risk. Don't run the "fully block Windows Update" or security-trade-off options on a PC you use for banking or work.

## License

Proprietary. © 2026 WOLFIE. All rights reserved. Do not copy, resell or re-upload without permission.

---

*WEFIX OPTIMIZER is not affiliated with Riot Games, Rockstar Games, Cfx.re / FiveM, KRAFTON / PUBG, or Microsoft. All trademarks belong to their respective owners.*
