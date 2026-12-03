// 金魚提灯 Yarn Holder v1.1（50g玉対応）
// part = lower / upper / cap / foot / grommet / assembly / exploded / section
part = "assembly";

/* ===== 主要寸法 ===== */
A      = 54;     // 横半径（外）→ 最大径 108mm
B      = 70;     // 縦半径（外）
wall   = 2.0;
zcut   = 55;     // 上下を平らに切る高さ（45°以内＝サポート不要）
foot_h = 4;
// バヨネット
neck_h = 10;  neck_w = 3;  fit = 0.3;  skirt_w = 2.2;
lugs   = [30, 150, 270];  lug_ang = 14;  lug_h = 3;  run = 35;  gd = 1.4;
// 糸出口（背面上部）
exit_z = 36;   exit_d = 10;   slit_w = 2.2;
// 金魚の彫刻
fish_ang = 35;  fish_z = -24;  fish_s = 1.0;   // 正面からの角度・高さ・倍率
gw = 1.2;  gd_eng = 0.8;                         // 溝の幅・深さ
$fn = 128;
/* ==================== */

Ai = A - wall; Bi = B - wall;
Rn = A;  Rs = Rn + fit;  Rsk = Rs + skirt_w;
eps = 0.01;
function rad(a,b,z) = a*sqrt(max(0, 1 - (z/b)*(z/b)));
module ell(a,b) scale([a,a,b]) sphere(r=1);

// ---------- 2D 線画ユーティリティ ----------
// Catmull-Rom でなめらかに補間
function _cr(p0,p1,p2,p3,t) = 0.5*((2*p1) + (-p0+p2)*t + (2*p0-5*p1+4*p2-p3)*t*t + (-p0+3*p1-3*p2+p3)*t*t*t);
function smooth(p, k=6) = let(n=len(p))
    concat([for (i=[0:n-2], j=[0:k-1]) _cr(p[max(i-1,0)], p[i], p[i+1], p[min(i+2,n-1)], j/k)], [p[n-1]]);
module stroke(p0, w=gw, closed=false) {
    p = smooth(p0);
    n = len(p);
    for (i=[0:n-(closed?1:2)]) hull() { translate(p[i]) circle(d=w, $fn=16); translate(p[(i+1)%n]) circle(d=w, $fn=16); }
}
module ring2d(c, r, w=gw) translate(c) difference() { circle(r=r, $fn=40); circle(r=r-w, $fn=40); }

// ---------- 金魚（一匹・流れる尾びれ） ----------
module fish2d() scale(fish_s) translate([15,0]) {
    // 胴
    stroke([[19,1],[17,6],[11,10],[3,11],[-5,8],[-11,4],[-14,0],[-11,-4],[-4,-8],[4,-10],[12,-8],[17,-4],[19,1]]);
    // 背びれ
    stroke([[6,10.5],[2,16],[-4,17],[-8,14],[-7,6.5]]);
    // 胸びれ・腹びれ
    stroke([[8,-6],[4,-13],[0,-14],[2,-9]]);
    stroke([[-3,-8.5],[-6,-14],[-10,-13]]);
    // えら・目
    stroke([[11,9],[9,4],[9,-2],[11,-7]]);
    ring2d([14,3.5], 2.3);
    // 鱗（控えめに3つ）
    for (c=[[3,2],[-2,-2],[-4,3.5]]) translate(c) intersection() { ring2d([0,0], 3.2); translate([-4,-4]) square([4,8]); }
    // 尾びれ（上）
    stroke([[-13,2],[-19,7],[-27,14],[-36,18],[-45,17],[-50,12],[-46,9],[-40,8],[-33,5],[-24,2],[-15,0]]);
    // 尾びれ（下）
    stroke([[-13,-2],[-18,-8],[-25,-16],[-33,-23],[-43,-25],[-49,-21],[-45,-16],[-38,-12],[-30,-6],[-22,-2],[-15,0]]);
    // 尾の流れ線
    stroke([[-17,1],[-26,7],[-36,12],[-44,13]]);
    stroke([[-17,-1],[-26,-8],[-35,-15],[-44,-20]]);
    stroke([[-18,0],[-27,-1],[-35,-4]]);
}
module front_bubbles2d() translate([15,0]) { ring2d([27,12],2.4); ring2d([31,20],3.0); ring2d([28,29],3.6); ring2d([-30,26],2.2); }

