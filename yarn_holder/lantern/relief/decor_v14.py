# v1.4 の模様：繊細な線の金魚・奥の金魚（すりガラス）・流水の波・水草・出口へ昇る泡
# 本体の曲面を (角度θ, 子午線の長さs) で展開した画像に高さ(mm)を描き、曲面に貼り付けて本体と合成する。
#   python3 relief/decor_v14.py lower v5/a_lower.stl v5/a_lower_deco.stl v5/frost_lower.stl
#   python3 relief/decor_v14.py upper v4/a_upper.stl v5/a_upper_deco.stl v5/frost_upper.stl
import sys, numpy as np, trimesh, manifold3d as mf
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

A, B = 58.0, 60.0
EXIT_TH = 90.0; FISH_TH = -60.0          # 糸出口（背面）と金魚の中心の角度
H_LINE, H_FROST, H_FIN, H_BUB = 0.40, 0.15, 0.10, 0.45
part = sys.argv[1]
Z0, Z1 = (-40.0, 13.3) if part == 'lower' else (16.8, 42.0)
G = 0.1                                   # 展開画像の格子(mm)

def rad(z): return A*np.sqrt(np.clip(1-(z/B)**2, 0, 1))
zz = np.linspace(-B*0.999, B*0.999, 20001)
ss = np.r_[0, np.cumsum(np.hypot(np.diff(rad(zz)), np.diff(zz)))]
def s_of(z): return np.interp(z, zz, ss)
def z_of(s): return np.interp(s, ss, zz)
S0, S1 = s_of(Z0), s_of(Z1)
NR = int((S1-S0)/G) + 1; NC = int(round(2*np.pi*A/G))
s_rows = S0 + np.arange(NR)*G
z_rows = z_of(s_rows); R_rows = rad(z_rows)
th_cols = -np.pi + np.arange(NC)*2*np.pi/NC
Hc = np.zeros((NR, NC), np.float32)      # 高さ
FR = np.zeros((NR, NC), np.float32)      # すりガラス表現用（描画のみ）

# ---------- 小さな作図キャンバス（mm座標・細かい解像度） ----------
class Canvas:
    def __init__(s, x0, x1, y0, y1, res=0.04):
        s.x0, s.x1, s.y0, s.y1, s.r = x0, x1, y0, y1, res
        s.W, s.H = int((x1-x0)/res), int((y1-y0)/res)
        s.h = np.zeros((s.H, s.W), np.float32); s.f = np.zeros((s.H, s.W), np.float32)
    def px(s, p): return ((p[0]-s.x0)/s.r, (s.y1-p[1])/s.r)
    def img(s): return Image.new('L', (s.W, s.H), 0)
    def arr(s, im): return np.array(im, np.float32)/255
    def poly(s, pts):
        im = s.img(); ImageDraw.Draw(im).polygon([s.px(p) for p in pts], fill=255); return s.arr(im)
    def line(s, P, w0, w1=None):
        w1 = w0 if w1 is None else w1
        im = s.img(); d = ImageDraw.Draw(im); n = len(P)
        for i in range(n-1):
            w = w0 + (w1-w0)*i/max(1, n-2); r = w/s.r/2
            a, b = s.px(P[i]), s.px(P[i+1])
            d.line([a, b], fill=255, width=max(1, int(round(2*r))))
            d.ellipse([a[0]-r, a[1]-r, a[0]+r, a[1]+r], fill=255)
        r = w1/s.r/2; b = s.px(P[-1]); d.ellipse([b[0]-r, b[1]-r, b[0]+r, b[1]+r], fill=255)
        return s.arr(im)
    def ring(s, c, r, w):
        im = s.img(); d = ImageDraw.Draw(im); q = s.px(c); R = r/s.r
        d.ellipse([q[0]-R, q[1]-R, q[0]+R, q[1]+R], outline=255, width=max(1, int(round(w/s.r)))); return s.arr(im)
    def disk(s, c, r):
        im = s.img(); d = ImageDraw.Draw(im); q = s.px(c); R = r/s.r
        d.ellipse([q[0]-R, q[1]-R, q[0]+R, q[1]+R], fill=255); return s.arr(im)
    def add(s, m, h, frost=0.0):
        s.h = np.maximum(s.h, m*h)
        if frost: s.f = np.maximum(s.f, m*frost)
    def outline(s, m, w):
        e = ndi.binary_erosion(m > 0.5, iterations=max(1, int(round(w/s.r))))
        return ((m > 0.5) & ~e).astype(np.float32)

