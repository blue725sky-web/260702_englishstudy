// 回転式ヤーンホルダー モチーフ案（見た目確認用ラフ）
motif  = "jelly";   // jelly / cloud / whale
scheme = "blue";    // blue = クリアブルー主体, pink = シルクピンク主体
$fn = 64;

BLUE = [0.25, 0.65, 1.0, 0.55];
PINK = [0.97, 0.62, 0.78, 1.0];
EYE  = [0.08, 0.15, 0.35, 1.0];
MAIN = scheme == "blue" ? BLUE : PINK;  // mix も本体はピンク
ACC  = scheme == "blue" ? PINK : BLUE;
SPRAY = scheme == "mix" ? BLUE : MAIN;   // mix = ピンクのくじら＋水色のしぶき
CHEEK = scheme == "mix" ? [1,0.45,0.6,1] : ACC;

pole_d = 12; cap_z = 118;

module pole() color(MAIN) cylinder(d=pole_d, h=cap_z + 4);
module yarn() color([0.93,0.80,0.55,0.95]) translate([0,0,8]) difference() {
    translate([0,0,42]) scale([1,1,1.1]) sphere(r=36);
    cylinder(d=pole_d+1, h=200, center=true);
}
module loop(z) color(MAIN) translate([0,0,z]) rotate([90,0,0]) rotate_extrude() translate([7,0]) circle(r=2.2);
module eyes(z, r, sp=14, d=5) color(EYE) for (s=[-1,1]) translate([s*sp, -r, z]) sphere(d=d);
module cheeks(z, r, sp=24) color(ACC) for (s=[-1,1]) translate([s*sp, -r, z]) scale([1,0.4,0.6]) sphere(r=5);

// ================= くらげ =================
module jelly() {
    // 受け皿：波のふち
    color(MAIN) {
        cylinder(r=46, h=3);
        translate([0,0,6]) rotate_extrude() translate([45,0]) circle(r=4);
        for (a=[0:20:359]) rotate(a) translate([45,0,9]) sphere(r=4.5);
    }
    color(ACC) for (a=[10:40:359]) rotate(a) translate([45,0,13]) sphere(r=2.2);
    pole();
    // かさ
    translate([0,0,cap_z]) {
        color(MAIN) {
            intersection() { scale([1,1,0.7]) sphere(r=48); cylinder(r=60, h=60); }
            for (a=[0:20:359]) rotate(a) translate([46,0,0]) scale([1,1,0.55]) sphere(r=7);
        }
        // 水玉模様
        color(ACC) for (p=[[0,-30,26],[22,-18,25],[-24,-12,26],[10,10,32],[-12,20,30],[30,12,20]])
            translate(p) sphere(r=3);
        // 短い足（ひらひら）
        color(ACC) for (a=[0:45:359]) rotate(a) translate([36,0,-2])
            for (i=[0:4]) translate([2.5*sin(i*90), 0, -i*4]) sphere(r=2.4);
        eyes(14, 44.5, 13, 5);
        cheeks(9, 44.5, 24);
    }
    loop(cap_z + 37);
}

// ================= 雨雲 =================
module cloud() {
    // 受け皿：しずくの波紋
    color(MAIN) {
        cylinder(r=46, h=3);
        for (r=[46, 34]) translate([0,0,3]) rotate_extrude() translate([r,0]) circle(r=r==46?5:2.2);
    }
    color(ACC) translate([0,0,3]) rotate_extrude() translate([40,0]) circle(r=1.8);
    pole();
    translate([0,0,cap_z]) {
        color(MAIN) intersection() {
            union() {
                translate([0,0,8]) sphere(r=28);
                for (s=[-1,1]) translate([s*30,0,0]) sphere(r=21);
                for (s=[-1,1], t=[-1,1]) translate([s*16, t*20, 2]) sphere(r=21);
                translate([0, 26, 0]) sphere(r=18);
                translate([0,-26, 0]) sphere(r=18);
            }
            translate([-80,-80,-4]) cube(160);
        }
        eyes(10, 42, 10, 5);
        cheeks(4, 40, 19);
        // 雨つぶ
        color(ACC) for (p=[[-34,-6],[34,-6],[-12,-30],[14,-30],[0,30]])
            translate([p[0], p[1], -12]) { sphere(r=3.2); cylinder(r1=3.1, r2=0, h=6); translate([0,0,6]) cylinder(d=1, h=4); }
    }
    loop(cap_z + 39);
}

// ================= くじら =================
module whale() {
    // 受け皿：くじらの体
    color(MAIN) difference() {
        union() {
            hull() { scale([1.15,1,1]) cylinder(r=46, h=16); translate([-62,0,0]) cylinder(r=14, h=10); }
            // しっぽ
            translate([-78,0,0]) for (s=[-1,1]) hull() {
                cylinder(r=5, h=8);
                translate([-12, s*20, 0]) scale([1,0.6,1]) cylinder(r=9, h=6);
            }
        }
        translate([0,0,3]) scale([1.15,1,1]) cylinder(r=42, h=20);
    }
    // 目とほっぺ（体の前側）
    color(EYE) for (s=[-1,1]) translate([30, s*0, 0]) rotate(s*0) translate([0,0,0]);
    color(EYE) translate([36, -38, 10]) sphere(d=5);
    color(CHEEK) translate([46, -30, 6]) scale([1,0.4,0.6]) sphere(r=5);
    color(EYE) translate([36, 38, 10]) sphere(d=5);
    color(CHEEK) translate([46, 30, 6]) scale([1,0.4,0.6]) sphere(r=5);
    // おなかの線
    color(scheme=="mix" ? [1,1,1,1] : ACC) for (z=[4,8]) translate([0,0,z]) scale([1.15,1,1]) rotate_extrude() translate([46.3,0]) circle(r=0.9);
    pole();
    // かさ：潮吹き
    translate([0,0,cap_z]) {
        color(SPRAY) {
            for (a=[0:40:359]) rotate(a) hull() { translate([0,0,10]) sphere(r=7); translate([40,0,-6]) sphere(r=7); }
            translate([0,0,10]) sphere(r=10);
        }
        color(SPRAY) for (a=[20:40:359]) rotate(a) translate([44,0,-14]) { sphere(r=3.5); cylinder(r1=3.3, r2=0, h=6); }
        color(SPRAY) translate([0,0,24]) sphere(r=5);
    }
    color(SPRAY) translate([0,0,cap_z+33]) rotate([90,0,0]) rotate_extrude() translate([7,0]) circle(r=2.2);
}

if (motif == "jelly") jelly(); else if (motif == "cloud") cloud(); else whale();
yarn();
