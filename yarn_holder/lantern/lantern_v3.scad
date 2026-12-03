// 金魚提灯 Yarn Holder v1.2 — 参考イメージ寄せ（まるい提灯・琉金・金の飾り）
// part = lower / upper / cap / crown / base / grommet / assembly / exploded
//        a_cap / a_crown / a_base / a_grommet / a_fishfill （組み立て位置で書き出し）
part = "assembly";

/* ===== 主要寸法 ===== */
A      = 57;     // 横半径（外）→ 最大径 114mm
B      = 66;     // 縦半径（外）
wall   = 2.0;
zcut   = 50;     // 上下を平らに切る高さ（45°以内）
foot_h = 4;
zs     = 16;     // 上下の分かれ目の高さ（赤道より上にして金魚を大きく）
neck_h = 10;  neck_w = 3;  fit = 0.3;  skirt_w = 2.2;
lugs   = [30, 150, 270];  lug_ang = 14;  lug_h = 3;  run = 35;  gd = 1.4;
exit_z = 35;   exit_d = 10;   slit_w = 2.2;
fish_ang = 30;  fish_z = -22;  fish_s = 1.0;
fish_mode = "lines";   // lines = 線彫り / relief = 浮き彫りを別途合成（金魚と泡を省いた本体を出力）
gw = 1.2;  gd_eng = 0.8;
$fn = 128;
/* ==================== */

Ai = A - wall; Bi = B - wall;
Rn = rad(A,B,zs);  Rs = Rn + fit;  Rsk = Rs + skirt_w;
eps = 0.01;
function rad(a,b,z) = a*sqrt(max(0, 1 - (z/b)*(z/b)));
module ell(a,b) scale([a,a,b]) sphere(r=1);
top_r  = rad(Ai,Bi,zcut);      // 上の口（内側）の半径
bot_r  = rad(A,B,-zcut);       // 足の半径

// ---------- 2D 線画 ----------
function _cr(p0,p1,p2,p3,t) = 0.5*((2*p1) + (-p0+p2)*t + (2*p0-5*p1+4*p2-p3)*t*t + (-p0+3*p1-3*p2+p3)*t*t*t);
function smooth(p, k=6) = let(n=len(p))
    concat([for (i=[0:n-2], j=[0:k-1]) _cr(p[max(i-1,0)], p[i], p[i+1], p[min(i+2,n-1)], j/k)], [p[n-1]]);
module stroke(p0, w=gw) { p = smooth(p0); for (i=[0:len(p)-2]) hull() { translate(p[i]) circle(d=w, $fn=12); translate(p[i+1]) circle(d=w, $fn=12); } }

// ---------- 琉金（ちょっとまるく・かわいく） ----------
module fish2d() scale(fish_s) translate([19,0]) {
    stroke([[18,1],[16,7],[10,11.5],[2,13],[-6,11],[-12,6],[-15,1],[-13,-4],[-7,-9],[1,-11.5],[10,-10],[16,-5],[18,1]]); // 胴
    stroke([[11,10.5],[9,4],[9.5,-3],[11.5,-8.5]]);                                    // えら
    difference() { translate([13.2,4]) circle(r=2.7, $fn=32); translate([14.1,5]) circle(r=0.9, $fn=16); } // 目
    stroke([[15.6,-3.6],[17,-4.3],[18.1,-3.3]], 1.0);                                   // 口
    for (c=[[3,4],[-2,0],[3,-4],[-7,4],[-7,-3]]) translate(c) intersection() {          // うろこ
        difference() { circle(r=2.6,$fn=24); circle(r=2.6-1.0,$fn=24); } translate([-3,-3]) square([3,6]); }
    stroke([[4,12.8],[1,18],[-5,21.5],[-12,20.5],[-10,15],[-9,10.5]]);                  // 背びれ
    stroke([[0,13.5],[-5,18.5]], 0.9); stroke([[-4,12.5],[-9,17.5]], 0.9);
    stroke([[7,-9.5],[5,-15],[0,-18.5],[-1.5,-14.5],[2,-10.8]]);                        // 胸びれ
    stroke([[-4,-10.8],[-8,-17],[-12.5,-16],[-9.5,-10.5]]);                             // 腹びれ
    // 尾びれ（長く流れる二枚）
    stroke([[-14,3],[-21,9],[-30,15],[-40,18],[-50,15],[-56,8],[-50,6.5],[-43,5],[-35,2.5],[-26,0.5]]);
    stroke([[-14,-3],[-21,-10],[-28,-19],[-37,-26],[-47,-28],[-55,-23],[-50,-19],[-44,-14],[-36,-8],[-27,-2],[-26,0.5]]);
    stroke([[-18,1],[-28,7],[-38,12],[-48,12.5]], 0.9);
    stroke([[-18,0],[-30,2],[-41,3]], 0.9);
    stroke([[-18,-1],[-27,-8],[-36,-15],[-46,-21]], 0.9);
    stroke([[-19,-2],[-28,-13],[-36,-21]], 0.9);
}
module waves2d() for (k=[0,1]) translate([0,-k*5.5]) stroke([for (x=[-44:4:44]) [x, 2.2*sin(x*360/16 + k*90)]], 1.1);

