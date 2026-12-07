# Roar Forever

Roar Forever restores missing character voice sounds when players use emotes in **World of Warcraft Forever**. It uses voice files already present in the game client—no additional voice pack is required.

**Creative direction:** Babuni · **Current build:** 0.6.12-beta · **Target:** Forever 1.60.1, Interface `16001` · **Settings:** account-wide `RoarForeverDB`

## What you hear

The addon listens for supported emotes and plays the corresponding character voice when Forever does not reliably play it. It covers `/roar`, `/hello`, `/bye`, `/cheer`, `/laugh`, `/joke`, `/train`, the faction cries and a range of other familiar calls.

`/giggle`, `/chuckle`, `/cackle`, `/guffaw`, `/rofl`, and `/gloat` play the speaker's laugh. The game has no separate recordings for them; retail plays the laugh, and Forever only does so for Sky Elves. Like `/roar`, they play for you, your group, and nearby players.

`/roar` is restored for every race, including Sky Elves, whether the roar is yours, a party or raid member's, or a nearby player's. In bear form, dire bear form, cat form, ghost wolf, aquatic form, moonkin form, or travel form, a typed `/roar` sends one form line instead (`roars like a bear.`, `roars like a cat.`, `howls like a spirit wolf.`, `gurgles like a murloc.`, `hoots like a moonkin.`, or `roars like a cheetah.`) and plays that creature sound. A Skyborne bear says `roars like an ursera.` and plays the ursera's own voice. A Skyborne cat says `roars like a prideclaw.` and plays the prideclaw's own voice. Skyborne travel says `cries like a galestrider.` and plays the strider cry those isle birds use. Other races keep the shared bear, cat, and cheetah cries. Other Roar Forever users hear that sound from the line, including party and raid members. A macro or emote button that calls the roar emote directly still sends the normal roar sentence.

While you are in one of those forms, the other voiced emotes the addon understands do the same kind of thing. `/joke` in bear form says `tells a joke like a bear, but nobody understands a word.` and plays the bear. A Skyborne joke in bear form names the ursera. `/train` stays a train whistle. Out of form, those emotes stay with the game.

`/rawr` works like `/roar`, and the addon's own lines name your target, as in `roars at Hogger like a bear.` or `blows a train whistle at Hogger. Choo choo!` In a form, a target of the same kind understands you: `tells Bob a joke like a bear, and Bob understands every word.` If you are the same kind of animal as a shapeshifted player, you hear their real voice, jokes included. Other players need the same version to hear a line that names a target. `/follow` is the game's own command again.

`/hello`, `/hi`, `/bye`, `/goodbye`, and `/farewell` play for nearby players who are not in your group. `/greet` and `/wave` have no voice files in this client, so they stay silent. Most other standard emotes follow that same nearby-player rule. Your own ordinary emotes, and those of your group, stay with the game unless you are shapeshifted and typed the emote.

Most standard emotes work when another player uses them, even if that player does not have Roar Forever installed. Custom train, faction cries, and form roars rely on a recognizable optional chat announcement for other addon users to hear them. Restored sounds, previews, and `/rf id` follow the dialog volume slider.

The audio is **local**. It does not send addon packets, and the current chat-driven design lets the game determine which nearby emotes reach your client. It does not promise simulated distance-based volume fading or sound from players whose chat event is unavailable. Inside a dungeon, battleground, or arena the addon stays quiet and leaves emotes to the game. It resumes after you leave.

See the [complete emote list and behavior](docs/EMOTE_REFERENCE.md).

## Install

Download `RoarForever.zip` from CurseForge or from the assets on the GitHub release. Do not install the GitHub source archive; that download is the development repository.

1. Extract `RoarForever.zip` into `World of Warcraft/_forever_/Interface/AddOns/`.
2. Make sure the `RoarForever` directory contains only `RoarForever.toc`, `Locales.lua`, `RoarForever.lua`, `Options.lua` and the `Media` folder with `RoarForever.tga`.
3. Restart the game and enable the addon.

No external library, account-specific folder link or separate language download is required.

