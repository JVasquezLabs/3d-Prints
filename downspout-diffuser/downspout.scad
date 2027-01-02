// Downspout diffuser. Slides over the outlet of a 90 degree elbow,
// skinny side down. Modeled as installed: x = width, y = flow, z = up.
// Exported standing on the sleeve end, which prints without supports. Sizes in mm.

print_orientation = true;

pipe_w     = 76.2;   // inside width, skinny side (bottom)
pipe_h     = 109.6;  // inside height
wall       = 2;
throat_len = 7.5;    // enclosed length past the elbow, holds the stops
sleeve_len = 1.75 * 25.4 - throat_len;  // overlap with the elbow, 1.75 in enclosed in total
fan_len    = 65;
fan_tilt   = 5;      // degrees the whole fan angles up from the sleeve
fan_slope  = 0.348;  // side spread per mm of length, same as v3

floor_in   = 7;      // floor thickness under the elbow
floor_tip  = 2;      // thinner at the tip, so the floor drains outward

stop       = 3;      // stops on the sides and top only, the floor stays clear
side_h_in  = 40;     // fan side height at the sleeve
side_h_tip = 18;

ridge_h     = 5;
ridge_top   = 1.2;
ridge_run   = 1.15;  // upstream slope, run over rise, printable with the fan tilted
ridge_pitch = 10;
ridge_rows  = 4;
ridge_angle = 20;    // arms sweep downstream toward the sides
ridge_y     = sleeve_len + 5;  // first row

fin_h      = 12;
fin_len    = 18;
fin_t      = 2;

screw_d    = 4.4;
screw_head = 8;

$fn = 64;
e = 0.01;
out_w  = pipe_w + 2 * wall;
body_l = sleeve_len + throat_len;
total  = body_l + fan_len;
out_h  = floor_in + pipe_h + wall;

function surf(y) = y < sleeve_len ? floor_in
    : floor_in + (floor_tip - floor_in) * (y - sleeve_len) / (total - sleeve_len);
function half_w(y) = out_w / 2 + max(0, y - body_l) * fan_slope;

module footprint(inset = 0, y0 = 0, y1 = total) {
    polygon([[-half_w(y0) + inset, y0], [half_w(y0) - inset, y0],
             [half_w(max(y0, body_l)) - inset, max(y0, body_l)], [half_w(y1) - inset, y1],
             [-half_w(y1) + inset, y1], [-half_w(max(y0, body_l)) + inset, max(y0, body_l)]]);
}
// Extrude a [y, z] profile across x, centered.
module across(w) { rotate([90, 0, 90]) translate([0, 0, -w / 2]) linear_extrude(w) children(); }

module floor_plate() {
    intersection() {
        linear_extrude(floor_in) footprint();
        across(300) polygon([[0, 0], [total, 0], [total, floor_tip], [sleeve_len, floor_in], [0, floor_in]]);
    }
}

module sleeve() {
    difference() {
        translate([-out_w/2, 0, 0]) cube([out_w, body_l, out_h]);
        translate([-pipe_w/2, -1, floor_in]) cube([pipe_w, body_l + 2, pipe_h]);
        translate([-pipe_w/2, sleeve_len, 1]) cube([pipe_w, throat_len + 1, floor_in]);
        for (s = [-1, 1]) translate([s * out_w/2, 10, floor_in + pipe_h/2]) rotate([0, -s * 90, 0]) {
            translate([0, 0, -1]) cylinder(d = screw_d, h = wall + 2);
            translate([0, 0, -e]) cylinder(d1 = screw_head, d2 = screw_d, h = (screw_head - screw_d) / 2);
        }
    }
    // stops, sloped so they print without supports
    for (s = [-1, 1]) scale([s, 1, 1]) translate([0, 0, floor_in + 15])
        linear_extrude(pipe_h - 15 + e)
            polygon([[pipe_w/2 + e, sleeve_len - e], [pipe_w/2 - stop, sleeve_len + stop],
                     [pipe_w/2 - stop, sleeve_len + stop + 1.5], [pipe_w/2 + e, sleeve_len + 2*stop + 1.5]]);
    across(pipe_w + 2*e) translate([0, floor_in + pipe_h])
        polygon([[sleeve_len - e, e], [sleeve_len + stop, -stop],
                 [sleeve_len + stop + 1.5, -stop], [sleeve_len + 2*stop + 1.5, e]]);
}

module fan_sides() {
    intersection() {
        linear_extrude(side_h_in) difference() {
            footprint(0, body_l - wall);
            footprint(wall, body_l - wall - 1, total + 1);
        }
        across(300) polygon([[body_l - wall, 0], [total, 0], [total, side_h_tip], [body_l - wall, side_h_in]]);
    }
}

// One arm, from x = x0 to x = x1 measured from the centerline.
module arm(y, x0, x1) {
    c = cos(ridge_angle);
    translate([0, y, surf(y)]) rotate([0, 0, ridge_angle]) translate([x0 / c, 0, 0])
        rotate([90, 0, 90]) linear_extrude((x1 - x0) / c)
            polygon([[-ridge_h * ridge_run - ridge_top, -2.5], [-ridge_h * ridge_run - ridge_top, 0], [-ridge_top, ridge_h], [0, ridge_h], [0, -2.5]]);
}

// Rows alternate: closed center with wide side gaps, then open center with narrow side gaps.
module ridges() {
    for (i = [0 : ridge_rows - 1], s = [-1, 1]) scale([s, 1, 1]) {
        y = ridge_y + i * ridge_pitch;
        reach = half_w(y + 15) - wall;
        if (i % 2 == 0) arm(y, -1, reach - 12); else arm(y, 6, reach - 6);
    }
}

module fins() {
    y0 = total - fin_len;
    for (k = [-1, 0, 1]) hull() {
        x0 = k * half_w(y0) / 2; x1 = k * half_w(total) / 2;
        translate([x0 - fin_t/2, y0, 1]) cube([fin_t, e, surf(y0) - 1]);
        translate([x0 + (x1 - x0) * fin_h * ridge_run/fin_len - fin_t/2, y0 + fin_h * ridge_run, 1]) cube([fin_t, e, surf(y0) + fin_h - 1]);
        translate([x1 - fin_t/2, total - e, 1]) cube([fin_t, e, surf(y0) + fin_h - 1]);
    }
}

// Tilt everything past the elbow upward, hinged where the elbow ends.
module tilt_up() {
    t = tan(fan_tilt);
    multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [0, t, 1, -t * sleeve_len], [0, 0, 0, 1]]) children();
}
module past_elbow() { translate([-150, sleeve_len - e, -50]) cube([300, 300, 300]); }

module diffuser() {
    sleeve();
    tilt_up() {
        intersection() { floor_plate(); past_elbow(); }
        fan_sides(); ridges(); fins();
    }
}

if (print_orientation) translate([0, out_h, 0]) rotate([90, 0, 0]) diffuser();
else diffuser();
