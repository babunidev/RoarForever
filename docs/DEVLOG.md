# RoarForever — development history

**Author:** Babuni.dev

## Retrospective review — 2026-10-26

A sound-restoration and voiced-emote companion for World of Warcraft: Forever, using game-bundled race/sex-specific voice assets. The source implements this direction through RoarForever.lua with Options.lua and Locales.lua provides emote and sound handling, settings/preview UI, options persistence and localizations; test_addon.py and an existing CHANGELOG document ongoing releases. Sound restoration is optional and per-emote; 0.6 beta source/README describes addon-to-addon COMM and distance rules, with SoundKitID coverage explicitly requiring in-game verification.

The README and CHANGELOG preserve more detailed functional and version context. This entry does not invent earlier discussion or imply the present audit tested the addon. The creative direction and authorship remain mine; AI created a source-grounded narrative and structure around the existing work. Peer emote detection, duplicated text/COMM cases, distance cutoff and SoundKitIDs still require validation inside the actual Forever client.

## 2026-10-27 — Audit #33: from a missing roar to audible company

RoarForever began with a characterful inconvenience: a voiced emote should be heard by those around the player, yet the Forever client could leave the moment silent. The direction I wanted was to restore the personality already encoded in the game's own voices without shipping an alternate sound library. From there, the standalone addon grew into a configurable set of emote categories, presentation controls and more complete race/sex voice coverage, with separate localization templates.

For 0.6.0-beta, the idea expanded into a second social layer: when nearby players also run the addon, a small COMM packet can identify the emote and position. A short fallback keeps visible emote chat as a source when that packet never arrives. Technical design and implementation support from my AI assistant covered the communication, deduplication and distance-handling approach while preserving the existing FileDataID fallback. The 50-yard rule establishes the intended audible boundary in source; true volume falloff still needs verified SoundKitIDs in the game.

**Creative direction:** mine. **AI contribution:** technical design, implementation support and documentation where evidenced. **Iteration:** moving from chat-only inference to COMM and distance handling without claiming universal audio coverage. **Verification:** source and changelog inspected; no game-client sound, network, latency or cross-player test was executed in this audit.

## 1 November 2026 — keeping the two Forever addons distinct

Looking across the older ROAR and Buxbrew projects, I wanted this audio-restoration work to retain its own place in the history. **Roar Forever** aims to make voiced emotes audible, while **Flourish Forever** decides when a selected ability may create an emote; the names are similar, but their triggers and responsibilities differ. The present sources were compared with my AI assistant, which added this context to [the full history](EMOTE_FAMILY_HISTORY.md) while preserving the separate origin in Roar Sound Effects. No new playback verification or code changes were made in this documentation pass.

## 4 November 2026 — preparing Roar Forever for the live client

With Forever leaving beta, the release-facing setup needed to match the live game without changing sound data that had not been reverified. The installation path now points to the live `_forever_` client, compatibility wording targets Forever 1.60.1 / Interface 16001, and `/rf debugcomm` reports outgoing addon-message result codes so throttling or communication lockdown can be diagnosed during multiplayer tests.

As part of this pass, my AI assistant compared the current repository against the latest Forever addon/API notes and implemented the diagnostics and documentation changes I accepted. Existing FileDataID mappings, COMM protocol behavior, distance gating and the empty SoundKit mapping layer were deliberately left unchanged; launch-client multiplayer and audio behavior still require in-game verification.

## 4 November 2026 — 0.6.1-beta publication

With the live Forever client about to open, I approved 0.6.1-beta as a deliberately cautious beta rather than waiting for an in-game test that was not yet possible. The automated Lua regression suite passed 593 translated template cases across seven locale variants together with menu, settings, preview, train, faction-cry, Skyborne, COMM-distance, identity and detection regressions.

