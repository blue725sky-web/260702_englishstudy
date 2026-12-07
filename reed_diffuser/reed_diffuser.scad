// =====================================================================
//  微香・長持ち リードディフューザーボトル（香水原液用）
//  OpenSCAD parametric model  —  PETG / サポート材不要設計
//
//  パーツ:
//    "tank"    : 1. タンク（本体）
//    "lid"     : 2. 中蓋（芯固定・ボス付き）
//    "cap"     : 3a. 外蓋 本体（ラビリンス＋通気穴4個）
//    "shutter" : 3b. 外蓋 回転シャッター（パチンとはめる円盤）
//    "assembly": 組立確認用（断面表示可）
//
//  書き出し例:  openscad -D 'part="tank"' -o tank.stl reed_diffuser.scad
//  ※ 各パーツは「印刷向きのまま」出力されます（そのままスライサーへ）。
// =====================================================================

/* [出力パーツ] */
part = "assembly";   // [tank, lid, cap, shutter, assembly, exploded]
cutaway = true;      // assembly 表示時に断面で見せる

/* [全体寸法] */
body_d        = 50;    // 外径
tank_h        = 45;    // タンク高さ
cap_h         = 25;    // 外蓋高さ（タンク肩～外蓋天面）

/* [タンク] */
wall_t        = 2.4;   // 壁厚（最低2.4）
bottom_t      = 5.0;   // 底厚（低重心化のため厚め。最低2.4）
neck_h        = 6.0;   // 上部リップ（外蓋がかぶるネック）の高さ
foot_chamfer  = 0.8;   // 底外周の面取り（象の足対策）
inner_fillet  = 2.0;   // 内底コーナーの45°面取り（洗いやすさ・強度）

/* [中蓋] */
lid_t         = 2.0;   // 中蓋天板（フランジ）厚
plug_h        = 5.0;   // ネック内に差し込むプラグ深さ（< neck_h）
plug_t        = 1.6;   // プラグ（リング）肉厚
wick_hole_d   = 4.0;   // 芯穴径
boss_d        = 10.0;  // ボス外径
boss_h        = 5.0;   // ボス高さ（天板下に突出）
pry_notch_w   = 4.0;   // 取り外し用ノッチ幅

/* [外蓋 本体] */
cap_wall      = 2.0;   // 外蓋側壁厚
cap_top_t     = 2.0;   // 天面厚
vent_d        = 2.5;   // 通気穴径
vent_n        = 4;     // 通気穴数（90°間隔）
vent_r        = 19.75; // 通気穴のピッチ円半径
top_zone_h    = 5.0;   // シャッターがかぶる上部（縮径部）の高さ
top_step      = 1.5;   // 上部縮径量（片側）
baffle_t      = 1.2;   // バッフル壁厚
baffle_r      = [7.0, 12.0, 16.5];  // バッフル内半径 [A(下開放), B(上窓), C(下開放)]
flow_gap      = 4.0;   // A,C 下端と中蓋上面のすき間（空気の通り道）
seal_gap      = 0.3;   // B 下端と中蓋上面のすき間（ほぼ密着）
window_n      = 4;     // B の菱形窓数
window_d      = 4.0;   // 菱形窓の対角寸法（45°でサポート不要）

/* [回転シャッター] */
sh_t          = 1.6;   // 円盤厚
sh_skirt_h    = 4.0;   // スカート高さ
sh_skirt_t    = 1.6;   // スカート肉厚
snap_c        = 3.0;   // 天面からスナップ中心までの距離
snap_depth    = 0.8;   // 外蓋側V溝深さ
snap_groove_hh= 1.1;   // V溝の半高さ（溝傾斜 < 45°）
sh_slots      = 6;     // スカートのスリット数（たわみ用）
sh_slot_w     = 1.6;
grip_n        = 24;    // ローレット（縦リブ）本数
grip_r        = 0.6;

/* [クリアランス（片側）] */
clr_lid       = 0.15;  // タンク⇔中蓋（密閉重視）
clr_cap       = 0.25;  // タンク⇔外蓋（着脱しやすく）
clr_shutter   = 0.30;  // 回転シャッター可動部

/* [品質] */
$fn = 128;

