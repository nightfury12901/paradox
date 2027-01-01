"""The trailers, shot by shot: (take, starts at, seconds on screen, words, speed, {card options}).
Words say only what is in the game today."""
TITLE = ('PLATE', ['PARADOX'], 2.5, {'size': 210, 'small': 'IN DEVELOPMENT'})

# Where the words stand, so that they never cover him.
TOP, MID, LOW = {'y': 330}, {'y': 620}, {'y': 1370}


def w(*lines): return list(lines)


EDITS = {
    # One: what the game is, in half a minute
    '01_paradox_main_trailer': [
        ('wake', 4.0, 1.5), ('mask', 5.5, 2.0, w('EVERYONE HERE', 'WEARS A CLOCK.')), ('mask', 7.5, 1.5, w('*HIS HAS STOPPED.')), ('face', 5.5, 3.0, w('ONE TOWN.', '*TWO TIMES.')),
        ('cupboard', 5.0, 2.0, w('CHANGE THE PAST.'), TOP), ('cupboard', 8.5, 3.0, w('*CLIMB THE PRESENT.'), TOP), ('play1', 30.5, 2.0, w('REWIND.'), TOP),
        ('play5', 36.5, 2.0, w('FREEZE.'), TOP), ('echo', 8.3, 2.5, w('BE TWO OF YOU.'), MID), ('lamps', 4.5, 1.5), ('ambush1', 10.3, 1.5), ('hour', 4.8, 2.0), ('crowdwide', 12.0, 1.5),
        ('mites', 8.9, 1.5), ('duel1', 9.0, 1.5), ('dial', 5.0, 2.0), TITLE],
    # Two: the one button
    '02_one_button_two_times': [
        ('tower', 5.5, 2.0, w('ONE TOWN.')), ('tower', 7.5, 3.0, w('*TWO TIMES.')), ('face', 5.5, 3.0), ('shop', 6.5, 2.5, w('ONE BUTTON', '*BETWEEN THEM.')),
        ('tower', 15.0, 3.0), ('inside', 7.5, 3.0), ('play2', 24.0, 2.5, w('WHAT YOU DO THEN', '*IS STILL THERE NOW.')), TITLE],
    # Three: the puzzle that is the heart of it
    '03_move_it_in_the_past': [
        ('shop', 6.0, 3.5, w('THERE WAS A STAIR.', '*ONCE.')), ('cupboard', 4.4, 4.0, w('SO GO BACK.', '*MOVE THE CUPBOARD.'), TOP), ('cupboard', 8.4, 2.5, w('COME HOME.'), TOP),
        ('cupboard', 10.8, 1.5, w('*CLIMB IT.'), LOW), ('play7', 54.5, 3.0, w('MOVE IT THEN.', '*USE IT NOW.'), TOP), TITLE],
    # Four: two of him
    '04_two_of_you': [
        ('play3', 29.3, 2.0, w('TWO PLATES.', 'ONE MAN.'), TOP), ('echo', 4.5, 2.5, w('RECORD YOURSELF.'), MID), ('echo', 7.0, 1.0), ('echo', 8.0, 3.5, w('*NOW THERE ARE', '*TWO OF YOU.'), MID),
        ('gatewide', 27.8, 2.5, w('ENOUGH FOR THE GATE.')), ('duel5', 6.5, 2.5, w('IT WORKS', 'IN A FIGHT, TOO.'), LOW), TITLE],
    # Five: the ambush
    '05_the_ambush': [
        ('dial', 4.5, 2.0, w('YOU START', 'THE CLOCK.'), TOP), ('lamps', 4.3, 3.0, w('*SOMETHING HEARS IT.')), ('ambush1', 8.5, 2.0), ('ambush1', 10.5, 2.0), ('mites', 4.5, 2.0, w('MIND THE DRAINS.')),
        ('mites', 7.5, 2.5), ('crowdwide', 11.5, 2.5), ('lamps', 10.5, 2.0, w('DROP A LAMP', 'ON THEM.'), LOW), ('ambush1', 26.0, 2.5), ('ambush1', 33.0, 2.0), TITLE],
    # Six: a mage, not a swordsman
    '06_fight_with_hours': [
        ('mask', 5.0, 2.0, w('NO SWORD.')), ('hour', 4.8, 2.5, w('*A CLOCK HAND', '*THAT OBEYS HIM.'), TOP), ('duel5', 9.5, 2.0), ('duel5', 11.5, 2.0, w('GIVE THEIR BLOW', '*BACK TO THEM.'), LOW),
        ('ambush1', 11.0, 2.0, None, .5), ('play5', 10.0, 2.5), ('crowdwide', 11.5, 2.5), ('mites', 8.7, 2.0), ('duel1', 8.5, 2.5), ('hour', 6.7, 2.0), TITLE],
    # Seven: the tower
    '07_climb_the_clock': [
        ('tower', 4.0, 2.5, w('THE CLOCK STOPPED.')), ('inside', 4.0, 3.0, w('CLIMB IT.'), TOP), ('play5', 36.0, 3.0, w('FREEZE THE', '*PENDULUM.'), TOP), ('play5', 39.0, 2.0),
        ('play6', 26.5, 2.5, w('CLIMB THE WRECK', 'OF THE LIFT.'), TOP), ('play6', 42.0, 2.5, w('*WIND IT AGAIN.'), LOW), ('dial', 5.0, 2.5), TITLE],
    # Eight: the mystery
    '08_who_took_the_gear': [
        ('wake', 4.0, 2.5, w('HE WAKES', 'IN A LOCKED ROOM.')), ('wake', 15.2, 2.5, w('SOMEBODY LEFT HIM', '*THIS.'), LOW), ('mask', 5.0, 3.0), ('tower', 4.0, 2.5, w('A CLOCK WITH A GEAR', 'MISSING.')),
        ('ambush1', 42.5, 2.5, w('ONE WINDOW, LIT.')), ('shop', 8.5, 2.5), ('play7', 57.0, 3.0, w('*WHO TOOK IT?'), TOP), TITLE],
    # Nine: seven seconds, no words
    '09_seven_seconds': [('face', 5.0, 7.0)],
}
CLIPS = {
    'clip_mask': ('mask', 4.0, 5.0), 'clip_tower_shift': ('tower', 6.0, 6.0), 'clip_workshop_shift': ('shop', 4.5, 7.0), 'clip_push_the_cupboard': ('cupboard', 4.4, 8.0),
    'clip_echo': ('echo', 4.5, 7.0), 'clip_great_hand': ('hour', 4.8, 4.0), 'clip_lamp_falls': ('lamps', 9.6, 3.5), 'clip_lamps_go_out': ('lamps', 4.2, 5.0),
    'clip_mites': ('mites', 7.0, 4.0), 'clip_ambush': ('ambush1', 9.0, 7.5), 'clip_duel': ('duel1', 6.5, 4.5), 'clip_freeze_pendulum': ('play5', 35.5, 6.0),
    'clip_rewind_gear': ('play1', 30.0, 5.0), 'clip_clock_face': ('dial', 4.2, 6.5),
}
EDITS.update({k: [v] for k, v in CLIPS.items()})
