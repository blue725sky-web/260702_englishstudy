// ぶら下げ式デザイン案ラフ（各パーツ単色）
motif = "lantern"; // lantern / potion / jelly
$fn = 72;
BLUE  = [0.25, 0.65, 1.0, 0.45];
PINK  = [0.97, 0.58, 0.76, 1];
BLACK = [0.12, 0.12, 0.14, 1];
WHITE = [0.97, 0.97, 0.97, 1];
GOLD  = [0.86, 0.68, 0.22, 1];
YARN  = [0.62, 0.86, 0.72, 1];     // 中の毛糸（ミント色の例）
STRAP = [0.55, 0.38, 0.25, 1];
HANDLE= [0.30, 0.22, 0.18, 1];

module yarn_ball(c=[0,0,0], r=34) color(YARN) translate(c) scale([1,1,1.08]) sphere(r=r);
module strand(pts) color(YARN) for (i=[0:len(pts)-2]) hull() { translate(pts[i]) sphere(r=1.3, $fn=12); translate(pts[i+1]) sphere(r=1.3, $fn=12); }
module ring(z, c=GOLD, r=8) color(c) translate([0,0,z]) rotate([90,0,0]) rotate_extrude() translate([r,0]) circle(r=2.4, $fn=24);
// カバンの持ち手とストラップ
module hanger(ztop) {
    color(STRAP) translate([0,0,ztop]) rotate([90,0,0]) difference() {
        hull() { translate([0,0,0]) cylinder(r=5, h=12, center=true); translate([0,34,0]) cylinder(r=5, h=12, center=true); }
        hull() { cylinder(r=3, h=20, center=true); translate([0,34,0]) cylinder(r=3, h=20, center=true); }
    }
    color(HANDLE) translate([-70,0,ztop+34]) rotate([0,90,0]) cylinder(r=6, h=140);
}
module grommet(p, rot, c=GOLD) color(c) translate(p) rotate(rot) rotate_extrude() translate([5,0]) circle(r=1.8, $fn=20);

// ========== 1. ちょうちん金魚鉢 ==========
module lantern() {
    yarn_ball([0,0,-2], 36);
    color(BLUE) difference() {
        intersection() { scale([1,1,0.92]) sphere(r=52); translate([-60,-60,-44]) cube([120,120,84]); }
        scale([1,1,0.92]) sphere(r=50);
    }
    // ちょうちんのリブ
    color(BLUE) for (z=[-30,-15,0,15,30]) translate([0,0,z]) rotate_extrude() translate([sqrt(52*52 - pow(z/0.92,2)) - 0.3, 0]) circle(r=1.4, $fn=16);
    // 上下の金のフチ（上＝フタ）
    color(GOLD) { translate([0,0,38]) cylinder(r=27, h=8); translate([0,0,45]) cylinder(r1=27, r2=20, h=4);
                  translate([0,0,-48]) cylinder(r=24, h=6); }
    ring(57);
    // 金魚（側面を泳ぐ）
    translate([0,0,6]) rotate(-35) translate([0,-51,0]) rotate([0,-12,0]) {
        color(PINK) { scale([1.5,0.55,0.9]) sphere(r=9);
            translate([-14,0,0]) for (s=[-1,1]) rotate([0,s*30,0]) translate([-6,0,0]) scale([1,0.3,0.55]) sphere(r=8);
            translate([0,0,8]) rotate([0,-25,0]) scale([0.8,0.25,0.6]) sphere(r=6); }
        color(BLACK) translate([9,-4.3,2]) sphere(d=3.2);
    }
    // 小さな泡
    color(BLUE) for (p=[[14,-52,22],[19,-49,30],[22,-45,37]]) translate(p) sphere(r=2.2+p[2]/30);
    // 斜め下の糸出し穴（金のハトメ）
    grommet([0,-36,-33], [-45,0,0]);
    strand([[0,-37,-34],[0,-42,-40],[3,-50,-55],[-4,-60,-75],[6,-70,-95]]);
    hanger(59);
}

