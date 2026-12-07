# Roar Forever — emote reference and technical notes

This reference keeps the full emote command list, detection behavior, language support, compatibility and earlier documentation notes. Begin with the [player guide](../README.md).

## Options and previews

Open `/rf` or `/rf config` for a movable Warcraft-style menu. Toggle individual emote categories, enable or disable the addon, and choose whether restored emotes send their extra chat messages (`/train`, `/forthehorde`, `/forthealliance`, and a form `/roar`). Aliases such as `/flee` and `/retreat` share one switch. Hello, bye, bear roar, cat roar, spirit wolf, aquatic form, moonkin, and cheetah are ordinary rows. Giggle, chuckle, cackle, guffaw, ROFL, and gloat follow Laugh in the list.

The minimap button opens and closes the same window. Drag it around the edge of the minimap. The **Show minimap button** checkbox and `/rf minimap` hide or show it, and the choice is saved in `RoarForeverDB.minimap` (`hide`, `minimapPos`). It is a named button parented to the minimap (`RoarForeverMinimapButton`), which minimap button collectors can gather. If another addon has already loaded LibDataBroker-1.1 and LibDBIcon-1.0 by login, Roar Forever registers a launcher named `RoarForever` through them instead, so it behaves like other library buttons. Roar Forever does not ship those libraries. The TOC also gives the addon compartment an entry (`RoarForever_OnAddonCompartmentClick`) and the banner icon (`Media/RoarForever.tga`).

Each speaker button plays one randomly selected sound for that emote from all mapped races and genders. It does not use only your character's voice. Previews work even if that emote or the addon is switched off, never send chat, and stop the previous preview when you choose another.

These switches control which built-in game voice-emote sounds Roar Forever restores. They do not silence voices that WoW itself plays. In particular, turning off the chat announcement does not disable the native `/train` animation or voice.

## Restored emotes

