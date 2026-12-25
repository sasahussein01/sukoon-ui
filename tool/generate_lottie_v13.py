#!/usr/bin/env python3
"""Generate Sukoon UI v13 original Lottie animations (hand-authored JSON).

Every animation is an original Sukoon work (seed / petal / island motifs,
Sukoon palette) drawn from primitive shapes — no third-party artwork.
Run: python3 tool/generate_lottie_v13.py
Writes assets/lottie/{error_shake,loading_dots,confetti_burst,seed_growth,
island_pulse,check_draw,bell_ring}.json and validates the structure.
"""
import json, math, os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(ROOT, "assets", "lottie")

# Sukoon palette (lib/src/sukoon/sukoon_tokens.dart), normalized RGBA.
def C(hexs):
    h = hexs.lstrip("#")
    return [round(int(h[i:i+2], 16) / 255, 4) for i in (0, 2, 4)] + [1]

TEAL, TEAL_DEEP, GOLD, GOLD_SOFT = C("0B6552"), C("14493C"), C("B57E24"), C("E4B96E")
ERROR, IVORY, SAGE, MINT = C("B3261E"), C("FFFEF9"), C("5B7268"), C("7FD1B9")
BLUSH, SAND = C("E8A598"), C("D8D0BE")

EASE = {"i": {"x": [0.22], "y": [1]}, "o": {"x": [0.36], "y": [0]}}
EASE_INOUT = {"i": {"x": [0.42], "y": [0]}, "o": {"x": [0.58], "y": [1]}}

def const(v):
    return {"a": 0, "k": v}

def anim(keys, ease=EASE):
    """keys: list of (frame, value)."""
    out = []
    for i, (t, v) in enumerate(keys):
        v = v if isinstance(v, list) else [v]
        kf = {"t": t, "s": v}
        if i < len(keys) - 1:
            nv = keys[i + 1][1]
            kf["e"] = nv if isinstance(nv, list) else [nv]
            kf.update(ease)
        out.append(kf)
    return {"a": 1, "k": out}

def fill(color, opacity=100):
    return {"ty": "fl", "c": const(color), "o": const(opacity)}

def stroke(color, width, opacity=100):
    return {"ty": "st", "c": const(color), "o": const(opacity),
            "w": const(width), "lc": 2, "lj": 2}

def ellipse(w, h, x=0, y=0):
    return {"ty": "el", "p": const([x, y]), "s": const([w, h])}

def rect(w, h, r, x=0, y=0):
    return {"ty": "rc", "p": const([x, y]), "s": const([w, h]), "r": const(r)}

def path(verts, closed=False, tangents=None):
    n = len(verts)
    z = tangents or [[0, 0]] * n
    return {"ty": "sh", "ks": const({"i": z, "o": z, "v": verts, "c": closed})}

def trim(start, end):
    return {"ty": "tm", "s": start, "e": end, "o": const(0), "m": 1}

def group(items, x=100, y=100, scale=None, rot=None, opacity=None):
    tr = {"ty": "tr", "p": const([x, y]), "a": const([0, 0]),
          "s": scale or const([100, 100]), "r": rot or const(0),
          "o": opacity or const(100)}
    return {"ty": "gr", "it": items + [tr], "nm": "g"}

def layer(ind, name, shapes, op, pos=None, rot=None, opacity=None, anchor=None):
    return {"ddd": 0, "ind": ind, "ty": 4, "nm": name, "sr": 1,
            "ks": {"o": opacity or const(100), "r": rot or const(0),
                   "p": pos or const([100, 100, 0]),
                   "a": anchor or const([0, 0, 0]), "s": const([100, 100, 100])},
            "ao": 0, "shapes": shapes, "ip": 0, "op": op, "st": 0, "bm": 0}

def comp(name, op, layers):
    return {"v": "5.7.4", "fr": 30, "ip": 0, "op": op, "w": 200, "h": 200,
            "nm": name, "ddd": 0, "assets": [], "layers": layers}

def pop(t0, t1, peak=112):
    return anim([(t0, [0, 0]), (t1, [peak, peak]), (t1 + 12, [100, 100])])

# ---------------------------------------------------------------- animations
def error_shake():
    shake = anim([(0, [100, 100, 0]), (18, [100, 100, 0]), (22, [88, 100, 0]),
                  (26, [112, 100, 0]), (30, [92, 100, 0]), (34, [108, 100, 0]),
                  (38, [100, 100, 0]), (60, [100, 100, 0])], EASE_INOUT)
    disc = group([ellipse(128, 128), fill(ERROR)], scale=pop(0, 16))
    x1 = group([path([[-26, -26], [26, 26]]), stroke(IVORY, 13),
                trim(const(0), anim([(14, 0), (30, 100)]))])
    x2 = group([path([[26, -26], [-26, 26]]), stroke(IVORY, 13),
                trim(const(0), anim([(22, 0), (38, 100)]))])
    return comp("Sukoon Error Shake", 60, [
        layer(1, "disc", [disc], 60, pos=shake),
        layer(2, "x1", [x1], 60, pos=shake),
        layer(3, "x2", [x2], 60, pos=shake)])