// ========== 2. ポーション瓶 ==========
module potion() {
    yarn_ball([0,0,-8], 33);
    color(BLUE) {
        translate([0,0,-52]) rotate(22.5) cylinder(r1=36, r2=46, h=8, $fn=8);
        translate([0,0,-44]) rotate(22.5) cylinder(r=46, h=58, $fn=8);
        translate([0,0,14]) rotate(22.5) cylinder(r1=46, r2=18, h=26, $fn=8);
        translate([0,0,40]) rotate(22.5) cylinder(r=14, h=14, $fn=8);
    }
    // 金の王冠キャップ
    color(GOLD) translate([0,0,54]) { rotate(22.5) cylinder(r=17, h=9, $fn=8);
        for (a=[0:45:359]) rotate(a+22.5) translate([15.5,0,9]) sphere(r=2.6, $fn=16); }
    ring(73);
    // ピンクのリボン
    color(PINK) translate([0,0,44]) {
        rotate_extrude() translate([14.5,0]) square([2,5]);
        translate([0,-16,2.5]) { for (s=[-1,1]) rotate([0,s*35,0]) translate([s*8,0,0]) scale([1,0.35,0.6]) sphere(r=8);
            sphere(r=3.2);
            for (s=[-1,1]) hull() { sphere(r=1.5); translate([s*7,-1,-18]) scale([1,0.4,1]) sphere(r=2.5); } }
    }
    // ラベル（白）＋金のふち
    translate([0,-42.7,-14]) rotate([90,0,0]) {
        color(GOLD) scale([1,0.75,1]) cylinder(r=20, h=1.2);
        color(WHITE) translate([0,0,1]) scale([1,0.75,1]) cylinder(r=17.5, h=1.2);
        color(PINK) translate([0,0,2]) linear_extrude(0.8) scale(0.9) { // ハート
            translate([-3.5,2]) circle(r=4.2); translate([3.5,2]) circle(r=4.2);
            polygon([[-7.6,0.5],[7.6,0.5],[0,-9]]); }
    }
    // 下寄りの横の糸出し穴
    grommet([30,-31,-34], [90,0,45]);
    strand([[31,-32,-34],[38,-38,-40],[44,-44,-56],[40,-50,-78],[48,-55,-98]]);
    hanger(75);
}

// ========== 3. 逆さクラゲ・しぶきチャーム ==========
module jelly() {
    // しぶきの傘（クリアブルー）
    color(BLUE) translate([0,0,40]) {
        intersection() { scale([1,1,0.55]) sphere(r=44); translate([-50,-50,0]) cube(100); }
        for (a=[0:30:359]) rotate(a) translate([40,0,0]) scale([1,1,0.6]) sphere(r=7);
    }
    color(BLUE) for (a=[15:60:359]) rotate(a) translate([40,0,26]) { sphere(r=3.6); cylinder(r1=3.4, r2=0, h=7); }
    color(BLUE) for (a=[45:60:359]) rotate(a) translate([31,0,30]) { sphere(r=2.6); cylinder(r1=2.5, r2=0, h=5); }
    ring(68, [0.25,0.65,1.0,0.8]);
    // 軸（白）
    color(WHITE) translate([0,0,-48]) cylinder(d=10, h=90);
    yarn_ball([0,0,-4], 34);
    // 下のストッパー（ピンクのしずく形）
    color(PINK) translate([0,0,-44]) { cylinder(r1=16, r2=13, h=5);
        translate([0,0,-6]) cylinder(r1=6, r2=16, h=6); translate([0,0,-10]) sphere(r=6); }
    // 目（傘に黒）
    color(BLACK) for (s=[-1,1]) translate([s*11, -38, 50]) sphere(d=4.5);
    strand([[22,-26,-12],[30,-34,-30],[26,-40,-55],[34,-46,-80],[28,-50,-100]]);
    hanger(70);
}

if (motif=="lantern") lantern(); else if (motif=="potion") potion(); else jelly();