- `/roar` / `/rawr` — restored for your own character and other players.
- `/cheer` / `/woot` — restores the race/sex-specific cheer for other players.
- `/laugh` / `/lol` — restores the race/sex-specific laugh for other players.
- `/giggle`, `/chuckle`, `/cackle`, `/guffaw`, `/rofl`, `/gloat` — play the speaker's laugh, for you, your group, and nearby players. No race has separate recordings for these in the client. Retail `EmotesTextSound` maps all six to each race's laugh kit; Forever 1.60.1.71139 maps them only for High Order and Windshaper Skyborne, so the other races were silent. Skyborne plays its own laugh (cackle) files. Each emote has its own row. Spanish chuckle shares its targeted lines with laugh, Spanish guffaw shares one line with chuckle, and French giggle shares two lines with chuckle. Those identical lines follow the earlier row, because the chat text cannot tell them apart. `/poke` and `/snicker` stay silent in the client and on retail, and their lines are listed so no laugh line claims them.
- `/joke` / `/silly` — restores a random race/sex-specific joke voice line for other players, chosen from that voice's full joke set.
- `/moo` — restores the dedicated Tauren male/female moo for other players. Other races have no dedicated player-character moo voice file.
- `/flee` / `/retreat` — restores the flee voice for other players. Retreat uses the same voice as flee.
- `/welcome` — restores the race/sex-specific welcome for other players.
- `/hello` / `/hi` — restores the hearty-hello voice for nearby players who are not in your group. You and your group stay with the game.
- `/bye` / `/goodbye` / `/farewell` — restores the farewell voice for nearby players who are not in your group. `/greet` and `/wave` have no voice files in this client.
- `/yes` / `/no` — restores the race/sex-specific yes and no voices for other players.
- `/healme` — restores the race/sex-specific call for healing for other players.
- `/rasp` — restores the raspberry voice for other players. `/rude` uses the same line.
- `/flirt` — restores a random race/sex-specific flirt line for other players.
- `/oom` — restores the low-mana voice for other players.
- `/sigh` — restores the race/sex-specific sigh for other players.
- `/charge` — restores the race/sex-specific charge voice for other players.
- `/cry` / `/weep` / `/sob` — restores the race/sex-specific cry for other players.
- `/congrats` / `/congratulate` / `/grats` / `/cong` — restores a random congratulations line for other players.
- `/followme` — restores the follow-me voice for other players.
- `/whistle` — restores the whistle for other players.
- `/roar` in bear form (`5487`), dire bear form (`9634`), cat form (`768`), ghost wolf (`2645`), aquatic form (`1066`), moonkin form (`24858`), or travel form (`783`) — a typed `/roar` does not send the normal roar sentence. It sends one English line in every client language: `roars like a bear.`, `roars like a cat.`, `howls like a spirit wolf.`, `gurgles like a murloc.`, `hoots like a moonkin.`, or `roars like a cheetah.` A Skyborne bear says `roars like an ursera.`, a Skyborne cat says `roars like a prideclaw.`, and Skyborne travel says `cries like a galestrider.` The creature sounds are bear aggro `544959`, cat aggro `545949`, wolf aggro `564222`, the classic murloc aggro `556000`, the Darkshore moonkin aggro `549235`, and the tiger aggro `562387` for the cheetah. On Forever 1.60.1.71037 the Skyborne form models are `druidbearskyborne_c60`, `druidcatskyborne_c60`, and `druidtravelskyborne_c60`. A Skyborne bear plays the ursera attack voice `8207931`, a Skyborne cat plays the prideclaw attack voice `8207961`, and Skyborne travel plays the galestrider strider cry `561390` (`tallstrideraggroa`). The travel-form model `druidtravelskyborne_c60` is wired to an eagle cry. The Zephras galestrider mounts, `craneskybornemount_c60`, use CreatureSoundData `10699`, whose aggro is the tallstrider cry. The ursera model's aggro slot is still the shared bear, and the prideclaw model has no aggro slot, so those two use the attack voice recorded for that model. Spell `783` cannot tell a galestrider from a cheetah barbershop choice, so Skyborne travel uses the galestrider line. Other Roar Forever users match that exact line and play the creature sound, including party and raid members. Your own returning line is ignored so it does not play twice. With announcements off, you still hear your own form sound and other players have no line to recognize. Turning the form row off, or turning the addon off, falls back to a normal `/roar`. A macro or emote button that calls `DoEmote("ROAR")` directly still sends the normal roar sentence. Inside a dungeon, battleground, or arena, Roar Forever gives `/roar`, `/train`, the faction cries, and the other voiced emote slashes back to the game and plays nothing of its own.
- Voiced emotes while shapeshifted — cheer, laugh, giggle, chuckle, cackle, guffaw, rofl, gloat, joke, moo, flee, retreat, welcome, hello, bye, yes, no, heal me, raspberry, rude, flirt, out of mana, sigh, charge, cry, congratulations, follow me, whistle, and both faction cries. A typed slash does not call `DoEmote`. It plays that form's creature sound and sends one English line, such as `tells a joke like a bear, but nobody understands a word.` A Skyborne joke in bear form says `tells a joke like an ursera, but nobody understands a word.` `/train` stays a train whistle. Out of form, the slash calls the normal emote token. A disabled form row or a disabled emote row also leaves the emote with the game. An emote button or macro that calls `DoEmote` directly still performs the normal voiced emote. Other Roar Forever users, including party and raid, hear the creature sound from the line. Your own returning line does not play a second time.
- `/train` — Roar Forever takes over `/train`, plays the normal choo-choo, and can announce "blows a train whistle. Choo choo!" Other Roar Forever users restore train when they receive its chat announcement and the game does not already play it. In a party or raid, group-member train stays with the native client sound (no addon double).
- `/forthehorde` / `/fth` — Horde-only. Plays the race/sex “For the Horde!” voice and optional announce line. Other Roar Forever users hear it when they receive its chat announcement, including in a party or raid.
- `/forthealliance` / `/fta` — Alliance-only. Same behavior with the “For the Alliance!” voices. Forever does not currently wire either native faction-emote token, so the cheer animation may be missing until Blizzard adds it. Using the wrong faction’s command prints a short refusal. No Skyborne faction-cry recording was found in the client.

### Lines that name your target

Form roars, shapeshifted voice emotes, `/train`, and the faction cries name the current target, player or creature: `roars at Hogger like a bear.`, `cheers for the Horde at Hogger! For the Horde!` The plain line is sent without a target, with yourself targeted, or when the target's name is secret. Receivers match the whole line around the name. A name must not start with a lowercase letter, so prose such as `roars at the moon like a bear.` plays nothing. Versions up to 0.6.11-beta recognize only the plain lines. In a form, a name typed after the command is ignored and the current target is used; out of form it is passed to the game.

### Animals of the same kind

