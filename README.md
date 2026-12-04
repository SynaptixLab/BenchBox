# BenchBox Community — v0.2.1 beta

**A free-to-inspect parametric electronics enclosure generator by SynaptixSolutions.**

Stop drawing the same box twice. Define your board, internal dimensions, screw mounts, connector opening and ventilation; generate a matching printable base and lid using OpenSCAD.

## Quick start

1. Install [OpenSCAD](https://openscad.org/downloads.html).
2. Open `BenchBox.scad`. Use the Customizer (or edit the parameter values at the top of the source).
3. Set your internal dimensions in millimeters. Set `pcb_holes` to your board's actual mounting-hole coordinates, measured from the inside corner of the base. Edit this nested list in the source if the Customizer does not expose it.
4. Select `part = "base"`, render (F6), then export STL (File → Export → Export as STL).
5. Select `part = "lid"`, render and export again without changing the other parameters.

The default example is an enclosure with a 60 × 35 × 18 mm cavity, 2.4 mm walls, floor and lid, four PCB mounts, four screw bosses, a rectangular connector opening and optional lid ventilation. Example STLs are in `examples/`.

### Command line

```sh
openscad -o base.stl -D 'part="base"' BenchBox.scad
openscad -o lid.stl -D 'part="lid"' BenchBox.scad
```

Use identical enclosure parameters when exporting both parts. The opening is on the low-Y wall; `usb_x` and `usb_z` locate it relative to the interior corner and floor. `post_h` is the lid-boss pilot-hole depth, not the full boss height. Pilot diameters are nominal holes, not guaranteed thread fits.

## Validation and limitations

This is an early beta. Eight generated meshes passed automated single-body, watertightness, consistent-winding, positive-volume and external-dimension checks. Five invalid configurations were rejected. See `test_results.txt`. To repeat the tests, install OpenSCAD and run `python -m pip install trimesh numpy`, then `python test_benchbox.py` from this folder.

No physical print, fastener fit, connector fit, thermal or load testing has been completed. Confirm clearances, screw lengths, printer tolerances and PCB component heights before use. The current lid is a flat screw-down plate, not a snap-fit or sealed enclosure. The script does not validate every possible parameter interaction. Intended for prototyping, not safety-critical or mains-voltage equipment.

## About SynaptixSolutions

Custom enclosure design, digital fabrication and practical engineering for electronics projects. Need a housing that a rectangular parametric box cannot accommodate? Ask SynaptixSolutions about a custom design.

Feedback on fit, printability and useful features is welcome.

## Licensing

A public distribution license has not yet been selected by the project owner. Do not assume that public access grants permission to redistribute or commercially reuse the source. Choose and add the release license before announcing open-source distribution.
