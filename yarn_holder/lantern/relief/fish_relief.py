# 琉金の浮き彫りハイトマップ（単位 mm）
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as ndi

RES = 0.15                      # mm / px
X0, X1, Y0, Y1 = -72, 32, -44, 36
W, H = int((X1-X0)/RES), int((Y1-Y0)/RES)
def px(p): return ((p[0]-X0)/RES, (Y1-p[1])/RES)

def cr(pts, k=12, closed=False):
    P = [np.array(p, float) for p in pts]
    if closed: P = [P[-1]] + P + [P[0], P[1]]
    else: P = [P[0]] + P + [P[-1]]
    out = []
    for i in range(1, len(P)-2):
        p0,p1,p2,p3 = P[i-1],P[i],P[i+1],P[i+2]
        for t in np.linspace(0,1,k,endpoint=False):
            out.append(0.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t*t+(-p0+3*p1-3*p2+p3)*t**3))
    out.append(P[-2]); return [tuple(p) for p in out]

def mask_poly(pts, blur=0):
    im = Image.new('F', (W,H), 0); d = ImageDraw.Draw(im); d.polygon([px(p) for p in pts], fill=1.0)
    a = np.array(im)
    return ndi.gaussian_filter(a, blur/RES) if blur else a
def lines(paths, width, blur=0.12):
    im = Image.new('F', (W,H), 0); d = ImageDraw.Draw(im)
    for pth, w in paths:
        q = [px(p) for p in pth]
        d.line(q, fill=1.0, width=max(1,int(round((w or width)/RES))), joint='curve')
        r = (w or width)/RES/2
        for e in (q[0], q[-1]): d.ellipse([e[0]-r,e[1]-r,e[0]+r,e[1]+r], fill=1.0)
    return ndi.gaussian_filter(np.array(im), blur/RES)
def wavy(pts, amp, freq):
    # 輪郭に細かいフリルを付ける
    P = np.array(pts); out = [P[0]]
    for i in range(1, len(P)-1):
        t = P[i+1]-P[i-1]; nrm = np.array([-t[1], t[0]]); nrm /= (np.linalg.norm(nrm)+1e-9)
        out.append(P[i] + nrm*amp*np.sin(i*freq))
    out.append(P[-1]); return [tuple(p) for p in out]

# ---------- 形 ----------
body = cr([(21,1.5),(18,7),(11,12.5),(2,17),(-7,16.5),(-14,12),(-19,6),(-20,1),(-18,-4),(-11,-11),(-1,-14.5),(9,-12),(16,-6.5),(20.5,-2)], 10, True)
# ひれは「外側の縁」と「内側の縁」（付け根→先端）で定義し、筋は2本の縁の間を補間して流す
def resample(path, n):
    P = np.array(path); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]
    t = np.linspace(0, d[-1], n); return np.c_[np.interp(t,d,P[:,0]), np.interp(t,d,P[:,1])]
FINS = {  # name: (outer, inner, 高さ, 筋の本数, フリル)
 'tail_lo':  ([(-17,0),(-22,-8),(-28,-17),(-36,-26),(-45,-33),(-55,-37),(-61,-34)],
              [(-14,-6),(-17,-14),(-22,-23),(-30,-31),(-40,-36),(-50,-38.5),(-61,-34)], 0.30, 9, 0.6),
 'tail_mid': ([(-18,3),(-28,0),(-39,-3),(-50,-6),(-60,-11),(-67,-19),(-66,-26)],
              [(-17,-3),(-25,-9),(-34,-15),(-44,-21),(-55,-25),(-66,-26)], 0.45, 11, 0.6),
 'tail_up':  ([(-18,5),(-24,12),(-33,18),(-44,21),(-54,19.5),(-61,14),(-65,6)],
              [(-18,0),(-28,1),(-38,1.5),(-48,2.5),(-57,4),(-65,6)], 0.6, 12, 0.6),
 'dorsal':   ([(5,16.5),(2,22),(-4,27),(-12,30),(-20,29),(-26,24)],
              [(-13,16),(-16,18),(-20,20),(-23,22),(-26,24)], 0.45, 9, 0.3),
 'pect':     ([(10,-8),(10,-14),(7,-20),(2,-25),(-5,-28)],
              [(5,-11),(2,-15),(-1,-19),(-3,-24),(-5,-28)], 0.4, 6, 0.3),
 'pelvic':   ([(-2,-13.5),(-5,-19),(-9,-25),(-15,-29)],
              [(-7,-13.5),(-9,-18),(-12,-24),(-15,-29)], 0.35, 4, 0.15),
 'anal':     ([(-12,-11),(-14,-16),(-18,-21),(-23,-23)],
              [(-16,-9),(-18,-13),(-20,-18),(-23,-23)], 0.3, 3, 0.15),
}
fin_layers = []
for name,(o,i,h,n,fr) in FINS.items():
    O = resample(cr(o,12), 140); I = resample(cr(i,12), 140)
    tt = np.linspace(0,1,len(O))[:,None]
    tg = np.gradient(O, axis=0); nr = np.c_[-tg[:,1], tg[:,0]]; nr /= np.linalg.norm(nr,axis=1,keepdims=True)+1e-9
    Ow = O + nr*fr*np.sin(np.linspace(0, 11*np.pi, len(O)))[:,None]*tt**1.5
    poly = [tuple(p) for p in Ow] + [tuple(p) for p in I[::-1]]
    rays_i = [([tuple(p) for p in ((1-l)*Ow + l*I)[3:-8]], 0.75) for l in np.linspace(0.14, 0.86, max(2, int(n*0.45)))]
    fin_layers.append((mask_poly(poly + [poly[0]]), h, rays_i))
