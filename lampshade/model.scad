d1 = 75;
w1 = 1.0;
gap = 0.5;
tab_l1 = 18;
tab_l2 = 9;
tab_w = 14;
tab_t = 3;

h1 = 300;
d_min = 0;
w2 = 2.0;
f1 = 0.50;
f2 = 0.18;
s_t = 3.0;
s_o = 2.0;
e_t = 1.0;
e_l = 5.0;

use_g = true;
g_n = 6;
g_h = 45;
g_r = 16;
g_t = 3.0;

use_p = true;
p_w = 5.2;
p_h = 3.6;
p_r = 0.55;
p_x = 7.8;
p_y = 8.0;
p_a = 60;
w3 = 5.0;
f3 = 0.76;
f4 = 0.91;
f5 = 0.75;
arc1 = 110;
rot1 = 0;
f6 = 0.17;
f7 = 0.94;

h2 = 36;
p_a2 = 75;

// Two-piece joint. The sleeve is fixed to the upper half and slides into the
// lower half, on the side without holes. Its ends stop against the thick
// holed wall, which sets the rotation.
j_z = 18;      // cut height above the shoulder
j_len = 8;     // overlap on each side of the cut
j_t = 2.0;     // sleeve thickness
j_gap = 0.2;   // clearance per side, to the wall and at the sleeve ends
j_cham = 0.6;  // lead-in on the lower half, also clears elephant foot

// Tube fit options. Both replace the joint test's lower half and take the
// same upper half.
tube_id = 76;    // measured
tube_wall = 1.5; // assumed

fit_holes = false; // true adds the holes and their thicker wall to both options

// Option 1: sleeve over the outside of the tube. The bore tapers, so it
// still goes on if the tube is up to about 2 mm wider than assumed.
o_len = 5;       // overlap
o_gap = 0.4;     // clearance on diameter at the seat
o_flare = 2;     // extra bore diameter at the open end
o_wall = 2;
o_seat = 37.5;   // inner radius of the ledge that rests on the rim

// Option 2: short tapered plug with a flat shoulder that rests on the rim
c_tip = 73;      // tip diameter
c_top = 75.6;    // diameter at the shoulder, just under tube_id
c_len = 15;      // depth inside the tube
c_band = 5;      // straight section below the shoulder, full contact
c_wall = 4.4;    // wall at the rim, above and below. 2.2x the 2 mm shell, so
                 // about 10x as stiff (thickness cubed)
c_wall_tip = 2.5;

// Mesh test: thin wall with finer holes, one piece on the option 2 plug
n_h = 42;      // wall height above the shoulder
n_w = 2.5;     // wall thickness behind the holes
n_pw = 4;      // hole width
n_pv = 5;      // hole height, measured on the wall
n_px = 5.9;    // spacing around the wall
n_py = 5.5;    // row spacing
n_a = 75;      // upward angle
n_z0 = 10;     // holes start here, just above the plug's thick wall

part = "a"; // [a,b,joint,over,plug,mesh]
facets = 88;
samples = 48;

$fn = facets;
eps = 0.06;
p_h2 = p_h*cos(p_a2)/cos(p_a);
d2 = d1 + 2*w1;
tab_l = part!="b" ? tab_l2 : tab_l1;
d3 = max(d_min, d2 + 2*s_o);
R = d3/2;
r1 = d1/2 - gap;
r2 = r1 - tab_t - 0.8;
drop = max(tab_l,e_l);

function fr(z,h,r)=
    let(t=max(0,min(1,(z/h-f1)/(1-f1))))
    r*(f2+(1-f2)*cos(90*t));
module solid_a(h,r) {
    rotate_extrude(convexity=10) polygon(
        points=concat([[0,0]],
                      [for(i=[0:samples])
                       [fr(h*i/samples,h,r),h*i/samples]],
                      [[0,h]]));
}

module shell() {
    difference() {
        solid_a(h1,R);
        translate([0,0,-eps])
            solid_a(h1-w2+eps,R-w2);
    }
}