module engrave(ang, z) rotate(ang) intersection() {
    translate([0,0,z]) rotate([90,0,0]) linear_extrude(height=90, convexity=10) children();
    difference() { ell(A+2, B+2); ell(A-gd_eng, B-gd_eng); }
}
// ぷっくりした泡（低い半球・高さ約1mm）
module bubble(ang, x, z, r) {
    rr = rad(A,B,z);
    rotate(ang) translate([x, -sqrt(rr*rr - x*x) + 0.3, z]) rotate([90,0,0]) rotate([0,0,0])
        scale([1,1,0.4]) sphere(r=r, $fn=32);
}
module rib(z, skip_c=undef, skip_w=0) {
    r = rad(A,B,z) - 0.35;
    translate([0,0,z])
    if (skip_c == undef) rotate_extrude() translate([r,0]) circle(r=0.9, $fn=12);
    else rotate(skip_c + skip_w/2) rotate_extrude(angle=360-skip_w) translate([r,0]) circle(r=0.9, $fn=12);
}

// ---------- 糸出口 ----------
er  = rad(A,B,exit_z);
ent = atan2(exit_z/(B*B), er/(A*A));
module at_exit() translate([0, er, exit_z]) rotate([-(90 - ent), 0, 0]) children();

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
front_bubbles = [[33,-10,2.2],[37,-3,2.8],[34,5.5,3.4],[-50,-2,1.8]];   // [x, z(魚中心から), r]
back_bubbles = [[-5,-16,2.0],[5,-10,2.4],[-5.5,-3,2.8],[5.5,4,3.1],[-4,10.5,2.3]];   // 背面：分かれ目へ昇る泡

module lower() {
    difference() {
        union() {
            intersection() { ell(A,B); translate([-100,-100,-zcut]) cube([200,200,zcut+zs]); }
            translate([0,0,-zcut-foot_h]) cylinder(r=bot_r, h=foot_h+eps);
            translate([0,0,zs]) difference() { cylinder(r=Rn, h=neck_h); groove_cut(); }
            for (z=[-38,-28,-18,-8,2,11]) rib(z, -90 + fish_ang, fish_mode == "lines" ? 104 : 108);
            for (b=back_bubbles) bubble(180, b[0], b[1], b[2]);
            if (fish_mode == "lines") for (b=front_bubbles) bubble(fish_ang, b[0]*fish_s - 0, fish_z + b[1], b[2]);
        }
        intersection() { ell(Ai,Bi); translate([-100,-100,-zcut+2]) cube([200,200,zcut+zs+eps]); }
        translate([0,0,zs-6]) cylinder(r1=Rn - neck_w + 1.5, r2=Rn - neck_w, h=6+eps);
        translate([0,0,zs-1]) cylinder(r=Rn - neck_w, h=neck_h+2);
        if (fish_mode == "lines") engrave(fish_ang, fish_z) fish2d();
        engrave(180, -44) waves2d();
        translate([0,0,-zcut-foot_h-eps]) difference() { cylinder(r=80, h=0.6); cylinder(r1=bot_r-0.6, r2=bot_r, h=0.6); }
    }
    translate([0,0,zs]) detents();
}

