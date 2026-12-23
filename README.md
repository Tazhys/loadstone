> [!WARNING]
> **The license has changed from MIT to [GPL-3.0](LICENSE).** If you use, change or share this code, the GPL-3.0 terms now apply. The original DeadOps code remains available under its [MIT notice](docs/LICENSE-DeadOps-MIT).

# Loadstone

Load your own GSC scripts in **Black Ops**, **Black Ops II**, **Black Ops III**, **Black Ops 4**, **Ghosts** and **Modern Warfare Remastered** on PS4/PS5.

You don't need to compile anything. Just drop your plain `.gsc` file in the right folder. Ghosts, Modern Warfare Remastered and Black Ops 4 also take compiled scripts.

---

## A Christmas Gift

As a Christmas gift from me to the modding community, I am including Enstone's legendary menus from PS3:

| Game | Menus |
|---|---|
| Black Ops II | Destiny, Revolution, Roll the Dice |
| Black Ops III | Fatality |
| Ghosts | Eternity |
| Modern Warfare Remastered | Legacy * |
| Black Ops 4 | Mirage * |

\* Made by Tazhys, ported from Enstone's Fatality. These two games never had the originals.

<details>
<summary><b>Destiny</b> (Black Ops II)</summary>

![Destiny menu in Black Ops II](docs/screenshots/bo2_destiny.png)

</details>

<details>
<summary><b>Revolution</b> (Black Ops II)</summary>

![Revolution menu in Black Ops II](docs/screenshots/bo2_revolution.png)

</details>

<details>
<summary><b>Fatality</b> (Black Ops III)</summary>

![Fatality menu in Black Ops III](docs/screenshots/bo3_fatality.png)

</details>

<details>
<summary><b>Eternity</b> (Ghosts)</summary>

![Eternity menu in Ghosts](docs/screenshots/ghosts_eternity.png)

</details>

<details>
<summary><b>Legacy</b> (Modern Warfare Remastered)</summary>

![Legacy menu in Modern Warfare Remastered](docs/screenshots/mwr_legacy.png)

</details>

<details>
<summary><b>Mirage</b> (Black Ops 4)</summary>

![Mirage menu in Black Ops 4](docs/screenshots/bo4_mirage.png)

</details>

> [!NOTE]
> Some features may not work as intended. Anyone is welcome to open a pull request with fixes to the GSC menus.
>
> The sources are in [`menus/`](menus/), laid out as they go in `/data/Loadstone/` on the console.

---

## Setup

1. Copy `Loadstone.sprx` to `/data/Loadstone/` on your console.
2. Add it to GoldHEN's `/data/GoldHEN/plugins.ini`, under your game's title ID:

   ```ini
   [CUSAXXXXX]
   /data/Loadstone/Loadstone.sprx
   ```

   Turn on the plugin loader in GoldHEN's settings, then start (or restart) the game.
3. Place your script in the folder for the current game. (See the table below)
4. Start a match. (**You can just edit and reload the match with changes at any time**)

## Where To Put Your Script?

| Game | Folder | File Name |
|---|---|---|
| Black Ops II Campaign | `/data/Loadstone/t6/sp/` | `_callbacksetup.gsc` |
| Black Ops II Zombies | `/data/Loadstone/t6/zm/` | `_clientids.gsc` |
| Black Ops II Multiplayer | `/data/Loadstone/t6/mp/` | `_clientids.gsc` |
| Black Ops Multiplayer | `/data/Loadstone/t5_mp/` | `_clientids.gsc` |
| Black Ops Campaign / Zombies | `/data/Loadstone/t5_cp/` | `cmp.gsc` |
| Black Ops III Multiplayer (1.33) | `/data/Loadstone/t7/mp/` | `duplicaterender_mgr.gsc` |
| Black Ops III Zombies (1.33) | `/data/Loadstone/t7/zm/` | `duplicaterender_mgr.gsc` |
| Black Ops III Campaign (1.33) | `/data/Loadstone/t7/sp/` | `duplicaterender_mgr.gsc` |
| Black Ops 4 Multiplayer (1.26) | `/data/Loadstone/t8/mp/` | `ai_interactables.gsc` (or compiled `ai_interactables.gscc`) |
| Ghosts Multiplayer (1.21) | `/data/Loadstone/iw6/mp/` | `1499.gsc` (or compiled `1499`) |
| Modern Warfare Remastered Multiplayer (1.15) | `/data/Loadstone/h1/mp/` | the script's asset name, e.g. `1344.gsc` (or compiled `1344`) |

**Example** (Black Ops II Zombies):

```
/data/Loadstone/t6/zm/_clientids.gsc
```

## Script Picker (Black Ops II Multiplayer 1.11)

> [!NOTE]
> The on-screen picker and menu folders are **Black Ops II multiplayer only** at this moment in time. Every other game loads the single script named in the table above.

<details>
<summary>Screenshot of the picker</summary>

![Loadstone script picker in the Black Ops II lobby](docs/screenshots/loadstone_picker.png)

