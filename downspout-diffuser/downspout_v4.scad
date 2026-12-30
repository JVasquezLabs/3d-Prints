// Downspout splash block, v4. Skinny side against the house (y = 0), water exits at +y.
// Prints as modeled: flat base on the bed, no supports. All sizes in mm.

pipe_depth  = 109.6;  // socket inside, wall to front (wide side of the downspout)
pipe_width  = 76.2;   // socket inside, along the house (skinny side)
wall        = 2;
socket_h    = 50;     // how far the downspout slides in
chamber_h   = 80;     // base to the ledge the downspout sits on
ledge       = 3;

tray_len    = 60;     // how far the tray extends past the socket
tray_w      = 130;    // tray width at the tip
tray_wall_1 = 30;     // tray side height at the socket
tray_wall_2 = 15;     // tray side height at the tip

ridge_h     = 7;
ridge_run   = 7;      // length of the upstream slope
ridge_top   = 1.6;
ridge_pitch = 14;
ridge_gap   = 12;     // gaps let the water drain and are staggered row to row

floor_tip   = 3;
floor_ramp  = 6.5;    // floor height where the curved ramp ends
ramp_r      = 118;
ramp_end    = 94;     // y where the ramp meets the floor

screw_d     = 4.4;
screw_head  = 8;

$fn = 64;
e = 0.01;

out_d = pipe_depth + 2 * wall;
out_w = pipe_width + 2 * wall;
total = out_d + tray_len;
top_z = chamber_h + socket_h;

function surf(y) = y < ramp_end
    ? floor_ramp + ramp_r - sqrt(pow(ramp_r, 2) - pow(ramp_end - y, 2))
    : floor_ramp + (floor_tip - floor_ramp) * (y - ramp_end) / (total - ramp_end);

function width_at(y) = y < out_d ? out_w
    : out_w + (tray_w - out_w) * (y - out_d) / tray_len;

// Extrude a [y, z] profile across x, centered.
module across(w) {
    rotate([90, 0, 90]) translate([0, 0, -w / 2]) linear_extrude(w) children();
}

module footprint(inset = 0) {
    polygon([[-out_w/2 + inset, inset], [out_w/2 - inset, inset],
             [out_w/2 - inset, out_d], [tray_w/2 - inset, total],
             [-tray_w/2 + inset, total], [-out_w/2 + inset, out_d]]);
}

module tower() {
    difference() {
        translate([-out_w/2, 0, 0]) cube([out_w, out_d, top_z]);
        // socket
        translate([-pipe_width/2, wall, chamber_h])
            cube([pipe_width, pipe_depth, socket_h + 1]);
        // opening through the ledge
        translate([-pipe_width/2 + ledge, wall + ledge, chamber_h - 2])
            cube([pipe_width - 2*ledge, pipe_depth - 2*ledge, 3]);
        // 45 degree underside of the ledge
        hull() {
            translate([-pipe_width/2 + ledge, wall + ledge, chamber_h - 1.5 - e])
                cube([pipe_width - 2*ledge, pipe_depth - 2*ledge, e]);
            translate([-pipe_width/2, wall, chamber_h - 1.5 - ledge - e])
                cube([pipe_width, pipe_depth, e]);
        }
        translate([-pipe_width/2, wall, -1])
            cube([pipe_width, pipe_depth, chamber_h - 1.5 - ledge + 1]);
        // exit, corners cut at 45 degrees so only a short bridge is printed
        translate([0, out_d + 1, 0]) rotate([90, 0, 0]) linear_extrude(wall + 2)
            polygon([[-pipe_width/2, -1], [pipe_width/2, -1], [pipe_width/2, 47],
                     [pipe_width/2 - 25, 72], [-pipe_width/2 + 25, 72], [-pipe_width/2, 47]]);
        // screw holes on the two exposed sides
        for (s = [-1, 1]) translate([s * out_w/2, out_d/2, top_z - 10]) rotate([0, -s * 90, 0]) {
            translate([0, 0, -1]) cylinder(d = screw_d, h = wall + 2);
            translate([0, 0, -e]) cylinder(d1 = screw_head, d2 = screw_d, h = (screw_head - screw_d) / 2);
        }
    }
}

module floor_and_ridges() {
    across_w = tray_w + 10;
    intersection() {
        linear_extrude(chamber_h) footprint();
        across(across_w) polygon(concat([[0, 0]], [for (i = [0:120]) let (y = total * i / 120) [y, surf(y)]], [[total, 0]]));
    }
    intersection() {
        linear_extrude(chamber_h) footprint(wall / 2);
        for (i = [0 : floor((total - 18) / ridge_pitch)]) {
            y = 14 + i * ridge_pitch;
            if (y < total - 2) difference() {
                across(across_w) polygon([[y - ridge_run, surf(y - ridge_run) - 1],
                    [y - ridge_top, surf(y) + ridge_h], [y, surf(y) + ridge_h], [y, surf(y) - 1]]);
                if (i % 2 == 0)
                    translate([-ridge_gap/2, y - 20, 0]) gap_cut(ridge_gap);
                else for (s = [-1, 1])
                    translate([s * (width_at(y)/2 - wall - ridge_gap/4) - ridge_gap/2, y - 20, 0]) gap_cut(ridge_gap);
            }
        }
    }
}
module gap_cut(w) { cube([w, 40, 200]); }

module tray_sides() {
    intersection() {
        difference() {
            linear_extrude(chamber_h) footprint();
            translate([0, 0, -1]) linear_extrude(chamber_h + 2)
                union() { footprint(wall); translate([-tray_w/2 + wall, total - e]) square([tray_w - 2*wall, 1]); }
        }
        across(tray_w + 10) polygon([[out_d - wall, 0], [total, 0], [total, tray_wall_2], [out_d - wall, tray_wall_1]]);
    }
}

tower();
floor_and_ridges();
tray_sides();