module ring() {
    union() {
        translate([0,0,-s_t])
        difference() {
            cylinder(h=s_t+0.9,r=R);
            translate([0,0,-eps])
                cylinder(h=s_t+0.9+2*eps,r=r2);
        }

        translate([0,0,-s_t-e_l])
        difference() {
            cylinder(h=e_l+0.9,r=R);
            translate([0,0,-eps])
                cylinder(h=e_l+0.9+2*eps,r=R-e_t);
        }

        ta = 2*asin(tab_w/(2*r1));
        for (a=[30,150,270]) {
            rotate([0,0,a-ta/2])
            rotate_extrude(angle=ta,convexity=4)
                translate([r1-tab_t,
                           -s_t-tab_l])
                    square([tab_t,tab_l+s_t+0.5]);
        }
    }
}

function ft(z) =
    let(f=max(0,min(1,(f4-z/h1)/
                      (f4-f3))))
    w2+(w3-w2)*f;

function fs(z) =
    let(f=max(0,min(1,(z/h1-f3)/
                      (f7-f3))))
    1-(1-f5)*f;

module pad() {
    z0=h1*(f6-0.045);
    z1=h1*min(0.97,f7+0.05);
    steps=50;
    arc=arc1+12;
    rotate([0,0,90+rot1-arc/2])
        rotate_extrude(angle=arc,convexity=10)
            polygon(points=concat(
                [for(i=[0:steps])
                    let(z=z0+(z1-z0)*i/steps)
                    [fr(z,h1,R)-0.30,z]],
                [for(i=[steps:-1:0])
                    let(z=z0+(z1-z0)*i/steps,
                        blend=min(1,i/3,(steps-i)/3),
                        t=w2+
                            (ft(z)-w2)*blend)
                    [fr(z,h1,R)-t,z]]
            ));
}

module cut_a(s=1,length=24,ph=p_h) {
    pr=min(p_r,ph*0.22);
    linear_extrude(height=length,center=true,convexity=4)
        offset(r=pr*s,$fn=12)
            offset(delta=-pr*s)
                polygon(points=[
                    [ph*s/2,0],
                    [0,p_w*s/2],
                    [-ph*s/2,0],
                    [0,-p_w*s/2]
                ]);
}

module cuts_1() {
    rows=max(2,floor(h1*(f7-f6)/p_y));
    for(row=[0:rows-1]) {
        z=h1*(f6+
            (f7-f6)*(row+0.5)/rows);
        r=fr(z,h1,R);
        arc=arc1;
        s=fs(z);
        count=max(2,floor((arc*PI/180)*r/(p_x*s)));
        st=(row%2==0) ? 0.25 : 0.75;
        for(col=[0:count-1]) {
            a=90+rot1-arc/2+arc*(col+st)/count;
            rotate([0,0,a])
                translate([r-ft(z)/2,0,z])
                    rotate([0,90-p_a,0])
                        cut_a(s);
        }
    }
}

module gussets() {
    h=min(g_h,h1*0.15);
    high_r=fr(h,h1,R)-w2;
    for(i=[0:g_n-1]) {
        rotate([0,0,360*i/g_n])
        hull() {
            translate([R-w2-g_r,-g_t/2,0])
                cube([g_r+0.7,g_t,1.2]);
            translate([high_r-0.2,-g_t/2,h-0.8])
                cube([0.9,g_t,0.8]);
        }
    }
}

module part_b() {
    difference() {
        union() {
            shell();
            ring();
            if (use_g) gussets();
            if (use_p) pad();
        }
        if (use_p) cuts_1();
    }
}

module cuts_2(extra=0) {
    m1 = 0.5;
    m2 = 0.9;

    hs = w3/2*tan(p_a2)
                + p_h2/2/cos(p_a2);
    usable = h2 - m1 - m2 - 2*hs;
    assert(usable>=0);
    rows = floor(usable/p_y)+1;