Release documentation and diagnostics were prepared with my AI assistant, while the final publication decision and tag approval were mine. The annotated `v0.6.1-beta` tag was pushed on commit `4064b9ffc43d14e27f6c74a07705139156e999f3`. CurseForge detected it as a **Beta** for Forever **1.60.1** and entered **Processing**. That confirms the tag-triggered packaging path reached CurseForge, but it is not yet evidence of an approved public file or successful live-client behavior.

The release notes explicitly preserve `v0.5.7-beta` as the pre-0.6 fallback if launch-day problems appear. Live multiplayer COMM, actual audio behavior, UI behavior and SoundKit-based attenuation remain unverified until the release client can be tested.

## 4 November 2026 — trimming the install package

After publishing 0.6.1-beta, I noticed the CurseForge archive was carrying repository documentation that players do not need to run the addon. The packaging rules had only excluded tests, so README, roadmap, project instructions and the documentation folder could travel with the install even though WoW ignores them.

The correction approved for 0.6.2-beta is deliberately narrow: keep the repository documentation intact for development and the babuni.dev portfolio, but exclude it from the CurseForge archive. The package now targets only `RoarForever.toc`, `Locales.lua`, `RoarForever.lua` and `Options.lua`. Runtime Lua behavior is unchanged from 0.6.1-beta, and live release-client verification remains pending.

## 4 November 2026 — publishing 0.6.2-beta

The packaging cleanup was released as `v0.6.2-beta` after confirming that `RoarForever.lua`, `Locales.lua` and `Options.lua` were byte-for-byte identical to `v0.6.1-beta`. Only package rules, version metadata and repository documentation changed, so this release does not introduce new addon runtime behavior.

Publication was explicitly approved by me. The annotated `v0.6.2-beta` tag points to commit `028af0ce4980ef232bb9af8177e5ca1444c19f40`. My AI assistant prepared and audited the packaging rules, version documentation and release comparison; the final tag was created and pushed from my local repository. CurseForge publication and the final downloadable archive remain separate verification steps until the new file is publicly visible and its contents can be inspected.

## 5 November 2026 — the first dungeon secret-value failure

A live dungeon run exposed something the simulated test environment could not reproduce: Forever returned the current target's name as a secret string, and RoarForever tried to compare that protected value while deciding whether an addon-message sender was me or someone in the group. The client stopped the comparison at the old `FindUnitBySender` path.

The fix I accepted follows Forever's restriction rather than trying to work around it. Unit names, GUIDs, race and sex are now checked for secrecy before RoarForever compares, normalizes or uses them as speaker identities. Self detection only inspects `player`, group detection only inspects party/raid units, and target/focus/mouseover are left as optional voice fallbacks that can simply fail when their identities are protected.

Technical tracing and implementation support from my AI assistant covered the stack analysis, current Forever secret-value predicates, the guarded identity layer and simulated regression cases. On 5 November 2026, `python tests/test_addon.py` passed with 593 translated template cases, seven locale variants, and the full regression suite including the new secret-identity guards. Those automated checks still cannot manufacture Blizzard's real secret-value tag, so the original dungeon case remains a required live retest before this fix is called in-game verified.

## 5 November 2026 — tracing the doubled group roar

While testing in a group, the roar sounded as though two copies were landing almost together. The existing COMM event-ID dedupe looked correct, so the next step was to compare the two event streams that represent the same emote. That exposed a mismatch the simulator had hidden: Forever's `CHAT_MSG_ADDON` supplies the sender name but no sender GUID, while `CHAT_MSG_TEXT_EMOTE` supplies a GUID.

RoarForever had preferred GUIDs when building the short-lived COMM/text fallback key. One logical roar could therefore be stored as a name-keyed COMM event and then fail to match the GUID-keyed text event, allowing the delayed text fallback to play a second copy roughly a tenth of a second later. The fix I accepted keeps identity-sensitive classification intact but correlates these two event streams by normalized sender name, which both provide.