// ================= 上半分 =================

module upper() {
    difference() {
        union() {
            intersection() { ell(A,B); translate([-100,-100,zs]) cube([200,200,zcut-zs]); }
            translate([0,0,zs]) cylinder(r=Rsk, h=neck_h);
            translate([0,0,zs]) rotate_extrude() polygon([[Rs-eps,neck_h-eps],[Rsk,neck_h-eps],[Rsk,neck_h+1.5],[rad(A,B,zs+neck_h+5)+0.3,neck_h+5],[rad(Ai,Bi,zs+neck_h+5)-1,neck_h+5],[rad(Ai,Bi,zs+neck_h+5)-1,neck_h+3.3],[Rs-3.3+0.5,neck_h+0.01]]);
            for (z=[zs+neck_h+5, 41]) rib(z, 90, 46);
            at_exit() translate([0,0,-3]) cylinder(d=exit_d+9, h=3, $fn=48);
        }
        intersection() { ell(Ai,Bi); translate([-100,-100,zs+neck_h-eps]) cube([200,200,zcut]); }
        translate([0,0,zs-eps]) cylinder(r=Rs, h=neck_h+eps);
        translate([0,0,zs-eps]) cylinder(r1=Rs+0.6, r2=Rs, h=0.6);
        translate([0,0,zcut-12]) cylinder(r=top_r, h=20);
        at_exit() { translate([0,0,-10]) cylinder(d=exit_d, h=20, $fn=48);
                    translate([0,0,-0.6]) cylinder(d=exit_d+6.4, h=5, $fn=48); }
        hull() { at_exit() translate([0,0,-10]) cylinder(d=slit_w, h=20, $fn=16);
                 translate([0, Rn, zs-1]) rotate([-90,0,0]) translate([0,0,-15]) cylinder(d=slit_w, h=30, $fn=16); }
    }
    translate([0,0,zs]) for (L = lugs) rotate(L - lug_ang/2) rotate_extrude(angle=lug_ang, $fn=192)
        translate([Rn - gd + 0.4, neck_h - 7.0]) square([Rs - (Rn - gd + 0.4) + 0.5, lug_h]);
}

// ================= 糸出口ハトメ（金） =================
module grommet() difference() {
    union() {
        cylinder(d=exit_d+6, h=1.6, $fn=64);
        translate([0,0,1.6]) cylinder(d1=exit_d+6, d2=exit_d+3, h=1.2, $fn=64);
        translate([0,0,-4]) cylinder(d=exit_d-0.15, h=4+eps, $fn=64);
    }
    translate([0,0,-5]) cylinder(d=exit_d-3, h=10, $fn=64);
    translate([0,0,1.2]) cylinder(d1=exit_d-3, d2=exit_d+1.5, h=1.7, $fn=64);
    translate([0,0,-4.01]) cylinder(d1=exit_d-1.6, d2=exit_d-3, h=1.4, $fn=64);
    translate([-slit_w/2, 0, -6]) cube([slit_w, 20, 12]);
}

// ================= つり輪キャップ（金・内側から差し込む） =================
fl_r = 39.5;
z1 = Bi*sqrt(1 - pow(fl_r/Ai, 2));
boss_r = top_r - 0.35;
module cap() {
    cylinder(r=fl_r-0.4, h=2.5);
    translate([0,0,2.5]) cylinder(r1=fl_r-0.4, r2=boss_r, h=zcut - z1);
    translate([0,0,2.5 + zcut - z1]) cylinder(r=boss_r, h=4.5);
    // 頭の小さなドーム＋つり輪
    translate([0,0,7 + zcut - z1]) {
        cylinder(r1=12, r2=9, h=3);
        translate([0,0,3]) cylinder(r1=9, r2=5.5, h=3);
        translate([0,0,5 + 9]) rotate([90,0,0]) rotate_extrude($fn=64) translate([8.5,0]) circle(r=2.6, $fn=24);
    }
}
cap_z = z1 - 2.5 - 0.15;

