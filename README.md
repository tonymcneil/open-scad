# OpenSCAD designs

Parametric OpenSCAD models for 3D printing. Each design is in its own folder. The README in each folder gives the parameters, the print settings and the assembly steps.

## Designs

| Design | Description |
| --- | --- |
| [Lamp shade](lamp-shade/) | A tapered, open tube lamp shade for spiral vase mode printing. It slides down over an existing lamp shade frame. You can add a surface pattern: corrugated, ripples, drape, twist or quilted. |
| [Wrist trainer](wrist-trainer/) | A cylindrical wrist strength trainer. Two handles turn against each other, and nylon washers between them make the resistance. A knob on an M12 rod compresses a spring to set the resistance. |

## Make an STL

The repository does not keep STL files. Make them from the `.scad` file in each folder:

```sh
openscad -o model.stl model.scad
```

Each design README gives the parameters that you can change with `-D`.
