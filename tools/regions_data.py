"""What stands where in the five regions, and every word said in them."""


def build(G):
    globals().update(G)
    foundry(); forgotten(); drowned(); morrow(); core()
    B.write_help()


def prop(name, parent, model, tr, lit=None):
    n = B.q.node(name, parent, inst=P_ % model, transform=tr)
    return n


def memory(h, n, x, y, z, text):
    s = h.s
    e = era('Memory%d' % n, PRESENT, tr=T(x, y, z))
    a = s.node('Watch', e, 'Area3D', paths=('model',), transform=T(0, 1.15, 0), script=SC(s, 'interaction/memory'), model='NodePath("Model")', prompt='"LISTEN TO THE WATCH"', says='"%s"' % text, sets_fact='&"mem_%d"' % n, unless_fact='&"mem_%d"' % n)
    s.node('Shape', a, 'CollisionShape3D', shape=B.ball)
    s.node('Model', a, inst=P_ % 'memory', transform=T(s=1.3))
    light('Light', a, T(), '1, 0.8, 0.45', .9, 2.6)


def wheel(name, parent, x, y, z, turn, rust=False):
    return prop(name, parent, 'hand_wheel_rust' if rust else 'hand_wheel', T(x, y, z, turn))


def crossing(h, name, tr, size, fact, says=''):
    s = h.s
    n = s.node(name, '.', 'Area3D', transform=tr, script=SC(s, 'puzzles/crossing'), fact='&"%s"' % fact, says='"%s"' % says)
    s.node('Shape', n, 'CollisionShape3D', shape=s.subres('BoxShape3D', size='Vector3(%s)' % size))


POWERS = 'Array[StringName]([&"rewind", &"timeline_shift", &"freeze", &"temporal_echo"])'


