<p align="center">
  <img src="docs/banner.png" alt="Thank-o-Matic: a marvel of gnomish engineering" width="100%">
</p>

<h1 align="center">Thank-o-Matic</h1>
<h3 align="center">A marvel of gnomish engineering.</h3>

<p align="center">
  <a href="https://www.curseforge.com/wow/addons/thank-o-matic"><b>Download on CurseForge</b></a> ·
  <a href="../../releases/latest">GitHub Releases</a> ·
  <a href="../../issues/new/choose">Report a bug</a>
</p>

<p align="center">
  <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-gold">
  <img alt="Forever" src="https://img.shields.io/badge/Forever-1.60.1-blue">
  <img alt="No dependencies" src="https://img.shields.io/badge/dependencies-none-success">
  <img alt="Vibecoded" src="https://img.shields.io/badge/vibecoded-claude-orange?logo=claude&logoColor=orange">
</p>

---

Never forget your manners again.

**Thank-o-Matic** notices when another player buffs you and thanks them for it, with a random, good-humoured emote that names them and the buff they cast. A Fortitude from a passing priest, a Mark of the Wild from a stranger in Ironforge, a Blessing in the middle of a dungeon: everyone gets their thank-you, and nobody gets spammed.

```
Hanschen tips their hat to Elara for the Power Word: Fortitude. Much obliged!
```

## Why you'll like it

- **Polite on autopilot.** Get buffed, and a thank-you goes out with your next key press or click.
- **50 different lines.** Picked at random and never the same one twice in a row, so you don't sound like a machine (even though you are using one).
- **Only real buffs.** Heals, heals over time, shields, procs, auras and shouts are ignored. Fortitude, Intellect, Mark of the Wild and Blessings are what count.
- **Never spams.** Each player is thanked at most once a minute, and there are at least three seconds between any two thank-yous.
- **Thanks strangers too.** The caster is read from the buff itself, so they don't need to be targeted, in your group or on a nameplate.
- **Safe fallback.** If the game won't let addons send custom lines, it switches to the built-in `/thank` emote on its own.
- **Tiny and standalone.** One small Lua file, no dependencies, no options to fiddle with.

## A few of the lines

| Emote |
|---|
| *tips their hat to Elara for the Power Word: Fortitude. Much obliged!* |
| *is now 37% more awesome thanks to Elara's Arcane Intellect.* |
| *feels ready to take on Onyxia herself thanks to Elara's Mark of the Wild.* |
| *would give Elara a gold coin, but is saving for a mount.* |
| *will defend Elara to the death. Or at least until the next corpse run.* |

## Features

### Thank-you emotes

- 50 custom lines, sent as an emote (`/e`), with the buffer's name and the buff they cast filled in
- Random order, never the same line twice in a row
- **Plain `/thank` mode:** prefer the game's own emote? Switch with `/tb text`. Thank-o-Matic also switches by itself, once, if the game blocks custom lines

### When it thanks someone

| Situation | What happens |
|---|---|
| Another player casts a long buff on you (over 2 minutes) | Thanked |
| The same player buffs you again within a minute | Not thanked again |
| Heals, heals over time, shields, procs | Ignored |
| Auras and shouts (Devotion Aura, Trueshot Aura, Battle Shout, Leader of the Pack, …) | Ignored |
| You cast a buff on yourself, or an NPC buffs you | Ignored |
| Buffs the game lists again after a loading screen | Ignored |
| You were AFK and the thank-you waited more than 2 minutes | Dropped |
| Chat is locked during an encounter | Kept for later |

### Why it waits for a key press

WoW Forever only lets addons send chat lines as a direct result of something you do. So Thank-o-Matic queues each thank-you and sends it with your next key press or click in the game world: moving, casting, anything counts. Your keys keep working exactly as usual, and it works with the UI hidden (Alt+Z) too.

### Minimap gizmo

A small gear-and-wrench button on the edge of the minimap. Its icon is greyed out while Thank-o-Matic is off.

| Action | What it does |
|---|---|
| Click | Turn Thank-o-Matic on or off |
| Drag | Move the button around the minimap |
| Hover | Show the status and the mode (custom lines or `/thank` only) |

Hide it with `/tb minimap` (type it again to bring it back). It has a global name (`ThankOMaticMinimapButton`), so minimap-button collector addons can gather it.

## Installation

**CurseForge app / site** (recommended): search for **Thank-o-Matic** and install, or [download it here](https://www.curseforge.com/wow/addons/thank-o-matic).

**Manually:**

1. Download the latest zip from [GitHub Releases](../../releases/latest).
2. Extract the `ThankOMatic` folder.
3. Copy it into the `Interface/AddOns/` folder of WoW Forever.
4. Restart the game or type `/reload`.

## Quick start

1. Install it. It's on from the start.
2. Get buffed.
3. Press any key or click in the world. Your thank-you goes out.
4. That's it. Type `/tb` or click the minimap gizmo whenever you want a break.

## Commands

| Command | What it does |
|---|---|
| `/tb` or `/thankomatic` | Turn Thank-o-Matic on or off |
| `/tb text` | Switch between custom lines and the plain `/thank` emote |
| `/tb minimap` | Show or hide the minimap button |

## Compatibility

| Game | Version | Interface | Status |
|---|---|---|---|
| **WoW Forever** | 1.60.1 | 16001 | Supported |

Buffs are read from the game's aura updates (`UNIT_AURA`) and the caster from the buff itself (`C_UnitAuras.GetAuraCasterGUID`), with the unit the game names as a fallback. Values the game hides from addons are never touched, and one odd buff can never break the addon.

Other game versions are not officially supported. If WoW flags the addon as out of date after a patch, tick **Load out of date AddOns**, or run `/dump select(4, GetBuildInfo())` and [open an issue](../../issues/new/choose) with the number.

## FAQ

**Why didn't it thank someone?**
The buff may be short (2 minutes or less), on the ignore list, cast by an NPC, or cast by someone you already thanked in the last minute. It's also possible you haven't pressed a key or clicked since: the thank-you goes out with your next one.

**Why did it switch to `/thank`?**
The game refused a custom line, so Thank-o-Matic uses the built-in `/thank` emote from then on. Type `/tb text` to try custom lines again.

**Will it thank someone for every buff in a full raid rebuff?**
No. Each player is thanked at most once a minute, with at least three seconds between thank-yous, and thank-yous that wait more than two minutes are dropped.

**Can I change the lines?**
Not from the game yet. They're at the top of `ThankOMatic.lua` if you're happy to edit a file; `{name}` and `{spell}` are filled in for you.

**Where are my settings stored?**
In the addon's saved variables (`ThankOMaticDB`), which are account-wide.

## Wishlist

Ideas, not promises. Open an issue if one matters to you:

- Add, remove and edit the lines from the game
- Your own list of ignored buffs
- Thank-yous in party or whisper instead of an emote
- Translated lines for non-English clients

## Contributing

Bug reports and ideas are welcome via [Issues](../../issues/new/choose). Pull requests too: the whole addon is a single readable Lua file.

When reporting a bug, please include the addon version, which buff was cast on you, and any Lua error text (BugSack or the in-game error popup).

## License

Released under the [MIT License](LICENSE). The logo and banner artwork were created for this project and are covered by the same license.