fin_h = np.zeros((H,W)); fin_m = np.zeros((H,W)); ray_m = np.zeros((H,W))
for m,h,rp in fin_layers:                      # 後に書いたひれが上に重なる
    ms = ndi.gaussian_filter(m, 0.18/RES)
    fin_h = fin_h*(1-ms) + h*ms
    ray_m = ray_m*(1-ms) + lines(rp, 0.75, 0.12)*m
    fin_m = np.maximum(fin_m, m)
fin_h = ndi.gaussian_filter(fin_h, 0.06/RES)

# 胴：ふっくらしたドーム
body_m = mask_poly(body + [body[0]])
dist = ndi.distance_transform_edt(body_m) * RES
dome = np.sqrt(np.clip(dist/ (dist.max()), 0, 1))
dome = ndi.gaussian_filter(dome, 0.25/RES)

# うろこ（三日月をずらして並べる）
scale_m = np.zeros((H,W)); yy, xx = np.mgrid[0:H,0:W]
X = X0 + xx*RES; Y = Y1 - yy*RES
for row in range(-8, 9):
    for col in range(-10, 7):
        cx = col*3.8 + (1.9 if row%2 else 0) - 2; cy = row*3.0
        r = np.hypot(X-cx-0.0, Y-cy)
        ring = (np.abs(r-2.2) < 0.38) & (X < cx-0.3)
        scale_m[ring] = 1
scale_m = ndi.gaussian_filter(scale_m, 0.08/RES)
head_cut = (X > 9.5) | (X < -16)
scale_m[head_cut] = 0
scale_m *= ndi.gaussian_filter(ndi.binary_erosion(body_m>0.5, iterations=int(1.2/RES)).astype(float), 0.3/RES)

# えらぶた・目・口
gill = lines([(cr([(12,11),(9.6,5),(9.4,-1),(10.8,-8)], 14), 0.8)], 0.8)
ex, ey = 14.2, 4.3
re = np.hypot(X-ex, Y-ey)
eye_ball = np.clip(1 - (re/2.6)**2, 0, 1)**0.5
eye_ring = ((re > 2.6) & (re < 3.4)).astype(float)
hl = np.hypot(X-ex-0.8, Y-ey-0.9) < 0.9
mouth = lines([(cr([(18.3,-3.4),(19.7,-4.3),(20.9,-3.3)], 10), 0.7)], 0.7)

# ---------- 高さを合成（+ が盛り上がり） ----------
Hm = np.zeros((H,W))
Hm = np.maximum(Hm, fin_h)                           # ひれの膜（重なり）
Hm -= ray_m*0.2                                     # ひれの筋
Hm = np.maximum(Hm, dome*1.35)                       # 胴
Hm -= scale_m*0.2 * np.clip(dome*2.2-0.7,0,1)                      # うろこ
Hm -= gill*0.3
Hm -= ndi.gaussian_filter(eye_ring, 0.06/RES)*0.35
Hm = np.maximum(Hm, (dome>0)*(1.0 + eye_ball*0.9))  if False else Hm
Hm = np.where(re < 2.6, np.maximum(Hm, 1.25 + eye_ball*0.55), Hm)
Hm = np.where(hl, Hm - 0.25, Hm)
Hm -= mouth*0.25

# 泡（ぷっくり）
for (bx,by,br) in [(27,6,2.2),(29,13,2.8),(27,21,3.4)]:
    rb = np.hypot(X-bx, Y-by)
    Hm = np.maximum(Hm, np.clip(1-(rb/br)**2,0,1)**0.5 * 0.9)
    Hm -= ((np.abs(rb-br*0.55) < 0.18) & (X-bx < -0.2) & (Y-by > 0.2)) * 0.15   # ハイライト

Hm = ndi.gaussian_filter(Hm, 0.05/RES)
np.save('fish_height.npy', Hm.astype(np.float32))
np.save('fish_meta.npy', np.array([X0,X1,Y0,Y1,RES]))

# 確認用：陰影図
gy, gx = np.gradient(Hm, RES)
L = np.array([-0.5, 0.6, 0.62]); L /= np.linalg.norm(L)
nrm = np.dstack([-gx*3, gy*3, np.ones_like(Hm)]); nrm /= np.linalg.norm(nrm, axis=2, keepdims=True)
sh = np.clip((nrm @ L), 0, 1)
img = (np.dstack([0.55+0.0*sh, 0.78+0*sh, 0.98+0*sh]) * (0.35 + 0.75*sh[...,None]))
img = np.clip(img + (Hm>0.02)[...,None]*0.04, 0, 1)
Image.fromarray((img*255).astype(np.uint8)).resize((W*2//3*2, H*2//3*2)).save('fish_preview.png')
print(W, H, Hm.min(), Hm.max())
