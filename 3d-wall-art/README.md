# 3D wall art

Parametric wall art made of 80 ribs that hang on hook-on rails. Overall size: 1778 x 864 mm.

| Files | Print |
|---|---|
| `fit_test/` | 1 of each, first |
| `rails/upper_rail_print_2.stl` | 2 |
| `rails/lower_rail_print_2.stl` | 2 |
| `ribs/rib_01.stl` to `rib_80.stl` | 1 of each, numbered left to right from the front |

## Assembly

1. Print the fit test. The rib piece should drop onto the upper rail and slide freely. If not, change `fit_clearance` in `wall_art.scad` and re-export the rails. The ribs stay the same.
2. Load-test the hook before mounting anything.
3. Number each rib on the back as it prints. Neighbors look nearly identical.
4. Screw the rails to wall studs, 500 mm apart, bottom edge to bottom edge. Upper rails have the hooks.
5. Hold each rib about 9 mm high, push it into both slots, then lower it.
