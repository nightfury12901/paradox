"""Takes motion out of a glTF with the Universal Animation Library skeleton (Quaternius, CC0) into a small file of ours.
blender -b -P tools/blender/extract_motion.py -- source.glb        writes tools/blender/motion_cc0.json.gz"""
import bpy, sys, os, gzip, json
MAP = dict(hips='pelvis', spine='spine_02', chest='spine_03', neck='neck_01', head='head')
CHILD = {}
for a, b in (('L', 'l'), ('R', 'r')):
    MAP.update({'arm' + a: 'upperarm_' + b, 'fore' + a: 'lowerarm_' + b, 'thigh' + a: 'thigh_' + b, 'shin' + a: 'calf_' + b, 'foot' + a: 'foot_' + b})
    CHILD.update({'arm' + a: 'lowerarm_' + b, 'fore' + a: 'hand_' + b, 'thigh' + a: 'calf_' + b, 'shin' + a: 'foot_' + b, 'foot' + a: 'ball_' + b})
WANT = '''Sword_Regular_A Sword_Regular_A_Rec Sword_Regular_B Sword_Regular_B_Rec Sword_Regular_C Sword_Attack Sword_Dash Sword_Block Sword_Idle
Roll Hit_Chest Hit_Head Hit_Knockback Death01 LayToIdle Jump_Start NinjaJump_Start Jump_Loop Jump_Land ClimbUp_1m Sprint_Loop
Crouch_Idle_Loop Crouch_Fwd_Loop Spell_Simple_Enter Spell_Simple_Shoot Spell_Simple_Exit Fixing_Kneeling Idle_Talking_Loop Push_Loop'''.split()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.render.fps = 30
bpy.ops.import_scene.gltf(filepath=sys.argv[-1])
rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
for o in list(bpy.data.objects):
    if o.type == 'MESH':
        bpy.data.objects.remove(o)
W = rig.matrix_world
r = lambda v: [round(x, 5) for x in v]
rest = {n: (W @ rig.data.bones[s].matrix_local).to_3x3().normalized() for n, s in MAP.items()}
head = lambda n: W @ rig.pose.bones[n].head
out = {'rest_dir': {n: r((W @ rig.data.bones[c].head_local - W @ rig.data.bones[MAP[n]].head_local).normalized()) for n, c in CHILD.items()},
       'rest_hips': r(W @ rig.data.bones['pelvis'].head_local), 'clips': {}}
rig.animation_data_create()
for name in WANT:
    a = bpy.data.actions[name]
    rig.animation_data.action = a
    if a.slots:
        rig.animation_data.action_slot = a.slots[0]
    frames = []
    for f in range(int(a.frame_range[1]) + 1):
        bpy.context.scene.frame_set(f)
        q = {n: r(((W @ rig.pose.bones[s].matrix).to_3x3().normalized() @ rest[n].inverted()).to_quaternion()) for n, s in MAP.items()}
        h = {k: r((head('index_01_' + b) - head('pinky_01_' + b)).normalized()) + r((head('middle_01_' + b) - head('hand_' + b)).normalized()) for k, b in (('L', 'l'), ('R', 'r'))}
        frames.append({'q': q, 'h': h, 'p': r(head('pelvis'))})
    out['clips'][name] = frames
with gzip.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'motion_cc0.json.gz'), 'wt') as fh:
    json.dump(out, fh, separators=(',', ':'))
print('EXTRACTED', len(out['clips']))