When a voiced emote is spoken in a form to a target of the same kind, the line ends `and Bob understands every word.` instead of `but nobody understands a word.` A player's form is read from the target's buffs, a creature's kind from `UnitCreatureFamily`. The kinds are bear, cat (cat form, non-Skyborne travel form, and the Cat family), wolf, strider (Skyborne travel form and the Tallstrider family), murloc, and moonkin. Murlocs and moonkin in the world have no family, so only shapeshifted players match those two. Secret or unavailable information gives the ordinary line. The form `/roar` line does not change.

A listener in the same kind of form hears a received animal emote in the speaker's own voice, whoever the target is. The animal sound plays instead when the listener is not that kind, the emote's row is off, the speaker's race or sex is unavailable, or that voice has no recording. The speaker always hears their own animal sound. This also works for plain lines sent by 0.6.10-beta and 0.6.11-beta.

### Shared jokes and flirts

A joke or flirt played from received chat is chosen by `GetServerTime()` in ten-second steps plus an offset from the speaker's GUID. Every client should therefore pick the same recording, and each step moves to the next one. Two clients can differ when a line arrives right at a step change. Native jokes and flirts, previews, and `/rf test` are not affected.

### Chat-driven playback

Received `CHAT_MSG_TEXT_EMOTE` and recognized custom `CHAT_MSG_EMOTE` lines are the sole remote sound triggers. The game controls delivery range; Roar Forever adds no distance calculation or attenuation. It neither sends nor receives addon packets, so old peers' SAY/PARTY/RAID copies cannot cause another sound. Hiding an emote in your chat-window settings is not an addon mute: receipt of the event is what matters.

Keep announcements enabled if you want nearby addon users to restore your train, faction cry, form roar, or shapeshifted voice emote. With announcements off, the local voice still works, but this addon supplies no remote restoration signal. Standard emotes do not require the sender to have this addon. Voice identity must be available through the event GUID or an accessible unit; inaccessible identities are skipped. A generic form line plays the shared creature file when the sender's race or sex cannot be resolved. A line that names an ursera, prideclaw, or galestrider selects that race's file. Restored playback, the options preview, and `/rf id` use `PlaySoundFile` on the Dialog channel, so they follow the dialog volume slider and dialog mute. That playback stays flat: there is no distance fade. A form-row preview plays your own race's file. The bottom of the `/rf` list has Skyborne ursera, prideclaw, and galestrider rows. Each has a checkbox and a speaker button. The speaker plays that race's file for bear, cat, and travel. Turning the checkbox off keeps the form and plays the shared bear, cat, or cheetah file instead.

One tracked sound per speaker replaces that speaker's previous restored voice. Different speakers can overlap. State is capped at 128 speakers; the least recently active speaker is evicted at capacity. Every five seconds, records idle for at least 60 seconds are removed and their handles stopped. There is no network-event cache. Preview pools are finite and independent.

Roar Forever does not replay your own normal voiced emotes, because the client already plays those. `/roar` and the laugh family are restored for your own character, your group, and nearby players of every race, including Skyborne. In a party or raid, most ordinary group voices are left to the client. Faction cries, form roars, and shapeshifted voice emotes remain addon-driven for the group, because Forever does not play those creature sounds or the faction cries for them. Nearby players who are not in your group still get the restored set.

Someone who is not using Roar Forever can still `/train` without sending a line, so there is nothing for the addon to hear unless they use a distinctive announce. The same is true for faction cries without the distinctive chat line.

## Installation

1. Extract `RoarForever.zip` into `World of Warcraft\_forever_\Interface\AddOns`.
2. Check that the `RoarForever` folder contains `RoarForever.toc`, `Locales.lua`, `RoarForever.lua`, `Options.lua`, and `Media/RoarForever.tga`. Install them together.
3. Restart WoW and enable **Roar Forever** in the addon list.

Playback is local: another player does not need Roar Forever installed for you to hear a supported detected emote from them (except announced custom lines such as `/train` and the faction cries). Your on/off state, individual emote choices, and announcement choice are saved through the normal account-wide `RoarForeverDB`. No folder links or account-specific setup are used.

## Commands

