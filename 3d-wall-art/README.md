# 3D wall art

Parametric wall art made of 80 ribs that hang on hook-on cassettes. Overall size: 1778 x 864 mm.

| Files | Print |
|---|---|
| `fit_test/fit_test_plate.stl`: 1 cassette and 3 coupons on one plate | 1, first |
| `fit_test/`: hook, coupon as single files | Only if you want them separately |
| `cassettes/upper_hook_cassette_print_2.stl` | 2 |
| `cassettes/lower_guide_cassette_print_2.stl` | 2 |
| `ribs/rib_01.stl` to `rib_80.stl` | 1 of each, numbered left to right from the front |

## Assembly

1. Print the fit test plate. Each coupon should drop onto a hook in the cassette and slide freely. If not, change `fit_clearance` in `wall_art.scad` and re-export the cassettes. The ribs stay the same.
2. Load-test the hook before mounting anything.
3. Number each rib on the back as it prints. Neighbors look nearly identical.
4. Screw the cassettes to wall studs, 500 mm apart, bottom edge to bottom edge. Upper cassettes have the hooks.
5. Hold each rib about 9 mm high, push it into both slots, then lower it.
