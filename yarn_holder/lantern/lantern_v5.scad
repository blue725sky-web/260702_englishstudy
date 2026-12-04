// 金魚提灯 Yarn Holder v1.4 — まるい提灯フォルム＋繊細な線の金魚・波・水草・泡（模様は relief/decor_v14.py で合成）
// part = lower / upper / cap / crown / base / grommet / assembly / exploded
//        a_cap / a_crown / a_base / a_grommet （組み立て位置で書き出し）
part = "assembly";
fish_window = true;     // 金魚の浮き彫りを合成する範囲のリブを空ける

/* ===== 主要寸法 ===== */
A = 58;  B = 60;  wall = 2.0;     // ほぼ球に近い提灯
zcut = 43;                        // 楕円体の部分はここまで（45°の点 = 43.1）
hb = 12;                          // 下の円すい（金の台座がかぶる）
hc = 16.5;                        // 上の円すい（金の笠がかぶる）
zs = 16;                          // 上下の分かれ目（外から見ると細い線だけ）
cw = 4.5;  neck_h = 9;  fit = 0.3;  sp_w = 2.2;
lugs = [30, 150, 270];  lug_ang = 14;  lug_h = 2.6;  run = 35;  gd = 1.4;
exit_z = 31;  exit_d = 10;  slit_w = 2.2;
fish_ang = 30;
$fn = 144;
/* ==================== */
eps = 0.01;  T = wall*sqrt(2);          // 45°の壁の水平方向の厚み
Ai = A - wall;  Bi = B - wall;
function rad(a,b,z) = a*sqrt(max(0, 1 - (z/b)*(z/b)));
module ell(a,b) scale([a,a,b]) sphere(r=1);
ro  = rad(A,B,zcut);                    // 楕円体と円すいのつなぎ目の外半径
r_bot = ro - hb;                        // 底の外半径
z_bot = -zcut - hb;
z_top = zcut + hc;
r_op  = ro - hc - T;                    // 上の口の内半径
Rn = rad(A,B,zs);  Rc = Rn - cw;        // 継ぎ目の外半径・カラー内面
Rsp_o = Rc - fit;  Rsp_i = Rsp_o - sp_w;
z_cb = zs - cw - neck_h;                // カラーの下端
z_sp = z_cb + 0.3;                      // 差し込み筒の下端（上半分を印刷するときの底）
band_top = z_sp + lug_h + 0.4;

module rib(z, skip_c=undef, skip_w=0) {
    r = rad(A,B,z) - 0.35;
    translate([0,0,z])
    if (skip_c == undef) rotate_extrude() translate([r,0]) circle(r=0.9, $fn=12);
    else rotate(skip_c + skip_w/2) rotate_extrude(angle=360-skip_w) translate([r,0]) circle(r=0.9, $fn=12);
}
module bubble(ang, x, z, r) {
    rr = rad(A,B,z);
    rotate(ang) translate([x, -sqrt(rr*rr - x*x) + 0.3, z]) rotate([90,0,0]) scale([1,1,0.4]) sphere(r=r, $fn=32);
}
module slant_cut() rotate_extrude() polygon([[Rc-8, zs-(Rn-Rc+8)], [Rn+6, zs+6], [Rn+6, zs+40], [Rc-8, zs+40]]);

// ---------- 糸出口 ----------
er  = rad(A,B,exit_z);
ent = atan2(exit_z/(B*B), er/(A*A));
module at_exit() translate([0, er, exit_z]) rotate([-(90 - ent), 0, 0]) children();

// ================= 下半分 =================
module groove_cut() for (L = lugs) {
    rotate(L - lug_ang/2 - 1) rotate_extrude(angle = run + lug_ang + 2, $fn=192)
        translate([Rc - 1, z_cb - 3]) square([gd + 1, band_top - z_cb + 3]);
    rotate(L + run - lug_ang/2 - 2) rotate_extrude(angle = lug_ang + 4, $fn=192)
        translate([Rc - 1, z_cb - 3]) square([gd + 1, 30]);
}
module detents() for (L = lugs) rotate(L + lug_ang/2 + 3) rotate_extrude(angle = 2.5, $fn=192)
    translate([Rc + gd - 0.55, z_sp + 0.4]) square([0.55 + eps, lug_h - 0.8]);