def cr(pts, k=16, closed=False):
    P = [np.array(p, float) for p in pts]
    P = ([P[-1]] + P + [P[0], P[1]]) if closed else ([P[0]] + P + [P[-1]])
    out = []
    for i in range(1, len(P)-2):
        p0, p1, p2, p3 = P[i-1], P[i], P[i+1], P[i+2]
        for t in np.linspace(0, 1, k, endpoint=False):
            out.append(0.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t*t+(-p0+3*p1-3*p2+p3)*t**3))
    out.append(P[-2]); return np.array(out)
def resample(P, n):
    d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]
    t = np.linspace(0, d[-1], n); return np.c_[np.interp(t, d, P[:, 0]), np.interp(t, d, P[:, 1])]

rng = np.random.default_rng(11)

# ---------- 金魚（線画＋うっすら曇り） ----------
BODY = [(19,2),(16,8),(9,13),(0,15.5),(-8,14),(-14,9),(-16.5,3),(-15.5,-3),(-11,-9),(-3,-12.5),(6,-11.5),(13,-7.5),(18,-2.5)]
FINS = [  # 外縁, 内縁, 筋の本数（v1.3と同じ形）
 ([(-15,-1),(-25,-3),(-37,-3),(-49,0),(-58,5),(-62,11),(-58,15),(-52,13)],
  [(-13,-7),(-20,-15),(-31,-23),(-46,-27),(-60,-24),(-70,-15),(-72,-3),(-68,8),(-60,14),(-52,13)], 15),
 ([(-15,5),(-21,13),(-27,22),(-30,31),(-28,38),(-22,41),(-17,38)],
  [(-16,1),(-26,5),(-38,11),(-47,20),(-50,31),(-45,40),(-35,44),(-24,43),(-17,38)], 14),
 ([(6,14.5),(2,21),(-4,26),(-12,30),(-19,31),(-23,28)],
  [(-10,13.5),(-13,17),(-16,21),(-20,25),(-23,28)], 9),
 ([(8,-9),(8,-15),(5,-21),(0,-25),(-6,-26)],
  [(3,-10.5),(0,-14),(-2,-18),(-4,-22),(-6,-26)], 6),
 ([(-5,-12),(-9,-19),(-16,-25),(-25,-29),(-33,-29),(-36,-26)],
  [(-11,-10),(-15,-15),(-20,-20),(-27,-23),(-36,-26)], 7),
]
def draw_fish(C, T, s, flip=False, detail=True, hscale=1.0):
    def tf(pts):
        P = np.array(pts, float)*s
        if flip: P[:, 0] *= -1
        return P + np.array(T)
    body = tf(cr(BODY, 12, True))
    bm = C.poly(body)
    for o, i, n in FINS:
        O = resample(cr(tf(o)), 220); I = resample(cr(tf(i)), 220)
        tt = np.linspace(0, 1, len(O))[:, None]
        tg = np.gradient(I, axis=0); nr = np.c_[tg[:, 1], -tg[:, 0]]; nr /= np.linalg.norm(nr, axis=1, keepdims=True)+1e-9
        Iw = I + nr*0.5*s*np.sin(np.linspace(0, 11*np.pi, len(I)))[:, None]*tt
        m = C.poly(np.r_[O, Iw[::-1]]) * (1 - bm)
        fade = np.clip(ndi.distance_transform_edt(m < 0.5)*0 + 1, 0, 1)
        C.add(m, H_FIN*hscale, frost=0.55*hscale)
        if detail:
            C.add(C.outline(m, 0.32), H_LINE)                       # ひれの輪郭
            for l in np.linspace(0.1, 0.9, n):                      # ひれの筋（細く・先は途切れる）
                P = (1-l)*O + l*I
                k1 = len(P) - int(len(P)*rng.uniform(0.08, 0.35))
                C.add(C.line(P[6:k1], 0.34, 0.26)*(1-bm), H_LINE*0.9)
    # 胴
    dist = ndi.distance_transform_edt(bm > 0.5)*C.r
    C.add(bm*np.clip(0.4 + dist/(5*s), 0, 1), H_FROST*hscale*1.6, frost=0.9*hscale)
    if not detail: return
    C.add(C.outline(bm, 0.36), H_LINE)                             # 胴の輪郭
    C.add(C.line(tf(cr([(11,11),(8.5,5),(8.3,-1),(9.8,-7.5)])), 0.32), H_LINE)      # えら
    C.add(C.line(tf(cr([(12.5,10.5),(14.5,8.5),(16,6)])), 0.26), H_LINE*0.8)        # 頭のふくらみ
    ex, ey = tf([(12.5, 4.5)])[0]
    C.add(C.ring((ex, ey), 1.5*s/0.6*0.6, 0.3), H_LINE)             # 目
    C.add(C.disk((ex + 0.15*s/0.6, ey), 0.55), H_LINE)
    C.add(C.line(tf(cr([(17.2,-3.6),(18.6,-4.6),(19.8,-3.6)], 8)), 0.28), H_LINE)   # 口
    # うろこ：細い三日月を密に
    sc = np.zeros_like(C.h)
    inner = ndi.binary_erosion(bm > 0.5, iterations=int(0.7/C.r))
    yy, xx = np.mgrid[0:C.H, 0:C.W]; X = C.x0 + xx*C.r; Y = C.y1 - yy*C.r
    px0 = tf([(8.0, 0)])[0][0]
    for row in range(-12, 13):
        for col in range(-16, 6):
            cx, cy = tf([(col*2.9 + (1.45 if row % 2 else 0), row*2.35 + 0.5)])[0]
            if (cx > px0) != flip and cx != px0: continue
            r = np.hypot(X-cx, Y-cy)
            dx = (X-cx) if not flip else (cx-X)
            sc[(np.abs(r-1.25*s/0.6*0.6/0.6*0.6) < 0.14) & (dx < -0.35)] = 1
    sc *= inner
    C.add(sc, H_LINE*0.85)

