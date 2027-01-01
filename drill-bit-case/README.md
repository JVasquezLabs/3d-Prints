# Drill bit case

Screw-top cylinder for 6 in. spade bits. It fits 12 at 3/4 in. wide with some room, or 14 packed tight. Inside, it's 6.25 in. (159 mm) long and 2.44 in. (62 mm) across. Closed, it's 167 mm tall and 3 in. (76 mm) across. Not printed yet.

| File | What it is | PETG | Time |
|---|---|---|---|
| `fit_test.stl` | The two threads only. Print this first. | 19 g | 1.25 h |
| `body.stl` | Body, 120 mm tall | 75 g | 4.5 h |
| `cap.stl` | Cap, 62 mm tall | 48 g | 3.5 h |
| `drill_bit_case.scad` | Source. Set `part` to export each piece. | | |

Weights and times are slicer estimates at 0.2 mm layers.

## Print settings

- PETG, since it takes drops better than PLA
- 0.4 mm nozzle, 0.2 mm layers, 4 walls, 5 top and bottom layers, 15% gyroid
- No supports. Print each file as it loads, without rotating it.

## Where it's strongest

- **Ends, 4 mm:** loose bits hit these when the case is dropped.
- **Joint, 6 to 7 mm across both parts:** it takes the load when the case is bent or the cap is twisted.
- **Side walls, 1.8 mm:** a round tube has no flat sides to flex or corners to crack.

## Use

Put the bits in shank first. Six-inch bits stick out of the open body by about 36 mm, so they're easy to grab.

If the cap is too tight or loose, change `thread_gap` and print the fit test again. For longer bits, change `inside_length`.
