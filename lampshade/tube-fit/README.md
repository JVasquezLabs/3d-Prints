# Tube fit test

Two options for the base. Each replaces the joint test's lower half (the one with the tabs) and fits the upper half already printed.

| File | How it fits |
|---|---|
| `option1_over_tube.stl` | Slides 5 mm over the outside of the tube. No tabs or inner lip. |
| `option2_tapered_plug.stl` | Plug that slides 15 mm into the opening, 73 mm at the tip to 75.6 mm for the top 5 mm. A flat shoulder rests on the rim. The wall is 4.4 mm thick in the plug and just above the rim. |

These have no light holes, to save time and filament. Set `fit_holes = true` in `model.scad` to add them.

Sized for a tube with a 76 mm opening. Option 1 assumes 1.5 mm walls (79 mm outside). Its bore narrows from 81.4 mm to 79.4 mm, so a tube up to about 81 mm wide still goes on, but not all the way.

## Printing

Use the [joint test settings](../README.md#joint-test-print-settings) with supports **off**. For option 2, use **6 walls** so the thick section prints solid, and keep it in PETG. Don't rotate the parts. The wide, flat end goes on the bed.

## Changing the size

In `../model.scad`, set `part` to `over` or `plug`. Option 1 uses `tube_wall` and `o_gap`. Option 2 uses `c_tip`, `c_top`, `c_len` and `c_wall`.
