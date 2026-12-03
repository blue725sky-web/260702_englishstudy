// ちょうちん金魚鉢 ヤーンホルダー
// part = "lower" / "upper" / "cap" / "foot" / "assembly" / "exploded"
part = "assembly";

/* ===== 寸法 ===== */
A       = 52;     // 横の半径（外側）
B       = 60;     // 縦の半径（外側）
wall    = 2.0;
zcut    = 45;     // 上下を平らに切る高さ（45°以内に収まりサポート不要）
// 赤道のねじ
neck_h  = 8;
pitch   = 5;
te      = 0.9;    // ねじ山
clr     = 0.35;   // ねじの隙間（固ければ 0.45）
// 糸
hole_d  = 9;      // 糸出し穴
hole_z  = -28;    // 糸出し穴の高さ
slit_w  = 2.2;    // 糸を滑り込ませるスリット幅
// 金魚の溝（ジェルネイル用）
fish_ang   = 55;  // 正面からの角度
fish_z     = -23;
groove_w   = 1.2;
groove_d   = 0.8;
// 上のキャップ
top_hole = 30;
$fn = 128;
/* ================ */

Ai = A - wall; Bi = B - wall;
rc = Ai + 0.5 + 0.5;          // ねじの谷の半径 (=50)
eps = 0.01;

module ell(a,b) scale([a,a,b]) sphere(r=1, $fn=$fn);
function rad(a,b,z) = a*sqrt(max(0, 1 - (z/b)*(z/b)));

module thread3d(h, extra=0)
    linear_extrude(height=h, twist=-360*h/pitch, slices=ceil(h/0.25), convexity=4)
        translate([te,0]) circle(r = rc + te + extra, $fn=96);

// ---- ちょうちんのリブ ----
module rib(z, skip=false) {
    r = rad(A,B,z) - 0.4;
    if (!skip) translate([0,0,z]) rotate_extrude($fn=128) translate([r,0]) circle(r=1.1, $fn=16);
    else translate([0,0,z]) rotate(-90 + fish_ang + 44) rotate_extrude(angle=360-88, $fn=128) translate([r,0]) circle(r=1.1, $fn=16);
}

// ---- 金魚の線画（2D, x=横 y=縦） ----
module fish_shape() {
    union() {
        scale([17,10]) circle(r=1, $fn=64);                        // 胴
        hull() { translate([-14,0]) circle(r=2); translate([-27,9]) circle(r=2); translate([-23,0]) circle(r=1); }
        hull() { translate([-14,0]) circle(r=2); translate([-27,-9]) circle(r=2); translate([-23,0]) circle(r=1); }
        hull() { translate([-2,8]) circle(r=1.5); translate([-8,14]) circle(r=1.5); translate([-10,8]) circle(r=1.5); } // 背びれ
    }
}
module fish_lines() {
    difference() { offset(r=groove_w/2) fish_shape(); offset(r=-groove_w/2) fish_shape(); }
    translate([11,3]) circle(r=1.7, $fn=24);                      // 目
    // えら
    difference() { translate([-1,0]) circle(r=7, $fn=48); translate([-1,0]) circle(r=7-groove_w, $fn=48);
                   translate([-20,-20]) square([18.4,40]); }
    // しっぽの筋
    for (s=[-1,1]) hull() { translate([-17, s*1.5]) circle(d=groove_w*0.8); translate([-23, s*5.5]) circle(d=groove_w*0.8); }
    // 泡
    for (b=[[20,7,2],[23.5,12.5,2.5],[21.5,18.5,3]]) translate([b[0],b[1]])
        difference() { circle(r=b[2], $fn=32); circle(r=b[2]-groove_w, $fn=32); }
}
module fish_groove() {
    rotate(fish_ang) intersection() {
        translate([0,0,fish_z]) rotate([90,0,0]) linear_extrude(height=80, convexity=6) fish_lines();
        difference() { ell(A+1, B+1); ell(A-groove_d, B-groove_d); }
    }
}

// ---- 糸出し穴とスリット（正面 = -Y） ----
module yarn_cut() {
    r  = rad(A,B,hole_z);
    nt = atan2(hole_z/(B*B), r/(A*A));        // 面の法線の傾き
    translate([0,-r,hole_z]) rotate([90 - nt, 0, 0]) translate([0,0,-6]) {
        cylinder(d=hole_d, h=12, $fn=48);
        translate([0,0,6+wall/2-0.2]) cylinder(d1=hole_d, d2=hole_d+5, h=2.5, $fn=48);   // 外側の面取り
        translate([0,0,6-wall/2-2.3]) cylinder(d1=hole_d+5, d2=hole_d, h=2.5, $fn=48);   // 内側の面取り
    }
    // スリット：赤道から穴まで
    hull() {
        translate([0,-A-10,neck_h+1]) rotate([-90,0,0]) cylinder(d=slit_w, h=30, $fn=16);
        translate([0,-A-10,hole_z])   rotate([-90,0,0]) cylinder(d=slit_w, h=30, $fn=16);
    }
}