</details>

Put your menus in `/data/Loadstone/t6/mp/`. A menu can be a single `.gsc` file with any name, or its own folder:

```
/data/Loadstone/t6/mp/Destiny/_clientids.gsc
/data/Loadstone/t6/mp/Destiny/maps/mp/gametypes/_globallogic.gsc   (optional: replaces that script for this menu only)
```

A folder is listed if it holds `_clientids.gsc`, or just one `.gsc` file. In the lobby:

| Button | Does |
|---|---|
| L3 + R3 (click both sticks) | Open the list |
| Up / Down | Move |
| Cross | Use that menu from the next match on |
| Circle | Close without changing anything |

The menu in use is written in green. The choice lasts until you close the game. If you pick nothing, `_clientids.gsc` runs as usual.

## Replacing Other Scripts (Optional)

You can replace any other game script too. Use its full game path in **lowercase**, inside your game's folder:

```
/data/Loadstone/t6/zm/maps/mp/zombies/_zm_utility.gsc
```

## Ghosts and Modern Warfare Remastered

`#include` is not supported for these two games. Call a game script's function by its path instead, e.g. `maps\mp\_utility::some_function()`. Your script replaces the whole game script, so keep what the original does.

## Black Ops 4

> [!WARNING]
> Just a heads up: Black Ops 4 is the most unstable of the supported games. Expect the odd script error or crash.

Scripts are compiled on the console. If both a `.gsc` and a `.gscc` are there, the `.gsc` is used.

### Adding a menu

Put any of these in `/data/Loadstone/t8/` and they are added to the match next to the game's own scripts:

| File | Runs as |
|---|---|
| `mp/menu.gsc` / `mp/menu.csc` | Multiplayer server / client script |
| `zm/menu.gsc` / `zm/menu.csc` | Zombies server / client script |

Give your script its own `#namespace`, and start it with `system::register` from an `autoexec` function, like the game's scripts do. Compiled `menu.gscc` / `menu.cscc` files work too.

### Replacing the game's script

`mp/ai_interactables.gsc` replaces the game's `ai_interactables`, so start from a decompiled copy of it and add your code. Only that script can be replaced.

### What the compiler does not take

`===` and `!==`, `childthread`, classes (`->`, `new`), `event_handler`, animation trees, `#define` / `#if` / `#insert`, `const` at file level, and `#using ... as`. `#"name"` literals are supported, including as `case` labels.

You can still compile on your PC with [ACTS](https://github.com/ate47/atian-cod-tools) if you need one of those:

```
acts gscc -g bo4 -p ps --name scripts/core_common/ai/systems/ai_interactables.gsc -o ai_interactables ai_interactables.gsc
```

## Permission

Loadstone continues [DeadOps](https://github.com/ItsJokerZz/DeadOps) by **ItsJoKerZz**, who gave up on that project and gave permission to rename it:

![ItsJokerZz agreeing to the rename](docs/rename-permission.png)

## Credits

Loadstone builds on other people's work. Thank you.

### Code and data used

- **ItsJoKerZz**: [DeadOps](https://github.com/ItsJokerZz/DeadOps), the project Loadstone continues.
- **xensik**: [gsc-tool](https://github.com/xensik/gsc-tool) (GPL-3). The Black Ops II compiler and parser (also used for Black Ops III and 4), the Ghosts and Modern Warfare Remastered tables and code generation, and the statement walk in the newer compilers.
- **ate47**: [atian-cod-tools](https://github.com/ate47/atian-cod-tools) (GPL-3). Black Ops III and 4 PlayStation opcodes and instruction sequences, Black Ops 4 name hashes and script format.
- **flatz**: the fSELF and ELF downgrade scripts (`make_fself.py`, `downgrade_elf.py`).
- **GoldHEN team**: [GoldHEN Plugins SDK](https://github.com/GoldHEN/GoldHEN_Plugins_SDK), the function detours (`detour.cpp`).
- **Vyacheslav Patkov**: Hacker Disassembler Engine 64 (`HDE64.c`).
- **Claude** (Anthropic): help reverse engineering the parts I got stuck on.

### The menus

- **Enstone**: the original PS3 menus.
- **Jordywastaken** and **TheRouletteBoi**: without them, getting the original GSC files out of the binaries wouldn't have been possible.

### Used as reference

- **Turtlesv3**: [DeadOps fork](https://github.com/Turtlesv3/DeadOps) with Black Ops III support.
- **mjkzy**: [iw6dev-gsc-dump](https://github.com/mjkzy/iw6dev-gsc-dump), Ghosts game scripts.
- **ate47**: [HashIndex](https://github.com/ate47/HashIndex), names for reading Black Ops 4 scripts.

## License
[GPL-3.0](LICENSE)

The original DeadOps code is by ItsJoKerZz under the MIT license; that notice is kept in [docs/LICENSE-DeadOps-MIT](docs/LICENSE-DeadOps-MIT).