    length = (w3+2)/cos(p_a2) + 2*extra;
    arc = arc1;
    count = max(2,floor((arc*PI/180)*R/p_x));
    for(row=[0:rows-1]) {
        z = m1 + hs + usable/2 + (row-(rows-1)/2)*p_y;
        st = (row%2==0) ? 0.25 : 0.75;
        for(col=[0:count-1])
            rotate([0,0,90+rot1-arc/2+arc*(col+st)/count])
                translate([R-w3/2,0,z])
                    rotate([0,90-p_a2,0])
                        cut_a(1,length,p_h2);
    }
}

holes_a = use_p && (fit_holes || (part!="over" && part!="plug"));

module solid_body_a() {
    arc2 = arc1+12;
    difference() {
        cylinder(h=h2,r=R);
        translate([0,0,-eps])
            cylinder(h=h2+2*eps,r=R-w2);
    }
    if (holes_a)
        rotate([0,0,90+rot1-arc2/2])
            rotate_extrude(angle=arc2,convexity=4)
                translate([R-w3,0])
                    square([w3-0.3,h2]);
}

module body_a() {
    difference() {
        solid_body_a();
        if (holes_a) cuts_2();
    }
}

assert(d1>18 && d2>d1);
assert(w2>0 && w2<R/3);
assert(f1>=0 && f1<0.85 && f2>0.05 && f2<0.6);
assert(tab_l1>0 && tab_l2>0 && w1>0 && tab_t>0 && gap>0);
assert(r2>0 && r1-tab_t>=r2);
assert(tab_w>0 && tab_w<r1);
assert(e_t>0 && e_l>0 && R-e_t>d2/2);
assert(g_n>=3 && g_h>0 && g_r>0 && g_t>0);
assert(p_a>=0 && p_a<=65);
assert(p_a2>=0 && p_a2<=78 && p_y>p_h2/cos(p_a2));
assert(w3>=w2 && w3<R/3);
assert(arc1>0 && arc1<=140);
assert(p_w>0 && p_h>0 && p_r>0 &&
       p_r<min(p_w,p_h)/4 &&
       p_x>p_w && p_y>p_h/cos(p_a));
assert(f3>=0.5 && f4>f3 && f4<=0.96);
assert(f5>=0.5 && f5<=1);
assert(f6>=0.10 && f7<=0.94 && f7>f6 && f7>f3);
module j_sleeve() {
    ro = R-w2;
    a0 = arc1+12 + 2*asin(j_gap/(ro-j_t));
    rotate([0,0,90+rot1+a0/2])
        rotate_extrude(angle=360-a0,convexity=4)
            polygon([
                [ro-j_gap-j_t, j_z-j_len],
                [ro-j_gap-0.6, j_z-j_len],
                [ro-j_gap,     j_z-j_len+0.6],
                [ro-j_gap,     j_z],
                [ro+0.3,       j_z],
                [ro+0.3,       j_z+j_len+j_t+j_gap+0.3],
                [ro-j_gap-j_t, j_z+j_len]
            ]);
}

module part_a() {
    ring();
    body_a();
}

// Option 1, below the shoulder. z = 0 is the top of the tube.
module over_tube() {
    ri = (tube_id+2*tube_wall+o_gap)/2;
    ro = ri+o_flare/2+o_wall;
    rotate_extrude(convexity=6) polygon([
        [R-w2, 1.5], [R-eps, 8], [R, 8], [ro, 0], [ro, -o_len],
        [ri+o_flare/2, -o_len], [ri, 0], [o_seat, 0], [o_seat, 0.5]
    ]);
}