The simulator was also corrected so addon messages no longer receive an invented GUID. Automated execution of that updated regression is still pending. If a live group retest still produces two simultaneous roars after this fix, the remaining candidate is native Forever group-roar audio overlapping one intentional addon restoration; that behavior must be verified separately before changing the established group-roar design.

## 5 November 2026 — preparing 0.6.3-beta

The two launch-day fixes now belong together in one beta: restricted dungeon identity can no longer be treated like ordinary Lua strings, and COMM/text roar deduplication now uses an identity field both Forever event paths actually share. After testing the dungeon fix successfully enough to continue and identifying the separate doubled-roar path, I approved 0.6.3-beta for public release.

Release preparation keeps the lean package introduced in 0.6.2-beta. My AI assistant updated the version, release notes, roadmap and provenance records and compared the release scope against the previous public tag. The annotated public tag remains deliberately uncreated until the complete updated regression suite passes on the exact release commit; live dungeon and grouped-roar listening remain separately documented beta verification.

## 5 November 2026 — removing the old group-roar exception

The first deduplication fix removed a genuine addon-versus-addon double path, but the grouped roar still sounded doubled in live play. Looking again at the playback rules exposed an older assumption: RoarForever deliberately restored `/roar` for party and raid members even though the client already owned most other grouped voices.

Current Forever behavior and player reports point the other way now. Grouped voiced emotes are audible natively, so keeping that exception can layer one addon roar over one client roar. The fix I accepted removes addon group-roar playback from both COMM and text restoration while leaving nearby non-grouped restoration and self-roar behavior intact.

Technical review and implementation support from my AI assistant covered the second-pass playback audit, regression updates and release-history correction. During that review, the `v0.6.3-beta` tag was found to have already been published on the earlier release-preparation commit, so the native group-roar correction could not truthfully be folded into that immutable tag. Development therefore advanced to 0.6.4-beta, with the complete updated test suite and grouped-roar live retest still pending.

## 5 November 2026 — testing the native-roar hypothesis

The native-overlap explanation did not survive a direct test. With RoarForever disabled, a grouped `/roar` produced no roar sound at all. That puts the central premise back where it belongs: group roar is missing from Forever and is precisely one of the sounds this addon must restore.

The temporary group-suppression implementation was therefore reverted before release. The failing automated test had independently caught the same design mistake by expecting a grouped friend's roar to add one restored sound. Rather than lengthening the intentionally short spam cooldown, the corrected 0.6.4 development code now uses the normalized sender identity consistently for both COMM/text correlation and the playback cooldown.

A new `/rf debugplay` trace records each actual FileDataID playback with its source path. Technical implementation and documentation corrections were handled with my AI assistant. The corrected automated suite then passed all 593 translated template cases, seven locale variants, and the full regression set including group roar restoration, COMM/text sender correlation, logical-sender playback dedupe and secret-identity guards. The remaining evidence needed is a live grouped roar trace showing whether the addon calls playback once or more than once.

## 5 November 2026 — the group-only timing gap

The useful clue was not merely that the roar sounded doubled, but that it seemed specific to being grouped. Outside a group, one COMM roar normally travels over SAY. Inside a group, the same logical event can also arrive through PARTY or RAID and sometimes INSTANCE_CHAT, all carrying the same event ID.

The event-ID dedupe itself was doing its job: later channel copies did not immediately play another sound. The timing gap sat beside it. Those later copies returned before refreshing the short COMM/text suppression timestamp, so a text-emote event arriving after the first packet's 0.35-second window could become eligible to restore the same roar again.

The fix I accepted moves fallback cancellation and recent-COMM refresh ahead of event-ID deduplication. Duplicate group-channel packets remain silent, but they keep the matching text fallback suppressed for the duration of the real multi-channel delivery. A regression now models SAY, a delayed PARTY copy and a later text-emote event for the same event ID. On 5 November 2026, the complete suite passed all 593 translated template cases, seven locale variants, and the full regression set including delayed group-channel dedupe. Live grouped-roar verification remains the final check for this fix.

