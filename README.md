# Perfect Dark for the Miyoo Flip

Perfect Dark as a native port, set up for the Miyoo Flip running JimmyOS or Zlyme. The release zip copies straight onto the SD card. No game data is included: you add your own ROM.

## Install

1. Download `Flip-PerfectDark.zip` from the latest release.
2. Unzip it onto the root of the Flip's main SD card. It adds `Roms/Ports (PORTS)/Perfect Dark.sh` and the `perfectdark` folder.
3. Copy your ROM into `Roms/Ports (PORTS)/perfectdark/`. It must be the USA Rev 1 (v1.1) ROM as a .z64 file, MD5 `e03b088b6ac9e0080440efed07c1e40f`. Other versions don't work.
4. On the Flip, open Ports and start **Perfect Dark**. The first start moves the ROM to `perfectdark/conf/data/pd.ntsc-final.z64`.

Unzipping a newer release over the card replaces the launcher and the game. It leaves your ROM, saves and `pd.ini` alone.

## Flip settings

| Setting | Value | Why |
| --- | --- | --- |
| Frame rate cap | 30 | Steady pacing on the RK3566 and longer battery life. The port's default is 60 |
| VSync | On | No tearing |

The launcher writes these into `perfectdark/conf/pd.ini` only when that file doesn't exist yet. The game adds its other settings to the file when it closes, and keeps your in-game changes and rebinds. To try 60 fps, set `FramerateLimit=0` under `[Video]` in that file.

On Zlyme the launcher asks for the CPU class Zlyme gives its N64 emulators (1104 MHz minimum instead of the 648 MHz Ports default), so 3D scenes don't stutter while the CPU speeds up. The Flip returns to its normal class when you leave the game.

## Controls

For two-stick play, pick your agent, open Options, then Controls, and set the control style to **1.2**: the left stick moves and the right stick aims. The style is saved with each agent.

| Flip | Game |
| --- | --- |
| R2 | Fire |
| L2 | Aim |
| A | Use, accept |
| B | Previous weapon |
| Y | Next weapon |
| X | Reload |
| L1 | Weapon menu |
| R1 | Alternate fire mode |
| L3 | Crouch |
| Start | Pause |
| Menu + Start | Quit to the Flip menu |

## How this repo works

`port.lock` pins the PortMaster build by URL and SHA-256. `files/` holds the Flip launcher. `build.py` downloads the pin, checks it, drops any x86_64 builds and writes the SD card zip. `names.txt` sets the game's name on the Flip's Ports list and its box art. Publishing a release on GitHub, such as `v1`, builds the zip in GitHub Actions and attaches it to the release.

The port is the [Perfect Dark PC port](https://github.com/fgsfdsfgs/perfect_dark) by fgsfdsfgs, built on the [n64decomp](https://github.com/n64decomp/perfect_dark) decompilation and packaged for handhelds by the [PortMaster](https://portmaster.games) team. This repo only adds the Flip setup.
