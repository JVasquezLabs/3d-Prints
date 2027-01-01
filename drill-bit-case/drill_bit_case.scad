// Screw-top case for about a dozen 6 in. spade bits. All dimensions in mm.
// Bits stand loose in the body. Both parts print without supports.

/* [Export] */
part = "assembled"; // [body, cap, fit_test, assembled]

/* [Size] */
inside_length = 158.75; // 6.25 in.
outside_d = 69.85;      // 2.75 in., across the corners of the collar
seat = 105;         // where the body and cap meet; 6 in. bits stick out of the neck

/* [Strength] */
wall = 1.8;
floor_t = 4;       // both ends, which take the hit when the case is dropped
neck_wall = 2.0;
collar_wall = 2.2; // thinnest wall outside the cap's thread

/* [Thread] */
pitch = 5;
thread_depth = 1.5;
thread_gap = 0.4; // radial clearance; raise it if the cap is tight

/* [Hidden] */
neck_h = 15;
collar_h = 16;
sides = 16; // on the collar, for grip and so the case doesn't roll
collar_r = outside_d / 2 * cos(180 / sides); // to the flats
neck_r = collar_r - collar_wall - thread_gap - thread_depth;
inner_r = neck_r - neck_wall; // 12 blades of 3/4 in. stacked 2 x 6 need 27.7
outer_r = inner_r + wall;
cap_in = floor_t + inside_length;
total_h = cap_in + floor_t;
eps = 0.01;
$fn = 90;

module collar(h, r = collar_r) cylinder(r = r / cos(180 / sides), h = h, $fn = sides);

// Right-hand trapezoid thread with 45-degree flanks, as a solid core of radius r.
// Its angle is fixed to z = 0, so the collars line up when the cap is closed.
module thread(h, r) {
  n = $fn;
  crest = (pitch - 2 * thread_depth) / 2;
  profile = [[0, thread_depth], [crest, thread_depth],
             [crest + thread_depth, 0], [pitch - thread_depth, 0]];
  rows = 4 * (ceil(h / pitch) + 2);
  // Column n is column 0, one pitch (4 rows) further up
  function id(j, i) = i == n ? (j + 4) * n : j * n + i;
  points = [for (j = [0 : rows + 4]) for (i = [0 : n - 1])
    let (c = profile[j % 4], rr = r + c[1], t = 360 * i / n)
    [rr * cos(t), rr * sin(t), c[0] + pitch * (floor(j / 4) - 1.5 + i / n)]];
  bottom = concat([for (i = [0 : n]) id(0, i)], [3 * n, 2 * n, n]);
  top = concat([for (i = [0 : n]) id(rows, i)], [for (k = [3, 2, 1]) (rows + k) * n]);
  c0 = len(points);
  m = len(bottom);
  intersection() {
    translate([0, 0, pitch / 2]) polyhedron(
      points = concat(points, [[0, 0, -pitch], [0, 0, pitch * (rows / 4 - 1)]]),
      faces = concat(
        [for (j = [0 : rows - 1]) for (i = [0 : n - 1]) [id(j, i), id(j + 1, i), id(j + 1, i + 1)]],
        [for (j = [0 : rows - 1]) for (i = [0 : n - 1]) [id(j, i), id(j + 1, i + 1), id(j, i + 1)]],
        [for (k = [0 : m - 1]) [c0, bottom[k], bottom[(k + 1) % m]]],
        [for (k = [0 : m - 1]) [c0 + 1, top[(k + 1) % m], top[k]]]),
      convexity = 10);
    cylinder(r = r + 10, h = h);
  }
}

module neck() translate([0, 0, seat]) difference() {
  intersection() {
    translate([0, 0, -eps]) thread(neck_h + eps, neck_r);
    // Lead-in at the top
    union() {
      translate([0, 0, -1]) cylinder(r = neck_r + 5, h = neck_h - 1);
      translate([0, 0, neck_h - 2 - eps])
        cylinder(r1 = neck_r + 1.6, r2 = neck_r - 0.4, h = 2 + eps);
    }
  }
  translate([0, 0, -1]) cylinder(r = inner_r, h = neck_h + 2);
}

module body() {
  difference() {
    union() {
      cylinder(r1 = outer_r - 1, r2 = outer_r, h = 1);
      translate([0, 0, 1 - eps]) cylinder(r = outer_r, h = seat - 1);
      // Collar, on a 45-degree flare
      flare = outside_d / 2 - outer_r;
      translate([0, 0, seat - 6]) collar(6);
      intersection() {
        translate([0, 0, seat - 6 - flare]) collar(flare + 1);
        translate([0, 0, seat - 6 - flare])
          cylinder(r1 = outer_r, r2 = outer_r + flare + 1, h = flare + 1);
      }
    }
    // Inside, with a bevel where the wall meets the floor
    translate([0, 0, floor_t]) cylinder(r1 = inner_r - 2, r2 = inner_r, h = 2 + eps);
    translate([0, 0, floor_t + 2]) cylinder(r = inner_r, h = seat);
  }
  neck();
}

module cap() {
  flare = outside_d / 2 - outer_r;
  difference() {
    union() {
      translate([0, 0, seat]) collar(collar_h);
      intersection() {
        translate([0, 0, seat + collar_h - 1]) collar(flare + 1);
        translate([0, 0, seat + collar_h - 1])
          cylinder(r1 = outer_r + flare + 1, r2 = outer_r, h = flare + 1);
      }
      translate([0, 0, seat + 1]) cylinder(r = outer_r, h = total_h - seat - 2);
      translate([0, 0, total_h - 1 - eps]) cylinder(r1 = outer_r, r2 = outer_r - 1, h = 1 + eps);
    }
    translate([0, 0, seat - 1]) cylinder(r = inner_r, h = cap_in - 2 - seat + 1);
    translate([0, 0, cap_in - 2 - eps]) cylinder(r1 = inner_r, r2 = inner_r - 2, h = 2);
    // Thread, then a bevel back down to the wall
    translate([0, 0, seat - eps]) thread(neck_h + 0.5, neck_r + thread_gap);
    translate([0, 0, seat + neck_h + 0.4])
      cylinder(r1 = neck_r + thread_gap, r2 = inner_r, h = neck_r + thread_gap - inner_r);
    // Lead-in
    translate([0, 0, seat - eps])
      cylinder(r1 = neck_r + thread_depth + thread_gap + 0.3, r2 = neck_r + thread_gap, h = 1.8);
  }
}

module cap_printed() translate([0, 0, total_h]) rotate([180, 0, 0]) cap();

// Just the threads, to check the fit before the full print
module fit_test() {
  test_h = 9; // thread length to print
  translate([0, 0, 2 - seat]) intersection() {
    body();
    translate([0, 0, seat - 2]) cylinder(r = 60, h = test_h + 2);
  }
  translate([outside_d + 5, 0, seat + test_h]) rotate([180, 0, 0]) intersection() {
    cap();
    translate([0, 0, seat]) cylinder(r = 60, h = test_h);
  }
}

if (part == "body") body();
else if (part == "cap") cap_printed();
else if (part == "fit_test") fit_test();
else { body(); translate([0, 0, 25]) %cap(); }
