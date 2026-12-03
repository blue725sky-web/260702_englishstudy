// デザイン案ラフ（各パーツ単色・組み立て式）
motif = "penguin"; // penguin / kakigori / mushroom / ramune / gem / goldfish
$fn = 64;
BLUE  = [0.25, 0.65, 1.0, 0.5];
PINK  = [0.97, 0.62, 0.78, 1];
BLACK = [0.12, 0.12, 0.14, 1];
WHITE = [0.97, 0.97, 0.97, 1];
GOLD  = [0.85, 0.68, 0.25, 1];
GREEN = [0.35, 0.75, 0.35, 1];
YARN  = [0.93, 0.80, 0.55, 0.95];

cap_z = 118;
module pole(c=WHITE) color(c) cylinder(d=12, h=cap_z + 4);
module yarn(z0=8) color(YARN) translate([0,0,z0]) translate([0,0,40]) scale([1,1,1.1]) sphere(r=36);
module loop(z, c) color(c) translate([0,0,z]) rotate([90,0,0]) rotate_extrude() translate([7,0]) circle(r=2.2);

// ---------- ペンギンと氷 ----------
module penguin() {
    color(BLUE) difference() {
        linear_extrude(14) offset(r=3) polygon([[-50,-30],[-20,-52],[25,-48],[52,-15],[45,30],[10,50],[-35,44],[-55,10]]);
        translate([0,0,4]) cylinder(r=40, h=20);
    }
    pole(WHITE);
    translate([0,0,cap_z]) {
        color(BLACK) intersection() { scale([1,1,0.85]) sphere(r=40); translate([-60,-60,-2]) cube(120); }
        color(WHITE) translate([0,-12,12]) scale([1,0.9,0.75]) intersection() {
            sphere(r=33); translate([-50,-80,-50]) cube([100,50,100]); }
        color(BLACK) for (s=[-1,1]) translate([s*11,-36.5,16]) sphere(d=6);
        color(GOLD) translate([0,-38,9]) rotate([90,0,0]) cylinder(r1=5, r2=0.5, h=9);
        color(PINK) for (s=[-1,1]) translate([s*20,-32,8]) scale([1,0.4,0.6]) sphere(r=4);
    }
    loop(cap_z + 37, BLACK);
}

// ---------- かき氷 ----------
module kakigori() {
    color(WHITE) difference() {
        union() { cylinder(r1=30, r2=48, h=22); cylinder(r=24, h=4); }
        translate([0,0,4]) cylinder(r1=26, r2=45, h=20);
    }
    color(BLUE) translate([0,0,21]) rotate_extrude() translate([46.5,0]) circle(r=2.2);
    pole(WHITE);
    translate([0,0,cap_z]) {
        color(BLUE) intersection() {
            union() {
                scale([1,1,0.9]) sphere(r=38);
                for (a=[0:45:359]) rotate(a) translate([30,0,0]) sphere(r=14);
                for (a=[20:60:359]) rotate(a) translate([16,0,18]) sphere(r=14);
            }
            translate([-60,-60,-4]) cube(120);
        }
        color(PINK) translate([0,0,38]) sphere(r=9);
        color(GREEN) translate([0,0,46]) rotate([0,20,0]) cylinder(d=2.4, h=12);
    }
    color(GREEN) translate([4.5,0,cap_z+57]) rotate([90,0,0]) rotate_extrude() translate([4,0]) circle(r=1.6);
}

// ---------- きのこ ----------
module mushroom() {
    color(GREEN) {
        cylinder(r=46, h=3);
        for (a=[0:15:359]) rotate(a) translate([44,0,0]) hull() { cylinder(r=4, h=1); translate([2,0,12]) sphere(r=1.5); }
    }
    color(WHITE) for (a=[40:120:359]) rotate(a) translate([30,0,3]) { sphere(r=3.5); }
    pole(WHITE);
    translate([0,0,cap_z]) {
        color(PINK) intersection() { scale([1,1,0.75]) sphere(r=50); translate([-60,-60,-1]) cube(120); }
        color(WHITE) for (p=[[0,0,90],[30,25,30],[30,95,28],[30,165,30],[30,235,28],[30,305,30],[18,60,58],[18,180,58],[18,300,58]])
            rotate(p[1]) rotate([0, p[0]==0?0:90-p[2], 0]) translate([0,0,0]) rotate([0,0,0])
                translate([p[0]*cos(0),0,0]) translate([0,0,0]) dot(p);
    }
    loop(cap_z + 37, PINK);
}
module dot(p) {
    // 球面上に白い水玉
    r = 50; a = p[2]; 
    color(WHITE) rotate([0, 90 - a, 0]) translate([0,0,0]);
}
module mushroom_dots() translate([0,0,cap_z]) color(WHITE)
    for (q=[[0,90],[0,45],[72,45],[144,45],[216,45],[288,45],[36,20],[108,20],[180,20],[252,20],[324,20]])
        rotate(q[0]) scale([1,1,0.75]) rotate([0,90-q[1],0]) translate([0,0,49]) scale([1,1,0.35]) sphere(r=q[1]==90?9:7);