// ---------- 背面：泡の列 ----------
module back_bubbles2d() {
    for (b=[[-5.5,-4,2.0],[5.0,4,2.4],[-6.0,13,2.8],[5.8,22,3.2],[-6.5,31,3.6]]) ring2d([b[0], b[1]], b[2]);
}

// 曲面に投影して彫る（ang=正面(-Y)からの角度, z=中心高さ）
module engrave(ang, z) rotate(ang) intersection() {
    translate([0,0,z]) rotate([90,0,0]) linear_extrude(height=90, convexity=10) children();
    difference() { ell(A+2, B+2); ell(A-gd_eng, B-gd_eng); }
}

// ---------- リブ（窓の部分はとばす） ----------
module rib(z, skip_c=undef, skip_w=0) {
    r = rad(A,B,z) - 0.4;
    translate([0,0,z])
    if (skip_c == undef) rotate_extrude() translate([r,0]) circle(r=1.1, $fn=16);
    else rotate(skip_c + skip_w/2) rotate_extrude(angle=360-skip_w) translate([r,0]) circle(r=1.1, $fn=16);
}

// ---------- 糸出口の位置と向き（背面 = +Y） ----------
er  = rad(A,B,exit_z);
ent = atan2(exit_z/(B*B), er/(A*A));   // 法線の仰角
module at_exit() translate([0, er, exit_z]) rotate([-(90 - ent), 0, 0]) children();  // +Z が外向き法線

// ================= 下半分 =================
band_z0 = neck_h - 7.2;  band_z1 = neck_h - 3.6;
module groove_cut() for (L = lugs) {
    rotate(L - lug_ang/2 - 1) rotate_extrude(angle = run + lug_ang + 2, $fn=192)
        translate([Rn - gd, band_z0]) square([gd + 1, band_z1 - band_z0]);
    rotate(L + run - lug_ang/2 - 2) rotate_extrude(angle = lug_ang + 4, $fn=192)
        translate([Rn - gd, band_z0]) square([gd + 1, neck_h - band_z0 + 1]);
}
module detents() for (L = lugs) rotate(L + lug_ang/2 + 3) rotate_extrude(angle = 2.5, $fn=192)
    translate([Rn - gd - eps, band_z0 + 0.6]) square([0.55, band_z1 - band_z0 - 1.2]);

module lower() {
    difference() {
        union() {
            intersection() { ell(A,B); translate([-100,-100,-zcut]) cube([200,200,zcut]); }
            translate([0,0,-zcut-foot_h]) cylinder(r=rad(A,B,-zcut), h=foot_h+eps);
            difference() { cylinder(r=Rn, h=neck_h); groove_cut(); }
            for (z=[-14,-28,-42]) rib(z, -90 + fish_ang, 112);
        }
        intersection() { ell(Ai,Bi); translate([-100,-100,-zcut+2]) cube([200,200,zcut+eps]); }
        translate([0,0,-1]) cylinder(r=Rn - neck_w, h=neck_h+2);
        engrave(fish_ang, fish_z) fish2d();
        engrave(fish_ang, fish_z) front_bubbles2d();
        translate([0,0,-zcut-foot_h-eps]) difference() { cylinder(r=70, h=0.6); cylinder(r1=rad(A,B,-zcut)-0.6, r2=rad(A,B,-zcut), h=0.6); }
    }
    detents();
}

// ================= 上半分 =================
module upper() {
    difference() {
        union() {
            intersection() { ell(A,B); translate([-100,-100,0]) cube([200,200,zcut]); }
            cylinder(r=Rsk, h=neck_h);
            // 肩（ねじ帯と胴をつなぐ・下面45°）
            rotate_extrude() polygon([[Rs-eps,neck_h-eps],[Rsk,neck_h-eps],[Rsk,neck_h+1.5],[Ai+0.5,neck_h+5],[Ai-1,neck_h+5],[Ai-1,neck_h+3.3]]);
            for (z=[20,32,44]) rib(z, 90, 50);
            // 出口まわりの台座（厚みを足す）
            at_exit() translate([0,0,-3]) cylinder(d=exit_d+9, h=3, $fn=48);
        }
        intersection() { ell(Ai,Bi); translate([-100,-100,neck_h-eps]) cube([200,200,zcut]); }
        translate([0,0,-eps]) cylinder(r=Rs, h=neck_h+eps);
        translate([0,0,-eps]) cylinder(r1=Rs+0.6, r2=Rs, h=0.6);
        translate([0,0,zcut-12]) cylinder(r=rad(Ai,Bi,zcut), h=20);
        // 糸出口：ハトメ用の穴＋座ぐり
        at_exit() { translate([0,0,-10]) cylinder(d=exit_d, h=20, $fn=48);
                    translate([0,0,-0.6]) cylinder(d=exit_d+6.4, h=5, $fn=48); }
        // スリット：出口から下の縁まで
        hull() { at_exit() translate([0,0,-10]) cylinder(d=slit_w, h=20, $fn=16);
                 translate([0, A, -1]) rotate([-90,0,0]) translate([0,0,-15]) cylinder(d=slit_w, h=30, $fn=16); }
        // 背面の泡（スリットの両側）
        engrave(180, 0) back_bubbles2d();
    }
    // ツメ
    for (L = lugs) rotate(L - lug_ang/2) rotate_extrude(angle=lug_ang, $fn=192)
        translate([Rn - gd + 0.4, neck_h - 7.0]) square([Rs - (Rn - gd + 0.4) + 0.5, lug_h]);
}

