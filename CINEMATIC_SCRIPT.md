# Cinematic script

Eighteen scenes. In-engine, `AnimationPlayer` on a `Camera3D`. All can be skipped after one second (hold). None over 90 s except the opening and the endings.
Control comes back with the camera already behind Elias. Letterboxing is two gold rules that draw in from the sides.
**No face, ever.** Lines are as spoken and as subtitled.

## 1. Opening: "Good hour" (95 s)
1. Black. Ticking. A gold line is ruled across ivory paper; another; they become the tower. *The past, drawn as we watch.*
2. Morning streets. Masks nod to masks. "Good hour." "Good hour." A child's chalk sun, low on a wall.
3. Blueprints slide over one another. Two signatures, one blue, one green. The blue one is smudged.
4. Hands (his) put a gear into the Core. It fits. Cut on the click.
5. Night. The tower lit. SERAPHINE (off): "You said you would wait for me."
6. ELIAS (off): "I've been waiting for a year."
7. The great hand moves *backwards*. Every line on the page lifts off it. Someone runs up a stair, green coat. A brake goes in.
8. Silence. 11:52. The sheet tears, and through the tear is the present: indigo, hanging stones.
9. A dark room. A hand with leather fingers opens. Forty marks on the wall, and the hand, not knowing why, touches the space after them.
   *Play begins as he sits up.*

## 2. The Core (20 s, Ch1 chamber)
It lies in a cradle shaped for it. He reaches; the harness closes round him by itself, gently, like something that has done it before.
ELIAS: "You know me. That makes one of us."

## 3. The first shift (18 s, Ch1)
No cut. The camera stays behind him while the ring of gold goes out over the square, and the colour comes back into a city. Birds.
People at the far side of the bridge. By the time he raises a hand they have gone in. ELIAS: "...Oh."

## 4. The first sighting (6 s, Ch1, in play)
The camera eases, it is not taken. Across the roofs, one chimney too many. A beam crosses the view. One fewer. Nothing is said.

## 5. Quill (40 s, Ch1 workshop)
He mends a winch that is not there. QUILL: "Hold the lamp, would you." Elias holds it. Twice he taps the brass.
QUILL: "You've his hands." ELIAS: "Whose?" QUILL: "Good hour. Hold the lamp, would you."

## 6. Boss: the Sentinel (11 s)
He walks along a buttress, hand on the stone. It is warm. It straightens.

## 7. The tower lights (45 s, Ch1 heart)
The trains take up one after another from below; the beat reaches the street lamps, then the far districts, one window at a time. He laughs, once. Every clock strikes together, then stops, at 11:52.

## 8. Her warning (40 s, Ch1 heart)
Gold line in the air, one second late. Cuffs folded. SERAPHINE: "If it's running, you've started it. Of course you have."
"Leave the centre alone. Elias. Please." He looks behind him for who she means. The viaduct comes down.

## 9. The signature (50 s, Ch2 Sanctum)
The Keeper reads in the voice of a clerk: "By order. Begin at eleven. Signed." It turns the page so that he can see.
ELIAS: "That's a good signature." Then: "That's mine."

## 10. Her last recording (75 s, Ch3 facility)
The stair from the opening, from her side. She is running *towards* it. SERAPHINE: "I had eight minutes. I've kept them."
"There's an old man in the walls. He cuts my letters up. Don't listen to him. Don't hate him."
She takes off her mask; we are behind her, and she is looking at something small in her hand. Cut.

## 11. The Architect at the desk (30 s + optional talk, Ch4)
He pours two cups. ARCHITECT: "Good hour. You are earlier than usual. Sit, if you like. You sometimes do."

## 12. The mask (55 s, Ch4)
The blow lands along the old crack. Half the gilding falls; white enamel; the same numerals. Two dials, one hand between them.
ARCHITECT: "Well. Now you know how tired we get." He goes down into the dark of the shaft as if it had stairs.

## 13. What the hole remembers (70 s, Ch5, in the player's hand)
*Hold* to take the offered hand. The black coat is drawn on paper; the paper is a child's; the drawing says, in chalk, **PAPA AT WORK**.
The bridge at dusk, empty. A covered bowl on the near side. We hear the winch. We do not see. Small boots, side by side.
SERAPHINE (off): "Imogen. Her name was Imogen." It is the first time the music is allowed a melody.

## 14. Two men and a machine (in play, Ch5)
They build it from either side and hand each other the right parts without asking. ARCHITECT: "I never told one of you her name." ELIAS: "I know. I'd not have either."
(If they talked in chapter 4 he says it first.)

## 15. Ending: The Loop (70 s)
The Core goes into its cradle. Tick. The Architect folds his coat over a chair and is not in it. Eight minutes run down on every clock we have mended.
Shot nine of the opening, exactly. Forty-**one** marks. A hand touches the space after them. Credits over ticking.

## 16. Ending: The Sacrifice (150 s)
The Escapement goes through the Core. No explosion: the gold goes out of the lines. Echoes one by one, each as the player left them. Her minute starts.
SERAPHINE: "Eight minutes. What shall we do?" ELIAS: "Tell me something I don't know." We see them sit on the steps and do not hear it.
Boots by the winch. Dawn in full colour and *no lines at all*: for the first time the world is painted, not drawn. Credits in silence, then one bird.

## 17. Ending: The Beginning (120 s)
Dusk at the winch. His hand, with the gear. He puts it back. He turns away before the footsteps come. Running, a bowl, a voice humming. She is across. That is all.
The square years later; a stranger in a blue hood in the crowd. A man with Elias's hands passes, carrying a girl's satchel, and says "Good hour."
The tower clock ticks once the wrong way. Cut. Credits over street sounds.

## 18. Ending: The Paradox (200 s)
He holds out the Core. The Architect has never been offered anything. ARCHITECT: "What do I do?" ELIAS: "Hold that end."
Every region at once, overlapping like sheets on a light-table; none erased. In each, somebody says the name, in passing, as you would of anyone. The Hollow Man kneels.
Elias lifts the coat and it weighs nothing. Seraphine opens a door from the inside. "You're late." "Yes."
The tower strikes twelve. One last look at it: a door, half-way up, that was not there. Inside, a light goes on. Credits with the whole theme.

## Smaller moments (in play, no camera)
Ch2 palace: the reflection. Ch3: the Ferryman, "no fare". Ch4: the coats, the fortieth still warm. Ch5: the Threshold opens in the first room.

## Production
| | |
|---|---|
| Script data | `resources/dialogue/*.tres`: speaker, line, hold, condition |
| Player | `CinematicPlayer`: plays, skips, returns control, sets facts so that skipping never loses anything |
| Proof | each scene is filmed start to end by a test, and its skip is tested at 1 s, half-way and the end |