## 5 November 2026 — the common self-echo path

The strongest clue arrived when both my own `/roar` and `/fta` produced the same nearly simultaneous double only while grouped. Those two commands do not share the same local playback path, but they do share grouped COMM. That made the returned PARTY/RAID packet the useful common denominator.

RoarForever already tried to reject its own COMM by matching the sender against the player unit. Forever can expose different display forms across event APIs, though, so an echoed packet can fail that name comparison and be treated like another player's sound. The correction I accepted no longer asks a display name to prove packet ownership. Each exact outbound payload is remembered briefly, and an exact local echo is discarded before it reaches any playback path.

Regression coverage now feeds the addon's own grouped roar and faction-cry packets back through `CHAT_MSG_ADDON` with deliberately mismatched sender text. Technical implementation and source tracing were handled with my AI assistant. The updated suite and live group retest still need to confirm the fix.

## 5 November 2026 — publishing 0.6.4-beta

The group-only duplicate was finally traced to RoarForever receiving its own grouped COMM packet back after the local sound had already played. Exact recent outbound payloads are now suppressed before playback, covering both `/roar` and faction cries without changing other players' restoration behavior.

Before publication, the full local regression suite passed with 593 translated template cases, seven locale variants, self-echo suppression, delayed group-channel dedupe, logical-sender playback dedupe, secret-identity guards and the existing regression set. The annotated `v0.6.4-beta` tag was then pushed on commit `8c98e630f09bbe68cf6abeaebd7f2118a44f6274`. GitHub publication is confirmed; CurseForge publication remains unconfirmed until the new file appears publicly and its package contents are inspected.



## 2026-11-06 — Fewer sound triggers, bounded memory

Repeated group voices led me to prioritize dependable playback over distance features. With that direction, AI removed the competing addon-message path and made received emote text the remote trigger, bounded speaker memory, and replaced a faction-cry timing workaround with explicit ownership. Silent custom announcements now mean no remote restoration signal. The Lua 5.1 simulations pass, including delayed old packets and idle cleanup; live testing must wait for the servers. This work remains local until that test is complete.

## 2026-11-06 — Preparing 0.6.5-beta

After testing, the simpler playback seemed to be working well, and publication became my next step. AI reconciled the newer 0.6.4 release documentation with the local runtime change and prepared 0.6.5-beta. The annotated `v0.6.5-beta` tag was subsequently published on commit `aa2c73445838460f58af53d0f07239e213d0d828`. This records my general positive test report, not completion of every scenario in the checklist.

## 6 November 2026 — battlegrounds expose the faction-slash boundary

A battleground run exposed a different kind of failure from the earlier duplicate-sound work: `/fta` reached Forever's protected `PerformEmote()` path through the addon's `DoEmote("FORTHEALLIANCE")` call. Wrapping that call in `pcall` had never made it safe; the restriction system blocks the action before ordinary Lua error handling matters.

The correction I accepted removes `DoEmote` from the faction slash path entirely. The command still plays its restored voice and sends its custom announcement, while the existing hook can observe a direct player or macro `DoEmote` without RoarForever initiating one itself. My AI assistant traced the live stack, implemented the narrow change and added a regression that checks the slash never calls `DoEmote`. Because 0.6.5-beta had already been published, this starts 0.6.6-beta development. The updated automated suite and a battleground retest remain pending.

## 6 November 2026 — drawing a hard line around battlegrounds

Another battleground attempt still produced the game's generic “Interface action failed because of an AddOn” warning. At that point the useful decision was no longer to keep shaving individual protected calls away. RoarForever exists to restore character voices, and there is no benefit in letting that work touch a context where Forever applies stricter PvP restrictions.

