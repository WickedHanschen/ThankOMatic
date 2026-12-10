![Thank-o-Matic](https://raw.githubusercontent.com/WickedHanschen/ThankOMatic/main/docs/banner.png)

# Thank-o-Matic: a marvel of gnomish engineering

**Never forget your manners again.**

Thank-o-Matic notices when another player buffs you and thanks them for it, with a random, good-humoured emote that names them and the buff they cast. A Fortitude from a passing priest, a Mark of the Wild from a stranger in Ironforge: everyone gets their thank-you, and nobody gets spammed.

> *Hanschen tips their hat to Elara for the Power Word: Fortitude. Much obliged!*

## What you get

- **50 thank-you emotes:** picked at random, never the same one twice in a row
- **Only real buffs:** heals, heals over time, shields, procs, auras and shouts are ignored
- **Never spams:** each player is thanked at most once a minute
- **Thanks strangers too:** no target, group or nameplates needed
- **Safe fallback:** switches to the game's own `/thank` if custom lines are blocked (or switch yourself with `/tb text`)
- **Minimap gizmo:** click to turn it on or off, drag to move it
- **Tiny and standalone:** one small addon, no dependencies, nothing to set up

## Quick start

1. Install it. It's on from the start.
2. Get buffed.
3. Press any key or click in the world: your thank-you goes out. (WoW only lets addons send chat lines in response to something you do.)

## Commands

- `/tb` or `/thankomatic`: turn it on or off
- `/tb text`: switch between custom lines and plain `/thank`
- `/tb minimap`: show or hide the minimap button

## Compatibility

Supports **WoW Forever 1.60.1**. Other game versions are not officially supported.

## FAQ

**Why didn't it thank someone?** The buff may be short, on the ignore list, cast by an NPC, or by someone you already thanked in the last minute. Or you haven't pressed a key since: the thank-you goes out with your next one.

**Why did it switch to /thank?** The game refused a custom line. Type `/tb text` to try custom lines again.

## Feedback

Found a bug or have an idea? Open an issue on [GitHub](https://github.com/WickedHanschen/ThankOMatic/issues). Please include the addon version and any Lua error text.