def loading_dots():
    layers, colors = [], [TEAL, GOLD, SAGE]
    for i, color in enumerate(colors):
        x = 62 + i * 38
        bounce = anim([(i * 6, [x, 112]), (i * 6 + 12, [x, 84]),
                       (i * 6 + 24, [x, 112]), (60, [x, 112])], EASE_INOUT)
        squash = anim([(i * 6, [100, 100]), (i * 6 + 12, [88, 112]),
                       (i * 6 + 24, [108, 92]), (60, [100, 100])], EASE_INOUT)
        dot = group([ellipse(26, 26), fill(color)], x=0, y=0, scale=squash)
        layers.append(layer(i + 1, f"dot{i+1}", [dot], 60,
                            pos=anim([(t, v + [0]) for t, v in
                                      [(k["t"], k["s"]) for k in bounce["k"]]],
                                     EASE_INOUT)))
    return comp("Sukoon Loading Dots", 60, layers)

def confetti_burst():
    layers, colors = [], [TEAL, GOLD, MINT, BLUSH, GOLD_SOFT, SAGE]
    for i in range(16):
        ang = math.radians(i * 22.5 + (i % 3) * 7)
        dist = 62 + (i % 4) * 12
        ex, ey = 100 + dist * math.cos(ang), 100 + dist * math.sin(ang) + 26
        delay = (i % 4) * 3
        pos = anim([(0, [100, 100, 0]), (delay, [100, 100, 0]),
                    (delay + 34, [round(ex, 1), round(ey - 18, 1), 0]),
                    (90, [round(ex, 1), round(ey + 34, 1), 0])])
        rot = anim([(0, 0), (90, 180 + i * 40)], EASE_INOUT)
        fade = anim([(0, 0), (delay + 4, 100), (64, 100), (88, 0)])
        shape = rect(11, 6, 2) if i % 2 == 0 else ellipse(9, 9)
        piece = group([shape, fill(colors[i % len(colors)])], x=0, y=0, rot=rot)
        layers.append(layer(i + 1, f"piece{i+1}", [piece], 90, pos=pos, opacity=fade))
    core = group([ellipse(30, 30), fill(GOLD)],
                 scale=anim([(0, [0, 0]), (10, [130, 130]), (24, [0, 0]), (90, [0, 0])]))
    layers.append(layer(17, "seed_flash", [core], 90))
    return comp("Sukoon Confetti Burst", 90, layers)

def seed_growth():
    soil = group([ellipse(120, 26, 0, 58), fill(SAND)], scale=pop(0, 14, 106))
    stem = group([path([[0, 56], [2, 18], [0, -22]]), stroke(TEAL, 9),
                  trim(const(0), anim([(10, 0), (44, 100)]))])
    leaf_l = group([ellipse(52, 26), fill(TEAL)], x=74, y=66, rot=const(-32),
                   scale=anim([(38, [0, 0]), (58, [112, 112]), (70, [100, 100]), (90, [100, 100])]))
    leaf_r = group([ellipse(52, 26), fill(MINT)], x=126, y=58, rot=const(32),
                   scale=anim([(46, [0, 0]), (66, [112, 112]), (78, [100, 100]), (90, [100, 100])]))
    seed = group([ellipse(20, 26), fill(GOLD)], x=100, y=140,
                 scale=anim([(0, [0, 0]), (12, [110, 110]), (26, [100, 100]),
                             (44, [70, 70]), (90, [70, 70])]))
    sprout = group([ellipse(16, 16), fill(GOLD_SOFT)], x=100, y=72,
                    scale=anim([(52, [0, 0]), (72, [120, 120]), (84, [100, 100]), (90, [100, 100])]))
    return comp("Sukoon Seed Growth", 90, [
        layer(1, "soil", [soil], 90), layer(2, "stem", [stem], 90),
        layer(3, "leaf_start", [leaf_l], 90), layer(4, "leaf_end", [leaf_r], 90),
        layer(5, "seed", [seed], 90), layer(6, "sprout", [sprout], 90)])