The boundary I chose is simple: while the client reports a battleground instance, the addon does nothing that can affect gameplay or sound. Restored voices, previews, tests, custom train and faction commands, announcements and emote-hook reactions are all suppressed, and any restored voice already playing is stopped when the battleground loads. The saved on/off choice remains untouched so ordinary behavior returns after leaving.

Technical verification with my AI assistant covered the Forever 1.60.1 instance API, the central battleground gate, and a simulated enter/leave regression. Live battleground testing then produced no addon errors, confirming the hard-disable works in the target context. Automated execution of the updated regression and the resume-after-leaving check remain pending.

## 7 November 2026 — approving 0.6.6-beta

The battleground boundary now has both sides of the live check behind it. RoarForever stayed quiet and error-free inside the battleground, then returned to its normal behavior after leaving without changing the saved enabled state. With that confirmed, I approved 0.6.6-beta for public beta publication.

The release remains gated on one final automated run against the exact release commit. Technical release preparation with my AI assistant covers the battleground hard-disable, protected faction-slash isolation, version boundary, regression coverage and publication records. The annotated tag should only be created after that exact commit passes the updated suite.

## 11 November 2026 — Sky Elf roars for everyone

A report from Zephyrus Isle said Sky Elf players could no longer hear each other's roars. The addon had been leaving Skyborne `/roar` to the game since 0.5.2, for the person roaring and for anyone in their party or raid, on the belief that Forever already played it. That belief does not match what players are hearing now.

The correction drops that exception. A Sky Elf roar is restored the same way as every other race: for yourself, for your group, and for nearby players. My AI assistant removed the voice-key check and updated the regression that used to require those roars to stay silent. A live listen with two Sky Elf characters is still the check that matters.

## 11 November 2026 — publishing 0.6.7-beta

The GitHub page had fallen behind the tags. It still described 0.6.6-beta as waiting for a tag, and the newest GitHub release download was 0.5.1. The public notes now name 0.6.7-beta as the current release and point installers at the four-file package rather than the development repository.

The install rule stays the one set for 0.6.2-beta: CurseForge excludes the documentation and tests, and the GitHub release file is the same four runtime files. My AI assistant corrected the release notes, checked the package list, and prepared the annotated tag. CurseForge's own generated archive still needs a look after it finishes processing.

## 2026-11-13 — Giving the repository clear permissions

Public source alone did not explain what others could reuse, so I approved MIT for original addon code, without licensing Blizzard/client audio. AI assistance added the license and brought the project notes into agreement, without changing how the application runs. Other people's content retains its own terms.

## 21 November 2026 — one working folder

Shapeshifted voice emotes now speak as the animal, and the Skyborne lines name the ursera, prideclaw, and galestrider. The `/rf` list ends with speaker buttons for those three cries. The first pass still played the shared bear, cat, and cheetah files. The form models on Forever 1.60.1.71037 identify the missing voices: the ursera and prideclaw attack files, and the galestrider eagle aggro. The isle galestriders are the crane mounts `craneskybornemount_c60`, and their aggro is the tallstrider cry `561390`, so Skyborne travel now plays that instead of the eagle. Cursor (Grok 4.7) wired those files in. A live listen is still the check that they are the cries wanted in game. Those three rows now have the same on/off checkbox as the other sounds. Turning one off keeps the form and uses the shared cry. Cursor (Grok 4.7) added the checkboxes.

## 21 November 2026 — releasing 0.6.10-beta

The Skyborne ursera, prideclaw, and galestrider rows were accepted in game, and publication was the next step. The annotated tag is `v0.6.10-beta`. The public notes are the player section of the changelog. The install file is the four runtime files. Cursor (Grok 4.7) prepared the tag, the GitHub release, and that archive. CurseForge still has to finish processing the tag before the download can be checked.

The unfinished work had landed in a second checkout beside the installed addon. That checkout was behind this repository. The code and notes now live here, on `main`, in `~/Projects/RoarForever`. Each change is committed locally and the four runtime files are copied into the game AddOns folder. That is not a CurseForge release. Cursor (Grok 4.7) moved the files and updated the notes. No live listen was done in this pass.