# ---------- 水草（細い茎＋輪生の葉） ----------
def draw_plant(C, base, height, lean, seed):
    """ゆらぐ細い葉（リボン状の水草）を数本"""
    r = np.random.default_rng(seed)
    for k in range(5):
        h = height*r.uniform(0.55, 1.0); bx = base[0] + r.uniform(-1.6, 1.6)
        sway = lean + r.uniform(-3, 3)
        pts = [(bx + sway*(t**1.5) + 1.2*np.sin(t*np.pi*1.5 + k), base[1] + h*t) for t in np.linspace(0, 1, 6)]
        P = resample(cr(pts), 160)
        tg = np.gradient(P, axis=0); nr = np.c_[-tg[:, 1], tg[:, 0]]; nr /= np.linalg.norm(nr, axis=1, keepdims=True)
        wdt = 0.55*np.sin(np.linspace(0.15, np.pi*0.92, len(P)))           # 葉の幅（輪郭を2本線で）
        L1 = P + nr*wdt[:, None]; L2 = P - nr*wdt[:, None]
        C.add(C.line(L1, 0.28, 0.22), H_LINE*0.85); C.add(C.line(L2, 0.28, 0.22), H_LINE*0.85)
        C.f = np.maximum(C.f, C.poly(np.r_[L1, L2[::-1]])*0.25)