## Controls

Click the Roar Forever banner on the minimap, or type `/rf` or `/rf config`, to open the movable options window. Drag the minimap button to move it around the map. Minimap button collectors can gather it, and the addon compartment has an entry too. From there, enable or disable categories, preview their voices, and choose whether train, faction cries, and form roars include an announcement. Hello, bye, bear roar, cat roar, spirit wolf, aquatic form, moonkin, and cheetah are ordinary rows in that list. The bottom three rows are Skyborne ursera, prideclaw, and galestrider, and their speaker buttons play those cries.

| Command | Use |
| --- | --- |
| `/rf on` / `/rf off` | Enable or disable restored playback |
| `/rf minimap` | Show or hide the minimap button |
| `/rf test` | Test your character's mapped roar |
| `/rf test <emote>` | Preview another mapped emote |
| `/rf status` | Show voice and enabled settings |
| `/rf debugplay` | Toggle playback diagnostics |
| `/fth` / `/fta` | Horde / Alliance faction cries |

`/roarforever` also works in place of `/rf`. For the FileDataID test command and every supported alias, see the [full reference](docs/EMOTE_REFERENCE.md).

## Version and verification

**0.6.12-beta** is the current release. The addon's own lines name your target, animals of the same kind understand each other, and `/follow` is the game's again. These changes were released before a live check. **0.6.11-beta**: `/giggle`, `/chuckle`, `/cackle`, `/guffaw`, `/rofl`, and `/gloat` play the laugh, and a minimap button opens the options. **0.6.10-beta**: shapeshifted voice emotes speak as the animal, and Skyborne form lines name the ursera, prideclaw, and galestrider. **0.6.9-beta** leaves emotes to the game in dungeons, battlegrounds, and arenas. **0.6.8-beta** adds hello, bye, and form roars. **0.6.7-beta** restores Sky Elf `/roar` for you and for other players. **0.6.6-beta** is the tagged battleground release on commit `01d0059485dc62e81e8600de740631e65edd7188`.

A battleground safeguard was tested live: Roar Forever disables itself in battleground instances to avoid protected-action failures and resumes outside them. This result does not mean that every sound, race, language or instance has been fully tested. A live listen with two Sky Elf characters is still pending.

For authoritative historical dates and versions, consult [CHANGELOG.md](CHANGELOG.md), [the technical reference](docs/EMOTE_REFERENCE.md) and the [development journal](docs/DEVLOG.md). A Git tag is not by itself proof that CurseForge has finished publishing the file.

## Development and documentation

Work happens in `~/Projects/RoarForever` on `main`. Every change is committed there and the runtime files are copied into `World of Warcraft/_forever_/Interface/AddOns/RoarForever`. That game folder is the install, not a second copy of the repository. A commit is not a CurseForge or GitHub release.

Run `python tests/test_addon.py` with the `lupa` package available to execute the Lua-mock checks. These are simulated WoW API tests, not confirmation of actual in-game audio or settings persistence. Tests and these documents are excluded from the install archive.

| Topic | Read |
| --- | --- |
| Scope and design | [Concept](docs/CONCEPT.md) · [Design](docs/DESIGN.md) |
| Behavior and compatibility | [Emote reference](docs/EMOTE_REFERENCE.md) · [Architecture](docs/ARCHITECTURE.md) |
| Progress and decisions | [Roadmap](docs/ROADMAP.md) · [Changelog](CHANGELOG.md) · [Decisions](docs/DECISIONS.md) |
| Origins and creative lineage | [Development journal](docs/DEVLOG.md) · [Emote project history](docs/EMOTE_FAMILY_HISTORY.md) |
| Contributor instructions | [AGENTS.md](AGENTS.md) · [Documentation standard](docs/DOCUMENTATION.md) |

Roar Forever concerns voice restoration; it is not the ability-triggered expression addon **Flourish Forever**. Their shared creative history does not make their mechanics interchangeable.

## License

Original addon software is licensed under [MIT](LICENSE). Voices and audio are provided by the game client and are not redistributed or relicensed here.
