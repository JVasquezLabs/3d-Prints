# Drill bit case

Screw-top cylinder for 6 in. spade bits. It fits 10 to 12 at 3/4 in. wide; 12 is snug. Inside, it's 6.25 in. (159 mm) long and 2.2 in. (56 mm) across. Closed, it's 167 mm tall and 2.75 in. (70 mm) across. Not printed yet.

| File | What it is | PETG | Time |
|---|---|---|---|
| `fit_test.stl` | The two threads only. Print this first. | 16 g | 1 h |
| `body.stl` | Body, 120 mm tall | 67 g | 4 h |
| `cap.stl` | Cap, 62 mm tall | 43 g | 3 h |
| `drill_bit_case.scad` | Source. Set `part` to export each piece. | | |

Weights and times are slicer estimates at 0.2 mm layers.

## Print settings

- PETG, since it takes drops better than PLA
- 0.4 mm nozzle, 0.2 mm layers, 4 walls, 5 top and bottom layers, 15% gyroid
- No supports. Print each file as it loads, without rotating it.

## Where it's strongest

- **Ends, 4 mm:** loose bits hit these when the case is dropped.
- **Joint, about 6 mm across both parts:** it takes the load when the case is bent or the cap is twisted.
- **Side walls, 1.8 mm:** a round tube has no flat sides to flex or corners to crack.

## Use

Put the bits in shank first. Six-inch bits stick out of the open body by about 36 mm, so they're easy to grab.

If the cap is too tight or loose, change `thread_gap` and print the fit test again. For longer bits, change `inside_length`.
