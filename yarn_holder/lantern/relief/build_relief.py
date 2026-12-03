# 金魚の浮き彫りを本体（下半分）の曲面に合成する
import sys, numpy as np, trimesh, manifold3d as mf
from scipy import ndimage as ndi
import os
A, B = float(os.environ.get('RA',57)), float(os.environ.get('RB',66))
fish_ang = 30.0          # 正面からの角度
S  = float(os.environ.get('RS',0.8))                # 図案の縮尺
YC, ZC, XC = [float(v) for v in os.environ.get('RC','-5,-15.2,-20').split(',')]
STEP = 0.25              # 図案上の格子間隔(mm)

Hm = np.load('relief/fish_height.npy'); X0,X1,Y0,Y1,RES = np.load('relief/fish_meta.npy')
k = int(round(STEP/RES)); Hs = ndi.zoom(Hm, RES/STEP, order=1)
ny, nx = Hs.shape
xs = np.linspace(X0, X1, nx); ys = np.linspace(Y1, Y0, ny)
# 端は高さ0に
Hs[:2,:]=0; Hs[-2:,:]=0; Hs[:,:2]=0; Hs[:,-2:]=0
Xg, Yg = np.meshgrid(xs, ys)
Z = ZC + S*(Yg - YC)
R = A*np.sqrt(np.clip(1-(Z/B)**2, 0, 1))
phi = np.radians(-90 + fish_ang) + S*(Xg - XC)/R
P = np.dstack([R*np.cos(phi), R*np.sin(phi), Z])
N = np.dstack([P[...,0]/A**2, P[...,1]/A**2, P[...,2]/B**2]); N /= np.linalg.norm(N, axis=2, keepdims=True)
top = P + N*(Hs[...,None] - 0.03)
bot = P - N*1.0
V = np.concatenate([top.reshape(-1,3), bot.reshape(-1,3)])
idx = np.arange(ny*nx).reshape(ny, nx); off = ny*nx
F = []
a=idx[:-1,:-1]; b=idx[:-1,1:]; c=idx[1:,:-1]; d=idx[1:,1:]
F.append(np.stack([a,c,b],-1).reshape(-1,3)); F.append(np.stack([b,c,d],-1).reshape(-1,3))
F.append(np.stack([a+off,b+off,c+off],-1).reshape(-1,3)); F.append(np.stack([b+off,d+off,c+off],-1).reshape(-1,3))
def side(e):   # 縁の頂点列 e（順番）で側面を張る
    e0, e1 = e[:-1], e[1:]
    return [np.stack([e0, e1, e0+off],-1), np.stack([e1, e1+off, e0+off],-1)]
for e in [idx[0,:], idx[:,-1], idx[-1,::-1], idx[::-1,0]]: F += side(e)
F = np.concatenate(F)
relief = trimesh.Trimesh(V, F, process=False)
if relief.volume < 0: relief.invert()
def to_mf(m): return mf.Manifold(mf.Mesh(vert_properties=np.asarray(m.vertices, np.float32), tri_verts=np.asarray(m.faces, np.uint32)))
body = trimesh.load(sys.argv[1]); body.merge_vertices()
out = to_mf(body) + to_mf(relief)
mesh = out.to_mesh()
res = trimesh.Trimesh(mesh.vert_properties[:,:3], mesh.tri_verts)
res.export(sys.argv[2])
if len(sys.argv) > 3:   # 描画用：盛り上がった所だけの面（すりガラス表現）
    mk = (Hs[:-1,:-1]>0.04)&(Hs[:-1,1:]>0.04)&(Hs[1:,:-1]>0.04)&(Hs[1:,1:]>0.04)
    ft = P + N*(Hs[...,None]+0.02)
    Ff = np.concatenate([np.stack([a,c,b],-1)[mk], np.stack([b,c,d],-1)[mk]])
    fm = trimesh.Trimesh(ft.reshape(-1,3), Ff); fm.remove_unreferenced_vertices(); fm.export(sys.argv[3])
print('ok', res.is_watertight, len(res.faces), [round(v,1) for v in res.extents])