back_bubbles = [[-5,-18,2.0],[5,-12,2.4],[-5.5,-5,2.8],[5.5,2,3.1]];

module lower() {
    difference() {
        union() {
            difference() {
                union() {
                    intersection() { ell(A,B); translate([-100,-100,-zcut]) cube([200,200,zcut+zs+2]); }
                    translate([0,0,z_bot]) cylinder(r1=r_bot, r2=ro, h=hb+eps);
                }
                intersection() { ell(Ai,Bi); translate([-100,-100,-zcut]) cube([200,200,zcut+zs+5]); }
                translate([0,0,z_bot+wall]) cylinder(r1=r_bot-T+wall, r2=ro-T+1, h=hb-wall+1+eps);
            }
            // 継ぎ目のカラー（内側に厚くして溝を彫る）
            intersection() {
                ell(A,B);
                rotate_extrude() polygon([[Rc, z_cb], [Rc, zs-cw], [Rn+2, zs+2], [Rn+2, z_cb-(Rn+2-Rc)]]);
            }
        }
        slant_cut();
        groove_cut();
    }
    detents();
}

// ================= 上半分 =================
module upper() {
    difference() {
        union() {
            difference() {
                union() {
                    intersection() { ell(A,B); translate([-100,-100,zs+0.2]) cube([200,200,zcut-zs]); }
                    translate([0,0,zcut-eps]) cylinder(r1=ro, r2=ro-hc, h=hc+eps);
                }
                ell(Ai,Bi);
                translate([0,0,zcut-1]) cylinder(r1=ro-T+1, r2=r_op, h=hc+1+eps);
                translate([0,0,zcut]) cylinder(r=r_op, h=hc+1);
            }
            // 斜めの継ぎ目＋差し込み筒
            intersection() {
                ell(A,B);
                rotate_extrude() polygon([[Rsp_i, z_sp], [Rsp_o, z_sp], [Rsp_o, zs-(Rn-Rsp_o)+0.2],
                                          [Rn+3, zs+3.2], [Rn+3, zs+10], [Rsp_i, zs-1+0]]);
            }
            for (z = [23, 30, 36]) rib(z, 90, 40);
            at_exit() translate([0,0,-3]) cylinder(d=exit_d+9, h=3, $fn=48);
            // ツメ
            for (L = lugs) rotate(L - lug_ang/2) rotate_extrude(angle=lug_ang, $fn=192)
                translate([Rsp_o - 0.5, z_sp]) square([Rc + gd - 0.4 - (Rsp_o - 0.5), lug_h]);
        }
        at_exit() { translate([0,0,-10]) cylinder(d=exit_d, h=20, $fn=48);
                    translate([0,0,-0.6]) cylinder(d=exit_d+6.4, h=5, $fn=48); }
        hull() { at_exit() translate([0,0,-10]) cylinder(d=slit_w, h=20, $fn=16);
                 translate([0, Rn, z_sp-1]) rotate([-90,0,0]) translate([0,0,-15]) cylinder(d=slit_w, h=30, $fn=16); }
    }
}

