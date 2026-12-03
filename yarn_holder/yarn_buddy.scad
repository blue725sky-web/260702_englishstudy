// ぽってり毛糸ホルダー「ゆるネコ」 — クリア素材向け
// part = "body" / "lid" / "ear" / "assembly"
part = "assembly";

/* ===== 調整パラメータ ===== */
open_d   = 82;    // 口の内径（毛糸玉がここを通る）
body_h   = 95;    // 本体の高さ（ねじ部より下）
r_bottom = 40;    // 底の半径
bulge    = 11;    // おなかのふくらみ
wall     = 2.0;
floor_t  = 1.6;

neck_h   = 10;    // バヨネット部の高さ
neck_w   = 3.0;   // 首の肉厚
lid_top  = 3;
lid_w    = 2.0;
fit      = 0.3;   // フタの隙間

slit_w   = 2.2;   // 口のスリット幅
eye_d    = 7;     // 目（ぷっくり）
strap_w  = 27;    // ストラップ穴の幅（25mmベルト用）

$fn = 96;
/* ========================== */

in_n  = open_d/2;
Rn    = in_n + neck_w;          // 首の外半径
Rs    = Rn + fit;               // フタ内半径
r_top = Rs + lid_w;             // 本体上端＝フタ外径
top   = body_h + neck_h;
eps   = 0.01;

function rr(z) = let(t = z/body_h) r_bottom*(1-t) + r_top*t + bulge*pow(sin(180*t), 1.2);

// ---------- バヨネット ----------
lugs     = [30, 150, 270];   // ロック位置
lug_ang  = 14;  lug_h = 3;
run      = 35;               // 回す角度
gd       = 1.4;              // 溝の深さ
band_z0  = body_h + neck_h - 7.2;
band_z1  = body_h + neck_h - 3.6;

module groove_cut() for (L = lugs) {
    // 横溝
    rotate(L - lug_ang/2 - 1)
        rotate_extrude(angle = run + lug_ang + 2, $fn=192)
            translate([Rn - gd, band_z0]) square([gd + 1, band_z1 - band_z0]);
    // 入口（縦溝）
    rotate(L + run - lug_ang/2 - 2)
        rotate_extrude(angle = lug_ang + 4, $fn=192)
            translate([Rn - gd, band_z0]) square([gd + 1, top - band_z0 + 1]);
}
module detents() for (L = lugs)   // カチッと止まる小さな突起
    rotate(L + lug_ang/2 + 3) rotate_extrude(angle = 2.5, $fn=192)
        translate([Rn - gd - eps, band_z0 + 0.6]) square([0.55, band_z1 - band_z0 - 1.2]);

// ---------- 本体 ----------
function outer_pts() = concat(
    [[0,0]], [for (z=[0:2:body_h]) [rr(z), z]], [[rr(body_h), body_h], [Rn, body_h], [Rn, top], [0, top]]);
function inner_pts() = concat(
    [[0, floor_t]], [for (z=[floor_t:2:body_h-4]) [rr(z) - wall, z]],
    [[rr(body_h-4) - wall, body_h-4], [in_n, body_h-0.5], [in_n, top+1], [0, top+1]]);

module face_cut() {
    zs = 64;            // 鼻（分かれ目）の高さ
    // ω の口：中心→下（糸が止まる穴）→ふわっと上へ
    arm = [for (i=[0:12]) let(t=i/12) [14*t, zs - 7*sin(180*t*0.85)]];
    paths = [ [[0, top+2], [0, zs]], arm, [for (p=arm) [-p[0], p[1]]] ];
    module seg(a,b) hull() for (p=[a,b])
        translate([p[0], 20, p[1]]) rotate([-90,0,0]) cylinder(d=slit_w, h=60, $fn=20);
    for (pa = paths) for (i=[0:len(pa)-2]) seg(pa[i], pa[i+1]);
    // 糸が落ち着く穴（ωの谷）
    for (s=[-1,1]) translate([s*14*0.588, 20, zs - 7]) rotate([-90,0,0]) cylinder(d=5.5, h=60, $fn=40);
}