// ---------- ラムネ瓶 ----------
module ramune() {
    yarn(4);
    color(BLUE) {
        cylinder(r=45, h=95);
        translate([0,0,95]) cylinder(r1=45, r2=22, h=30);
        translate([0,0,125]) cylinder(r1=22, r2=14, h=10);   // くびれ
        translate([0,0,135]) cylinder(r1=14, r2=17, h=8);
        translate([0,0,143]) cylinder(r=17, h=12);
    }
    color(WHITE) translate([0,0,132]) sphere(r=12);           // ビー玉
    color(WHITE) translate([0,0,155]) difference() { cylinder(r=18.5, h=8); translate([0,0,-1]) cylinder(d=8, h=20); }
}

// ---------- 宝石 ----------
module gem() {
    yarn(6);
    color(BLUE) {
        cylinder(r1=22, r2=56, h=60, $fn=10);
        translate([0,0,60]) cylinder(r1=56, r2=36, h=28, $fn=10);
    }
    color(GOLD) translate([0,0,60]) rotate([0,0,0]) difference() { cylinder(r=57.5, h=3, $fn=10); translate([0,0,-1]) cylinder(r=54, h=5, $fn=10); }
    color(GOLD) translate([0,0,88]) difference() { cylinder(r=10, h=4); translate([0,0,-1]) cylinder(d=8, h=6); }
    loop(100, GOLD);
}

// ---------- 金魚鉢 ----------
module goldfish() {
    yarn(16);
    color(BLUE) difference() {
        union() {
            intersection() { translate([0,0,58]) sphere(r=60); cylinder(r=70, h=108); }
            translate([0,0,104]) rotate_extrude() translate([44,0]) scale([1.4,1]) circle(r=4);   // ふち
        }
    }
    color(BLUE) translate([0,0,104]) cylinder(r=44, h=3);                                 // フタ
    // 金魚（フタのふちにのぞく）
    translate([20,-40,110]) rotate([0,0,-30]) {
        color(PINK) scale([1.4,0.7,1]) sphere(r=9);
        color(PINK) translate([-16,0,2]) rotate([0,-20,0]) scale([1,0.25,1]) for (s=[-1,1]) rotate([0,s*25,0]) translate([-6,0,0]) sphere(r=7);
        color(BLACK) for (s=[-1,1]) translate([8,s*4.5,3]) sphere(d=3);
    }
    // 水草
    color(GREEN) for (i=[0:2]) translate([-30+i*7, -20+i*2, 4]) rotate([0, 8*(i-1), 0])
        for (k=[0:6]) translate([2.5*sin(k*70), 0, k*8]) sphere(r=2.6);
    color(WHITE) translate([0,0,107]) difference() { cylinder(r=6, h=3); translate([0,0,-1]) cylinder(d=8, h=5); }
}

if (motif=="penguin") { penguin(); yarn(); }
else if (motif=="kakigori") { kakigori(); yarn(); }
else if (motif=="mushroom") { 
    color(GREEN) { cylinder(r=46, h=3);
        for (a=[0:15:359]) rotate(a) translate([44,0,0]) hull() { cylinder(r=4, h=1); translate([2,0,12]) sphere(r=1.5); } }
    pole(WHITE);
    translate([0,0,cap_z]) color(PINK) intersection() { scale([1,1,0.75]) sphere(r=50); translate([-60,-60,-1]) cube(120); }
    mushroom_dots(); loop(cap_z + 37, PINK); yarn(); }
else if (motif=="ramune") ramune();
else if (motif=="gem") gem();
else goldfish();