# =================================================================== one: the foundry
def foundry():
    h = Here('Foundry', 'foundry', 'THE FOUNDRY', 'foundry', 0, fall=-3.0, ambient=1.3, music='foundry',
             chapter='"THE FOUNDRY"', chapter_under='"WHERE THE HOURS WERE CAST"', entered_fact='&"foundry_entered"', abilities=POWERS,
             arrival_line='"STILL HOT. THREE HUNDRED YEARS, AND NOBODY TOLD IT TO STOP."', arrival_look='Vector3(0, 0, 3)',
             lines=words({'runner_set': 'NOW IT HAS SOMEWHERE TO GO.', 'iron_poured': 'POURED. IT WILL WANT A FEW HUNDRED YEARS TO COOL.', 'hammer_passed': 'SOMEONE OUGHT TO TELL IT THE SHIFT IS OVER.'}),
             looks_at=spots({'iron_poured': (0, 0, 3), 'runner_set': (0, -.3, 7)}))
    h.file = 'foundry'
    h.spawn('start', 0, .05, 25); h.spawn('court', 0, .05, -38.5); h.spawn('way', 0, .05, -4.5)
    pair('Works', E_ % 'foundry_%s', T())
    for z in (20, 8, -8, -18, -27):
        light('Fire%d' % (z + 30), '.', T(-5.5 if z % 4 else 5.5, 3, z), '1, 0.44, 0.14', 2.2, 11)
    light('River', '.', T(0, -1.2, 3), '1, 0.40, 0.10', 4.0, 15)
    for i, (x, z) in enumerate(((-9, -46), (9, -60), (9, -46), (-9, -60))):
        light('Court%d' % i, '.', T(x, 4, z), '1, 0.55, 0.22', 2.4, 13)
    # ---- iron, poured once
    n = era('Then', PAST)
    l = B.q.node('Crane', n, 'Node3D', transform=T(-4.6, 2.0, 11.0)); prop('Ladle', l, 'ladle', T())
    light('Glow', l, T(0, 2.6, 0), '1, 0.6, 0.2', 3.0, 7)
    wheel('Runner', n, 4.6, 0, 9.6, 20); wheel('Tip', n, -2.2, 0, 11.6, -10)
    use('SetRunner', n, T(4.6, 1.1, 10.0), prompt='TURN THE RUNNER TO THE BRIDGE MOULD', sets_fact='runner_set', unless_fact='runner_set', animation='pull', acts_at=.9)
    use('Pour', n, T(-2.2, 1.1, 12.0), prompt='TIP THE LADLE', needs_fact='runner_set', sets_fact='iron_poured', unless_fact='iron_poured', animation='pull', acts_at=.9, refusal='IT WOULD RUN STRAIGHT INTO THE PIT. THE OTHER WHEEL TURNS THE RUNNER.')
    use('Mould', n, T(0, .6, 8.6), prompt='LOOK AT THE MOULD', unless_fact='iron_poured', says="A MOULD FOR A BRIDGE, ALL READY. 'POUR TUESDAY.' THEY NEVER HAD A TUESDAY.")
    use('FireDoor', n, T(0, 1.2, -2.0), prompt='TRY THE FIRE DOOR', says='SHUT. THEY WERE CAREFUL PEOPLE, UP TO A POINT.')
    p = era('Running', PAST, needs='iron_poured'); prop('Iron', p, 'iron_running', T(0, -.32, 3)); light('Hot', p, T(0, 1.4, 3), '1, 0.5, 0.15', 5, 12)
    n = era('Now', PRESENT)
    wheel('Runner', n, 4.6, 0, 9.6, 34, True); wheel('Tip', n, -2.2, 0, 11.6, 24, True)
    prop('Fallen', n, 'ladle_fallen', T(-5.2, 0, 12.0, 35))
    use('Rusted', n, T(-2.2, 1.1, 12.0), prompt='TRY THE WHEEL', says='RUSTED INTO ONE PIECE. AND THE LADLE IS ON THE FLOOR, EMPTY.')
    use('Trough', era('NoBridge', PRESENT, unless='iron_poured'), T(0, .6, 8.6), prompt='LOOK ACROSS', says='THERE WAS A MOULD FOR A BRIDGE HERE. ONLY THE HOOKS ARE LEFT. IT WAS NEVER POURED.')
    prop('Bridge', era('IronBridge', PRESENT, needs='iron_poured'), 'iron_bridge', T(0, .0, 3))
    crossing(h, 'Crossed', T(0, 1, -5), '8, 2.4, 2', 'iron_crossed', 'IT RINGS WHEN I WALK ON IT. IT IS STILL IN TUNE.')
    # ---- who keeps it
    f = era('Keepers', PRESENT)
    h.enemy('Watch0', f, 'watchman', T(-3.5, .02, -13, 200), 'foundry_1'); h.enemy('Watch1', f, 'watchman', T(3.5, .02, -18, 170), 'foundry_2')
    for i, (x, z) in enumerate(((-5, -19), (0, -22), (5, -24))):
        h.enemy('Mite%d' % i, f, 'mite', T(x, .02, z, 180), 'foundry_m%d' % i)
    # ---- the hammer over the only way through
    s = h.s
    hm = s.node('Hammer', '.', 'Node3D', paths=('head',), transform=T(0, 0, -33.4), script=SC(s, 'puzzles/hammer'), head='NodePath("Head")', blow=s.res('res://resources/moves/hammer_blow.tres', 'Resource'), half='Vector2(1.7, 1.1)')
    b = s.node('Head', hm, 'AnimatableBody3D', collision_layer=1, collision_mask=0); s.node('Model', b, inst=P_ % 'hammer_head'); s.node('Shape', b, 'CollisionShape3D', transform=T(0, 1.0, 0), shape=s.subres('BoxShape3D', size='Vector3(3.3, 1.8, 1.7)'))
    light('HammerLight', '.', T(0, 2.4, -31.2), '1, 0.6, 0.25', 1.8, 6)
    crossing(h, 'Passed', T(0, 1, -36.6), '3.4, 2.4, 1.2', 'hammer_passed')
    h.clock('Clock0', T(5.6, 0, 22, -60)); h.clock('Clock1', T(-6.2, 0, -27.4, 40))
    memory(h, 1, 6.6, 0, -6.2, "A WOMAN LAUGHING. 'YOU'LL BURN YOUR SUPPER, ELIAS.' THEN THE SPRING RUNS OUT.")
    # ---- the sentinel
    c = era('Court', PRESENT, tr=T(0, 0, -53))
    h.arena(c, 'sentinel', T(0, 0, -6, 180), 'sentinel_fallen', T(0, 1, 9), '9, 3, 2', [(T(0, 0, 15.6), 5), (T(0, 0, -16.2), 4)], T(0, .05, 12.5),
            'IT HAS BEEN STANDING AT ATTENTION SINCE THE STOP.', "THE HAND IT KEPT IS STILL WARM. IT WAS GUARDING THAT, NOT THE DOOR.", 'hand_ember')
    h.door('ToCity', era('Out', PRESENT), T(0, 1.1, -74.4), 'forgotten', 'start', prompt='TAKE THE STAIR UP', needs_fact='sentinel_fallen', refusal='NOT WITH THAT BEHIND ME.')
    use('Shut', era('OutThen', PAST), T(0, 1.1, -74.4), prompt='TRY THE STAIR', says='BOLTED FROM ABOVE. THE CAPITAL DID NOT CARE FOR SMOKE.')
    h.door('Back', era('BackNow', PRESENT), T(0, 1.1, 27), 'workshop', 'door', prompt='CLIMB BACK TO THE WORKSHOP')
    B.puzzle('cold_iron', 'COLD IRON', ['runner_set', 'iron_poured', 'iron_crossed'], ['THE BRIDGE WAS NEVER POURED. IT COULD HAVE BEEN', 'THE RUNNER IS SET. NOW THE LADLE', 'COME BACK WHEN IT HAS COOLED'], 'cold_iron_done', after='foundry_entered')
    B.puzzle('hammer', 'THE HAMMER', ['hammer_passed'], ['THE HAMMER STANDS OVER THE ONLY WAY. HOLD IT UP'], 'hammer_done', after='cold_iron_done')
    B.puzzle('sentinel', 'THE SENTINEL', ['sentinel_fallen', 'forgotten_entered'], ['SOMETHING IS STANDING IN THE COURT', 'TAKE THE STAIR, BEYOND THE COURT'], 'sentinel_done', after='hammer_done')
    h.save('cold_iron', 'hammer', 'sentinel')


