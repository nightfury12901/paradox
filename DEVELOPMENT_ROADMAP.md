# Roadmap

Phases are the brief's, A to O. They are for our own order; nobody is asked between them. What is *done* is recorded only in `PROGRESS.md`.
Order of work inside a phase: make it playable in grey → test → model → sound → test again → commit.

| Phase | Contents | Finished when |
|---|---|---|
| **A Audit and foundation** | documents, asset audit, own art direction, `assets/private/` rule, Android export proven with the present square | an APK of the square runs on a phone |
| **B Player** | jump, ledge, ladder, crouch, sprint, dodge; AnimationTree; lock-on camera; touch controls; settings and remapping | movement course passed by a bot at 30 and 120 fps, and by touch |
| **C Time** | freeze, accelerate, third era, rewinding groups and enemies, second echo; `SaveManager` | each ability's rule test; save in mid-puzzle and return |
| **J₁ Combat core** | `CombatManager`, moves, Escapement form 1, tension, numerals, Watchman, Mites, Sentinel | set-pieces 1 and 2 won by the 220 ms bot |
| **D Clockwork City** | all of region 1, Quill, Seraphine's recording, sightings 1–3, boss 1, quests, journal, sound | chapter 1 from New Game to the viaduct with no help |
| **E Forgotten City** | region 2, lens, phase key, boss 2 | chapter 2 likewise |
| **F Drowned District** | region 3, water, stealth, grapple, boss 3, first chase | likewise |
| **G Last Tomorrow** | region 4, future era, beacon, the hunt, boss 4 | likewise |
| **H Fractured Core** | region 5, gravity, bosses 5 and final | likewise |
| **I, J, K** | complete rosters, gadget improvements, all scenes, four endings | each ending reached from one save |
| **L** | interface, journal art, accessibility, sound pass | |
| **M** | LOD, merging, quality levels, real-device measurement | targets in `MOBILE_DESIGN.md` met on a phone |
| **N** | New Game to each ending by bot and by hand; fixes | testing report |
| **O** | handover: report, pictures, builds, one list of questions | |

J₁ is moved ahead of D because chapter 1's fights need it.

## Honest size
This is an 11–14 hour game with 25 enemies, 6 bosses, 40 numbered puzzles and 39 places. The square that exists is about one of those places. Each region is many working
sessions. If something must give, this is the order in which it is cut, and each cut is written here: optional quests → size of places → enemy
*variants* of behaviour → never: the four endings, the Hollow Man's rules, the story order.

## Next
Done 1 January 2027: casting motion and the Escapement, the Watchman, jump, ledge, freeze, saving, the chamber, the tower, the Ambush at the Lamps with the Mites.
1. The Clockmaker's Workshop, with The Cupboard: a thing moved in the past and used in the present (`PUZZLE_DESIGN.md`, "The heart of it").
2. Quill, and talking to people.
3. Replace the half-timbered houses.

## Commits
At least fifty over the game, one finished piece each, at their real times. Not pushed until the owner says.
