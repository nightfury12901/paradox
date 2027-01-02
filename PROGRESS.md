# Progress

Last updated 2 January 2027, version 0.9.0. **Complete** here means: works in the game *and* a test has shown it.

## In one line
The story can be played from the Awakening Chamber to any of four endings: the Clockwork City, the Foundry, the Forgotten City, the Drowned District, the Hour to Come and the Fractured Core. There is a Windows copy.

## Complete and tested
| Feature | Proof |
|---|---|
| City chapter: chamber, square, tower, workshop, seven puzzles, the Ambush | `tests/run_playthrough.sh`, seven parts, 87 checks |
| Quill, five regions, their puzzles, doors and talks | `tests/run_regions.sh`, 92 checks (bosses are worn down by the test there) |
| Four keepers in three phases: Clockwork Sentinel, the Keeper, Deepwater Warden, the Architect | `tests/run_bosses.sh SEED LEVEL`: a bot with a 240 ms reaction wins in 55 to 84 s, Balanced and Hard |
| Ordinary enemies of every region | `tests/mobs_test.tscn -- --place=foundry` |
| Endings: Loop, Sacrifice, Beginning, Paradox | Beginning through the real controls; the others started by the test and played to their title |
| Five clock hands: minute, ember, ink, tide, storm | combat part 7, 17 checks |
| Hints that come by themselves and get plainer | hints test, 37 checks |
| Sound and music, levels for both on the pause page | `tests/sound_test.tscn` finds every file and each place's tune. Nobody has judged it by ear |
| Time powers, saving, menu, movement, moved things | abilities 25, timeline 11, movement 21, save 17, menu 9, moved 20 |
| Speed, laptop RTX 4050, 1080p | 406 to 515 frames a second in six places (`tests/speed_test.tscn`) |
| Windows copy | `tools/export_windows.sh`, then `tools/try_exe.py`: starts, new game, walks, takes the Core, saves, quits |

## Not proved
- Only bots have played the new regions. Whether the puzzles are clear and the fights feel good is for a person to say.
- The Loop, Sacrifice and Paradox endings were not chosen at the Heart by the bot, only started.
- Of the exported copy only the first minute has been played. Gamepad not tested. No phone build.

## Left out on purpose
Six regions became four and a finale. No Accelerate power, future era switch, gadgets or ladders.
The hours Elias gathers are on the clock hands; there is no other upgrading.