# =================================================================== two: the forgotten city
def forgotten():
    Y = 4.6
    h = Here('Forgotten', 'forgotten', 'THE FORGOTTEN CITY', 'forgotten', 1, fall=-8.0, ambient=1.0, music='forgotten',
             chapter='"MEMORIES OF STONE"', chapter_under='"THE FORGOTTEN CITY"', entered_fact='&"forgotten_entered"', abilities=POWERS,
             arrival_line='"A CITY THAT WROTE EVERYTHING DOWN. THEN IT STARTED CROSSING THINGS OUT."', arrival_look='Vector3(0, 8, -30)',
             lines=words({'seed_planted': 'THERE. SOMEBODY WATER THAT.', 'gallery_reached': 'THREE HUNDRED YEARS OF GROWING, AND I WAITED FOUR SECONDS.', 'reading_gate': 'TWO PEOPLE TO OPEN A DOOR. THEY DID NOT TRUST ONE.'}),
             looks_at=spots({'reading_gate': (0, 7, -44)}))
    h.file = 'forgotten'
    h.spawn('start', 0, .05, 43); h.spawn('court', 0, .05, 1.5); h.spawn('gallery', 0, Y + .05, -27.5)
    pair('City', E_ % 'forgotten_%s', T())
    n = era('LampsPast', PAST)
    for i, (x, y, z) in enumerate(((-4.5, 3, 20), (4.5, 3, 10), (-10, 3, -6), (10, 3, -14), (-5, Y + 3, -32), (5, Y + 3, -39), (0, Y + 4, -60))):
        light('Lamp%d' % i, n, T(x, y, z), '1, 0.66, 0.42', 2.6, 10)
    # ---- the archivist, who is the only one left who does not cross things out
    h.person('Archivist', era('ArchivistNow', PRESENT), 'res://assets/enemies/archivist.glb', 'Archivist', T(4.2, 0, 1.2, 60), [
        'THE ARCHIVIST|QUIETLY, PLEASE. THEY COME WHEN THEY HEAR A FACT.',
        'ELIAS|WHO DOES?',
        'THE ARCHIVIST|THE REDACTORS. FIRST WE CORRECTED BRIDGES. THEN TREATIES. THEN A KING.',
        'ELIAS|WHICH KING?',
        'THE ARCHIVIST|QUITE.',
        'THE ARCHIVIST|THE KEEPER IS UPSTAIRS, WITH EVERYTHING WE HAVE LEFT. THERE IS NO STAIR.',
        'ELIAS|THERE IS A PLANTER.',
        'THE ARCHIVIST|IT HAS BEEN EMPTY SINCE THE STOP. I HAVE THE SEED. NOBODY ASKED.'],
        again=['THE ARCHIVIST|THE SEED IS ON THE DESK BEHIND ME. I HAVE WRITTEN DOWN THAT YOU ASKED.'],
        other=['THE ARCHIVIST|SHE LET YOU READ IT. I AM SORRY. I FILED IT MYSELF.', 'ELIAS|YOU MIGHT HAVE SAID.', 'THE ARCHIVIST|YOU WOULD HAVE ASKED ME TO CROSS IT OUT.'], other_after='keeper_fallen',
        sets_fact='archivist_met')
    # ---- the seed
    prop('Desk', '.', 'lectern', T(6.6, 0, .2, -50))
    sd = era('Seed', PRESENT, unless='seed_planted', tr=T(6.5, 1.22, .2)); prop('Model', sd, 'sapling', T(s=.55))
    use('Take', sd, T(0, 0, .1), prompt='TAKE THE SEEDLING', gives_item='seed', says='PAPERBARK. THE LEAVES COME OUT WITH WRITING ON, IF YOU BELIEVE IN THAT.')
    n = era('EarthPast', PAST)
    use('Plant', n, T(0, .9, -16.2), prompt='PLANT THE SEEDLING', needs_item='seed', uses_up_item='true', sets_fact='seed_planted', unless_fact='seed_planted', refusal='GOOD EARTH, JUST WATERED. NOTHING PLANTED YET.')
    use('Shut', n, T(0, 1.2, -23.3), prompt='TRY THE DOORS', says="'CLOSED BY ORDER, WHILE THE KING IS CORRECTED.'")
    prop('Young', era('Planted', PAST, needs='seed_planted', tr=T(0, .6, -17.6)), 'sapling', T())
    use('Dust', era('EarthNow', PRESENT, unless='seed_planted'), T(0, .9, -16.2), prompt='LOOK AT THE PLANTER', says='DUST. ANYTHING PUT IN HERE NOW WOULD ONLY GET DUSTY.')
    prop('Tree', era('Grown', PRESENT, needs='seed_planted', tr=T(0, 0, -17.6)), 'page_tree', T())
    crossing(h, 'Up', T(0, Y + 1, -26), '17, 2.4, 2', 'gallery_reached')
    # ---- two people to open a door
    s = h.s
    box = s.subres('BoxShape3D', size='Vector3(1.3, 1.2, 1.3)')
    for nm, sx in (('PlateWest', -1), ('PlateEast', 1)):
        pl = s.node(nm, '.', 'Area3D', paths=('top', 'lamp'), transform=T(sx * 5.6, Y, -37), script=SC(s, 'puzzles/pressure_plate'), top='NodePath("Model/Top")', lamp='NodePath("Lamp/Lamp")')
        s.node('Model', pl, inst=P_ % 'pressure_plate'); s.node('Shape', pl, 'CollisionShape3D', transform=T(0, .7, 0), shape=box)
        s.node('Lamp', pl, inst=P_ % 'gate_lamp', transform=T(-sx * 5.6 + sx * 3.2, 3.4, -6.9))
    gt = era('GatePresent', PRESENT, tr=T(0, Y, -44.9))
    gg = s.node('Gate', gt, 'Node3D', paths=('plates', 'temporal'), script=SC(s, 'puzzles/twin_gate'), plates='[NodePath("../../PlateWest"), NodePath("../../PlateEast")]', temporal='NodePath("..")', fact='&"reading_gate"', seen_fact='&"reading_seen"', lift=5.0)
    s.node('Model', gg, inst=P_ % 'tower_gate')
    # ---- the redactors
    f = era('Redactors', PRESENT)
    for i, (x, y, z) in enumerate(((-2.5, 0, 16), (2.6, 0, 9), (-4, Y, -31), (4, Y, -34))):
        h.enemy('Redactor%d' % i, f, 'archivist', T(x, y + .02, z, 180), 'redactor_%d' % i)
    for i, (x, z) in enumerate(((-9, -9), (9, -11))):
        h.enemy('Mite%d' % i, f, 'mite', T(x, .02, z, 180), 'forgotten_m%d' % i)
    h.clock('Clock0', T(-6.6, 0, 40, 60)); h.clock('Clock1', T(-7.2, Y, -29, 60))
    memory(h, 2, 7.4, 0, 30, "CHILDREN COUNTING IN A COURTYARD. ONE OF THEM ALWAYS SKIPS SEVEN.")
    memory(h, 3, -11.4, 0, -21.5, "'HE WAS A GOOD KING.' 'WHO WAS?' A LONG QUIET. 'I DON'T KNOW WHY I SAID THAT.'")
    use('Statement', era('Order', PRESENT, tr=T(-7.6, Y, -41.6)), T(0, 1.1, .4), prompt='READ THE PINNED SHEET', says="'I, ANSELM QUILL, BUILT THE WINCH, AND THE FAULT WAS MINE.' IT WAS NOT. HE WAS SHORT ONE GEAR.")
    prop('Pinned', '.', 'lectern', T(-7.6, Y, -42.1, 20))
    # ---- the keeper
    c = era('Room', PRESENT, tr=T(0, Y, -60.5))
    h.arena(c, 'keeper', T(0, 0, -6, 180), 'keeper_fallen', T(0, 1, 9.5), '9, 3, 2', [(T(0, 0, 15.8), 5), (T(0, 0, -16.2), 4)], T(0, .05, 13.2),
            'SHE HAS EVERYONE IN THOSE DRAWERS. THREE ARE MISSING.', "ONE DRAWER IS LEFT OPEN. THE ORDER FOR THE LAST EXPERIMENT. I KNOW THAT SIGNATURE.", 'hand_ink')
    use('Order', era('TheOrder', PRESENT, needs='keeper_fallen', tr=T(0, Y, -66)), T(0, 1.1, .5), prompt='READ THE ORDER', says="'START THE CENTRAL MECHANISM.' SIGNED, E. VEYNE. IT WAS ME. I STARTED IT.", sets_fact='order_read', unless_fact='order_read')
    prop('OrderStand', 'TheOrder', 'lectern', T()); light('OrderLight', 'TheOrder', T(0, 2, .6), '1, 0.8, 0.6', 1.6, 4)
    h.door('ToSea', era('Out', PRESENT), T(0, Y + 1.1, -82.6), 'drowned', 'start', prompt='GO DOWN TO THE BOATS', needs_fact='order_read', refusal='THE OPEN DRAWER FIRST. I HAVE RUN FROM ENOUGH PAPER.')
    h.door('Back', era('BackNow', PRESENT), T(0, 1.1, 44.6), 'foundry', 'court', prompt='GO BACK DOWN TO THE FOUNDRY')
    B.puzzle('paperbark', 'THE PAPERBARK', ['archivist_met', 'seed_planted', 'gallery_reached'], ['SOMEBODY IS STANDING IN THE COURT', 'AN EMPTY PLANTER, UNDER A WALL TOO HIGH TO CLIMB', 'GIVE IT TIME. YOU HAVE PLENTY'], 'paperbark_done', after='forgotten_entered')
    B.puzzle('reading_room', 'THE READING ROOM', ['reading_gate'], ['TWO PLATES, AND ONE OF YOU'], 'reading_done', after='paperbark_done')
    B.puzzle('keeper', 'THE MEMORY KEEPER', ['keeper_fallen', 'order_read', 'drowned_entered'], ['SHE IS WAITING TO READ TO YOU', 'READ WHAT SHE WAS KEEPING', 'THE BOATS ARE BEYOND THE READING ROOM'], 'keeper_done', after='reading_done')
    h.save('paperbark', 'reading_room', 'keeper')


