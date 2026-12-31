// 3D wall art: parametric ribs on hook-on cassettes. All dimensions in mm.
//
// - Ribs hang on the upper cassettes: each slot has a 45-degree lip that fits
//   a notch in the back of the rib. The lower cassettes keep ribs straight.
// - To fit a rib: hold it hook_lift high, push it in, then lower it.
// - Every part prints flat without supports.
// - Print the fit test first and adjust fit_clearance if needed.

/* [Export] */
part = "fit_test_hook"; // [fit_test_plate,fit_test_hook,fit_test_guide,upper_hook_cassette,lower_guide_cassette,fit_test_coupon,rib,assembly,all_ribs,all_cassettes]
rib_number = 0; // [0:4]
first_test_rib = 44; // [0:75]

/* [Artwork] */
art_width = 1778; // overall width
art_height = 863.6; // overall height
total_ribs = 80;
rib_thickness = 12;
sample_step = 3;
end_round = 0;         // rounding length at rib top and bottom
edge_round = 0.8;       // front long-edge radius
// Each fold: crest height at 0,20,40,60,80,100% of the width, then its
// strength in mm at the same places. Folds are crisp below, soft above.
folds = [
  [[620,600,385,300,450,580],[14,20,24,24,20,16]],
  [[850,700,660,800,960,1000],[18,22,20,12,0,0]],
  [[720,600,575,690,840,960],[6,13,15,13,8,0]],
  [[210,345,225,120,190,260],[16,19,17,15,14,12]],
  [[400,430,450,490,650,900],[0,0,4,14,20,20]]];
// Bottom edge heights at 0,20,40,60,80,100% of the width
edge_heights = [70,160,70,3,65,115];
fold_crisp = 24;        // drop length on the lower side of each crest
fold_soft = 105;        // fade length on the upper side


/* [Mounting] */
test_slots = 5;
full_slots = 40;
rail_height = 28;
rail_depth = 23;
lower_rail_y = 200;
upper_rail_y = 700;
slot_back = 8;
fit_clearance = 0.2;    // per side, so ribs can slide down onto the hook
hook_depth = 8;         // how far the lip reaches into the rib
hook_low = 4;           // underside of lip, above rail bottom
hook_seat = 12;         // lip top at the slot back; rises 45 deg outward
hook_lift = 9;          // lift needed to clear the lip
hook_gap = 0.4;         // clearance in front of lip and below its travel
screw_every_gap = true; // a hole in every gap
screw_y = 21;
screw_clearance = 4.5;
screw_head_diameter = 8.5;
screw_head_recess = 3;

/* [Hidden] */
$fn = 36;
pitch = art_width / total_ribs;
slot_width = rib_thickness + 2*fit_clearance;
rib_back = slot_back; // rib back rests on the slot back
eps = 0.02;

assert(first_test_rib >= 0 && first_test_rib+4 < total_ribs);
assert(rib_number >= 0 && rib_number < 5);
assert(pitch > slot_width+2);
assert(screw_head_diameter/2 + slot_width/2 < pitch/2);
assert(fit_clearance >= 0);
assert(slot_back > 0 && rail_depth > slot_back);
assert(lower_rail_y > max([for(i=[0:total_ribs-1]) bottom(i)]) + end_round,
       "Lower rail would show below the ribs");
assert(min([for(i=[0:total_ribs-1], r=[lower_rail_y,upper_rail_y], d=[0:4:rail_height])
       face_depth(i,r+d)]) >= rail_depth+5, "Rib too shallow at a rail");
assert(max([for(i=[0:total_ribs-1], y=[0:8:art_height]) face_depth(i,y)]) <= 76.2,
       "Deeper than 3 inches");
