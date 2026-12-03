# すりガラス風の金魚（v1.3）ハイトマップ（単位 mm）
# 体は小さめ・ひれは細い筋の束で長く上へ流す。浅く平らに盛り上げ、印刷後にやすりで曇らせる想定。
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

RES = 0.12
X0, X1, Y0, Y1 = -76, 74, -42, 46
W, H = int((X1-X0)/RES), int((Y1-Y0)/RES)
yy, xx = np.mgrid[0:H, 0:W]
X = X0 + xx*RES; Y = Y1 - yy*RES
rng = np.random.default_rng(7)

def px(p): return ((p[0]-X0)/RES, (Y1-p[1])/RES)
def cr(pts, k=14, closed=False):
    P = [np.array(p, float) for p in pts]
    P = ([P[-1]] + P + [P[0], P[1]]) if closed else ([P[0]] + P + [P[-1]])
    out = []
    for i in range(1, len(P)-2):
        p0,p1,p2,p3 = P[i-1],P[i],P[i+1],P[i+2]
        for t in np.linspace(0,1,k,endpoint=False):
            out.append(0.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t*t+(-p0+3*p1-3*p2+p3)*t**3))
    out.append(P[-2]); return np.array(out)
def resample(P, n):
    d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]
    t = np.linspace(0, d[-1], n); return np.c_[np.interp(t,d,P[:,0]), np.interp(t,d,P[:,1])]
def poly_mask(pts):
    im = Image.new('L', (W,H), 0); ImageDraw.Draw(im).polygon([px(p) for p in pts], fill=255)
    return np.array(im, float)/255
def strand_mask(P, w0, w1):
    """先細りの線（P: 点列, 太さ w0→w1）"""
    im = Image.new('L', (W,H), 0); d = ImageDraw.Draw(im)
    n = len(P)
    for i in range(n-1):
        w = w0 + (w1-w0)*i/(n-1); r = w/RES/2
        a, b = px(P[i]), px(P[i+1])
        d.line([a,b], fill=255, width=max(1,int(round(2*r))))
        d.ellipse([a[0]-r,a[1]-r,a[0]+r,a[1]+r], fill=255)
    return np.array(im, float)/255

def fish(T, s=1.0, flip=False, strands=True):
    """1匹ぶんの (膜マスク, 筋マスク, 胴ドーム, 細部の彫り) を返す。T=(x,y) 位置, s=縮尺"""
    def tf(pts):
        P = np.array(pts, float)*s
        if flip: P[:,0] *= -1
        return P + np.array(T)
    body = tf(cr([(19,2),(16,8),(9,13),(0,15.5),(-8,14),(-14,9),(-16.5,3),(-15.5,-3),(-11,-9),(-3,-12.5),(6,-11.5),(13,-7.5),(18,-2.5)], 12, True))
    # ひれ：外縁と内縁（付け根→先端）。筋はこの間を補間して流す
    fins = [
     # 下の尾：ふわっと広がって後ろへ流れ、先がやわらかく上へ巻く
     ([(-15,-1),(-25,-3),(-37,-3),(-49,0),(-58,5),(-62,11),(-58,15),(-52,13)],
      [(-13,-7),(-20,-15),(-31,-23),(-46,-27),(-60,-24),(-70,-15),(-72,-3),(-68,8),(-60,14),(-52,13)], 13),
     # 上の尾：大きく上へ翻る
     ([(-15,5),(-21,13),(-27,22),(-30,31),(-28,38),(-22,41),(-17,38)],
      [(-16,1),(-26,5),(-38,11),(-47,20),(-50,31),(-45,40),(-35,44),(-24,43),(-17,38)], 12),
     # 背びれ：後ろ上へなびく
     ([(6,14.5),(2,21),(-4,26),(-12,30),(-19,31),(-23,28)],
      [(-10,13.5),(-13,17),(-16,21),(-20,25),(-23,28)], 7),
     # 胸びれ
     ([(8,-9),(8,-15),(5,-21),(0,-25),(-6,-26)],
      [(3,-10.5),(0,-14),(-2,-18),(-4,-22),(-6,-26)], 5),
     # 腹びれ：長く後ろ下へ
     ([(-5,-12),(-9,-19),(-16,-25),(-25,-29),(-33,-29),(-36,-26)],
      [(-11,-10),(-15,-15),(-20,-20),(-27,-23),(-36,-26)], 6),
    ]
    mem = np.zeros((H,W)); stz = np.zeros((H,W))
    for o, i, n in fins:
        O = resample(cr(tf(o)), 200); I = resample(cr(tf(i)), 200)
        tt = np.linspace(0, 1, len(O))[:,None]
        tg = np.gradient(I, axis=0); nr = np.c_[tg[:,1], -tg[:,0]]; nr /= np.linalg.norm(nr,axis=1,keepdims=True)+1e-9
        Iw = I + nr*0.9*s*np.sin(np.linspace(0, 9*np.pi, len(I)))[:,None]*tt   # 縁をゆらゆら
        m = poly_mask(np.r_[O, Iw[::-1]])
        mem = np.maximum(mem, m)
        if strands:
            for l in np.linspace(0.08, 0.92, n):
                P = (1-l)*O + l*I
                k1 = len(P) - int(len(P)*rng.uniform(0.05, 0.3))
                stz = np.maximum(stz, strand_mask(P[:k1], 1.0*s, 0.5*s))
    bm = poly_mask(body)
    dist = ndi.distance_transform_edt(bm)*RES
    dome = np.clip(dist/(6*s), 0, 1)**0.6           # 縁だけなだらか、中は平ら
    # 細部（彫り）：えら・目・口・うろこ
    det = np.zeros((H,W))
    def sx(x): return T[0] + (-x if flip else x)*s
    def sy(y): return T[1] + y*s
    gill = cr(tf([(11,11),(8.5,5),(8.3,-1),(9.8,-7.5)]))
    det = np.maximum(det, strand_mask(gill, 0.7*s, 0.6*s))
    ex, ey = sx(12.5), sy(4.5); re = np.hypot(X-ex, Y-ey)
    det = np.maximum(det, ((re > 2.0*s) & (re < 2.7*s)).astype(float))
    pupil = re < 1.1*s
    det = np.maximum(det, strand_mask(cr(tf([(17.2,-3.6),(18.6,-4.6),(19.8,-3.6)]),10), 0.55*s, 0.55*s))
    sc = np.zeros((H,W))
    for row in range(-1, 4):
        for col in range(-3, 2):
            cx = sx(col*4.4 + (2.2 if row % 2 else 0) + 1); cy = sy(row*3.4)
            r = np.hypot(X-cx, Y-cy)
            dx = (X-cx) if not flip else (cx-X)
            sc[(np.abs(r-2.3*s) < 0.28) & (dx < -1.0*s)] = 1
    sc *= ndi.binary_erosion(bm > 0.5, iterations=int(2.0*s/RES))
    sc *= ((X > sx(5)) if flip else (X < sx(5)))
    return mem, stz, dome, det, sc, pupil