# =================================================================== three: the drowned district
def drowned():
    BED = -3.2
    h = Here('Drowned', 'drowned', 'THE DROWNED DISTRICT', 'drowned', 2, fall=-8.0, ambient=1.0, music='drowned',
             chapter='"DROWNED MEMORIES"', chapter_under='"THE DROWNED DISTRICT"', entered_fact='&"drowned_entered"', abilities=POWERS, water_at=-1.6, dry_after='&"sluice_open"',
             arrival_line='"SHE LIVED HERE. I KNOW THAT THE WAY ONE KNOWS WHICH STAIR CREAKS."', arrival_look='Vector3(0, 12, -80)',
             lines=words({'sluice_open': 'IT RUNS OUT SLOWLY. THEN IT HAS BEEN OUT FOR THREE HUNDRED YEARS.', 'far_quay': 'A DIVING BELL, FOR STANDING ON. SHE WOULD HAVE LAUGHED.'}),
             looks_at=spots({'sluice_open': (0, -2, -4)}))
    h.file = 'drowned'
    h.spawn('start', 0, .05, 44); h.spawn('quay', 0, .05, 22); h.spawn('far', 0, .05, -19)
    pair('District', E_ % 'drowned_%s', T()); pair('Sea', E_ % 'sea_%s', T())
    for nm, f in (('past', PAST), ('present', PRESENT)):
        B.q.node('Water', era('Basin' + nm.capitalize(), f, unless='sluice_open'), inst=E_ % ('basin_' + nm))
    n = era('LampsNow', PRESENT)
    for i, (x, y, z) in enumerate(((-2.6, 2.4, 36), (9, 3, 20), (-9, 3, 15), (0, 1.0, -2), (-8, 2.4, -26), (8, 3, -30), (-10, 4, -48), (10, 4, -60))):
        light('Lamp%d' % i, n, T(x, y, z), '0.45, 1, 0.82', 2.2, 10)
    # ---- the ferryman
    h.person('Ferryman', '.', 'res://assets/characters/ferryman.glb', 'Ferryman', T(1.9, 0, 38.5, 60), [
        'THE FERRYMAN|MIND THE STEP. YOU ALWAYS MISS IT.',
        'ELIAS|WHAT DO I OWE YOU?',
        'THE FERRYMAN|NOTHING. YOU GAVE IT LAST TIME.',
        'ELIAS|THERE WAS A LAST TIME?',
        'THE FERRYMAN|THE DOCTOR IS ON THE FAR QUAY. WHAT IS LEFT OF HER EVENING.',
        'THE FERRYMAN|THE BASIN IS IN YOUR WAY. IT HAD A SLUICE, WHEN IT HAD A HARBOUR MASTER.'],
        again=['THE FERRYMAN|TIDE IS AT EIGHT MINUTES TO. IT USUALLY IS.'],
        other=['THE FERRYMAN|SHE WAITED FOR YOU, YOU KNOW. I TOOK HER THE MESSAGE EVERY NIGHT.', 'ELIAS|WHAT MESSAGE?', 'THE FERRYMAN|THAT YOU WERE WORKING.'], other_after='seraphine_heard', sets_fact='ferryman_met')
    # ---- the sluice
    n = era('QuayThen', PAST); wheel('Wheel', n, 8.2, 0, 14.0, -14)
    use('Open', n, T(8.2, 1.1, 14.4), prompt='OPEN THE SLUICE', sets_fact='sluice_open', unless_fact='sluice_open', animation='pull', acts_at=1.0)
    n = era('QuayNow', PRESENT); wheel('Wheel', n, 8.2, 0, 14.0, 20, True)
    use('Stuck', n, T(8.2, 1.1, 14.4), prompt='TRY THE SLUICE', says='THE SEA HAS HELD THIS WHEEL LONGER THAN ANYBODY. IT IS NOT LETTING GO.')
    # ---- the diving bell
    s = h.s
    s.node('Bell', '.', 'Node3D', paths=('then', 'then_shape', 'now'), script=SC(s, 'puzzles/moved_thing'), id='&"diving_bell"', then='NodePath("Past/Body")', then_shape='NodePath("Past/Body/Shape")', now='NodePath("Present/Aged")')
    n = era('Past', PAST, 'Bell'); b = s.node('Body', n, 'AnimatableBody3D', transform=T(3.5, BED, -7.0), collision_layer=1, collision_mask=0); s.node('Model', b, inst=P_ % 'diving_bell_past')
    s.node('Shape', b, 'CollisionShape3D', transform=T(0, .69, 0), shape=s.subres('BoxShape3D', size='Vector3(1.7, 1.38, 1.5)'))
    for nm, x, z in (('East', .98, 0), ('West', -.98, 0), ('South', 0, .88), ('North', 0, -.88)):
        use('Hold' + nm, b, T(x, 1.0, z), prompt='TAKE HOLD', animation='brace', acts_at=.1)
    n = era('Present', PRESENT, 'Bell'); b = s.node('Aged', n, 'Node3D', transform=T(3.5, BED, -7.0)); s.node('Model', b, inst=P_ % 'diving_bell_present')
    use('Heavy', b, T(0, 1.0, 0), prompt='MOVE THE BELL', says='THE SEABED HAS IT BY THE WHEELS. IT ROLLED, ONCE.')
    crossing(h, 'Far', T(0, 1, -18), '24, 2.4, 2', 'far_quay')
    # ---- divers
    f = era('Divers', PRESENT)
    for i, (x, y, z) in enumerate(((-4.5, BED, -3), (4.5, BED, -11), (5, 0, -33.5))):
        h.enemy('Diver%d' % i, f, 'diver', T(x, y + .02, z, 180), 'diver_%d' % i)
    for i, (x, z) in enumerate(((-3, -33), (0, -35))):
        h.enemy('Mite%d' % i, f, 'mite', T(x, .02, z, 180), 'drowned_m%d' % i)
    # ---- seraphine
    h.person('Seraphine', era('HerEvening', PRESENT), 'res://assets/characters/seraphine.glb', 'Seraphine', T(-8.2, 0, -25.4, -150), [
        'SERAPHINE|IF YOU CAN HEAR THIS, THE MESSAGE GOT THROUGH. HE CHANGES THEM.',
        'ELIAS|WHO DOES?',
        'SERAPHINE|HE CALLS HIMSELF THE ARCHITECT. HE WANTS YOU TO TURN ROUND.',
        'SERAPHINE|I STOPPED THE MACHINE, ELIAS. EIGHT MINUTES SHORT. I AM STILL IN THEM.',
        'SERAPHINE|DO NOT TAKE ALL THE BLAME. YOU NEVER COULD SHARE ANYTHING.',
        'ELIAS|WHAT WERE WE TO EACH OTHER?',
        'SERAPHINE|THERE IS A LETTER ON MY BENCH. I DID NOT SEND IT. NEITHER DID YOU.'],
        again=['SERAPHINE|...EIGHT MINUTES SHORT. I AM STILL IN THEM.'], sets_fact='seraphine_heard', light_only=True, prompt='LISTEN')
    use('Letter', era('Bench', PRESENT), T(-9.9, 1.1, -27.4), prompt='READ THE LETTERS', says="TWO LETTERS, TIED TOGETHER. BOTH BEGIN 'I SHOULD HAVE SAID'. ONE NAME HAS BEEN CUT OUT.")
    h.clock('Clock0', T(-9.6, 0, 18.5, 50)); h.clock('Clock1', T(9.8, 0, -20.5, -60))
    memory(h, 4, -8.6, BED, -12.6, "SOMEBODY HUMMING, BADLY, UNDER WATER. IT IS THE TUNE THE BELL PLAYS.")
    memory(h, 5, 10.4, 0, -35.6, "'IF IT RAINS, TAKE THE SMALL BOOTS. THE RED ONES.' 'THEY PINCH.' 'THEN RUN.'")
    # ---- the warden
    c = era('Pan', PRESENT, tr=T(0, 0, -54))
    h.arena(c, 'warden', T(0, 0, -6, 180), 'warden_fallen', T(0, 1, 10), '9, 3, 2', [(T(0, 0, 16.4), 5), (T(0, 0, -17), 4)], T(0, .05, 14.0),
            'HE WENT DOWN TO FETCH THEM UP. HE HAS NOT STOPPED.', "IT IS ALL RIGHT. THEY ARE ALL UP. YOU CAN PUT THE LAMP DOWN.", 'hand_tide', 'seraphine_heard')
    h.door('ToMorrow', era('Out', PRESENT), T(0, 1.1, -77.4), 'morrow', 'start', prompt='CLIMB TO THE LIGHT', needs_fact='warden_fallen', refusal='NOT WHILE HE IS STILL LOOKING.')
    h.door('Back', era('BackNow', PRESENT), T(-2.0, 1.1, 44.8), 'forgotten', 'gallery', prompt='TAKE THE BOAT BACK')
    B.puzzle('basin', 'THE BASIN', ['sluice_open', 'far_quay'], ['THE STREET IS UNDER THE SEA. IT HAD A SLUICE', 'THE FAR WALL IS TOO HIGH. SOMETHING DOWN HERE HAD WHEELS'], 'basin_done', after='drowned_entered')
    B.puzzle('her_evening', 'HER EVENING', ['seraphine_heard'], ['A LIGHT, IN A GLASS HOUSE ON THE QUAY'], 'evening_done', after='basin_done')
    B.puzzle('warden', 'THE DEEPWATER WARDEN', ['warden_fallen', 'morrow_entered'], ['HE IS STANDING WHERE THE BELLS ARE', 'THE LIGHTHOUSE. CLIMB'], 'warden_done', after='evening_done')
    h.save('basin', 'her_evening', 'warden')


