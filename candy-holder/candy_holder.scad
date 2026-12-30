// Five-slot candy holder. All dimensions in mm.
//
// Based on "PMAG Holder" by Irvin1251 (CC BY-SA 4.0), without the lettering.
// The defaults reproduce candy_holder.stl. Prints flat without supports.

/* [Holder] */
length = 180;
width = 80;
height = 32;
corner_radius = 2.5;

/* [Slots] */
slots = 5;
slot_length = 30; // along the holder's length
slot_width = 71;  // across the holder
divider = 5;      // wall between slots
floor_thickness = 2;
rim_chamfer = 2;  // 45-degree bevel around the top of each slot

/* [Hidden] */
// The original's slots sit slightly off center. To center them, set
// row_offset = 0 and slot_offsets = [].
row_offset = 0.09;
slot_offsets = [0.492, 0.492, 0.652, 0.723, 0.704];
pitch = slot_length + divider;
eps = 0.01;
$fn = 96;

module body() {
  linear_extrude(height)
    offset(r = corner_radius)
      square([length - 2 * corner_radius, width - 2 * corner_radius], center = true);
}

module slot() {
  translate([0, 0, floor_thickness])
    linear_extrude(height)
      square([slot_length, slot_width], center = true);
  // Bevel, carried eps past the top so the cut is clean
  hull() {
    translate([0, 0, height - rim_chamfer])
      linear_extrude(eps / 2)
        square([slot_length, slot_width], center = true);
    translate([0, 0, height])
      linear_extrude(eps)
        square([slot_length + 2 * rim_chamfer, slot_width + 2 * rim_chamfer], center = true);
  }
}

difference() {
  body();
  for (i = [0 : slots - 1])
    translate([(i - (slots - 1) / 2) * pitch + row_offset,
               i < len(slot_offsets) ? slot_offsets[i] : 0, 0])
      slot();
}