def compose(parts, base):
    mem, stz, dome, det, sc, pupil = parts
    Hm = mem*0.30*base                                  # ひれの膜（うすく曇る面）
    Hm = np.maximum(Hm, stz*0.50*base)                  # ひれの筋（少し高い＝白く光る線）
    Hm = np.maximum(Hm, dome*0.80*base)                 # 胴（平らな台地）
    Hm -= ndi.gaussian_filter(det, 0.05/RES)*0.30*base
    Hm -= ndi.gaussian_filter(sc, 0.05/RES)*0.18*base
    Hm = np.where(pupil, np.maximum(Hm, 0.95*base), Hm)
    return Hm

main = fish((0, 0))
small = fish((46, -22), s=0.45, flip=True, strands=True)   # 奥の小さな金魚（逆向き・うすく）
Hm = np.maximum(compose(main, 1.0), compose(small, 0.65))

# 泡：口から斜め上へ（細い輪＋中を少し曇らせる）
for (bx, by, br) in [(25, 4, 1.6), (28, 11, 2.2), (26, 19, 2.8), (31, 28, 3.4), (38, 0, 1.2), (34, 37, 2.0)]:
    rb = np.hypot(X-bx, Y-by)
    ring = np.clip(1 - np.abs(rb - br)/0.35, 0, 1)
    Hm = np.maximum(Hm, ring*0.55 + (rb < br)*0.18)
    Hm = np.maximum(Hm, ((np.hypot(X-bx+br*0.35, Y-by-br*0.35) < br*0.22))*0.55)

Hm = ndi.gaussian_filter(Hm, 0.05/RES)
Hm[:3,:]=0; Hm[-3:,:]=0; Hm[:,:3]=0; Hm[:,-3:]=0
np.save('relief/fish_height.npy', Hm.astype(np.float32))
np.save('relief/fish_meta.npy', np.array([X0,X1,Y0,Y1,RES]))

# 確認用：すりガラス風の見え方（盛り上がった所を白く）
frost = np.clip(Hm/0.5, 0, 1)
gy, gx = np.gradient(Hm, RES)
L = np.array([-0.5, 0.6, 0.62]); L /= np.linalg.norm(L)
nrm = np.dstack([-gx*2, gy*2, np.ones_like(Hm)]); nrm /= np.linalg.norm(nrm, axis=2, keepdims=True)
sh = np.clip(nrm @ L, 0, 1)
bg = np.array([0.42, 0.66, 0.86])
img = bg*(1-frost[...,None]*0.75) + np.array([0.93,0.96,1.0])*frost[...,None]*0.75
img *= (0.55 + 0.55*sh[...,None])
Image.fromarray((np.clip(img,0,1)*255).astype(np.uint8)).resize((W//2, H//2)).save('relief/fish_preview.png')
print(W, H, round(float(Hm.min()),2), round(float(Hm.max()),2))
