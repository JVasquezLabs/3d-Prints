# Tube fit test

Two options for the base. Each replaces the joint test's lower half (the one with the tabs) and fits the upper half already printed.

| File | How it fits |
|---|---|
| `option1_over_tube.stl` | Slides 12 mm over the outside of the tube. No tabs or inner lip. |
| `option2_tapered_plug.stl` | 40 mm cone, 70 mm at the tip to 81 mm at the top, that wedges into the opening. |

Sized for a tube with a 76 mm opening. Option 1 assumes 1.5 mm walls (79 mm outside). Its bore narrows from 81.4 mm to 79.4 mm, so a tube up to about 81 mm wide still goes on, but not all the way.

## Printing

Use the [joint test settings](../README.md#joint-test-print-settings) with supports **off**. Don't rotate the parts. The cut edge with the holes goes on the bed.

## Changing the size

In `../model.scad`, set `part` to `over` or `plug`. Option 1 uses `tube_wall` and `o_gap`. Option 2 uses `c_tip` and `c_len`.