assert(hook_lift > hook_depth, "Rib cannot clear the lip");
assert(hook_seat+hook_depth < rail_height && hook_depth < rail_depth-slot_back);
assert(min([for(i=[0:total_ribs-1], d=[-hook_lift:4:rail_height])
       face_depth(i,upper_rail_y+d)]) - slot_back-hook_depth-hook_gap >= 15,
       "Rib too thin in front of its notch");
assert(rail_height > screw_y + screw_head_diameter/2);

// Straight, full-height receiving slot for the rib body.
module rib_slot() {
    translate([-slot_width/2,-eps,slot_back])
        cube([slot_width,rail_height+2*eps,rail_depth-slot_back+eps]);
}

module screw_hole(x) {
    translate([x,screw_y,-eps])
        cylinder(h=rail_depth+2*eps,d=screw_clearance);
    translate([x,screw_y,rail_depth-screw_head_recess])
        cylinder(h=screw_head_recess+eps,d=screw_head_diameter);
}

// Prism from a (Y,Z) outline, centered on X.
module yz_prism(w,outline)
    translate([-w/2,0,0]) rotate([90,0,90]) linear_extrude(height=w) polygon(outline);

// Load-bearing lip, joined to the slot back and both slot sides.
// Prints support-free with the rail's rear face on the bed.
module hook_lip()
    yz_prism(slot_width+0.4, [[hook_low,slot_back-0.2],[hook_seat-0.2,slot_back-0.2],
        [hook_seat+hook_depth,slot_back+hook_depth],[hook_low,slot_back+hook_depth]]);

// Matching cut in the rib back, long enough for the lift-and-drop travel.
module hook_notch()
    translate([0,upper_rail_y,0])
        yz_prism(rib_thickness+1, let(z=slot_back+hook_depth+hook_gap, lo=hook_low-hook_lift-1)
            [[lo,slot_back-1],[hook_seat-1,slot_back-1],[hook_seat+hook_depth+hook_gap,z],[lo,z]]);

// Rear-mounted comb rail. hook=true for the upper rail.
module cassette(n,hook=false) {
    if(hook) for(i=[0:n-1]) translate([(i+0.5)*pitch,0,0]) hook_lip();
    width = n*pitch;
    difference() {
        cube([width,rail_height,rail_depth]);
        for(i=[0:n-1])
            translate([(i+0.5)*pitch,0,0]) rib_slot();
        for(j=[1:n-1])
            if(screw_every_gap || j==1 || j==n-1 || j%5==0)
                screw_hole(j*pitch);
    }
}

// Surface definition
function u(i) = (i+0.5)/total_ribs;
function bottom(i) = max(0,curve(edge_heights,u(i)));
function face_depth(i,y) = fold_depth(i,y);
// Smooth curve through six evenly spaced values (Catmull-Rom).
function curve(v,x) = let(n=len(v)-1, k=min(n-1,floor(x*n)), t=x*n-k,
    b=v[k], c=v[k+1], a=k>0?v[k-1]:2*b-c, d=k<n-1?v[k+2]:2*c-b)
    b + t*(c-a + t*(2*a-5*b+4*c-d + t*(3*(b-c)+d-a)))/2;
function fold(f,x,y) = let(d=y-curve(f[0],x), w=d<0?fold_crisp:fold_soft)
    max(0,curve(f[1],x))*exp(-pow(d/w,2));
function fold_sum(x,y,k=0) = k==len(folds) ? 0 : fold(folds[k],x,y)+fold_sum(x,y,k+1);
function fold_depth(i,y) =
    37 + 4*sin(300*u(i)+160*y/art_height) + fold_sum(u(i),y);
// Quarter-round the profile at both ends.
function end_ease(t) = t>=end_round ? 1 : sqrt(max(0,1-pow(1-t/end_round,2)));
function rib_depth(i,y) =
    let(tip=rib_back+8, e=end_ease(min(y-bottom(i),art_height-y)))
    tip + (face_depth(i,y)-tip)*e;

