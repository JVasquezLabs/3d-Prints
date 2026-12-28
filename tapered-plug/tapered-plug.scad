wide_d = 3.25;
narrow_d = 2.5;
height = 2.5;
mark_mm = 75;
hole_mm = 7.3;
mark_depth = 0.6;

inch = 25.4;
$fn = 200;

mark_z = height * inch * (wide_d - mark_mm / inch) / (wide_d - narrow_d);
mark_r = mark_mm / 2;

difference() {
    cylinder(d1 = wide_d * inch, d2 = narrow_d * inch, h = height * inch);
    translate([0, 0, -1])
        cylinder(d = hole_mm, h = height * inch + 2);
    translate([0, 0, mark_z])
        rotate_extrude()
            polygon([[mark_r - mark_depth, 0],
                     [mark_r + 1, mark_depth + 1],
                     [mark_r + 1, -mark_depth - 1]]);
}