# ---------- 泡（細い輪＋ハイライト） ----------
def draw_bubble(C, c, r):
    C.add(C.ring(c, r, 0.34 if r < 1.6 else 0.4), H_BUB)
    a = np.linspace(np.radians(105), np.radians(165), 12)
    arc = np.c_[c[0] + 0.62*r*np.cos(a), c[1] + 0.62*r*np.sin(a)]
    if r >= 1.2: C.add(C.line(arc, 0.28), H_BUB*0.8)
    C.f = np.maximum(C.f, C.disk(c, r)*0.12)

# ---------- 展開画像へ貼る ----------
def paste(C, th_c_deg, s_c):
    """作図キャンバスの原点を (θ=th_c, s=s_c) に置き、局所の mm 座標で貼る"""
    th_c = np.radians(th_c_deg)
    r0 = max(0, int((s_c + C.y0 - S0)/G) - 1); r1 = min(NR, int((s_c + C.y1 - S0)/G) + 2)
    for rr in range(r0, r1):
        R = R_rows[rr]
        d = (th_cols - th_c + np.pi) % (2*np.pi) - np.pi
        x = d*R; y = s_rows[rr] - s_c
        ok = (x > C.x0) & (x < C.x1)
        if not ok.any(): continue
        cx = (x[ok] - C.x0)/C.r; cy = (C.y1 - y)/C.r*np.ones(ok.sum())
        Hc[rr, ok] = np.maximum(Hc[rr, ok], ndi.map_coordinates(C.h, [cy, cx], order=1))
        FR[rr, ok] = np.maximum(FR[rr, ok], ndi.map_coordinates(C.f, [cy, cx], order=1))

if part == 'lower':
    # 正面：金魚（主役）＋奥の金魚＋口からの泡
    C = Canvas(-48, 34, -22, 30)
    draw_fish(C, (0, 0), 0.55)
    for (bx, by, br) in [(13, 1.5, 0.6), (14.6, 4.8, 0.85), (13.6, 8.6, 1.1), (15.4, 13.0, 1.35), (14.2, 18.6, 1.6)]:
        draw_bubble(C, (bx, by), br)
    s_fish = s_of(12.4) - 0.55*44 - 0.3
    print('fish center z', round(float(z_of(s_fish)),1), 'bottom z', round(float(z_of(s_fish - 0.55*29 - 0.3)),1))
    paste(C, FISH_TH, s_fish)
    # 奥の小さな金魚（左側・逆向き・すりガラスだけ）
    Cg = Canvas(-26, 8, -12, 16)
    draw_fish(Cg, (0, 0), 0.32, flip=True, detail=False, hscale=0.8)
    paste(Cg, -127, s_of(-2.0))
    # 背面：出口へ昇る泡の列（下から小→大）
    Cb = Canvas(-8, 8, -30, 24)
    for (bx, bz, br) in [(0.5,-26,0.9),(-1.2,-21.5,1.2),(1.4,-16.5,1.5),(-1.5,-10.5,1.8),(1.6,-4,2.1),(-1.7,3,2.4),(1.0,10,2.7)]:
        draw_bubble(Cb, (bx, s_of(bz) - s_of(-8)), br)
    paste(Cb, EXIT_TH, s_of(-8))
    # 水草：左右に2株
    for th, h, lean, sd, sc_ in [(-165, 24, 3, 1, 1.0), (22, 22, -3, 3, 1.0), (150, 14, 2, 5, 1.0)]:
        Cp = Canvas(-12, 12, -1, h + 4)
        draw_plant(Cp, (0, 0), h, lean, sd)
        paste(Cp, th, s_of(-28.0))
    # 流水の波（一周）：波線＋波頭の巻き
    R0 = rad(-33.0); L = 2*np.pi*R0; NP = 13; P = L/NP
    Cw = Canvas(0, L, -6.8, 4.6, res=0.05)
    u = np.linspace(0, L, 6000)
    for k, (amp, off, w) in enumerate([(1.8, 0.0, 0.42), (1.5, -2.3, 0.34), (1.1, -4.4, 0.3)]):
        y = off + amp*np.sin(2*np.pi*u/P - k*0.35)
        Cw.add(Cw.line(np.c_[u, y], w), H_LINE)
    r0 = 2.3
    for j in range(NP):                                  # 波頭がくるりと巻く
        xc = (j + 0.25)*P; c = (xc + 0.9*r0, 1.8 - r0)
        t = np.linspace(0, 2.3*np.pi, 160); rr_ = r0*(1 - 0.78*t/(2.3*np.pi))
        sp = np.c_[c[0] + rr_*np.cos(np.pi/2 - t), c[1] + rr_*np.sin(np.pi/2 - t)]
        Cw.add(Cw.line(np.r_[[[xc - 1.0, 1.75]], sp], 0.36, 0.26), H_LINE)
    th_c = 0.0; sc_w = s_of(-32.4)
    for rr in range(NR):
        y = s_rows[rr] - sc_w
        if y < Cw.y0 or y > Cw.y1: continue
        x = ((th_cols + np.pi) % (2*np.pi))/(2*np.pi)*L
        cx = (x - Cw.x0)/Cw.r; cy = (Cw.y1 - y)/Cw.r*np.ones(NC)
        Hc[rr] = np.maximum(Hc[rr], ndi.map_coordinates(Cw.h, [cy, cx], order=1, mode='grid-wrap'))