// One closed polyhedron: a rounded-front cross-section swept up the rib.
// The rear face and the slot-contact sides stay flat.
module rib_profile(i,y0,y1) {
    fine = [0:1.5:end_round];
    ys = concat([for(d=fine) if(y0+d<(y0+y1)/2) y0+d],
        [for(y=[y0+end_round+sample_step:sample_step:y1-end_round-1]) y],
        [for(d=[end_round:-0.5:0]) if(d%1.5==0 && y1-d>(y0+y1)/2) y1-d]);
    h = rib_thickness/2; q = edge_round; ns = 5; m = 2+2*ns; n = len(ys);
    pts = [for(y=ys) let(z=rib_depth(i,y)) each concat(
        [[-h,y,rib_back],[h,y,rib_back]],
        [for(k=[0:ns-1]) let(a=90*k/(ns-1)) [h-q+q*cos(a),y,z-q+q*sin(a)]],
        [for(k=[0:ns-1]) let(a=90+90*k/(ns-1)) [-h+q+q*cos(a),y,z-q+q*sin(a)]])];
    faces = concat([[for(k=[m-1:-1:0]) k]], [[for(k=[0:m-1]) (n-1)*m+k]],
        [for(s=[0:n-2],k=[0:m-1]) let(a=s*m+k,b=s*m+(k+1)%m) each [[a,b,a+m],[b,b+m,a+m]]]);
    polyhedron(points=pts,faces=faces,convexity=10);
}

// Full rib with its hanging notch.
module rib(i) {
    difference() { rib_profile(i,bottom(i),art_height); hook_notch(); }
}

// Short piece around the notch, for testing the hook fit.
module coupon(i) {
    difference() {
        rib_profile(i,upper_rail_y-18,upper_rail_y+rail_height+6);
        hook_notch();
    }
}

// Rib laid flat on its side for printing, long direction along Y.
module rib_print(i, short=false) {
    translate([100,short ? -(upper_rail_y-18) : -bottom(i),
               rib_thickness/2])
        rotate([0,-90,0])
            if(short) coupon(i); else rib(i);
}

// Cassette laid on its rear face for printing, long direction along Y.
module cassette_print(n,hook) {
    translate([rail_height,0,0])
        rotate([0,0,90]) cassette(n,hook);
}

// One test cassette and three coupons on one plate, centered on the origin.
module fit_test_plate() {
    translate([-rail_height/2,-test_slots*pitch/2,0]) cassette_print(test_slots,true);
    for(p=[[60,-55],[60,3],[-20,-26]])   // [x of flat back, y start]
        translate([p[0]-(100-rib_back),p[1],0]) rib_print(first_test_rib,true);
}

module assembly() {
    color("DimGray") {
        translate([0,lower_rail_y,0]) cassette(test_slots);
        translate([0,upper_rail_y,0]) cassette(test_slots,true);
    }
    for(j=[0:4])
        color([0.17+j*0.025,0.17+j*0.025,0.17+j*0.025])
            translate([(j+0.5)*pitch,0,0]) rib(first_test_rib+j);
}

if(part=="fit_test_hook") cassette_print(test_slots,true);
else if(part=="fit_test_guide") cassette_print(test_slots,false);
else if(part=="upper_hook_cassette") cassette_print(full_slots,true);
else if(part=="lower_guide_cassette") cassette_print(full_slots,false);
else if(part=="fit_test_coupon") rib_print(first_test_rib+rib_number,true);
else if(part=="rib") rib_print(first_test_rib+rib_number);
else if(part=="assembly") assembly();
else if(part=="all_ribs")
    for(i=[0:total_ribs-1]) translate([(i+0.5)*pitch,0,0]) rib(i);
else if(part=="all_cassettes")
    for(x=[0,1], y=[lower_rail_y,upper_rail_y])
        translate([x*art_width/2,y,0]) cassette(full_slots,y==upper_rail_y);
else if(part=="fit_test_plate") fit_test_plate();
else assert(false,"Unknown part");