// ---------------------------------------------------------------------
//  派生寸法
// ---------------------------------------------------------------------
R          = body_d/2;
neck_or    = R - cap_wall - clr_cap;          // ネック外半径
neck_ir    = neck_or - wall_t;                // ネック内半径（壁2.4確保）
tank_ir    = R - wall_t;                      // 胴部内半径
shoulder_z = tank_h - neck_h;                 // 肩の高さ
lid_fr     = neck_or - 0.25;                  // 中蓋フランジ半径
plug_or    = neck_ir - clr_lid;               // プラグ外半径
cap_bore   = neck_or + clr_cap;               // 外蓋内半径（ネック部）
top_or     = R - top_step;                    // 外蓋上部の縮径外半径
groove_r   = top_or - snap_depth;             // V溝底半径
top_ir     = groove_r - 1.2;                  // 上部内半径（溝部肉厚1.2）
ceil_z     = cap_h - cap_top_t;               // 外蓋天井下面（外蓋座標）
lid_top_z  = neck_h + lid_t;                  // 中蓋上面（外蓋座標）
sh_ir      = top_or + clr_shutter;            // シャッタースカート内半径
sh_or      = sh_ir + sh_skirt_t;
bead_r     = groove_r + clr_shutter;          // スナップビード先端半径
bead_p     = sh_ir - bead_r;                  // ビード突出量

assert(bottom_t >= 2.4 && wall_t >= 2.4, "tank wall/bottom must be >= 2.4mm");
assert(plug_h < neck_h, "plug must fit inside neck");
assert(vent_r + vent_d/2 < top_ir - 0.3, "vents must be inside cap top zone");
assert(vent_r - vent_d/2 > baffle_r[2] + baffle_t + 0.3, "vents must be outside baffle C");
assert(bead_p + snap_c <= sh_skirt_h, "snap bead must fit on skirt");

// =====================================================================
//  1. タンク（印刷向き＝使用向き）
// =====================================================================
module tank() {
    z1 = shoulder_z - (tank_ir - neck_ir);    // 内径を45°で絞り始める高さ
    rotate_extrude() polygon([
        [0, 0],
        [R - foot_chamfer, 0],
        [R, foot_chamfer],
        [R, shoulder_z],
        [neck_or, shoulder_z],
        [neck_or, tank_h - 0.4],
        [neck_or - 0.4, tank_h],               // 外蓋の導入面取り
        [neck_ir, tank_h],
        [neck_ir, shoulder_z],
        [tank_ir, z1],                          // 45°絞り（オーバーハング45°以内）
        [tank_ir, bottom_t + inner_fillet],
        [tank_ir - inner_fillet, bottom_t],
        [0, bottom_t]
    ]);
}

// =====================================================================
//  2. 中蓋（使用向きで定義：z=0 がタンク上端）
// =====================================================================
module lid_use() {
    difference() {
        rotate_extrude() union() {
            // フランジ天板
            square([lid_fr, lid_t]);
            // プラグリング（先端に導入面取り0.5）
            polygon([
                [plug_or - plug_t, 0],
                [plug_or, 0],
                [plug_or, -plug_h + 0.5],
                [plug_or - 0.5, -plug_h],
                [plug_or - plug_t, -plug_h]
            ]);
            // ボス
            translate([0, -boss_h]) square([boss_d/2, boss_h + 0.01]);
        }
        // 芯穴
        cylinder(d = wick_hole_d, h = 100, center = true);
        // 取り外し用ノッチ（フランジ外周）
        translate([lid_fr - 1.0, -pry_notch_w/2, -1])
            cube([5, pry_notch_w, lid_t + 2]);   // 全厚カット（ブリッジ無し）
    }
}
module lid() {   // 印刷向き：天面を下に（プラグ・ボスが上向き）
    translate([0, 0, lid_t]) mirror([0, 0, 1]) lid_use();
}

// =====================================================================
//  3a. 外蓋 本体（使用向き：z=0 がタンク肩に当たる下端）
// =====================================================================
module cap_use() {
    zt = cap_h;
    difference() {
        union() {
            // 外殻（回転断面）
            rotate_extrude() polygon([
                [cap_bore, 0],
                [R, 0],
                [R, zt - top_zone_h - top_step],
                [top_or, zt - top_zone_h],              // 45°縮径
                [top_or, zt],
                [0, zt],
                [0, ceil_z],
                [top_ir, ceil_z],
                [top_ir, zt - top_zone_h - 1.5],
                [cap_bore, zt - top_zone_h - 1.5 - (cap_bore - top_ir)] // 45°
            ]);
            // ラビリンス用バッフル（天井から吊り下げ）
            baffle(baffle_r[0], lid_top_z + flow_gap);      // A: 下開放
            difference() {                                  // B: 下は中蓋に近接、上部に窓
                baffle(baffle_r[1], lid_top_z + seal_gap);
                for (i = [0 : window_n - 1])
                    rotate([0, 0, 45 + i * 360 / window_n])
                        translate([baffle_r[1] + baffle_t/2, 0, ceil_z - 0.8 - window_d/2])
                            rotate([0, 45, 0])                // 菱形窓（45°）
                                cube([window_d/sqrt(2), 10, window_d/sqrt(2)], center = true);
            }
            baffle(baffle_r[2], lid_top_z + flow_gap);      // C: 下開放
        }
        // 通気穴
        for (i = [0 : vent_n - 1])
            rotate([0, 0, i * 360 / vent_n])
                translate([vent_r, 0, ceil_z - 1]) cylinder(d = vent_d, h = cap_top_t + 2, $fn = 48);
        // スナップ用V溝
        rotate_extrude() polygon([
            [top_or + 0.01, zt - snap_c + snap_groove_hh],
            [groove_r,      zt - snap_c],
            [top_or + 0.01, zt - snap_c - snap_groove_hh],
            [top_or + 2,    zt - snap_c - snap_groove_hh],
            [top_or + 2,    zt - snap_c + snap_groove_hh]
        ]);
        // 「全開」位置マーカー（通気穴0°の真下、外周に縦溝・先端45°）
        hull() for (z = [zt - top_zone_h - top_step - 8, zt - top_zone_h - top_step - 1.5])
            translate([R, 0, z]) rotate([45, 0, 0]) cube([1.2, 1.0, 1.0], center = true);
    }
}
module baffle(ri, z_bottom) {
    translate([0, 0, z_bottom])
        difference() {
            cylinder(r = ri + baffle_t, h = ceil_z - z_bottom + 0.01);
            translate([0, 0, -1]) cylinder(r = ri, h = ceil_z - z_bottom + 2);
        }
}
module cap() {   // 印刷向き：天面を下に
    translate([0, 0, cap_h]) mirror([0, 0, 1]) cap_use();
}

