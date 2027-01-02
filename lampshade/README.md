# Lampshade

| File | What it is |
|---|---|
| `joint_test.stl` | Two-piece test of the tube fit, holes and glue joint. Print this one. |
| `part_a.stl` | The same test in one piece |
| `mesh_test.stl` | One-piece light test: 2.5 mm wall, finer 75° holes, on the tapered plug base. Use the settings below with supports off and 6 walls, and don't rotate it. |
| `model.scad` | Source. Set `part` to `a`, `b` (full lamp), `joint` or `mesh`. |

## Joint test print settings

For OrcaSlicer, a Prusa MK4S with a 0.4 mm nozzle, and Polymaker PETG. Start from the 0.20 mm print preset and the Polymaker PETG or Generic PETG filament preset. Leave anything not listed at the preset value. These are starting points and haven't been printed yet.

| Filament | Value |
|---|---|
| Nozzle, first layer | 250°C |
| Nozzle, other layers | 245°C |
| Bed, all layers | 70°C |
| Max volumetric speed | 10 mm³/s |
| No cooling for the first | 3 layers |
| Fan min / max | 30% / 50% |

| Quality and strength | Value |
|---|---|
| Layer height, including first layer | 0.20 mm |
| Seam position | Aligned |
| Ironing | Off |
| Elephant foot compensation | 0.15 mm |
| X-Y hole / contour compensation | 0 |
| Walls | 3 |
| Top / bottom layers | 5 / 5 |
| Infill | 15% gyroid |

| Speed | Value |
|---|---|
| First layer | 20 mm/s |
| Outer wall | 40 mm/s |
| Inner wall and infill | 80 mm/s |

| Support and brim | Value |
|---|---|
| Support | On, Normal (auto) |
| On build plate only | On |
| Threshold angle | 40° |
| Top Z distance | 0.25 mm |
| Brim | Outer only, 5 mm |
| Print sequence | By layer |

## Printing

1. Use the textured or satin sheet, washed with dish soap and dried. On the smooth sheet, add glue stick.
2. Import `joint_test.stl` as one object and don't rotate it.
3. In the preview, supports should appear only inside the half with the three tabs. The diamond holes should be clear.
4. Watch the whole first layer.

If it strings badly, dry the spool at 65°C for about 6 hours, then try 240°C.

## After printing

1. Let it cool, pull out the supports and trim the brim, especially on the lower half's cut edge.
2. Push the halves together without glue. The diamonds should line up across the seam.
3. Check the fit in the tube.
4. Put it 12 inches from the wall with the holes facing it. Hold a flashlight inside, pointing up, 3 to 7 inches below the tube's rim. Note how high the light lands and whether any leaks through the seam.
5. If it all works, glue the sleeve with a thin layer of epoxy, away from the holes.

If the joint is too tight or loose, change `j_gap` in `model.scad` and export again. Repeat the fit test if you change filament.
