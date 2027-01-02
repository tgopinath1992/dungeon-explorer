"""The 3D models of Dungeon Explorer.  Blender -b --factory-startup -P tools/build_models.py"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE + "/../addons/bt_engine/tools")
from models_common import *

WOOD, DARKWOOD, STONE, GOLD, IRON = '#9a6a42', '#5f3f2a', ('#4f5a58', '#98a59c'), '#ffc62e', '#6a7080'
bit(); cloud(); slab(); disc(); star(); pine(c=('#1f5a4c', '#3f8f70')); rock('rock', ('#5a5f6a', '#a0a6b0')); grass(c=('#3a7a4a', '#7ac06c')); flower(c='#9ad8ff'); bush()

# ---- the fox with the lantern ----
def gear(m):
    m.ring(.06, .016, (.44, .44, .24), IRON, n=12, m=6, joint=HAND); m.cyl(.1, .04, (.44, .33, .24), IRON, top=.05, n=10, joint=HAND)
    m.cyl(.085, .2, (.44, .13, .24), '#ffb84a', n=10, mat=GLOW, joint=HAND); m.cyl(.1, .04, (.44, .09, .24), IRON, n=10, joint=HAND)
    for a in range(4): m.cyl(.012, .22, (.44 + .09 * math.cos(a * 1.57), .12, .24 + .09 * math.sin(a * 1.57)), IRON, n=5, bevel=0, joint=HAND)
    j = leg(.8, .84)
    m.box((.06, .14, .06), (-.42, .42, .17), DARKWOOD, bevel=.02, joint=j, r=(70, 0, 0)); m.box((.22, .05, .07), (-.42, .48, .3), GOLD, bevel=.02, mat=METAL, joint=j)
    m.box((.09, .6, .03), (-.42, .48, .34), '#dfe8f4', bevel=.012, mat=METAL, joint=j, r=(70, 0, 0), taper=.6)
    # cape and bag
    m.blob([((0, .8, -.2), (.3, .2, .12), '#3f8a4a'), ((0, .55, -.3), (.34, .3, .07), '#357a42'), ((0, .36, -.34), (.38, .12, .06), '#2c6a3a')], voxel=.05, ratio=.5); m.ring(.25, .07, (0, .93, 0), '#3f8a4a', r=(88, 0, 0)); m.ball(.05, (0, .9, .28), GOLD, mat=METAL)
    m.cyl(.12, .46, (-.23, .95, -.34), '#b98a5a', r=(0, 0, -90), n=12); [m.ring(.125, .02, (x, .95, -.34), DARKWOOD, r=(0, 90, 0), n=12, m=5) for x in (-.1, .1)]
biped('hero', 'fox', '#c08a4a', '#5f4a3a', hold=gear, feet='#4a3226')

# ---- who lives below; about 1.5 high ----
m = Model('slime'); m.blob([((0, .34, 0), (.66, .42, .6), '#6ade4a'), ((0, .78, 0), (.44, .42, .42), '#8cf05a'), ((.5, .12, .3), (.24, .14, .22), '#5acc3f'), ((-.55, .12, .1), (.26, .14, .24), '#5acc3f'), ((.1, .1, -.5), (.3, .12, .2), '#5acc3f')], voxel=.06, ratio=.5, mat=SHINY)
m.eyes(.19, .82, .4, .085, white=True); [m.box((.26, .06, .08), (.2 * k, .95, .42), '#3f9a2a', r=(0, 0, 20 * k), bevel=.02) for k in (-1, 1)]; m.ring(.15, .025, (0, .6, .46), '#2f7a20', arc=180, r=(0, 0, 180), n=10, m=5); [m.ball(r, p, '#d8ffb8', mat=GLOW, n=1) for p, r in (((.34, .5, .46), .05), ((-.4, .36, .44), .04), ((.1, 1.12, .2), .05))]

m = Model('bat', ground=False); m.blob([((0, .7, 0), (.32, .34, .29), '#8a5ac8'), ((0, .62, .16), (.22, .22, .18), '#b48ae8')], voxel=.05, ratio=.55); m.eyes(.13, .8, .27, .075, white=True)
for k in (-1, 1):
    m.cyl(.12, .34, (.17 * k, .94, 0), '#7a4ab8', top=.01, n=8, r=(0, 0, -18 * k), sz=.5); m.cyl(.07, .24, (.17 * k, .95, .04), '#e89ad8', top=.01, n=8, r=(0, 0, -18 * k), sz=.4)
    j = wing(k, .24 * k, .74); m.tube([(.24 * k, .74, 0), (.7 * k, 1.1, -.02), (1.25 * k, .96, -.06)], [.05, .035, .01], '#6a3fa8', n=6, joint=j)
    p = [(0, 0), (.46, .34), (1.0, .2), (.9, -.24), (.66, -.06), (.48, -.36), (.26, -.12), (.02, -.24)]; m.poly([(x * k, y) for x, y in (p if k < 0 else p[::-1])], .03, (.24 * k, .74, -.03), '#a070e0', joint=j)
    m.cyl(.025, .09, (.07 * k, .58, .33), '#ffffff', top=.002, n=6, r=(180, 0, 0), bevel=0); m.ball((.05, .07, .08), (.1 * k, .36, .06), '#6a3fa8')

m = Model('mushroom'); m.blob([((0, .44, 0), (.34, .4, .32), '#f4e4c4'), ((0, .7, 0), (.3, .24, .28), '#fff2d8')], voxel=.05, ratio=.5)
for k in (-1, 1): m.ball((.14, .1, .19), (.15 * k, .08, .05), '#c89a6a', joint=leg(k, .3)); m.ball((.09, .17, .09), (.38 * k, .44, .08), '#f4e4c4', r=(0, 0, 30 * k), joint=leg(-k, .6)); m.ball((.05, .085, .03), (.11 * k, .6, .3), '#2a1a18', mat=SHINY); m.ball((.05, .03, .02), (.19 * k, .48, .29), '#f0a090')
m.lathe([(0, .74), (.55, .76), (.74, .84), (.72, .98), (.54, 1.26), (.28, 1.44), (0, 1.5)], (0, 0, 0), '#e0482e', n=24, mat=SHINY); [m.ball((.11 * s, .05, .11 * s), (r * math.cos(a), y, r * math.sin(a)), '#fff4e0', r=(0, 0, 0)) for a, r, y, s in ((1.2, .55, 1.2, 1), (2.6, .5, 1.24, .8), (.2, .6, 1.12, .8), (4.0, .5, 1.24, 1), (5.2, .56, 1.18, .9), (0, 0, 1.49, 1.1))]
m.ball((.2, .24, .14), (0, .5, -.36), '#4f8a3f', lumps=.1)

m = Model('wisp', ground=False, ao=.2); m.blob([((0, .7, 0), (.42, .42, .38), '#6ad8ff'), ((.0, .5, -.25), (.3, .28, .3), '#4ab8f0'), ((.05, .36, -.55), (.18, .16, .26), '#3a9ae0'), ((0, 1.1, -.1), (.16, .24, .16), '#9aeaff')], voxel=.06, ratio=.5, mat=GLOW); m.tube([(.04, .36, -.6), (.1, .3, -.85), (-.05, .36, -1.08)], [.13, .08, .01], '#3a9ae0', mat=GLOW, joint=tail(.8, 0, -.5)); m.tube([(0, 1.2, -.1), (.1, 1.42, -.16), (-.02, 1.56, -.2)], [.1, .06, .01], '#b8f4ff', mat=GLOW, joint=sway(4, 1.1))
for k in (-1, 1): m.ball((.06, .1, .04), (.14 * k, .78, .35), '#12304a', mat=SHINY); m.ball((.14, .08, .12), (.42 * k, .6, .1), '#6ad8ff', mat=GLOW, joint=wing(k * .5, .3 * k, .6))
m.ring(.09, .02, (0, .62, .37), '#12304a', arc=180, r=(0, 0, 180), n=10, m=5)

m = Model('beetle'); m.ball((.52, .46, .62), (0, .56, -.14), ('#7a2f14', '#e0702a'), mat=SHINY, n=3); m.box((.025, .1, 1.0), (0, .96, -.16), '#5a200e', bevel=.01); m.ball((.36, .3, .26), (0, .5, .42), ('#6a2a12', '#c05a22'), mat=SHINY); m.eyes(.2, .62, .6, .08, white=True)
for k in (-1, 1):
    m.tube([(.14 * k, .62, .62), (.3 * k, .9, .9), (.14 * k, 1.16, 1.02), (.05 * k, 1.1, 1.04)], [.08, .07, .05, .01], '#5a200e', mat=SHINY)
    for i, z in enumerate((-.45, -.05, .3)): m.tube([(.36 * k, .45, z), (.72 * k, .55, z + (i - 1) * .1), (.84 * k, 0, z + (i - 1) * .2)], [.07, .06, .03], '#4a1a0c', joint=leg(k * (1 if i % 2 else -1) * .5, .45, z))

def stony(name, big, c, glow, top):
    m = Model(name); q = 1.0
    m.ball((.5, .5, .42), (0, .78, 0), c, lumps=.22, seed=5, n=3); m.ball((.34, .28, .32), (0, 1.3, .08), c, lumps=.2, seed=8, n=3)
    for k in (-1, 1):
        m.ball((.21, .3, .24), (.26 * k, .22, .02), c, lumps=.22, seed=3 + k, joint=leg(k, .45)); m.ball((.24, .26, .24), (.6 * k, .98, 0), c, lumps=.2, seed=12 + k, joint=leg(-k * .7, 1.05)); m.ball((.26, .32, .27), (.74 * k, .5, .1), c, lumps=.22, seed=20 + k, joint=leg(-k * .7, 1.05)); m.ball((.08, .06, .05), (.13 * k, 1.33, .38), glow, mat=GLOW)
        if not big: m.ball((.2, .07, .2), (.58 * k, 1.2, 0), '#6aa83f', lumps=.3, joint=leg(-k * .7, 1.05))
    if big:
        m.ball((.13, .15, .08), (0, .84, .42), glow, mat=GLOW); m.ring(.19, .035, (0, .84, .4), '#4a5668', n=8, m=5)
        for x, y, z, h, rz in ((0, 1.5, -.05, .5, 0), (.2, 1.44, -.08, .4, -22), (-.2, 1.44, -.08, .42, 22), (.5, 1.16, -.1, .44, -30), (-.5, 1.16, -.1, .46, 30), (.72, 1.06, -.05, .3, -46), (-.72, 1.06, -.05, .3, 46), (.14, 1.2, -.34, .5, -12), (-.16, 1.16, -.34, .46, 14)): m.cyl(.085, h, (x, y, z), top, top=.01, n=6, bevel=0, r=(-14, 0, rz), mat=SHINY)
    else:
        m.ring(.13, .03, (0, .82, .41), glow, n=4, m=4, mat=GLOW); [m.ball((.06, .2, .02), (x, 1.66, 0), '#7ac84a', r=(0, 0, -x * 260), joint=sway(2, 1.4)) for x in (-.12, 0, .12)]; m.ball((.24, .07, .22), (0, 1.52, .02), '#6aa83f', lumps=.3)
stony('stone', False, ('#6a6a5c', '#b4b09c'), '#7af0e0', None); stony('golem', True, ('#4f5a6a', '#9aa6b4'), '#5ae0ff', ('#2a8ae0', '#8ae4ff'))

m = Model('imp'); O = '#f0702a'
m.blob([((0, .62, 0), (.24, .26, .2), O), ((0, .44, 0), (.22, .2, .2), '#e05a20'), ((0, 1.04, .02), (.34, .3, .3), '#ff8a3a')], voxel=.05, ratio=.55); m.eyes(.14, 1.08, .28, .07, white=True); [m.box((.2, .05, .07), (.15 * k, 1.2, .29), '#8a2a10', r=(0, 0, 24 * k), bevel=.02) for k in (-1, 1)]; m.ring(.12, .022, (0, .96, .3), '#7a1f10', arc=180, r=(0, 0, 180), n=10, m=5)
for k in (-1, 1):
    m.cyl(.08, .36, (.13 * k, .04, 0), O, n=9, joint=leg(k, .4)); m.ball((.1, .07, .15), (.13 * k, .06, .05), '#c0481a', joint=leg(k, .4)); m.tube([(.22 * k, .74, 0), (.4 * k, .6, .1), (.4 * k, .5, .26)], [.07, .06, .06], O, joint=leg(-k, .74)); m.ball(.09, (.4 * k, .5, .29), '#ff9a4a', joint=leg(-k, .74)); m.cyl(.08, .32, (.3 * k, 1.06, 0), O, top=.005, n=8, r=(0, 0, -70 * k), sz=.5)
for x, z, h, rx in ((0, 0, .62, -12), (.17, .02, .46, -6), (-.17, .02, .48, -6), (0, -.18, .52, -30), (.12, -.16, .4, -26), (-.12, -.16, .4, -26)): m.cyl(.15, h, (x, 1.22, z), '#ff9a1e', top=.005, n=8, bevel=0, r=(rx, 0, -x * 90), mat=GLOW, joint=sway(3, 1.2)); m.cyl(.08, h * .6, (x, 1.24, z + .05), '#ffe06a', top=.004, n=7, bevel=0, r=(rx, 0, -x * 90), mat=GLOW, joint=sway(3, 1.2))
m.tube([(0, .42, -.16), (0, .36, -.46), (0, .6, -.7)], [.05, .04, .03], O, joint=tail(.8, 0, -.16)); m.cyl(.1, .3, (0, .58, -.7), '#ffb02a', top=.005, n=8, mat=GLOW, joint=tail(.8, 0, -.16))

m = Model('moth', ground=False); m.blob([((0, .62, 0), (.3, .4, .28), '#e8dcc0'), ((0, .34, -.06), (.22, .26, .22), '#c8b090'), ((0, 1.06, .06), (.3, .27, .27), '#fff6e0')], voxel=.05, ratio=.55); m.ring(.26, .11, (0, .88, .02), '#ffffff', r=(86, 0, 0), n=14, m=6); m.eyes(.14, 1.1, .29, .085, '#ff9a1e')
for k in (-1, 1):
    m.tube([(.1 * k, 1.28, .1), (.26 * k, 1.58, .14), (.44 * k, 1.66, .16)], [.03, .05, .012], '#ffcf5a', n=5, joint=sway(3, 1.2)); m.ball((.05, .14, .06), (.14 * k, .1, .02), '#8a6a4a')
    for hi, pts, c in ((True, [(0, 0), (.5, .56), (1.12, .74), (1.3, .36), (1.0, .02), (.4, -.14)], '#d8b888'), (False, [(0, -.04), (.46, -.1), (.98, -.24), (.94, -.62), (.6, -.8), (.24, -.5)], '#c8a070')):
        j = wing(k * .8, .16 * k, .74); z = -.06 if hi else -.1; p = pts if k < 0 else pts[::-1]; m.poly([(x * k, y) for x, y in p], .035, (.16 * k, .74, z), c, joint=j, bevel=.01)
        cx, cy = (.9, .4) if hi else (.68, -.45); m.ball((.24, .24, .035), ((.16 + cx) * k, .74 + cy, z + .01), '#3fb8c8', joint=j); m.ball((.13, .13, .05), ((.16 + cx) * k, .74 + cy, z + .015), '#ffe06a', mat=GLOW, joint=j); m.ball((.1, .1, .03), ((.16 + cx * .5) * k, .74 + cy * .5, z + .01), '#3f6ab8', joint=j)

m = Model('shadow', ground=False, ao=.6); P = ('#1a1230', '#6a4aa0')
m.lathe([(.62, .0), (.52, .3), (.34, .8), (.3, 1.05), (.36, 1.24), (.3, 1.5), (.12, 1.72), (0, 1.76)], (0, 0, 0), P, n=18, joint=sway(3)); m.ball((.24, .22, .12), (0, 1.28, .26), '#0c0818')
for k in (-1, 1):
    m.ball((.075, .05, .04), (.11 * k, 1.3, .37), '#fff04a', mat=GLOW, r=(0, 0, 22 * k)); m.tube([(.28 * k, 1.02, 0), (.56 * k, .82, .2), (.62 * k, .7, .46)], [.15, .13, .16], '#4a347a', joint=leg(-k * .7, 1.0)); [m.cyl(.03, .2, (.62 * k + x, .68, .5), '#1a1230', top=.004, n=6, r=(70, 0, 0), joint=leg(-k * .7, 1.0)) for x in (-.07, 0, .07)]
for i in range(9): a = i * .7; m.cyl(.14, .5, (.5 * math.cos(a), .2, .5 * math.sin(a)), '#241840', top=.005, n=7, r=(180 - 16 * math.sin(a), 0, 16 * math.cos(a)), bevel=0, joint=sway(5))

m = Model('king'); R = '#d8482a'
m.blob([((0, .62, 0), (.46, .5, .4), R), ((0, .54, .18), (.34, .4, .28), '#ffc07a'), ((0, 1.02, 0), (.34, .3, .3), R), ((0, 1.36, .06), (.32, .28, .3), '#e0583a'), ((0, 1.28, .34), (.22, .17, .24), '#f0805a')], voxel=.055, ratio=.5); m.eyes(.17, 1.44, .31, .065, '#ffd02a'); [m.box((.2, .05, .07), (.17 * k, 1.53, .3), '#7a1f14', r=(0, 0, 22 * k), bevel=.02) for k in (-1, 1)]
m.lathe([(.23, 1.58), (.27, 1.6), (.28, 1.7), (.24, 1.7)], (0, 0, 0), GOLD, n=18, mat=METAL); [m.cyl(.055, .2, (.25 * math.cos(a), 1.68, .25 * math.sin(a)), GOLD, top=.008, n=6, mat=METAL) or m.ball(.04, (.27 * math.cos(a), 1.65, .27 * math.sin(a)), '#e8384a', mat=GLOW, n=1) for a in [i * math.tau / 7 for i in range(7)]]
for k in (-1, 1):
    m.ball((.2, .22, .22), (.26 * k, .2, .04), R, joint=leg(k * .6, .5)); m.ball((.2, .1, .27), (.28 * k, .08, .12), '#c03a22', joint=leg(k * .6, .5)); m.tube([(.4 * k, .98, .02), (.58 * k, .74, .14), (.5 * k, .6, .36)], [.15, .13, .11], R, joint=leg(-k * .7, .98)); [m.cyl(.03, .09, (.5 * k + x, .6, .42), '#fff1d6', top=.004, n=6, r=(80, 0, 0), joint=leg(-k * .7, .98)) for x in (-.06, .01, .08)]; [m.cyl(.03, .09, (.28 * k + x, .06, .36), '#fff1d6', top=.004, n=6, r=(80, 0, 0), joint=leg(k * .6, .5)) for x in (-.1, 0, .1)]; m.cyl(.06, .26, (.2 * k, 1.56, -.14), '#ffe0a8', top=.008, n=8, r=(-30, 0, -24 * k))
m.ring(.36, .09, (0, 1.1, -.02), '#fff4e0', r=(84, 0, 0), n=18, m=7); m.blob([((0, .95, -.28), (.42, .22, .12), '#b0203a'), ((0, .6, -.4), (.5, .36, .1), '#a01c34'), ((0, .2, -.5), (.58, .16, .12), '#8a1830')], voxel=.06, ratio=.5)
m.tube([(0, .3, -.3), (0, .2, -.75), (.1, .3, -1.1), (.1, .6, -1.25)], [.2, .15, .09, .05], R, joint=tail(.4, 0, -.3)); m.cyl(.14, .4, (.1, .58, -1.25), '#ff9a1e', top=.005, n=8, mat=GLOW, joint=tail(.4, 0, -.3))

# ---- rooms: every wall piece is 3 wide, 3.3 high, and looks to +z ----
R = random.Random(4)
def bricks(m, c, x0, x1, y0=0.0, y1=3.3, hole=None):
    y = y0; row = 0
    while y < y1 - .05:
        h = min(.55, y1 - y); x = x0 + (0 if row % 2 else -.35)
        while x < x1 - .02:
            a, b = max(x, x0), min(x + .72 + .2 * ((row * 3 + int(x * 7)) % 2), x1); x = b if b > x0 else x + .8
            if hole and hole((a + b) / 2, y + h / 2): continue
            if b - a > .1: m.box((b - a - .03, h - .03, .36 + R.uniform(-.05, .08)), ((a + b) / 2, y, -.2), c, bevel=.05, seg=1)
        y += h; row += 1
def wallbox(n): m = Model(n, ao=.8); m.box((3, 3.3, .2), (0, 0, -.36), '#20242a', bevel=0); return m
arch = lambda x, y: abs(x) < .88 and (y < 1.5 or (x * x + (y - 1.5) ** 2) < .82)
def frame(m, c, deep='#0c0a18', glow='#2a2050'):
    m.box((1.9, 2.5, .1), (0, 0, -.3), deep, bevel=0); [m.cyl(.14, 1.55, (.98 * k, 0, .0), c, n=10) for k in (-1, 1)]; [m.box((.36, .2, .36), (.98 * k, 0, 0), c, bevel=.04) for k in (-1, 1)]
    m.ring(.98, .15, (0, 1.5, 0), c, arc=180, n=14, m=8); m.box((.34, .42, .3), (0, 2.34, .04), c, bevel=.05)
m = wallbox('wall_hall'); bricks(m, STONE, -1.5, 1.5); [m.ball((.26, .07, .12), (x, y, .02), '#5a9a3f', lumps=.3) for x, y in ((-.8, 2.75), (.5, 1.65), (1.0, 3.25), (-.3, 3.3))]; [m.tube([(x, 3.3, .05), (x + .05, 2.8, .1), (x - .04, 2.3, .06)], [.05, .035, .01], '#4a8a3a', n=5, joint=None) for x in (-1.2, .9, 1.1)]
m = wallbox('gate_hall'); bricks(m, STONE, -1.5, 1.5, hole=arch); frame(m, ('#6a7470', '#b0bab0'))
def torch(c, f): return [m.cyl(.05, .5, (1.28, 1.5, .18), DARKWOOD, n=8, r=(18, 0, 0)), m.ring(.1, .03, (1.28, 1.72, .18), IRON, r=(90, 0, 0), n=10, m=5), m.ball((.1, .17, .1), (1.28, 2.1, .34), c, mat=GLOW), m.ball((.05, .1, .05), (1.28, 2.06, .4), f, mat=GLOW)]
def cave(n, c, gate, extra): 
    global m
    m = wallbox(n)
    for i in range(20):
        x, y = -1.3 + (i % 5) * .65 + .2 * ((i // 5) % 2), .25 + (i // 5) * .85
        if gate and arch(x, y - .2): continue
        m.ball((.5, .55, .34), (x, y, -.18), c, lumps=.3, seed=i * 3 + len(n), n=2)
    extra(m)
    if gate: frame(m, c)
def shards(m, c=('#3a8ae0', '#a8f0ff')): [m.cyl(.11 * k, .75 * k, (x, y, .05), c, top=.01, n=6, bevel=0, r=(rx, 0, rz), mat=GLOW if i % 2 else SHINY) for i, (x, y, k, rx, rz) in enumerate(((-1.25, 0, 1.2, 14, 14), (-1.0, 0, .8, 22, -18), (1.25, .1, 1.3, 10, -12), (1.3, 1.9, .9, 60, 20), (-1.2, 2.3, .8, 70, -20), (1.05, 0, .7, 24, 20)))]
def seams(m): [m.tube([(x, 0, .18), (x + .12, .7, .2), (x - .08, 1.3, .18), (x + .1, 2.0 + .3 * i, .14)], [.07, .05, .045, .01], '#ff7a1e', n=5, mat=GLOW) for i, x in enumerate((-1.25, 1.22))]
cave('wall_crystal', ('#2f4a7a', '#7a9ad0'), False, shards); cave('gate_crystal', ('#2f4a7a', '#8aaae0'), True, shards)
cave('wall_fire', ('#4a2420', '#a0584a'), False, seams); cave('gate_fire', ('#4a2420', '#b06a54'), True, seams)
m = Model('torch', ground=False); m.cyl(.05, .5, (0, 0, .1), DARKWOOD, n=8, r=(18, 0, 0)); m.ring(.1, .03, (0, .36, .2), IRON, r=(90, 0, 0), n=10, m=5); m.ball((.09, .16, .09), (0, .6, .26), '#ffffff', mat=GLOW, joint=sway(4, .4)); m.cyl(.09, .3, (0, .62, .26), '#ffffff', top=.004, n=8, bevel=0, mat=GLOW, joint=sway(6, .5))
m = Model('tile', ground=False, ao=.3); m.box((.96, .2, .96), (0, -.2, 0), '#ffffff', bevel=.04, seg=1)
m = Model('pillar'); m.box((.7, .25, .7), (0, 0, 0), STONE, bevel=.05); m.cyl(.25, 1.5, (0, .25, 0), STONE, n=14); m.cyl(.27, .12, (0, .9, 0), STONE, n=14); m.ball((.24, .16, .24), (.03, 1.74, 0), STONE, lumps=.35)
m = Model('bones'); m.ball((.15, .14, .17), (0, .14, 0), '#efe6d0'); [m.ball(.035, (.055 * k, .16, .15), '#2a2420', n=1) for k in (-1, 1)]; [m.cyl(.03, .4, (x, .03, z), '#e0d6bc', r=(90, ry, 0), n=7) for x, z, ry in ((.3, 0, 30), (-.25, .1, -60))]
m = Model('barrel'); m.lathe([(0, 0), (.22, 0), (.29, .2), (.3, .36), (.28, .52), (.22, .7), (0, .7)], (0, 0, 0), WOOD, n=16); [m.ring(r, .02, (0, y, 0), IRON, r=(90, 0, 0), n=18, m=5, mat=METAL) for r, y in ((.27, .14), (.27, .57))]
m = Model('mush'); [m.cyl(.05 * k, .3 * k, (x, 0, z), '#e8dcc0', n=8) and m.ball((.17 * k, .11 * k, .17 * k), (x, .32 * k, z), '#6ae8c8', mat=GLOW, cut=-.2) for x, z, k in ((0, 0, 1.1), (.24, .08, .7), (-.18, .14, .8))]
m = Model('shard'); [m.cyl(.13 * k, .9 * k, (x, 0, z), ('#3a8ae0', '#b8f4ff'), top=.012, n=6, bevel=0, r=(rx, 0, rz), mat=SHINY) for x, z, k, rx, rz in ((0, 0, 1.3, 0, 0), (.18, .04, .9, 8, -24), (-.2, .05, 1.0, 6, 22), (.03, .18, .7, 28, -4))]
m = Model('spike'); m.cyl(.3, 1.2, (0, 0, 0), ('#3a1c1a', '#9a5a48'), top=.02, n=8); m.cyl(.18, .6, (.34, 0, .1), ('#3a1c1a', '#9a5a48'), top=.02, n=7)
m = Model('lava', ground=False, ao=0); m.cyl(1, .1, (0, -.08, 0), '#4a2018', n=24, bevel=.03); m.cyl(.86, .1, (0, -.06, 0), '#ff7a1e', n=24, bevel=.02, mat=GLOW); m.cyl(.5, .1, (.1, -.05, .1), '#ffc23a', n=20, bevel=.02, mat=GLOW)
# ---- things ----
def chest(n, open_):
    m = Model(n); m.box((1.0, .5, .66), (0, 0, 0), WOOD, bevel=.05); [m.box((.1, .53, .7), (x, 0, 0), GOLD, bevel=.03, mat=METAL) for x in (-.42, .42)]
    b = m.base
    if open_: m.base = Matrix.Translation((0, .5, -.33)) @ Matrix.Rotation(math.radians(-75), 4, 'X') @ Matrix.Translation((0, 0, .33)); 
    else: m.base = Matrix.Translation((0, .5, 0))
    m.cyl(.33, 1.0, (.5, 0, 0), WOOD, n=16, r=(0, 0, 90)); [m.cyl(.345, .1, (x + .05, 0, 0), GOLD, n=16, r=(0, 0, 90), mat=METAL) for x in (-.42, .42)]; m.box((.16, .2, .06), (0, -.08, .34), GOLD, bevel=.03, mat=METAL); m.base = b
    if open_: [m.cyl(.1, .04, (.36 * math.sin(i * 2.1), .48 + .04 * (i % 4), .2 * math.cos(i * 3.1)), GOLD, n=12, r=(20 * math.sin(i), 0, 25 * math.cos(i)), mat=METAL, bevel=.01) for i in range(16)]; m.ball(.1, (.1, .66, .1), '#5ae0ff', mat=GLOW, n=1)
    return m
chest('chest', False); chest('chest_open', True)
m = Model('coin', ground=False); m.cyl(.2, .07, (0, -.035, 0), GOLD, n=16, r=(90, 0, 0), mat=METAL, bevel=.015)
m = Model('gem', ground=False, ao=.2); m.cyl(.2, .22, (0, 0, 0), '#5ae0ff', top=.1, n=6, bevel=0, mat=SHINY); m.cyl(.2, .26, (0, 0, 0), '#3ab0f0', top=.005, n=6, bevel=0, r=(180, 0, 0), mat=SHINY)
def flask(n, c): m = Model(n); m.lathe([(0, 0), (.2, .02), (.29, .18), (.25, .36), (.1, .48), (.09, .62), (.12, .64), (0, .64)], (0, 0, 0), c, n=18, mat=GLOW); m.cyl(.08, .12, (0, .62, 0), WOOD, n=10); m.ball((.05, .1, .03), (.12, .26, .22), '#ffffff', mat=GLOW, n=1)
flask('potion', '#ff4a6a'); flask('oil', '#ffb02a')
m = Model('spring'); m.lathe([(0, 0), (.7, 0), (.78, .3), (.66, .34), (.6, .2), (0, .2)], (0, 0, 0), STONE, n=22); m.cyl(.62, .05, (0, .22, 0), '#6ae8ff', n=22, mat=GLOW); m.cyl(.13, .6, (0, .1, 0), STONE, n=12); m.ball((.24, .12, .24), (0, .74, 0), '#8af0ff', mat=GLOW)
m = Model('slash', ground=False, ao=0); m.ring(.75, .05, (0, 0, 0), '#fff8d0', arc=150, n=18, m=5, mat=GLOW)
m = Model('puff', ground=False, ao=0); m.ball(.3, (0, 0, 0), '#ffffff', lumps=.15, mat=GLOW)
m = Model('ring', ground=False, ao=0); m.ring(1.0, .035, (0, 0, 0), '#ffffff', r=(90, 0, 0), n=36, m=5, mat=GLOW)
# ---- the camp ----
m = Model('tent'); m.roof((1.9, 1.35, 1.7), (0, 0, 0), '#d8643a', r=(0, 90, 0), bevel=.05); m.poly([(-.42, 0), (.42, 0), (0, 1.0)], .05, (0, 0, .96), '#3a2420'); [m.cyl(.035, 1.6, (x, 0, z), WOOD, n=7) for x, z in ((0, .99), (0, -.99))]; [m.box((.16, .02, 1.94), (.3 * k + .1 * k, .74, 0), '#ffe0a8', r=(0, 0, -55 * k), bevel=.008) for k in (-1, 1)]; m.poly([(0, 0), (.4, .1), (0, .22)], .03, (.02, 1.42, .99), '#ffc62e', joint=sway(5, 1.3))
m = Model('fire'); [m.cyl(.07, .7, (.3 * math.cos(a), .04, .3 * math.sin(a)), DARKWOOD, n=8, r=(0, -math.degrees(a), 66)) for a in (0, 1.6, 3.1, 4.7)]; [m.ball((.12, .09, .11), (.46 * math.cos(a), .06, .46 * math.sin(a)), ('#5a5f6a', '#9aa0aa'), lumps=.2, seed=int(a * 3)) for a in [i * .7 for i in range(9)]]
m = Model('flame', ground=False, ao=0); m.ball((.14, .3, .14), (0, .22, 0), '#ff8a1e', mat=GLOW, joint=sway(5)); m.ball((.08, .18, .08), (0, .16, .05), '#ffe06a', mat=GLOW, joint=sway(5)); m.cyl(.1, .3, (0, .3, 0), '#ff8a1e', top=.003, n=8, bevel=0, mat=GLOW, joint=sway(6))
m = Model('mouth', ao=.9); [m.ball((r, h, .9), (x, y, z), ('#3f4a58', '#8f9aa8'), lumps=.28, seed=i, n=3) for i, (x, y, z, r, h) in enumerate(((-1.9, .8, 0, 1.0, 1.5), (1.9, .8, 0, 1.0, 1.5), (0, 3.0, -.1, 1.7, .8), (-2.9, .4, -.3, .9, 1.0), (2.9, .4, -.3, .9, 1.0), (-1.2, 2.3, -.1, .9, .9), (1.2, 2.3, -.1, .9, .9), (0, 1.6, -.9, 2.0, 1.9)))]; m.box((2.0, 2.2, .1), (0, 0, .25), '#0c0a18', bevel=0); frame_z = m.base; m.base = Matrix.Translation((0, 0, .5)); [m.cyl(.16, 1.55, (1.0 * k, 0, 0), ('#7a8480', '#c0cac0'), n=10) for k in (-1, 1)]; m.ring(1.0, .17, (0, 1.5, 0), ('#7a8480', '#c0cac0'), arc=180, n=14, m=8); m.box((.4, .5, .36), (0, 2.34, .04), ('#7a8480', '#c0cac0'), bevel=.05); m.base = frame_z; [m.ball((.5, .09, .4), (x, y, .2), '#4f8a4a', lumps=.3) for x, y in ((-1.4, 3.2), (1.0, 3.6), (2.6, 1.3))]
def lute(m): m.ball((.2, .26, .08), (.15, .55, .32), '#c98a4a', mat=SHINY, r=(0, 0, 40)); m.box((.05, .5, .04), (-.02, .66, .33), DARKWOOD, r=(0, 0, 50), bevel=.01)
def ladle(m): m.cyl(.025, .6, (.42, .3, .25), WOOD, n=6, joint=HAND, r=(20, 0, 0))
biped('bard', 'rabbit', '#5a8ae0', '#4a4a70', hat=cap('#e8584a'), hold=lute); biped('cook', 'bear', '#e8a04a', '#5a4a3a', apron='#fff4e0', hat=chef, hold=ladle); biped('smith', 'badger', '#7a5a8a', '#3f3a4a', apron='#8a5a3a'); biped('mapper', 'owl', '#4a9a8a', '#4a4a5a', scarf='#ffc62e')
m = Model('pot'); m.ball((.3, .24, .3), (0, .62, 0), '#3a3f4a', mat=METAL); m.cyl(.25, .04, (0, .78, 0), '#e8984a', n=16); [m.tube([(.5 * math.cos(a), 0, .5 * math.sin(a)), (0, 1.3, 0)], .025, DARKWOOD, n=5) for a in (.5, 2.6, 4.7)]; m.cyl(.012, .5, (0, .8, 0), IRON, n=5, bevel=0)
save(HERE + '/../assets/models.bin')
