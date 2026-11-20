# みがわり人形風フィギュア (A1 mini / 単色 / サポートほぼ不要) を SDF で生成
import numpy as np, trimesh
from skimage import measure

H = 0.3  # グリッド解像度(mm)

def ellipsoid(p, c, r):
    q = (p - c) / r
    k0 = np.linalg.norm(q, axis=-1); k1 = np.linalg.norm(q / r, axis=-1)
    return k0 * (k0 - 1.0) / np.maximum(k1, 1e-9)

def capsule(p, a, b, ra, rb=None):
    rb = ra if rb is None else rb
    a, b = np.array(a, float), np.array(b, float)
    pa, ba = p - a, b - a
    h = np.clip((pa @ ba) / (ba @ ba), 0, 1)
    return np.linalg.norm(pa - h[..., None] * ba, axis=-1) - (ra + (rb - ra) * h)

def smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)

def base(p):
    d = ellipsoid(p, np.array([0, 0, 19.0]), np.array([17, 14, 19.0]))          # 胴
    d = smin(d, ellipsoid(p, np.array([0, 0, 43.0]), np.array([18, 15, 15.0])), 5)  # 頭
    for s in (-1, 1):
        d = smin(d, capsule(p, (s*9, 0, 52), (s*19, 1, 70), 6.5, 2.0), 4)    # 耳
        d = smin(d, capsule(p, (s*14, -1, 30), (s*23, -3, 22), 5.0, 4.2), 3)  # 腕
        d = smin(d, capsule(p, (s*8, -2, 6), (s*9, -6, 2), 6.5), 3)           # 足
    return np.maximum(d, -p[..., 2])  # 底面をフラットに

def surface_y(x, z):
    """正面(-y方向)の表面 y 座標を二分法で求める"""
    lo, hi = -40.0, 0.0
    for _ in range(40):
        m = (lo + hi) / 2
        if base(np.array([[x, m, z]]))[0] > 0: lo = m
        else: hi = m
    return hi

def full(p):
    d = base(p)
    # 目 (くぼみ)
    for s in (-1, 1):
        x, z = s * 6.5, 45.0
        y = surface_y(x, z)
        d = np.maximum(d, -ellipsoid(p, np.array([x, y - 0.6, z]), np.array([2.3, 1.8, 2.8])))
    # 口 (小さな横線)
    pts = [(xx, 38.5 + 0.02 * xx * xx) for xx in np.linspace(-3, 3, 7)]
    pts = [(x, surface_y(x, z), z) for x, z in pts]
    for a, b in zip(pts, pts[1:]):
        d = np.maximum(d, -capsule(p, a, b, 0.7))
    # 縫い目 (正面中央の点線) と ステッチの横線
    for z in np.arange(8, 33, 3.2):
        y = surface_y(0, z)
        d = np.maximum(d, -capsule(p, (0, y, z), (0, y, z + 1.6), 0.6))
        d = np.maximum(d, -capsule(p, (-1.4, y + 0.2, z + 0.8), (1.4, y + 0.2, z + 0.8), 0.5))
    return d

xs = np.arange(-34, 34, H); ys = np.arange(-24, 22, H); zs = np.arange(-1, 76, H)
X, Y, Z = np.meshgrid(xs, ys, zs, indexing="ij")
P = np.stack([X, Y, Z], -1)
D = np.concatenate([full(P[i:i+20]) for i in range(0, len(xs), 20)])
v, f, _, _ = measure.marching_cubes(D, 0.0, spacing=(H, H, H))
v += [xs[0], ys[0], zs[0]]
m = trimesh.Trimesh(v, f[:, ::-1])
m.merge_vertices(); m.update_faces(m.nondegenerate_faces()); m.fix_normals()
m.apply_translation([0, 0, -m.bounds[0][2]])
m.export("migawari_doll.stl")
print("watertight", m.is_watertight, "size(mm)", m.extents.round(1), "vol(cm3)", round(m.volume/1000, 1))
