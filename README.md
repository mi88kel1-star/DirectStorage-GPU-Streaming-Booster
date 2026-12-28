<img width="707" height="690" alt="image" src="https://github.com/user-attachments/assets/602bec0d-63d9-428c-a037-c26d36d31022" />


# DirectStorage & GPU Streaming Booster v3.0 (Windows 11)

A lightweight, user-friendly GUI utility built for gamers to verify Windows 11 **BypassIO / 

DirectStorage** readiness, upgrade game DirectStorage libraries (`dstorage.dll` & `dstoragecore.dll`), and enable **NVMe Turbo Streaming** in heavy Unreal Engine 5 titles (such as *ARK: Survival Ascended*, *Dune: Awakening*, etc.).

## Features
1. **System & BypassIO Check:** Verifies if your primary NVMe SSD supports Windows 11 BypassIO direct-to-VRAM transfers and detects your GPU.
2. **Game Scanner:** Scans all connected drives to detect installed games using DirectStorage, displaying their `dstorage.dll` version and GPU Decompression support (`dstoragecore.dll`).
3. **UE5 Turbo Streaming (Game + AppData Auto):** Automatically configures `Engine.ini` (both in the game directory and `AppData\Local`) to unlock parallel NVMe async read requests, async loading threads, and an 8 GB VRAM texture streaming pool—eliminating traversal stuttering.
4. **One-Click DirectStorage Upgrade:** Automatically finds the newest `dstorage.dll` / `dstoragecore.dll` available on your system and upgrades older DirectStorage games (with automatic `.bak` backups).
5. **Safe Restore:** Reverts any modified `Engine.ini` or `.dll` files back to their original `.bak` backups with a single click.

## How Turbo Streaming (UE5 `Engine.ini`) Works
* **`r.IO.MaxAsyncReadRequests=256`**: Increases simultaneous disk read requests from the default 32–64 up to 256, allowing fast NVMe SSDs to stream textures and assets in parallel during high-speed traversal.
* **`r.IO.UseDirectStorage=1`**: Forces the Unreal Engine 5 I/O system to utilize the Windows 11 DirectStorage / BypassIO pipeline whenever supported by the game.
* **`s.AsyncLoadingThreadEnabled=1`**: Offloads map and asset loading onto a dedicated background thread so the main render thread doesn't stall, significantly reducing traversal stuttering.
* **`r.Streaming.PoolSize=8192`**: Expands the VRAM texture streaming pool from the conservative 3–4 GB default to 8 GB (8,192 MB), keeping high-resolution textures cached in fast video memory instead of constantly reloading them from storage.

## How to Use
- Download `DirectStorage_Booster.exe` (or inspect and run `DirectStorage_Booster.ps1` directly via PowerShell).
- Double-click `DirectStorage_Booster.exe` (no installation required).
- Use **Button 5 (Restore)** anytime to revert all changes back to the `.bak` backups.

## Disclaimer
Use at your own discretion. Automatic `.bak` backups are created before modifying any game configuration or DirectStorage files. Avoid modifying `.dll` files in competitive multiplayer games with strict kernel-level anti-cheat.
