// 毛糸ホルダー（ねじ式フタ・ストラップ/カラビナ用タブ付き）
// Bambu Lab A1 mini / PLA 想定
// part = "body" / "lid" / "assembly"
part = "assembly";

/* ===== 調整パラメータ ===== */
inner_d   = 85;   // 内径：毛糸玉の直径 + 5〜10mm
inner_h   = 105;  // 内寸の高さ：毛糸玉の長さ + 5〜10mm
wall      = 1.8;  // 側面の厚み（透明フィラメントは薄めの方が透ける）
floor_t   = 1.6;  // 底の厚み

neck_h    = 12;   // ねじ部の高さ
pitch     = 5;    // ねじピッチ
thread_e  = 1.0;  // ねじ山の深さ/2
clr       = 0.35; // フタのねじの隙間（キツければ 0.45 に）
lid_wall  = 2.2;
lid_top   = 3;

hole_d    = 10;   // 糸出し穴の直径
slit      = true; // 途中の編み地ごと糸を入れられるスリット
slit_w    = 2.0;  // スリット幅（細いほどゴミが入りにくい）

strap_w   = 27;   // タブの穴の幅（25mm幅の面ファスナーベルト用）
strap_g   = 5;    // タブの穴の奥行き
tab_t     = 6;    // タブの厚み

$fn = 96;
/* ========================== */

in_r   = inner_d/2;
R      = in_r + wall;               // 本体外半径 = ねじの谷径
body_h = floor_t + inner_h - neck_h; // ねじ部より下の高さ
lid_r  = R + 2*thread_e + clr + lid_wall;
eps    = 0.01;

module thread2d(extra=0) translate([thread_e,0]) circle(r = R + thread_e + extra);
module thread3d(h, extra=0)
    linear_extrude(height=h, twist=-360*h/pitch, slices=ceil(h/0.25), convexity=4)
        thread2d(extra);

// ---------- 本体 ----------
module tab() {
    zt = body_h - 1 - tab_t;   // タブ下面
    y0 = -(R - 8);             // 壁の中まで食い込ませる
    y1 = -(R + 1.5 + strap_g + 4.5); // タブ先端
    tw = strap_w + 13;
    difference() {
        union() {
            translate([-tw/2, y1, zt]) cube([tw, y0 - y1, tab_t]);
            // 45°のサポート（中央：壁〜穴の手前）
            hull() {
                translate([-strap_w/2, -(R+1.5), zt]) cube([strap_w, (R+1.5) + y0, eps]);
                translate([-strap_w/2, -(R-2.5), zt - 2]) cube([strap_w, (R-2.5) + y0, eps]);
            }
            // 45°のサポート（左右の柱）
            for (s=[-1,1]) hull() {
                translate([s>0 ? strap_w/2 : -tw/2, y1, zt]) cube([(tw-strap_w)/2, y0 - y1, eps]);
                translate([s>0 ? strap_w/2 : -tw/2, -(R-5), zt - (-y1 - R) - 10]) cube([(tw-strap_w)/2, (R-5) + y0, eps]);
            }
        }
        // ストラップ / カラビナ穴（角を丸めて紐が傷まないように）
        hull() for (x=[-strap_w/2+2, strap_w/2-2], y=[-(R+1.5)-2, -(R+1.5+strap_g)+2])
            translate([x, y, zt-50]) cylinder(r=2, h=100, $fn=24);
    }
}

module body() {
    difference() {
        union() {
            cylinder(r=R, h=body_h);
            translate([0,0,body_h - eps]) thread3d(neck_h + eps);
            tab();
        }
        translate([0,0,floor_t]) cylinder(r=in_r, h=inner_h + 10);
        // 底の外周を少し面取り（エレファントフット対策）
        translate([0,0,-eps]) difference() {
            cylinder(r=R+30, h=0.6);
            cylinder(r1=R-0.6, r2=R, h=0.6);
        }
    }
}

// ---------- フタ（組み立て状態の座標で作成） ----------
module slit_cut() {
    n = 14; a_end = 150;
    r0 = hole_d/2; r1 = R - 4;
    pts = [for (i=[0:n]) let(t=i/n, r=r0 + t*(r1-r0), a=t*a_end) [r*cos(a), r*sin(a)]];
    all = concat(pts, [[(lid_r+5)*cos(a_end), (lid_r+5)*sin(a_end)]]);
    for (i=[0:len(all)-2]) hull() for (p=[all[i], all[i+1]])
        translate([p[0], p[1], -1]) cylinder(d=slit_w, h=neck_h + lid_top + 2, $fn=16);
}

module lid() {
    difference() {
        union() {
            cylinder(r=lid_r, h=neck_h + lid_top);
            // 滑り止めリブ
            for (a=[0:15:359]) rotate(a) translate([lid_r - 0.4, 0, 0])
                cylinder(r=1, h=neck_h + lid_top - 1, $fn=12);
        }
        translate([0,0,-eps]) thread3d(neck_h + 2*eps, clr);
        // 入口の面取り
        translate([0,0,-eps]) cylinder(r1=R+2*thread_e+clr+0.8, r2=R+2*thread_e+clr-0.2, h=1);
        // 糸出し穴（縁を丸めるため一回り大きく抜く）
        translate([0,0,neck_h-1]) cylinder(r=hole_d/2 + lid_top/2, h=lid_top + 2);
        // 天面外周の面取り
        translate([0,0,neck_h + lid_top - 1]) difference() {
            cylinder(r=lid_r+5, h=2);
            cylinder(r1=lid_r+1, r2=lid_r-1, h=2);
        }
        if (slit) slit_cut();
    }
    // 糸出し穴の丸い縁（トーラス）
    difference() {
        translate([0,0,neck_h + lid_top/2]) rotate_extrude($fn=64)
            translate([hole_d/2 + lid_top/2, 0]) circle(d=lid_top, $fn=32);
        if (slit) slit_cut();
    }
}

if (part == "body") body();
else if (part == "lid") translate([0,0,neck_h + lid_top]) rotate([180,0,0]) lid();
else {
    color("LightBlue", 0.6) body();
    color("Salmon") translate([0,0,body_h + 0.5]) lid();
}