# =================================================================== four: the hour to come
def morrow():
    h = Here('Morrow', 'morrow', 'THE HOUR TO COME', 'morrow', 3, fall=-9.0, ambient=1.15, music='morrow',
             chapter='"THE LAST TOMORROW"', chapter_under='"A CITY THAT HAS NOT BEEN"', entered_fact='&"morrow_entered"', abilities=POWERS,
             arrival_line='"IT IS VERY CLEAN. NOBODY HAS EVER LIVED HERE. NOBODY WILL."', arrival_look='Vector3(0, 9, -59)',
             lines=words({'wall_gone': 'RUBBED OUT. IT TURNS OUT NOBODY HAD BUILT IT YET.', 'bridge_true': 'THERE. STRAIGHT ACROSS. THEY WILL HAVE ALWAYS MEANT IT THAT WAY.', 'hollow_seen': 'THERE WAS SOMEBODY THERE. TALL. HE WENT OUT LIKE A MATCH.'}))
    h.file = 'morrow'
    h.spawn('start', 0, .05, 43.5); h.spawn('hub', 0, .05, 13); h.spawn('archive', 0, .05, -24)
    pair('City', E_ % 'morrow_%s', T())
    for i, (x, y, z) in enumerate(((0, 4, 37), (-6, 4, 8), (6, 4, 8), (0, 5, -28), (-9, 5, -52), (9, 5, -66))):
        light('Glow%d' % i, '.', T(x, y, z), '0.95, 0.55, 1', 2.4, 13)
    s = h.s
    # ---- the plan, and the bridge in it
    t = s.node('Turning', '.', 'Node3D', paths=('then', 'now', 'wheel'), transform=T(0, 0, -8.9), script=SC(s, 'puzzles/turntable'), then='NodePath("Plan/Bridge")', now='NodePath("Built/Bridge")', wheel='NodePath("../TableThen/Turn")',
               facts='Array[StringName]([&"", &"bridge_askew", &"bridge_true"])', words='PackedStringArray("ALONG THE EDGE AGAIN, LEADING NOWHERE AT EITHER END.", "HALF ROUND. IT WOULD MISS BOTH SIDES.", "")', look='Vector3(0, 0, -9)')
    for nm, f in (('Plan', PAST), ('Built', PRESENT)):
        b = s.node('Bridge', era(nm, f, t), 'AnimatableBody3D', collision_layer=1, collision_mask=0, sync_to_physics='false'); s.node('Model', b, inst=P_ % 'glass_bridge')
        s.node('Shape', b, 'CollisionShape3D', transform=T(0, -.18, 0), shape=s.subres('BoxShape3D', size='Vector3(14.9, 0.36, 2.6)'))
    prop('Table', '.', 'lectern', T(4.6, 0, 3.2, -30, s=1.15))
    use('Turn', era('TableThen', PAST), T(4.6, 1.1, 3.7), prompt='TURN THE LINE ON THE PLAN', animation='interact', acts_at=.5)
    use('Look', era('TableNow', PRESENT), T(4.6, 1.1, 3.7), prompt='LOOK AT THE PLAN', says='A DRAWING OF THIS PLACE, UNDER GLASS. IT IS FINISHED. THERE IS NO PEN. THERE WAS ONE.')
    # ---- the wall somebody drew
    for nm, f in (('WallThen', PAST), ('WallNow', PRESENT)):
        prop('Model', era(nm, f, unless='wall_gone', tr=T(0, 0, -20.2)), 'drawn_wall', T())
    use('Rub', era('RubThen', PAST, unless='wall_gone'), T(0, 1.1, -19.3), prompt='RUB OUT THE WALL', sets_fact='wall_gone', unless_fact='wall_gone', animation='interact')
    use('Solid', era('SolidNow', PRESENT, unless='wall_gone'), T(0, 1.1, -19.3), prompt='LOOK AT THE WALL', says='SOLID. ONE PIECE, NO JOINTS. IT LOOKS DRAWN WITH A RULER. IT WAS.')
    # ---- the coats
    use('Coats', era('CoatsNow', PRESENT), T(5.4, 1.1, -30), prompt='READ THE LABELS', says="'CYCLE 12. CYCLE 13. CYCLE 14.' FORTY COATS, ALL CUT FOR ME. ALL WORN AT THE SAME ELBOW.", sets_fact='coats_read')
    use('White', era('WhiteNow', PRESENT), T(5.4, 1.1, -40), prompt='READ THE LAST LABEL', says="'CYCLE 9.' THIS STAND IS EMPTY. HE IS WEARING THAT ONE.")
    n = era('Watching', PRESENT)
    hm = s.node('Hollow', n, 'Node3D', transform=T(0, 0, -39.5, 180), script=SC(s, 'core/hollow_man'), only_watches='true', wakes_at=11.0, fact='&"hollow_seen"')
    m = s.node('Body', hm, 'Node3D', transform=T(0, 0, 0, 180, s=1.32)); s.node('Model', m, inst='res://assets/characters/hollow.glb')
    # ---- enforcers
    f = era('Enforcers', PRESENT)
    for i, (x, z) in enumerate(((-4, 10), (4, 7), (-3, -30), (3, -36))):
        h.enemy('Enforcer%d' % i, f, 'enforcer', T(x, .02, z, 180), 'enforcer_%d' % i)
    h.clock('Clock0', T(-4.6, 0, 41, 60)); h.clock('Clock1', T(-6.2, 0, -17.4, 60))
    memory(h, 6, -6.4, 0, 12.6, "A PARTY. EVERYONE SINGS A NAME, AND THE WATCH HAS BEEN SCRATCHED JUST THERE.")
    memory(h, 7, 2.1, 0, -82, "HIS VOICE. MY VOICE. 'I COULD NOT SAY HER NAME TO THEM. NOT ONCE.'")
    # ---- the architect
    c = era('Court', PRESENT, tr=T(0, 0, -59))
    h.arena(c, 'architect', T(0, 0, -7, 180), 'architect_fallen', T(0, 1, 11), '9, 3, 2', [(T(0, 0, 16.2), 4), (T(0, 0, -16.4), 4)], T(0, .05, 14.4),
            "TURN ROUND, ELIAS. THIRTY-TWO OF YOU HAVE.", "HIS MASK HAS BROKEN ALONG MY CRACK. HE IS ME. HE IS THE NINTH OF ME.", 'hand_storm')
    h.door('ToCore', era('Out', PRESENT), T(0, 1.1, -82.9), 'core', 'start', prompt='STEP INTO THE FRACTURE', needs_fact='architect_fallen', refusal='HE WOULD ONLY FOLLOW.')
    h.door('Back', era('BackNow', PRESENT), T(0, 1.1, 44.8), 'drowned', 'far', prompt='GO BACK DOWN THE LIGHTHOUSE')
    B.puzzle('true_line', 'THE TRUE LINE', ['bridge_true', 'wall_gone'], ['THE BRIDGE WAS DRAWN WRONG. FIND THE DRAWING', 'SOMEBODY RULED A WALL ACROSS THE WAY'], 'true_line_done', after='morrow_entered')
    B.puzzle('coats', 'FORTY COATS', ['coats_read'], ['ROWS OF COATS, ALL ONE SIZE'], 'coats_done', after='true_line_done')
    B.puzzle('architect', 'THE ARCHITECT', ['architect_fallen', 'core_entered'], ['HE HAS BEEN EXPECTING YOU. AGAIN', 'THE FRACTURE IS OPEN'], 'architect_done', after='coats_done')
    h.save('true_line', 'coats', 'architect')