## 4 December 2026 — giggles, chuckles, and a minimap button

It always seemed sad and a little strange that `/giggle`, `/chuckle`, and `/cackle` make no sound. Before deciding anything, I wanted to know whether the game files hid recordings for them. Claude Code (Claude Opus 5.5) searched the community listfile and Forever's own tables on wago.tools. The original races have one laugh each and nothing else. Forever's `EmotesTextSound` gives the laugh-type emotes a sound only for Skyborne, and that sound is the laugh. Retail gives every race its laugh for all six, `/guffaw`, `/rofl`, and `/gloat` included.

If retail does it, so do we. The six emotes now play the laugh, each with its own row, on by default. Alongside that, I wanted a minimap button with the Roar Forever banner that opens the menu and works with the addons that collect minimap buttons. Claude Code (Claude Opus 5.5) wired the six emotes, pulled their lines from the Forever tables in all five languages, made the icon from my banner, built the button, and extended the tests. Because LibDBIcon has no license text, the addon uses it only when another addon has already loaded it. In every other case Roar Forever shows its own button. Running every game emote line through detection showed that Spanish `/poke` had been playing a laugh. It is now silent, as it is on retail.

This build is installed locally for a live test. It is not released.

## 4 December 2026 — releasing 0.6.11-beta

I tried the build in game, it looked good, and I asked for the release. The annotated tag is `v0.6.11-beta`. The public notes are the player section of the changelog. The install file is the four runtime files plus the banner icon. Claude Code (Claude Opus 5.5) prepared the tag, the GitHub release, and that archive. CurseForge still has to finish processing the tag before the download can be checked.

## 7 December 2026 — roaring at someone

A player's feedback pointed out two things that should have been there already. Typing `/rawr` ought to give the proper roar, and the custom emotes ignored the target. Game emotes aim at whoever you have targeted, so every emote the addon changes should do that too. That was an oversight.

Claude Code (Claude Opus 5.5) found `/rawr` among Forever 1.60.1.71309's own names for roar and added it, wrote the targeted wording for each line, changed detection so other addon users recognize a line with a name in it, and extended the tests. The simulated suite passes. This build is installed locally for a live test. It is not released.

## 7 December 2026 — bears understand bears

Once the lines had a target, the next question was whether the addon could tell that the target is a bear, or someone shapeshifted. Claude Code (Claude Opus 5.5) suggested the joke that came out of it: animals of the same kind understand each other, and everyone else still understands nothing. That was worth building.

The same pass fixed two things Claude Code had found while adding `/rawr`. The addon had taken `/follow`, which is the game's command for following someone, and five other emote names skipped the animal version. Claude Code wrote the code and tests, and took the animal families from Forever 1.60.1.71309 in every supported language. The simulated suite passes. Reading another player's form and a creature's family has not been tried in the live client.

## 7 December 2026 — hearing the joke

If a bear tells a joke and I am a bear, then I should be the one who understands it, in the night elf's own voice. Everyone else hears a bear.

That raised the question of which joke. Claude Code (Claude Opus 5.5) proposed numbering the jokes in the chat line. Keeping the text unchanged mattered more to me, and all players already share the server time, so the clock can choose the joke for everyone. Claude Code suggested ten-second steps instead of one, to absorb chat delay and clock differences, then wrote the code and tests. The simulated suite passes. Nothing has been heard live yet.

## 7 December 2026 — releasing 0.6.12-beta

Testing the bear jokes properly takes several druids, so I decided to release and chance it. There was no live check first. The annotated tag is `v0.6.12-beta`, and the public notes are the player section of the changelog. Claude Code (Claude Opus 5.5) prepared the tag, the GitHub release, and the install archive. CurseForge still has to finish processing the tag before the download can be checked.