else:
    # 上半分：継ぎ目の上に泡をひとつ → 金のハトメ（いちばん上の大きな泡）
    Cb = Canvas(-9, 9, -4, 6)
    draw_bubble(Cb, (-4.9, 0.0), 3.0)
    draw_bubble(Cb, (4.6, 0.6), 1.5)
    paste(Cb, EXIT_TH, s_of(20.2))

Hc = ndi.gaussian_filter(Hc, 0.4)
print('canvas', NR, NC, 'max', float(Hc.max()))

# ---------- 曲面に貼り付けて合成 ----------
def surf(rr, cc):
    z = z_rows[rr][:, None]; R = R_rows[rr][:, None]; th = th_cols[cc][None, :]
    P = np.dstack(np.broadcast_arrays(R*np.cos(th), R*np.sin(th), z)).astype(np.float64)
    N = np.dstack([P[..., 0]/A**2, P[..., 1]/A**2, P[..., 2]/B**2]); N /= np.linalg.norm(N, axis=2, keepdims=True)
    return P, N
def block(r0, r1, c0, c1, ring=False):
    rr = np.arange(r0, r1); cc = np.arange(NC) if ring else np.arange(c0, c1)
    P, N = surf(rr, cc); h = Hc[np.ix_(rr, cc)].copy()
    h[0, :] = 0; h[-1, :] = 0
    if not ring: h[:, 0] = 0; h[:, -1] = 0
    top = P + N*(h[..., None] - 0.03); bot = P - N*1.0
    ny, nx = h.shape; off = ny*nx
    V = np.concatenate([top.reshape(-1, 3), bot.reshape(-1, 3)])
    idx = np.arange(ny*nx).reshape(ny, nx)
    if ring: idx = np.c_[idx, idx[:, :1]]
    a = idx[:-1, :-1]; b = idx[:-1, 1:]; c = idx[1:, :-1]; d = idx[1:, 1:]
    F = [np.stack([a, b, c], -1).reshape(-1, 3), np.stack([b, d, c], -1).reshape(-1, 3),
         np.stack([a+off, c+off, b+off], -1).reshape(-1, 3), np.stack([b+off, c+off, d+off], -1).reshape(-1, 3)]
    def side(e):
        e0, e1 = e[:-1], e[1:]
        return [np.stack([e0, e0+off, e1], -1), np.stack([e1, e0+off, e1+off], -1)]
    edges = [idx[0, :], idx[-1, ::-1]] if ring else [idx[0, :], idx[:, -1], idx[-1, ::-1], idx[::-1, 0]]
    for e in edges: F += side(e)
    m = trimesh.Trimesh(V, np.concatenate(F), process=False)
    if m.volume < 0: m.invert()
    return m