// ================= 糸出口ハトメ（金） =================
// 回して閉じるハトメ（v1.4.1）
//  切れ目を下（スリット側）に向けて糸を入れ、半回転させて切れ目を上に向けると、糸がスリットに落ちない。
//  切れ目の反対側の小さな溝が、指先で回すつまみと向きの目印になる（溝が下＝閉じている）。
g_top = 2.4;                         // 玉縁の頂点を少し平らにして、ここを下にして印刷する
module grommet() difference() {
    union() {
        intersection() {
            translate([0,0,0.9]) rotate_extrude($fn=96) translate([exit_d/2 + 0.2, 0]) circle(r=1.9, $fn=40);
            cylinder(r=20, h=g_top);
        }
        cylinder(d=exit_d + 1.5, h=1.4, $fn=96);
        translate([0,0,-4]) cylinder(d=exit_d - 0.1, h=4+eps, $fn=96);
        // 筒の外側に細い突起3本：穴にきゅっとはまり、引っぱっても勝手に回らない
        for (a = [60, 180, 300]) rotate(a) translate([exit_d/2 - 0.1, 0, -3.6]) hull() {
            translate([0,0,0]) cylinder(r=0.35, h=0.01, $fn=12);
            translate([0,0,0.8]) cylinder(r=0.35, h=2.8, $fn=12);
            translate([-0.35,0,0]) cylinder(r=0.35, h=3.6, $fn=12);
        }
    }
    translate([0,0,-5]) cylinder(d=exit_d-3, h=10, $fn=64);
    translate([0,0,0.9]) cylinder(d1=exit_d-3, d2=exit_d+0.4, h=g_top-0.9+eps, $fn=64);
    translate([0,0,-4.01]) cylinder(d1=exit_d-1.6, d2=exit_d-3, h=1.4, $fn=64);
    translate([-slit_w/2, 0, -6]) cube([slit_w, 20, 12]);                // 糸を入れる切れ目
    translate([0, -(exit_d/2 + 1.7), 0.5]) cylinder(r=1.0, h=5, $fn=24);  // 指先の溝（向きの目印）
}

// ================= 金の花びら（本体表面に沿う） =================
module petals(z0, z1, n, up=true) {
    intersection() {
        difference() { ell(A+1.8, B+1.8); ell(A+0.2, B+0.2); }
        for (i=[0:n-1]) rotate(i*360/n) hull() {
            translate([0,0,up ? z1 : z0]) rotate([0,90,0]) cylinder(r=0.1, h=90);
            for (s=[-1,1]) rotate(s*360/n*0.42) translate([0,0,up ? z0 + (z1-z0)*0.35 : z1 - (z1-z0)*0.35]) rotate([0,90,0]) cylinder(r=(z1-z0)*0.35, h=90, $fn=24);
        }
        translate([-100,-100,z0]) cube([200,200,z1-z0]);
    }
}

// ================= 笠（金・上の円すいにかぶせる） =================
c_in0 = ro + 0.25;  c_t = 2.6;            // 内面のすき間0.25・水平厚み
z_ct = z_top + 2;                         // 笠の天面
module crown() {
    difference() {
        union() {
            rotate_extrude() polygon([[c_in0, zcut], [c_in0 + c_t, zcut], [c_in0 + c_t - (z_ct - zcut), z_ct],
                                      [r_op + 0.3, z_ct], [r_op + 0.3, z_top + 0.15], [ro - hc + 0.25, z_top + 0.15]]);
            petals(zcut - 5, zcut + eps, 16, false);
            // 放射状のひだ
            for (i = [0:15]) rotate(i*22.5 + 11.25) hull() {
                translate([c_in0 + c_t - 0.6, 0, zcut + 0.8]) sphere(r=1.1, $fn=12);
                translate([c_in0 + c_t - (z_ct - zcut) + 0.4, 0, z_ct + 0.6]) sphere(r=1.1, $fn=12);   // 天面までのばす（逆さ印刷でプレートから立ち上がる）
            }
            // 天面の玉縁
            intersection() {   // 天面の玉縁：頂点を平らにして、逆さに置いたとき面でプレートに付くように
                translate([0,0,z_ct]) rotate_extrude() translate([r_op + 2.2, 0]) circle(r=1.2, $fn=16);
                translate([0,0,z_ct - 2]) cylinder(r=60, h=2.6);
            }
        }
        translate([0,0,z_top - 30]) cylinder(r=r_op + 0.3, h=60);
        translate([0,0,z_ct + 0.6]) cylinder(r=80, h=20);     // 天面を平らにそろえる
    }
}