// ================= 糸出口ハトメ（金） =================
module grommet() difference() {
    union() {
        cylinder(d=exit_d+6, h=1.6, $fn=64);                              // 外のフチ
        translate([0,0,1.6]) cylinder(d1=exit_d+6, d2=exit_d+3, h=1.2, $fn=64);
        translate([0,0,-4]) cylinder(d=exit_d-0.15, h=4+eps, $fn=64);     // 差し込み筒
    }
    translate([0,0,-5]) cylinder(d=exit_d-3, h=10, $fn=64);
    translate([0,0,1.2]) cylinder(d1=exit_d-3, d2=exit_d+1.5, h=1.7, $fn=64);   // 糸があたる面を丸く
    translate([0,0,-4.01]) cylinder(d1=exit_d-1.6, d2=exit_d-3, h=1.4, $fn=64);
    translate([-slit_w/2, 0, -6]) cube([slit_w, 20, 12]);                // スリット用の切れ目
}

// ================= キャップ（金） =================
z1 = Bi*sqrt(1 - pow(35.5/Ai, 2));
module cap() {
    ri1 = 35.5 - 0.4;  ri2 = rad(Ai,Bi,zcut) - 0.35;
    cylinder(r=ri1, h=2.5);
    translate([0,0,2.5]) cylinder(r1=ri1, r2=ri2, h=zcut - z1);
    translate([0,0,2.5 + zcut - z1]) cylinder(r=ri2, h=3);
    translate([0,0,5.5 + zcut - z1]) cylinder(r1=ri2+1.5, r2=ri2-3, h=3);
    // 金具を付けるループ（太め）
    translate([0,0,8.5 + zcut - z1]) {
        translate([0,0,-0.6]) cylinder(r=7, h=3.6);
        translate([0,0,3 + 8]) rotate([90,0,0]) difference() {
            hull() { cylinder(r=8, h=6, center=true); translate([0,-8.5,0]) cube([16,2,6], center=true); }
            cylinder(r=3.5, h=10, center=true);
        }
    }
}
cap_z = z1 - 2.5 - 0.15;

// ================= 足のリング（金） =================
module foot() difference() {
    union() { cylinder(r=rad(A,B,-zcut)+2.6, h=foot_h); translate([0,0,foot_h]) cylinder(r1=rad(A,B,-zcut)+2.6, r2=rad(A,B,-zcut)+0.8, h=1.5); }
    translate([0,0,-1]) cylinder(r=rad(A,B,-zcut)+0.15, h=20);
}

BLUE = [0.45, 0.75, 1.0, 0.55]; GOLD = [0.86, 0.68, 0.22, 1]; YARN = [0.95, 0.92, 0.86, 1];
module yarnball() color(YARN) translate([0,0,-6]) scale([1,1,1.15]) sphere(r=43, $fn=48);
module all(gap=0, yb=true) {
    color(BLUE) lower();
    color(BLUE) translate([0,0,gap]) upper();
    color(GOLD) translate([0,0,cap_z + gap*2]) cap();
    color(GOLD) translate([0,0,-zcut-foot_h - gap]) foot();
    color(GOLD) translate([0,0,gap]) at_exit() translate([0,0,-0.6 + gap/3]) grommet();
    if (yb) yarnball();
}
if (part == "lower") lower();
else if (part == "upper") upper();
else if (part == "cap") cap();
else if (part == "foot") foot();
else if (part == "grommet") grommet();
else if (part == "exploded") all(30, false);
else if (part == "section") difference() { all(0, true); translate([0,-150,-150]) cube(300); }
else all(0, true);