// Option 2: plug plus a thicker wall above the rim, up to just below the
// joint sleeve. Inner slopes are 45 degrees, so it prints without supports.
module plug() {
    ri = c_top/2-c_wall;        // inside the plug
    rb = R-c_wall;              // inside the wall above the rim
    zt = j_z-j_len-0.5;         // stay clear of the sleeve
    rotate_extrude(convexity=6) polygon([
        [R-w2+0.3, zt+0.3], [R-w2+0.3, 0], [c_top/2, 0], [c_top/2, -c_band],
        [c_tip/2, -c_len], [c_tip/2-c_wall_tip, -c_len], [ri, -c_band],
        [ri, 0], [rb, rb-ri], [rb, zt-(R-w2-rb)]
    ]);
}

// The light holes go through the thicker wall too, but not into the plug.
module plug_base() {
    difference() {
        union() {
            plug();
            solid_body_a();
        }
        if (holes_a) intersection() {
            cuts_2(16);
            translate([-50,-50,0.02]) cube(100);
        }
    }
}

module base_a() {
    if (part=="plug") plug_base();
    else {
        if (part=="over") over_tube();
        else ring();
        body_a();
    }
}

module joint_lower() {
    difference() {
        intersection() {
            base_a();
            translate([-100,-100,-100]) cube([200,200,100+j_z]);
        }
        // Lead-in on the plain wall only
        difference() {
            translate([0,0,j_z-j_cham])
                cylinder(h=j_cham+eps,r1=R-w2,r2=R-w2+j_cham+eps);
            rotate([0,0,90+rot1-(arc1+12)/2])
                rotate_extrude(angle=arc1+12)
                    square([R+1,h2]);
        }
    }
}

module joint_upper() {
    intersection() {
        part_a();
        translate([-100,-100,j_z]) cube([200,200,100]);
    }
    j_sleeve();
}

// Both halves laid out for printing: lower half on its cut face with the
// tabs up, upper half on its rim with the sleeve up.
module joint_plate() {
    translate([-(R+10),0,j_z]) rotate([180,0,0]) joint_lower();
    translate([R+10,0,h2]) rotate([180,0,0]) joint_upper();
}

// z = 0 is the top of the tube
module mesh_cuts() {
    hs = (n_w*tan(n_a)+n_pv)/2;   // half the height one channel takes up
    usable = n_h-0.9-n_z0-2*hs;
    assert(usable>=0);
    rows = floor(usable/n_py)+1;
    count = floor(arc1*PI/180*R/n_px);
    ph = n_pv*cos(n_a);
    pr = ph*0.22;
    for(row=[0:rows-1], col=[0:count-1])
        rotate([0,0,90+rot1-arc1/2+arc1*(col+(row%2==0?0.25:0.75))/count])
            translate([R-n_w/2,0,n_z0+hs+usable/2+(row-(rows-1)/2)*n_py])
                rotate([0,90-n_a,0])
                    linear_extrude(height=(n_w+2)/cos(n_a),center=true)
                        offset(r=pr,$fn=12) offset(delta=-pr)
                            polygon([[ph/2,0],[0,n_pw/2],[-ph/2,0],[0,-n_pw/2]]);
}

module mesh_test() {
    plug();
    difference() {
        union() {
            difference() {
                cylinder(h=n_h,r=R);
                translate([0,0,-eps]) cylinder(h=n_h+2*eps,r=R-w2);
            }
            rotate([0,0,90+rot1-(arc1+12)/2])
                rotate_extrude(angle=arc1+12,convexity=4)
                    translate([R-n_w,0]) square([n_w-0.3,n_h]);
        }
        mesh_cuts();
    }
}

assert(part=="a" || part=="b" || part=="joint" || part=="over" || part=="plug" || part=="mesh");
assert(n_w>=w2 && n_px>n_pw && n_z0>=j_z-j_len);
assert(j_z-j_len>1 && j_z+j_len+j_t+j_gap+0.3<h2);

if (part=="joint") joint_plate();
else if (part=="mesh") translate([0,0,n_h]) rotate([180,0,0]) mesh_test();
else if (part=="over" || part=="plug")
    translate([0,0,j_z]) rotate([180,0,0]) joint_lower();
else translate([0,0,s_t+drop])
    if (part=="a") part_a();
    else part_b();