| Command | Purpose |
|---|---|
| `/rf` or `/rf config` | Open or close the options window. |
| `/rf minimap` | Show or hide the minimap button. |
| `/rf on` | Turn Roar Forever on. |
| `/rf off` | Turn Roar Forever off. |
| `/rf test` | Play your character's mapped roar sound. |
| `/rf test <emote>` | Test a mapped emote for your character, including `train`, `whistle`, `forthehorde`, and `forthealliance`. |
| `/forthehorde` or `/fth` | Horde faction cry (Roar Forever). |
| `/forthealliance` or `/fta` | Alliance faction cry (Roar Forever). |
| `/rf status` | Show whether the addon is on, your character voice, and the mapped emotes. |
| `/rf id <FileDataID>` | Test a specific FileDataID. |
| `/rf debugplay` | Toggle actual restored-sound playback tracing, including source path, speaker key, FileDataID, and sound handle. |

`/roarforever` can also be used in place of `/rf`.

## Compatibility

- Targets World of Warcraft: Forever 1.60.1, Interface `16001`.
- Includes male and female voice mappings for Dwarf, Gnome, Human, Night Elf, Orc, Tauren, Troll, Undead, and Skyborne characters.
- Bundled languages: English, German, French, Spanish, and Russian. The menu and standard emote detection follow your client language. `enGB` uses English and `esMX` uses the Spanish pack; unsupported client languages fall back to English labels/templates.
- Translated full-message templates were sourced from [Forever 1.60.1.70009 EmotesTextData](https://wago.tools/db2/EmotesTextData?build=1.60.1.70009). The laugh-family lines come from [build 1.60.1.71139](https://wago.tools/db2/EmotesTextData?build=1.60.1.71139). No separate CurseForge language downloads are needed. French grammatical prefixes and Russian declined names are accounted for; client updates can change wording, so release builds should be spot-checked in game.
- Custom `/train`, faction-cry, and form-roar announcements remain the same English lines in every locale so different-language addon users can recognize them.
- On restricted maps such as dungeons and raids, Forever can make non-group unit identity values secret. Development main checks `issecretvalue` before using unit names/GUIDs/race/sex and skips inaccessible identities instead of comparing them.
- Sound mappings use Blizzard FileDataIDs from the current wowdev community listfile.
- Gnome female `/roar` playback has been confirmed in-game. The new restored emotes should be treated as beta until they have been checked in the Forever client.


## Release notes

See [CHANGELOG.md](CHANGELOG.md).

## Development checks

Run `python tests/test_addon.py` with the `lupa` package installed (Lua 5.1 runtime). Tests are excluded from CurseForge packages. Automated checks use simulated WoW APIs; verify window layout, actual audio, and a logout/login settings cycle in the game before treating a beta release as fully validated.

## Development documentation

- [Concept](CONCEPT.md) · [Roadmap](ROADMAP.md) · [Changelog](CHANGELOG.md)
- [Architecture](docs/ARCHITECTURE.md) · [Design evidence](docs/DECISIONS.md) · [Development journal](docs/DEVLOG.md)
- [AI collaborator rules](AGENTS.md)

The journal distinguishes source-based reconstruction, author direction, AI assistance, and independently verified behavior.

## Documentation audit #33 — 27 October 2026

This audit is historical. The current release is **0.6.8-beta** (Interface 16001). The audit records the evolution from local missing-voice restoration to configured emote categories, multiplayer COMM, text fallback and distance-based suppression. These are separate from *verified volume attenuation*, which depends on verified SoundKitID mappings. The existing client audio is not authored by the addon.

Expanded portfolio documentation: [interaction design](docs/DESIGN.md), [content/audio provenance](docs/CONTENT.md), [architecture](docs/ARCHITECTURE.md), [decisions](docs/DECISIONS.md), [development history](docs/DEVLOG.md) and [human–AI collaboration](docs/AI_COLLABORATION.md). This audit is documentation-only; no client tests were run.

## The wider creative lineage

Roar Forever is the **WoW Forever voice-restoration project**, creatively related to Roar Sound Effects. It restores client-native voice playback for a growing set of recognized emotes and explores addon communication and distance-sensitive audio. It does **not** implement an action-slot or successful-spellcast emote generator; that latter behavior belongs to Flourish Forever. Its own mapping and voice-preview choices must not be confused with the Roar Guild editable emote registry. The [cross-repository expressive-addon history](docs/EMOTE_FAMILY_HISTORY.md) distinguishes the older Roar Sound Effects experiment, action-emote generators, and Flourish Forever's successful-spellcast approach.