module eyes() for (s=[-1,1]) {
    z = 74; x = 21;
    a = asin(x / rr(z));
    rotate(90 - s*a) translate([rr(z) - eye_d/2 + 1.8, 0, z]) sphere(d=eye_d, $fn=40);
}

module tab() {
    R = r_top; tab_t = 6; g = 5;
    zt = body_h - 1 - tab_t;
    y0 = -(R - 10); y1 = -(R + 1.5 + g + 4.5);
    tw = strap_w + 13;
    difference() {
        union() {
            translate([-tw/2, y1, zt]) cube([tw, y0 - y1, tab_t]);
            for (s=[-1,1]) hull() {
                translate([s>0 ? strap_w/2 : -tw/2, y1, zt]) cube([(tw-strap_w)/2, y0 - y1, eps]);
                translate([s>0 ? strap_w/2 : -tw/2, -(R-6), zt - (-y1 - R) - 8]) cube([(tw-strap_w)/2, (R-6) + y0, eps]);
            }
        }
        hull() for (x=[-strap_w/2+2, strap_w/2-2], y=[-(R+1.5)-2, -(R+1.5+g)+2])
            translate([x, y, zt-50]) cylinder(r=2, h=100, $fn=24);
    }
}

module body() {
    difference() {
        union() {
            difference() { rotate_extrude() polygon(outer_pts()); groove_cut(); }
            detents();
            eyes();
            tab();
        }
        rotate_extrude() polygon(inner_pts());
        face_cut();
    }
}

// ---------- フタ（組み立て座標：z=0 がスカート下端） ----------
ear_pos = [[-27, 18], [27, -18]];   // [x位置, 外向きの回転]
ears_y = 4;   // 耳の前後位置
peg = [9.4, 3.6, 6.5];

module lid() {
    difference() {
        union() {
            difference() {
                cylinder(r=r_top, h=neck_h + lid_top);
                translate([0,0,-eps]) cylinder(r=Rs, h=neck_h + eps);
                // 天面のふち丸め（面取り）
                translate([0,0,neck_h+lid_top-1.2]) difference() {
                    cylinder(r=r_top+5, h=2);
                    cylinder(r1=r_top, r2=r_top-1.6, h=1.2);
                }
            }
            // ツメ
            for (L = lugs) rotate(L - lug_ang/2) rotate_extrude(angle=lug_ang, $fn=192)
                translate([Rn - gd + 0.4, neck_h - 7.0]) square([Rs - (Rn - gd + 0.4) + 0.5, lug_h]);
            // 耳の差し込み用ボス
            for (e = ear_pos) translate([e[0],ears_y,neck_h - 5]) cylinder(r=7, h=5 + eps);
        }
        for (e = ear_pos) translate([e[0],ears_y,neck_h + lid_top - peg[2] + eps]) rotate(e[1])
            translate([-peg[0]/2, -peg[1]/2, 0]) cube([peg[0], peg[1], peg[2]]);
    }
}

// ---------- 耳（平置きで印刷） ----------
module ear2d() hull() for (p=[[-8,3],[8,3],[0,14]]) translate(p) circle(r=3, $fn=40);
module ear() {
    hull() {
        linear_extrude(3.5) ear2d();
        linear_extrude(5) offset(r=-1.2) ear2d();
    }
    translate([-(peg[0]-0.4)/2, -peg[2]+0.5, 1]) cube([peg[0]-0.4, peg[2], peg[1]-0.4]);
}

if (part == "body") body();
else if (part == "lid") translate([0,0,neck_h + lid_top]) rotate([180,0,0]) lid();
else if (part == "ear") { ear(); translate([24,0,0]) ear(); }
else {
    color("DeepSkyBlue", 0.55) body();
    color("DeepSkyBlue", 0.75) translate([0,0,body_h]) {
        lid();
        for (e = ear_pos) translate([e[0],ears_y,neck_h + lid_top]) rotate(e[1])
            rotate([90,0,0]) translate([0,0,-2.5]) ear();
    }
}