// ================= 飾りクラウン（金・上からかぶせる） =================
module petals(z0, z1, n, up=true) {   // 本体表面に沿う花びら
    intersection() {
        difference() { ell(A+1.8, B+1.8); ell(A+0.2, B+0.2); }
        for (i=[0:n-1]) rotate(i*360/n) hull() {
            translate([0,0,up ? z1 : z0]) rotate([0,90,0]) cylinder(r=0.1, h=90);
            for (s=[-1,1]) rotate(s*360/n*0.42) translate([0,0,up ? z0 + (z1-z0)*0.35 : z1 - (z1-z0)*0.35]) rotate([0,90,0]) cylinder(r=(z1-z0)*0.35, h=90, $fn=24);
        }
        translate([-100,-100,z0]) cube([200,200,z1-z0]);
    }
}
module crown() {
    difference() {
        union() {
            petals(zcut-6, zcut+eps, 16, false);
            // 上面：放射状のひだ
            translate([0,0,zcut]) cylinder(r1=rad(A,B,zcut)+1.8, r2=boss_r+2.5, h=3);
            for (i=[0:15]) rotate(i*22.5+11.25) translate([0,0,zcut])
                hull() { translate([boss_r+2.5,0,3]) sphere(r=1.2,$fn=12); translate([rad(A,B,zcut)+1.2,0,0.6]) sphere(r=1.2,$fn=12); }
        }
        translate([0,0,-1]) cylinder(r=boss_r+0.25, h=200);
    }
}

// ================= 台座（金・下からはめる） =================
module base() difference() {
    union() {
        cylinder(r=bot_r+2.6, h=foot_h);
        translate([0,0,foot_h]) cylinder(r1=bot_r+2.6, r2=bot_r+1.2, h=1.2);
        translate([0,0,foot_h+zcut]) petals(-zcut, -zcut+6, 16, true);
        // 下のふち飾り
        for (i=[0:23]) rotate(i*15) translate([bot_r+2.6,0,foot_h/2]) scale([0.6,1,1]) sphere(r=2.0, $fn=16);
    }
    translate([0,0,-1]) cylinder(r=bot_r+0.15, h=foot_h+1.3);
    translate([0,0,-1]) cylinder(r=bot_r-3, h=100);
}

BLUE = [0.45, 0.75, 1.0, 0.55]; GOLD = [0.86, 0.68, 0.22, 1];
module all(gap=0) {
    color(BLUE) lower();
    color(BLUE) translate([0,0,gap]) upper();
    color(GOLD) translate([0,0,cap_z + gap*2]) cap();
    color(GOLD) translate([0,0,gap*2.6]) crown();
    color(GOLD) translate([0,0,-zcut-foot_h - gap]) base();
    color(GOLD) translate([0,0,gap]) at_exit() translate([0,0,-0.6 + gap/3]) grommet();
}
if (part == "lower") lower();
else if (part == "upper") upper();
else if (part == "cap") cap();
else if (part == "crown") translate([0,0,-(zcut-6)]) crown();
else if (part == "base") base();
else if (part == "grommet") grommet();
else if (part == "a_cap") translate([0,0,cap_z]) cap();
else if (part == "a_crown") crown();
else if (part == "a_base") translate([0,0,-zcut-foot_h]) base();
else if (part == "a_grommet") at_exit() translate([0,0,-0.6]) grommet();
else if (part == "a_fishfill") intersection() { engrave(fish_ang, fish_z) fish2d(); ell(A,B); }
else if (part == "exploded") all(30);
else all(0);