// ================= つり輪キャップ（金・内側から差し込んで荷重を受ける） =================
cap_c = 0.25;  cap_t = 3.2;  z_c0 = zcut + 3;
r_tube = r_op - 0.35;  z_tube = z_ct + 1;
function rin(z) = ro - (z - zcut) - T - cap_c;               // 上半分の内側の円すい（すき間込み）
module cap() difference() {
    union() {
        rotate_extrude() polygon([[rin(z_c0) - cap_t, z_c0], [rin(z_c0), z_c0], [r_tube, z_top + 0.1], [r_tube, z_tube],
                                  [r_tube - 4, z_tube + 4], [7, z_tube + 12], [5, z_tube + 14], [0, z_tube + 14], [0, z_c0]]);
        translate([0,0,z_tube + 20.5]) rotate([90,0,0]) rotate_extrude($fn=64) translate([8.2,0]) circle(r=2.6, $fn=24);
    }
    // 中は45°の円すい状に空洞（毛糸玉が入り込める・サポート不要）
    intersection() {
        translate([0,0,z_c0 - eps]) cylinder(r1=rin(z_c0) - cap_t, r2=0, h=rin(z_c0) - cap_t);
        translate([0,0,z_c0 - 1]) cylinder(r=60, h=z_tube + 8 - z_c0);
    }
}

// ================= 台座（金・下の円すいにかぶせる） =================
b_t = 2.6;
module base() {
    rotate_extrude() polygon([[r_bot - 6, z_bot - 2], [r_bot + 0.25 + b_t, z_bot - 2], [r_bot + 0.25 + b_t, z_bot],
                              [ro + 0.25 + b_t, -zcut], [ro + 0.25, -zcut], [r_bot + 0.25, z_bot], [r_bot - 6, z_bot]]);
    petals(-zcut - eps, -zcut + 5, 16, true);
    intersection() {   // 下の玉飾り：底面より下に出ないように切りそろえる
        for (i = [0:23]) rotate(i*15) translate([r_bot + 0.25 + b_t, 0, z_bot - 1]) scale([0.6,1,1]) sphere(r=1.8, $fn=16);
        translate([0,0,z_bot - 2]) cylinder(r=80, h=10);
    }
    for (i = [0:15]) rotate(i*22.5 + 11.25) hull() {
        // 下端は足の上で表面に埋め込み、上へ行くほど少しずつ浮き出す（空中から始まる所を作らない）
        translate([r_bot + 0.25 + b_t - 1.0, 0, z_bot]) sphere(r=1.0, $fn=12);
        translate([ro + 0.25 + b_t - 0.9 - 0.6, 0, -zcut - 0.9]) sphere(r=1.0, $fn=12);
    }
}

BLUE = [0.45, 0.75, 1.0, 0.55]; GOLD = [0.86, 0.68, 0.22, 1];
module all(gap=0) {
    color(BLUE) lower();
    color(BLUE) translate([0,0,gap]) upper();
    color(GOLD) translate([0,0,gap*1.6]) cap();
    color(GOLD) translate([0,0,gap*2.4]) crown();
    color(GOLD) translate([0,0,-gap]) base();
    color(GOLD) translate([0,0,gap]) at_exit() translate([0,0,-0.6 + gap/3]) grommet();
}
// 印刷の向きで書き出し：lower=底を下, upper=差し込み筒を下, crown=天面を下（逆さ）, cap/base=そのまま
if (part == "lower") translate([0,0,-z_bot]) lower();
else if (part == "upper") translate([0,0,-z_sp]) upper();
else if (part == "cap") translate([0,0,-z_c0]) cap();
else if (part == "crown") translate([0,0,z_ct + 0.6]) rotate([180,0,0]) crown();
else if (part == "base") translate([0,0,-(z_bot-2)]) base();
else if (part == "grommet") translate([0,0,g_top]) rotate([180,0,0]) grommet();   // 平らにした玉縁の頂点を下に
else if (part == "a_lower") lower();
else if (part == "a_upper") upper();
else if (part == "a_cap") cap();
else if (part == "a_crown") crown();
else if (part == "a_base") base();
else if (part == "a_grommet") at_exit() translate([0,0,-0.6]) grommet();
else if (part == "exploded") all(30);
else if (part == "section") difference() { all(0); translate([0,-150,-150]) cube(300); }
else all(0);
echo(str("ro=",ro," r_bot=",r_bot," r_op=",r_op," z_bot=",z_bot," z_top=",z_top," Rn=",Rn," Rc=",Rc," z_cb=",z_cb, " height=", z_tube+20.5+10.8 - (z_bot-2), " z_tube=", z_tube));
