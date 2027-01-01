# Drill bit case

Screw-top cylinder for about a dozen 6 to 7 in. spade bits up to 3/4 in. wide. A few 1 in. bits fit too, with fewer total. Closed, it's 189 mm tall and 77 mm across. Not printed yet.

| File | What it is | PETG | Time |
|---|---|---|---|
| `fit_test.stl` | The two threads only. Print this first. | 19 g | 1.5 h |
| `body.stl` | Body, 120 mm tall | 76 g | 4.5 h |
| `cap.stl` | Cap, 84 mm tall | 60 g | 4 h |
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

If the cap is too tight or loose, change `thread_gap` and print the fit test again. For longer bits, change `bit_length`.
