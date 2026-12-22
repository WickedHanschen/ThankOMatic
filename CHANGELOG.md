# Changelog

All notable changes to **Thank-o-Matic** are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

## [3.0.1] - Unreleased

### Fixed
- An error while reading one buff no longer prevents other buffs in the same update from being processed.
- The addon now checks for protected caster names and identifiers before comparing them, so it can safely skip unreadable values.

## [3.0.0] - 2026-12-10

First public release on GitHub and CurseForge.

### Added
- Automatic thank-you when another player casts a long buff on you, with 50 random emotes that name the player and the buff. Lines never repeat twice in a row.
- The caster is read from the buff itself, so passersby are thanked too: no target, group or nameplates needed.
- Only real buffs count: heals, heals over time, shields, procs, auras and shouts are ignored, as are buffs of 2 minutes or less.
- Each player is thanked at most once a minute, with at least 3 seconds between any two thank-yous.
- Thank-yous are queued and sent with your next key press or click, since the game only lets addons send chat lines in response to something you do. Keys keep working as usual, also with the UI hidden. Thank-yous left waiting for more than 2 minutes (you were AFK) are dropped.
- Buffs the game lists again after a loading screen are not mistaken for new ones.
- Plain `/thank` mode, with `/tb text` to switch. If the game blocks custom lines, Thank-o-Matic switches to `/thank` on its own and tells you.
- Minimap button: click to turn it on or off, drag to move it. Its icon is greyed out while off.
- `/tb` (or `/thankomatic`) to turn it on or off, and `/tb minimap` to show or hide the minimap button.

### Removed
- Friendly nameplates are no longer turned on by the addon. If an earlier private version changed that setting, your own setting is restored once.
