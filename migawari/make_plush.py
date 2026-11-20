# 写真のぬいぐるみを参考にしたフィギュア (A1 mini / 単色)
import numpy as np, trimesh
from skimage import measure
from make_doll_lib import ellipsoid, capsule, smin

H = 0.3

def base(p):
    d = ellipsoid(p, np.array([0, 6, 18.0]), np.array([20, 22, 18.0]))               # 胴 (前後に長め)
    d = smin(d, ellipsoid(p, np.array([0, -4, 46.0]), np.array([26, 22, 19.0])), 7)   # 大きな頭
    d = smin(d, capsule(p, (0, 20, 9), (0, 38, 1.5), 8.0, 1.8), 5)                   # とがったしっぽ
    for s in (-1, 1):
        d = smin(d, capsule(p, (s*16, 6, 57), (s*18.5, 8, 63), 7.5, 4.0), 4)    # 小さな丸三角の耳 (頭の後ろ寄り)
        d = smin(d, capsule(p, (s*19, -6, 28), (s*23, -14, 22), 5.5, 5.0), 3) # 短い腕
        d = smin(d, capsule(p, (s*12, -4, 6), (s*13, -20, 5), 7.0, 6.5), 4)   # 前に出た足
    return np.maximum(d, -p[..., 2])

def surf(x, z):  # 正面方向の表面
    lo, hi = -45.0, 5.0
    for _ in range(40):
        m = (lo + hi) / 2
        if base(np.array([[x, m, z]]))[0] > 0: lo = m
        else: hi = m
    return np.array([x, hi, z])

def surf_top(x, y):  # 上方向の表面
    lo, hi = 80.0, 30.0
    for _ in range(40):
        m = (lo + hi) / 2
        if base(np.array([[x, y, m]]))[0] > 0: lo = m
        else: hi = m
    return np.array([x, y, hi])

def cut(d, p, pts, r):
    for a, b in zip(pts, pts[1:]):
        d = np.maximum(d, -capsule(p, a, b, r))
    return d

def full(p):
    d = base(p)
    for s in (-1, 1):
        # 閉じた目 (∩ 形、顔の両サイド寄り)
        t = np.linspace(np.radians(10), np.radians(170), 14)
        d = cut(d, p, [surf(s*15 + 4.5*np.cos(t[i]), 49 + 6*np.sin(t[i])) for i in range(len(t))], 0.9)
        # ほっぺ (盛り上がった楕円)
        c = surf(s*20.5, 43.5)
        d = smin(d, ellipsoid(p, c + [0, 0.9, 0], np.array([3.4, 2.0, 4.6])), 0.6)
    # 横に広い口 (中央が少し山になる波線)
    xs = np.linspace(-20, 20, 40)
    zs = 39.5 + 0.006*xs**2 + 1.6*np.exp(-(xs - 2)**2 / 25)
    d = cut(d, p, [surf(x, z) for x, z in zip(xs, zs)], 0.75)
    # 口の下のしわ
    for x in np.linspace(-12, 12, 7):
        z0 = 39.5 + 0.006*x**2 + 1.6*np.exp(-(x - 2)**2 / 25)
        d = cut(d, p, [surf(x*1.0, z0 - 2.0), surf(x*0.9, z0 - 5.5)], 0.4)
    # 頭のてっぺんの縫い目
    d = cut(d, p, [surf_top(0, y) for y in np.linspace(-18, 14, 12)], 0.5)
    # おなかの白い部分の輪郭
    t = np.linspace(np.radians(-200), np.radians(20), 40)
    d = cut(d, p, [surf(x, z) for x, z in zip(13*np.cos(t), 17 + 11*np.sin(t))], 0.6)
    return d

if __name__ == "__main__":
    xs = np.arange(-35, 35, H); ys = np.arange(-32, 41, H); zs = np.arange(-1, 70, H)
    X, Y, Z = np.meshgrid(xs, ys, zs, indexing="ij")
    P = np.stack([X, Y, Z], -1)
    D = np.concatenate([full(P[i:i+12]) for i in range(0, len(xs), 12)])
    v, f, _, _ = measure.marching_cubes(D, 0.0, spacing=(H, H, H))
    v += [xs[0], ys[0], zs[0]]
    m = trimesh.Trimesh(v, f[:, ::-1]); m.merge_vertices(); m.update_faces(m.nondegenerate_faces()); m.remove_unreferenced_vertices(); m.fix_normals()
    m.apply_translation([0, 0, -m.bounds[0][2]])
    m.export("plush_figure.stl")
    print("watertight", m.is_watertight, "size", m.extents.round(1), "vol cm3", round(m.volume/1000, 1))