def island_pulse():
    layers = []
    for i in range(3):
        d = i * 20
        ring = group([ellipse(84, 84), stroke(MINT, 5)], scale=anim(
            [(d, [60, 60]), (d + 40, [190, 190]), (90, [190, 190])]),
            opacity=anim([(d, 70), (d + 40, 0), (90, 0)]))
        layers.append(layer(i + 1, f"ring{i+1}", [ring], 90))
    pill = group([rect(104, 38, 19), fill(TEAL_DEEP)],
                 scale=anim([(0, [100, 100]), (15, [106, 112]), (30, [100, 100]),
                             (45, [106, 112]), (60, [100, 100]), (75, [106, 112]),
                             (90, [100, 100])], EASE_INOUT))
    dot = group([ellipse(15, 15), fill(GOLD_SOFT)], x=72,
                scale=anim([(0, [100, 100]), (15, [140, 140]), (30, [100, 100]),
                            (45, [140, 140]), (60, [100, 100]), (75, [140, 140]),
                            (90, [100, 100])], EASE_INOUT))
    bar = group([rect(44, 9, 4.5), fill(IVORY, 85)], x=112)
    layers += [layer(4, "island_pill", [pill], 90),
               layer(5, "island_dot", [dot], 90),
               layer(6, "island_bar", [bar], 90)]
    return comp("Sukoon Island Pulse", 90, layers)

def check_draw():
    ring = group([ellipse(132, 132), stroke(TEAL, 10),
                  trim(const(0), anim([(0, 0), (34, 100)]))], rot=const(-90))
    check = group([path([[-34, 2], [-11, 26], [38, -28]]), stroke(GOLD, 13),
                   trim(const(0), anim([(26, 0), (52, 100)]))])
    dot = group([ellipse(14, 14), fill(GOLD)], x=100, y=34,
                scale=anim([(30, [0, 0]), (42, [130, 130]), (54, [100, 100]), (60, [100, 100])]))
    return comp("Sukoon Check Draw", 60, [
        layer(1, "ring", [ring], 60), layer(2, "check", [check], 60),
        layer(3, "seed_dot", [dot], 60)])

def bell_ring():
    swing = anim([(0, 0), (8, 16), (18, -14), (28, 10), (38, -7),
                  (48, 4), (58, -2), (68, 0), (90, 0)], EASE_INOUT)
    bell_path = path([[-38, 34], [-34, -6], [-16, -34], [16, -34],
                      [34, -6], [38, 34]], closed=True)
    bell = group([bell_path, fill(GOLD)], x=0, y=6)
    rim = group([rect(88, 13, 6.5, 0, 40), fill(TEAL_DEEP)], x=0, y=6)
    knob = group([ellipse(17, 17, 0, -44), fill(TEAL)], x=0, y=6)
    clapper = group([ellipse(19, 19, 0, 58), fill(TEAL_DEEP)], x=0, y=6)
    layers = [layer(1, "bell", [bell, rim, knob, clapper], 90,
                    pos=const([100, 62, 0]), rot=swing)]
    for i, (x, flip) in enumerate([(38, -1), (162, 1)]):
        arc = group([path([[0, -26], [flip * 14, 0], [0, 26]]),
                     stroke(MINT, 7)], x=x,
                    opacity=anim([(6, 0), (16, 100), (30, 0), (40, 100),
                                  (54, 0), (90, 0)], EASE_INOUT))
        layers.append(layer(2 + i, f"sound_arc{i+1}", [arc], 90))
    return comp("Sukoon Bell Ring", 90, layers)

ANIMS = {"error_shake": error_shake, "loading_dots": loading_dots,
         "confetti_burst": confetti_burst, "seed_growth": seed_growth,
         "island_pulse": island_pulse, "check_draw": check_draw,
         "bell_ring": bell_ring}

def validate(name, d):
    assert set(d) >= {"v", "fr", "ip", "op", "w", "h", "nm", "layers"}, name
    assert d["fr"] > 0 and d["op"] > d["ip"] and d["layers"], name
    for l in d["layers"]:
        assert l["ty"] == 4 and l["shapes"] and "ks" in l, (name, l.get("nm"))
        for g in l["shapes"]:
            assert g["ty"] == "gr" and g["it"][-1]["ty"] == "tr", name

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for name, fn in ANIMS.items():
        data = fn()
        validate(name, data)
        text = json.dumps(data, separators=(",", ":"))
        json.loads(text)  # must round-trip
        with open(os.path.join(OUT, name + ".json"), "w") as f:
            f.write(text + "\n")
        print(f"{name}.json  layers={len(data['layers'])} frames={data['op']} "
              f"bytes={len(text)}")
    print("OK: 7 original Sukoon Lottie animations generated + validated")