// =====================================================================
//  3b. 回転シャッター（使用向き：z=0 が円盤下面＝外蓋天面）
// =====================================================================
module shutter_use() {
    difference() {
        union() {
            rotate_extrude() union() {
                square([sh_or, sh_t]);                              // 円盤
                translate([sh_ir, -sh_skirt_h]) square([sh_skirt_t, sh_skirt_h + 0.01]); // スカート
                polygon([                                           // スナップビード（印刷時の下面は約40°）
                    [sh_ir + 0.01, -snap_c + bead_p * 1.2],
                    [bead_r,       -snap_c],
                    [sh_ir + 0.01, -snap_c - bead_p]
                ]);
            }
            // ローレット（縦リブ）
            for (i = [0 : grip_n - 1])
                rotate([0, 0, 7.5 + i * 360 / grip_n])
                    translate([sh_or, 0, -sh_skirt_h]) cylinder(r = grip_r, h = sh_skirt_h + sh_t, $fn = 16);
            // 位置マーカー（0°＝穴位置。外蓋マーカーと合わせると全開）
            translate([sh_or, 0, -sh_skirt_h])
                linear_extrude(sh_skirt_h + sh_t) polygon([[-0.2, -1.5], [1.6, 0], [-0.2, 1.5]]);
        }
        // シャッター穴（外蓋の通気穴と同径・同ピッチ）
        for (i = [0 : vent_n - 1])
            rotate([0, 0, i * 360 / vent_n])
                translate([vent_r, 0, -1]) cylinder(d = vent_d, h = sh_t + 2, $fn = 48);
        // たわみ用スリット
        for (i = [0 : sh_slots - 1])
            rotate([0, 0, 30 + i * 360 / sh_slots])
                translate([sh_ir - 1, -sh_slot_w/2, -sh_skirt_h - 1]) cube([sh_skirt_t + 3, sh_slot_w, sh_skirt_h + 1]);
    }
}
module shutter() {   // 印刷向き：円盤を下に（スカートが上向き）
    translate([0, 0, sh_t]) mirror([0, 0, 1]) shutter_use();
}

// =====================================================================
//  組立表示
// =====================================================================
module assembly() {
    color("LightSkyBlue", 0.9) tank();
    color("Orange") translate([0, 0, tank_h]) lid_use();
    color("WhiteSmoke", 0.9) translate([0, 0, shoulder_z]) cap_use();
    color("MediumSeaGreen") translate([0, 0, shoulder_z + cap_h]) shutter_use();
    // 芯（参考表示）
    color("Wheat") translate([0, 0, bottom_t + 1]) cylinder(d = 3.6, h = tank_h + lid_t + 10 - bottom_t - 1, $fn = 24);
}

if (part == "tank")          tank();
else if (part == "lid")      lid();
else if (part == "cap")      cap();
else if (part == "shutter")  shutter();
else if (part == "exploded") {   // 分解図（使用向き）
    color("LightSkyBlue") tank();
    color("Orange") translate([0, 0, tank_h + 15]) lid_use();
    color("WhiteSmoke") translate([0, 0, shoulder_z + 35]) cap_use();
    color("MediumSeaGreen") translate([0, 0, shoulder_z + cap_h + 50]) shutter_use();
}
else if (part == "assembly") {
    if (cutaway) difference() { assembly(); translate([0, -100, -1]) cube([200, 200, 200]); }
    else assembly();
}
