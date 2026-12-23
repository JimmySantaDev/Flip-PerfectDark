#!/bin/bash
# JimmyOS launcher for Perfect Dark on the Miyoo Flip.
# Based on the PortMaster launcher (2025-03-11). Changes: Zlyme's N64 CPU
# class, a 30 fps cap written into a new pd.ini, and a message that says
# where the ROM goes when it is missing.

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

# Zlyme starts ports in its light CPU class (648 MHz floor). This is a 3D
# game, so ask for the class Zlyme gives its N64 emulators (1104 MHz floor).
# NextUI goes back to its own class on exit. Other firmwares skip this.
command -v zlyme-governor >/dev/null 2>&1 && zlyme-governor emu n64 >/dev/null 2>&1

GAMEDIR="/$directory/ports/perfectdark"
BINARY=pd.arm64

mkdir -p "$GAMEDIR/conf/data"
cd "$GAMEDIR"
: > "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
$ESUDO chmod +x "$GAMEDIR/$BINARY"

bind_directories ~/.local/share/perfectdark "$GAMEDIR/conf"

# The game wants the USA Rev 1 ROM at conf/data/pd.ntsc-final.z64. Find it
# anywhere in this folder by its checksum and move it there.
rom_file="./conf/data/pd.ntsc-final.z64"
rom_md5=e03b088b6ac9e0080440efed07c1e40f
if [ ! -f "$rom_file" ]; then
  find . -maxdepth 2 -type f -iname '*.z64' | while read -r file; do
    if [ "$(md5sum "$file" | awk '{print $1}')" = "$rom_md5" ]; then
      echo "Found ROM $file, moving it into place"
      mv "$file" "$rom_file"
      break
    fi
  done
fi
if [ ! -f "$rom_file" ]; then
  pm_message "Perfect Dark needs its USA Rev 1 ROM as a .z64 file. Copy it to Roms/Ports (PORTS)/perfectdark on the SD card."
  sleep 8
  pm_finish
  exit 0
fi

# First start only: cap the frame rate at 30 for steady pacing and battery.
# The port writes its other defaults into this file when the game closes, and
# later starts leave the file alone, so in-game changes and rebinds are kept.
if [ ! -s conf/pd.ini ]; then
  printf '[Video]\nVSync=1\nFramerateLimit=30\n' > conf/pd.ini
fi

export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

if [ -f "${controlfolder}/libgl_${CFW_NAME}.txt" ]; then
  source "${controlfolder}/libgl_${CFW_NAME}.txt"
else
  source "${controlfolder}/libgl_default.txt"
fi

$GPTOKEYB "$BINARY" &
pm_platform_helper "$GAMEDIR/$BINARY" >/dev/null
./$BINARY

pm_finish