// ================= 下半分（底を下にして印刷） =================
module lower() {
    difference() {
        union() {
            intersection() { ell(A,B); translate([-100,-100,-zcut]) cube([200,200,zcut]); }
            translate([0,0,-zcut-4]) cylinder(r=rad(A,B,-zcut), h=4+eps);        // 足（金のリングをはめる）
            translate([0,0,-eps]) thread3d(neck_h + eps);                         // ねじ
            for (z=[-12,-24,-36]) rib(z, true);
        }
        intersection() { ell(Ai,Bi); translate([-100,-100,-zcut+2]) cube([200,200,zcut]); }
        translate([0,0,-1]) cylinder(r=rc-2, h=neck_h+2);                         // 口
        yarn_cut();
        fish_groove();
        // 底の面取り
        translate([0,0,-zcut-4-eps]) difference() { cylinder(r=60, h=0.6); cylinder(r1=rad(A,B,-zcut)-0.6, r2=rad(A,B,-zcut), h=0.6); }
    }
}

// ================= 上半分（赤道側を下にして印刷） =================
skirt_r = rc + 2*te + clr + 1.8;
module upper() {
    difference() {
        union() {
            intersection() { ell(A,B); translate([-100,-100,0]) cube([200,200,zcut]); }
            cylinder(r=skirt_r, h=neck_h);                                        // ねじの帯（ちょうちんの胴輪）
            for (z=[16,28,38]) rib(z);
        }
        intersection() { ell(Ai,Bi); translate([-100,-100,neck_h-eps]) cube([200,200,zcut]); }
        translate([0,0,-eps]) thread3d(neck_h + 2*eps, clr);
        translate([0,0,-eps]) cylinder(r1=rc+2*te+clr+0.8, r2=rc+2*te+clr-0.2, h=1);   // 入口の面取り
        translate([0,0,zcut-10]) cylinder(r=top_hole, h=20);                      // キャップの穴
    }
}

// ================= キャップ（金・つり輪付き、そのまま印刷） =================
module cap() {
    z1 = 40.4; ri1 = rad(Ai,Bi,z1) - 0.4;   // 上半分の内面に沿うつば
    ri2 = rad(Ai,Bi,zcut) - 0.35;           // 上の口
    cylinder(r=ri1, h=2.5);
    translate([0,0,2.5]) cylinder(r1=ri1, r2=ri2, h=zcut - z1);
    translate([0,0,2.5 + zcut - z1]) cylinder(r=ri2, h=4);
    translate([0,0,6.5 + zcut - z1]) cylinder(r1=ri2, r2=ri2-2, h=1.5);
    // つり輪
    translate([0,0,8 + zcut - z1]) cylinder(r=5, h=2);
    translate([0,0,8 + zcut - z1 + 9]) rotate([90,0,0]) rotate_extrude($fn=64) translate([8,0]) circle(r=3, $fn=24);
}
cap_z = 40.4 - 2.5 - 0.15;   // 組み立て時の位置

// ================= 足のリング（金） =================
module foot() difference() {
    union() { cylinder(r=rad(A,B,-zcut)+2.6, h=4); translate([0,0,4]) cylinder(r1=rad(A,B,-zcut)+2.6, r2=rad(A,B,-zcut)+0.8, h=1.5); }
    translate([0,0,-1]) cylinder(r=rad(A,B,-zcut)+0.15, h=10);
}

BLUE = [0.25, 0.65, 1.0, 0.5]; GOLD = [0.86, 0.68, 0.22, 1];
if (part == "lower") lower();
else if (part == "upper") upper();
else if (part == "cap") cap();
else if (part == "foot") foot();
else {
    gap = part == "exploded" ? 30 : 0;
    color(BLUE) lower();
    color(BLUE) translate([0,0,gap]) upper();
    color(GOLD) translate([0,0,cap_z + gap*2]) cap();
    color(GOLD) translate([0,0,-zcut-4 - gap]) foot();
    color([0.62,0.86,0.72,1]) if (part=="assembly") translate([0,0,-4]) scale([1,1,1.08]) sphere(r=38, $fn=48);
}