# =================================================================== five: the fractured core
def core():
    h = Here('Fracture', 'core', 'THE FRACTURED CORE', 'core', 4, script='core/heart', fall=-7.0, ambient=1.1, music='core',
             chapter='"THE PARADOX"', chapter_under='"THE FRACTURED CORE"', entered_fact='&"core_entered"', abilities=POWERS,
             arrival_line='"A PIECE OF EVERYWHERE. NONE OF IT FITS. ALL OF IT WAS HERE."', arrival_look='Vector3(0, 12, -34)', paths_=1,
             lines=words({'boots_found': 'SMALL BOOTS. RED. SHE WAS ON THE BRIDGE.'}))
    h.file = 'core'
    s = h.s
    h.spawn('start', 0, .05, 45); h.spawn('hall', 0, .65, 20); h.spawn('heart', 0, .65, -23)
    pair('Pieces', E_ % 'core_%s', T())
    for i, (x, y, z) in enumerate(((0, 4, 42), (-3, 4, 16), (3, 4, 5), (0, 4, -12), (0, 9, -34))):
        light('Gold%d' % i, '.', T(x, y, z), '1, 0.74, 0.36', 2.6 if i < 4 else 6, 14 if i < 4 else 24)
    # ---- the hall: what he was, in the order it happened
    for i, (x, z, pr, tx) in enumerate(((-4.4, 19, 'LOOK THROUGH', "A PUPIL WITH INK ON HIS CUFFS, TAKING A WINCH APART. AN OLD MAN LETS HIM."),
                                        (4.4, 19, 'LOOK THROUGH', "TWO PEOPLE ARGUING OVER A MACHINE, AND ENJOYING IT. ONE OF THEM IS ME."),
                                        (-4.4, 13.5, 'LOOK THROUGH', "A SMALL HOUSE. A CRADLE. ONE CHAIR TOO MANY."),
                                        (4.4, 13.5, 'LOOK THROUGH', "I TAKE ONE GEAR FROM THE BRIDGE. I WILL PUT IT BACK IN THE MORNING."),
                                        (-4.4, 8, 'LOOK THROUGH', "EVENING. A BRIDGE. A COVERED BOWL. I DO NOT WANT TO SEE THIS ONE."))):
        use('Door%d' % i, era('DoorNow%d' % i, PRESENT), T(x, 1.7, z), prompt=pr, says=tx)
    n = era('BootsNow', PRESENT, tr=T(4.3, .6, 8)); prop('Boots', n, 'boots', T(0, 0, 0, -60, s=1.25)); light('Light', n, T(0, 1.2, 0), '1, 0.5, 0.35', 1.6, 3.5)
    use('Kneel', n, T(0, .8, 0), prompt='KNEEL', sets_fact='boots_found', unless_fact='boots_found')
    h.person('Seraphine', era('InTheMinute', PRESENT, needs='boots_found'), 'res://assets/characters/seraphine.glb', 'Seraphine', T(-3.6, .6, 2.4, -130), [
        'SERAPHINE|YOU FOUND THEM. I WAS AFRAID YOU WOULD. I WAS AFRAID YOU WOULDN\'T.',
        'ELIAS|WHOSE ARE THEY?',
        'SERAPHINE|SHE WAS SIX. SHE WAS BRINGING YOU YOUR SUPPER.',
        'ELIAS|SAY HER NAME.',
        'SERAPHINE|IMOGEN.',
        'ELIAS|I TRIED TO PULL HER OUT OF IT.',
        'SERAPHINE|YOU PULLED HER OUT OF EVERYTHING. THAT HOLE HAS BEEN FOLLOWING YOU EVER SINCE.',
        'SERAPHINE|WHEN IT COMES, DO NOT RUN. NOBODY HAS EVER STOOD STILL FOR IT.'],
        again=['SERAPHINE|DO NOT RUN FROM IT, ELIAS. AND WHATEVER YOU CHOOSE, CHOOSE IT SLOWLY.'], sets_fact='name_known')
    b = era('NotYet', PRESENT, unless='name_known', tr=T(0, .6, -1.2))
    bb = s.node('Stop', b, 'StaticBody3D'); s.node('Shape', bb, 'CollisionShape3D', transform=T(0, 2, 0), shape=s.subres('BoxShape3D', size='Vector3(12, 4, 0.4)'))
    for i in range(5):
        prop('Bar%d' % i, b, 'grille', T(-4.8 + 2.4 * i, 0, 0))
    b = era('NotYetThen', PAST, tr=T(0, .6, -1.2)); bb = s.node('Stop', b, 'StaticBody3D'); s.node('Shape', bb, 'CollisionShape3D', transform=T(0, 2, 0), shape=s.subres('BoxShape3D', size='Vector3(12, 4, 0.4)'))
    for i in range(5):
        prop('Bar%d' % i, b, 'grille', T(-4.8 + 2.4 * i, 0, 0))
    # ---- the gear, in his own coat pocket, on the day
    g_ = era('ThatDay', PAST, tr=T(4.3, .6, 13.5)); prop('Table', g_, 'lectern', T(0, 0, 0, -90)); prop('Gear', g_, 'carried_gear', T(-.1, 1.32, 0, 0, 90, 0, .7)); light('Light', g_, T(-.3, 1.7, 0), '1, 0.8, 0.5', 1.4, 3.5)
    use('TakeGear', g_, T(-.3, 1.1, 0), prompt='TAKE THE GEAR BACK', gives_item='winch_gear', needs_fact='name_known', refusal='ONE SMALL GEAR, ON MY OWN DESK. I DO NOT KNOW WHY MY HANDS ARE SHAKING.', says='THIS TIME I KNOW WHERE IT GOES.')
    # ---- who has been following
    hm = s.node('Hollow', era('HeWalks', PRESENT, needs='name_known'), 'Node3D', transform=T(0, .6, -18.5, 180), script=SC(s, 'core/hollow_man'), wakes_at=12.5)
    m = s.node('Body', hm, 'Node3D', transform=T(0, 0, 0, 180, s=1.32)); s.node('Model', m, inst='res://assets/characters/hollow.glb')
    crossing(h, 'HallLeft', T(0, 1.6, -2.8), '12, 2.4, 1.2', 'hall_left')
    crossing(h, 'AtTheHeart', T(0, 1.6, -23.4), '12, 2.4, 2', 'heart_reached')
    memory(h, 8, -4.6, .6, -18.6, "SMALL FEET ON A BRIDGE. 'FATHER! I BROUGHT IT, AND I DIDN'T SPILL!'")
    h.clock('Clock0', T(-2.8, 0, 43.5, 60)); h.clock('Clock1', T(-4.6, .6, -4.6, 60))
    # ---- four things to do about it
    n = era('TheChoice', PRESENT)
    prop('Cradle', n, 'cradle', T(0, .6, -42)); use('Loop', n, T(0, 1.7, -41.1), prompt='PUT THE CORE BACK, AND START THE CLOCK')
    prop('Anvil', n, 'anvil', T(-8.4, .6, -36, 60)); use('Break', n, T(-7.6, 1.6, -35.6), prompt='BREAK THE CORE')
    prop('Winch', n, 'winch_present', T(7.6, .6, -37.4, -40)); use('Return', n, T(7.3, 1.7, -35.9), prompt='PUT THE GEAR BACK', needs_item='winch_gear', refusal='A BARE AXLE. I KNOW WHAT IS MISSING, AND WHOSE POCKET IT IS IN.')
    h.person('Architect', n, 'res://assets/enemies/architect.glb', 'Architect', T(3.4, .6, -28.4, 150), [
        'THE ARCHITECT|PUT IT BACK IN THE CRADLE. BROKEN AND TURNING IS BETTER THAN NOTHING.',
        'ELIAS|YOU NEVER TOLD ANY OF THEM ABOUT HER.',
        'THE ARCHITECT|NO.',
        'ELIAS|THERE ARE THINGS HERE I HAVE NOT SEEN YET.',
        'THE ARCHITECT|THERE ARE EIGHT WATCHES, AND ONE OF US WHO HAS NEVER BEEN ASKED. I CANNOT LOOK.'],
        again=['THE ARCHITECT|THE CRADLE, THE ANVIL, OR THE WINCH. I ONLY EVER FOUND THREE.'],
        other=['ELIAS|HIS NAME ISN\'T THE HOLLOW MAN. HE IS WHAT SHE REMEMBERED. HE IS US.',
               'THE ARCHITECT|I KNOW. I HAVE ALWAYS KNOWN. I COULD NOT STAND STILL.',
               'ELIAS|HER NAME IS IMOGEN. SAY IT.',
               'THE ARCHITECT|...IMOGEN.',
               'ELIAS|YOU KNOW HOW TO HOLD A LOOP OPEN. I KNOW WHAT IT WAS FOR. HELP ME.',
               'THE ARCHITECT|TWO OF US. AT ONCE. THAT IS NOT POSSIBLE.',
               'ELIAS|NO. HOLD THE LAMP, WOULD YOU.'], other_after='whole_truth')
    B.puzzle('hall', 'THE HALL OF MEMORIES', ['boots_found', 'name_known'], ['EVERY DOOR IS A DAY. ONE OF THEM HAS SOMETHING LEFT BESIDE IT', 'SHE IS HERE. SPEAK TO HER'], 'hall_done', after='core_entered')
    B.puzzle('he_walks', 'WHAT FOLLOWS', ['heart_reached'], ['HE IS COMING. RUN PAST HIM, OR DO NOT RUN'], 'walks_done', after='hall_done')
    B.puzzle('heart', 'THE HEART', ['never'], ['THE CRADLE, THE ANVIL, THE WINCH, OR THE OTHER ONE OF YOU'], 'heart_done', after='walks_done')
    h.save('hall', 'he_walks', 'heart')