mask = ndi.binary_dilation(Hc > 0.02, iterations=8)
lab, n = ndi.label(mask)
boxes = []
for sl in ndi.find_objects(lab):
    boxes.append([sl[0].start, sl[0].stop, sl[1].start, sl[1].stop])
# 一周する帯（波）は ring、それ以外は重ならないようにまとめる
rings = [b for b in boxes if b[3]-b[2] > NC*0.8]
rest = [b for b in boxes if b[3]-b[2] <= NC*0.8]
merged = True
while merged:
    merged = False
    for i in range(len(rest)):
        for j in range(i+1, len(rest)):
            a, b = rest[i], rest[j]
            if a[0] < b[1]+2 and b[0] < a[1]+2 and a[2] < b[3]+2 and b[2] < a[3]+2:
                rest[i] = [min(a[0], b[0]), max(a[1], b[1]), min(a[2], b[2]), max(a[3], b[3])]; rest.pop(j); merged = True; break
        if merged: break
if rings:
    rg = [min(b[0] for b in rings), max(b[1] for b in rings)]
    for b in rest:   # 波の帯と行が重なる箱は、間に2行あけて切り分ける（重なりは余白だけ）
        if b[0] <= rg[1] and b[1] >= rg[0]:
            assert b[0] > rg[0], ('box below ring', b, rg)
            mid = (b[0] + rg[1])//2
            assert Hc[mid-1:mid+2].max() < 0.02, 'content at split row'
            rg[1] = mid - 1; b[0] = mid + 1
def to_mf(m): return mf.Manifold(mf.Mesh(vert_properties=np.asarray(m.vertices, np.float32), tri_verts=np.asarray(m.faces, np.uint32)))
body = trimesh.load(sys.argv[2]); body.merge_vertices()
out = to_mf(body)
parts = [block(b[0], b[1], b[2], b[3]) for b in rest] + ([block(rg[0], rg[1], 0, 0, ring=True)] if rings else [])
for m in parts:
    out = out + to_mf(m)
mesh = out.to_mesh()
res = trimesh.Trimesh(mesh.vert_properties[:, :3], mesh.tri_verts)
comps = res.split(only_watertight=False)            # 合成で出る面積ゼロの細片を捨てる
res = max(comps, key=lambda c: len(c.faces))
res.export(sys.argv[3])
print('ok', res.is_watertight, len(res.faces), len(parts), [round(v, 1) for v in res.extents])

# 描画用：すりガラスの面（盛り上がり＋曇らせる所）
FRs = ndi.gaussian_filter(FR, 0.6)
rr, cc = np.nonzero(ndi.binary_dilation((FRs > 0.05) | (Hc > 0.05), iterations=1))
if len(rr):
    keep = np.zeros((NR, NC), bool); keep[rr, cc] = True
    P, N = surf(np.arange(NR), np.arange(NC))
    top = P + N*(Hc[..., None] + 0.02)
    idx = np.arange(NR*NC).reshape(NR, NC)
    k = keep[:-1, :-1] & keep[1:, :-1] & keep[:-1, 1:] & keep[1:, 1:]
    a = idx[:-1, :-1][k]; b = idx[:-1, 1:][k]; c = idx[1:, :-1][k]; d = idx[1:, 1:][k]
    alpha = np.clip(np.maximum(FRs, (Hc > 0.25)*1.0), 0, 1).reshape(-1)
    fm = trimesh.Trimesh(top.reshape(-1, 3), np.concatenate([np.stack([a, b, c], -1), np.stack([b, d, c], -1)]), process=False)
    col = np.c_[np.full((len(alpha), 3), 255), (alpha*255)].astype(np.uint8)
    fm.visual.vertex_colors = col
    fm.remove_unreferenced_vertices()
    fm.export(sys.argv[4])
# 確認用の展開図
img = np.clip(1 - np.maximum(Hc/0.45, FRs*0.5), 0, 1)
Image.fromarray((img*255).astype(np.uint8)).resize((NC//3, NR//3)).save(sys.argv[3].replace('.stl', '_flat.png'))
