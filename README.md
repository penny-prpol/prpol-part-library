# Quickstart
1. **Download and install OpenSCAD from [openscad.org](https://openscad.org/).** OpenSCAD is a program that generates 3D models from code.
2. **Clone or download this repository onto your computer.** [github's helpful article if you don't know how](https://docs.github.com/en/get-started/start-your-journey/downloading-files-from-github)
3. **Start OpenSCAD, choose Open, navigate to your copy of this repository on your machine, and select my-first-project.scad.** You can think of my-first-project.scad as your workspace for generating parts. It has a special include statement at the top of the file that links it to all the files that contain the PRPOL OpenSCAD modules. You will also find a collection of usage examples as a comment in my-first-project.scad.
4. **Find the existing shell_bin(); call, then press Render below the 3D viewport or hit F6.** Congratulations, you've just generated your first PRPOL part. Next try replacing that call with shell_bin([2,3,4]); and press Render again. Congratulations! You've just customized your first PRPOL part! The shell_bin() module is just one of many modules available for generating PRPOL parts.
5. **To export an STL file in OpenSCAD, go to File >> Export >> Export as STL.** Keep in mind that you must Render the model before you can export.

# Single-file library: prpol.scad

For sharing a part without the whole library folder (for example, uploading
to Thingiverse), the repository also ships a flattened, self-contained copy of
the entire library in [prpol.scad](./prpol.scad). Everything is already
inlined into that one file, so there is no library folder to install — just
`include <prpol.scad>` from your own `.scad` file.

`prpol.scad` is generated from the source tree and is not meant to be edited
by hand. To regenerate it after changing the library, run the generator that
lives in the `prpol-dev` repository:

    python3 ../prpol-dev/single_file_library/flatten.py

The generator starts from `prpol-header.scad` and inlines every `include` in
order, preserving the license headers of the third-party code bundled in the
library. Regenerate the file before distributing a new release so it reflects
the current source, including the exclusion of archived parts.

## Upgrading from 0.3.0

- Shell modules now use the `shell_` prefix, for example `bin()` becomes
  `shell_bin()`.
- One-unit-wide `flat()` parts now have rounded ends. Struts default to the
  strengthened form; use `strengthened=false` for the previous slim form.
- Hubs default to no nut pockets. Enable them with `do_nut_pockets=true`;
  the default `nut_pocket_type="A"` uses the original orientation.
- Positional arguments changed in `flat()`, `hub()`, `truss_set()`,
  `truss_canon()`, and `block_frame()`. Update calls to use named arguments.
  `block_frame()` no longer accepts `frame_thickness`.
- `strut_wrench()`, `straight_marble_track()`, and `helix_marble_track()` are
  no longer included. The global variables file moved to the library root;
  update any direct include paths.

# PRPOL Is An Open-Source Library of 3D Printable Parts.
The PRPOL part system is designed for STEM students and teachers, hobbyists, makers, builders, and designers of all stripes.
Build anything from robots to camera rigs to lab fixtures with parts you can customize and print at home.
Dis-assemble and re-use the parts you make, and build a collection over time to make every new build faster than the last.

## Structure Parts
PRPOL structure parts are designed to be simple, durable, and easy to print. The dimensional basis of structural parts is M3-sized holes on a 10mm grid; the default hole diameter is 3.2mm for clearance. Metric M3 machine screws and nuts are the primary method for attaching structural parts together. Holes can also serve as bushings for 3mm round steel rods.

The standard chamfer depth is 0.75 mm, shared by structural and other parts
unless a feature needs a specific shape. Parts with a `chamfer_depth` parameter
can override it.

### Block
Block structure parts are solid rectangular blocks with 3mm diameter holes on a 10mm grid on each side. Holes go all the way through the block. At opposite ends, there are pockets where you can insert an M3 nut after printing, so that an M3 machine screw can thread into the end of the block. 

`block()`, `block_angle()`, and `block_frame()` default to
`hole_pattern="sparse"`; use `hole_pattern="dense"` for 5 mm spacing.
Additional dense holes that could intersect a nut pocket are omitted when
`do_nut_pockets=true`. Existing sparse holes and their intended nut
connections remain unchanged. In `block()`, dense vertical holes also avoid
the entire X columns containing nut pockets.

`block_cee()`, `block_vee()`, `block_sofa()`, `block_corner()`,
`block_bin()`, and `block_tube()` have the same orientations as their shell
counterparts, but use 10 mm-thick walls and outside dimensions specified in
10 mm units. `block_tee()` has a T-shaped XY cross-section extruded along Z;
its centered stem and crossbar are 10 mm thick. Its overall X dimension must
be odd and at least 3 units, and its Y dimension must be at least 2 units.
Minimum `[x, y, z]` dimensions are `[3, 1, 2]` for cee, `[2, 1, 2]`
for vee, `[2, 3, 2]` for sofa, `[2, 2, 2]` for corner, `[3, 3, 2]`
for bin, and `[3, 3, 1]` for tube.
All seven use block-style through-holes on all three axes and support sparse
and dense patterns. Dense holes on the edges of openings form open grooves.
`block_cee()` and `block_vee()` default to nut pockets behind the standard
holes on both XZ end faces. `block_tee()` and `block_tube()` have them behind
the standard holes on both XY end faces. Access slots open at the part edges.
Pockets require at least two units of depth along the hole axis (Y for cee and
vee, Z for tee and tube); use `do_nut_pockets=false` for one-unit depth.
Conflicting extra dense holes are omitted. At two units of depth, each pair
of opposite holes shares a pocket. The other three parts do not have nut pockets.

`block_diagonal_brace(length=N)` braces an inside corner of two blocks meeting
in a T. Its 10 × 10 mm section has N vertical cross-holes spaced 10√2 mm
apart and aligned with the block grid; the N − 2 interior positions also have
side cross-holes. N must be an integer of at least 2. The 45-degree end faces
each have a 10 × 10 mm footprint and
a grid-aligned connection hole, counterbored to 6.5 mm for M3 screw heads with
3 mm of material beneath. It has no nut pockets or lengthwise bore; use the
mating blocks for the end fasteners.

### Plate 
Plate parts include several flat shapes as well as thin "shells" around the corresponding-size Block part. For example, one of the Plate part types is the Bin, which you can visualize as a box with no lid. A 3 unit wide, 3 unit long, 3 unit tall Block part would be exactly 3 cm by 3 cm by 3 cm. However, a Bin that is 3 units by 3 units by 3 units is sized so that a 3 x 3 x 3 block **fits perfectly inside** the Bin. The default thickness of plate parts is 2.5 mm. 

`flat()` defaults to a sparse 10 mm hole grid. Use
`flat(hole_pattern="dense")` for a 5 mm grid, or `do_holes=false` for
no holes. Both grids keep their outermost hole centers 5 mm from the edges.
One-unit-wide flats have rounded ends, including the round 1×1 flat.
`arbitrary_flat()` also defaults to a sparse grid; use
`arbitrary_flat(hole_pattern="dense")` to add holes between adjacent filled
cells and at corners shared by four filled cells.
`flat_angle()` and `flat_frame()` likewise accept `hole_pattern="dense"`
for 5 mm hole spacing; their default is `"sparse"` at 10 mm.
The hollow, shell, and waffle parts also accept these patterns. Dense waffle
grids omit holes centered on internal cell walls.

`flat_diagonal_brace(length=N)` is a rounded, 10 mm-wide flat brace with N
holes spaced 10√2 mm apart for a diagonal block grid. Its plate thickness
defaults to 2.5 mm; N must be an integer of at least 2.

`right_triangle(dimensions=[width, height])` makes a triangular frame from
rounded 1×N-style sides joined at their end holes. Its holes follow the global
grid, with sparse and dense patterns available.

`arbitrary_triangle(side_lengths=[base, right, left])` makes a similar frame
with N holes spaced 10 mm apart on each side. Values represent hole counts, so
each pair of end holes is (N − 1) × 10 mm apart; those distances must form a
nondegenerate triangle. All dimensions must be integers of at least 2. Both
modules accept `do_holes=false`.

`regular_polygon(sides=6, side_length=4)` makes a rounded regular-polygon
frame with four holes on each side. `sides` must be at least 3, and
`side_length` is the number of holes per side, at least 2. Both are integers.
Set `spokes=true` to connect the center to each vertex, with a center hole and
holes at 10 mm intervals along the spokes. Spoke holes too close to other holes
are omitted. Use `do_holes=false` to omit all holes.

### Truss
Whereas Block and Plate parts are joined together with M3 screws and nuts, Truss parts lock together without the need for fasteners. Truss parts include Hubs and Struts. The compact Hubs pack a lot of connective potential in a small package: A Strut can be inserted into any one of 18 connection pockets in a Hub, then the Strut is rotated 90 degrees to lock it in place. Hubs can also be printed with six M3 machine screws captive inside to allow other kinds of structural parts to be screwed directly to a Truss assembly. Truss parts are the most material and time-efficient way to make larger structures. When assembling Hubs and Struts, keep in mind that all the Hubs need to be oriented the same way. The default Strut lengths are set so that the **centers of hubs are exactly 10 cm to each adjacent hub center.** The shorter Leg Strut connects adjacent hubs in a 3D cubic grid pattern, and the longer Hyp (hypotenuse) Strut connects diagonal Hubs to make the truss rigid. It is perfectly acceptable for an individual truss connection to be a bit wobbly, because as long as the truss structure has both Leg and Hyp struts, the structure as a whole will still be rigid. 

Struts default to a reinforced T-beam form. Use
`leg_strut(strengthened=false)` or `hyp_strut(strengthened=false)` for the
slim form. Print reinforced struts flat with the ridge facing upward.
Both strut modules generate them in this print-ready orientation.

Hubs default to no nut pockets; use `hub(do_nut_pockets=true)` or
`truss_set(do_nut_pockets=true)` to include them. The default
`nut_pocket_type="A"` uses orthogonal equatorial pockets and through-holes.
Set `nut_pocket_type="B"` to rotate those pockets and their through-holes
45 degrees about the hub's pole. Nutless hubs retain orthogonal through-holes
regardless of type. A polar through-hole remains in every configuration.
**Hubs are a choking hazard.** Through-holes do not make them safe to swallow
or guarantee an open airway; keep them away from children who may mouth them.

The available truss panels are `external_truss_panel()` and
`internal_truss_panel()`. Other panel designs are archived in `prpol-dev`.

`two_hub_anchor_plate()` and `four_hub_anchor_plate()` combine two or four hubs
with a grid plate. Hubs are spaced 100 mm apart; the plates measure 120 × 20 mm
and 120 × 120 mm respectively. The plate and hubs rest on the same surface.
Each anchor hub omits its bottom and four downward diagonal connection pockets.
Grid holes avoid the hubs; set `hole_pattern="dense"` for 5 mm spacing instead
of the default 10 mm. `plate_thickness` controls the plate thickness, which
defaults to the hub's octagon triangle leg (approximately 5.86 mm).

## Transition Parts

Use transition parts to attach off-the-shelf components like motors, circuit boards, and battery holders onto PRPOL structural parts. 

### Universal Transition Parts

Any off-the-shelf component that has mounting holes that don't line up with a 10mm grid can be attached with slot plate or slot brackets.

A slot plate is a flat rectangular part with a grid of slots instead of circular
holes. Many off-the-shelf components can attach to slot plate directly.

A slot bracket is a small part that acts like an adjustable anchor point to bolt an off-the-shelf component to. 

### Motor Holders

Prpol currently has motor holders for mini servos, TT motors, and generic hobby-sized DC motors. Planned additions include all common servo motor sizes, as well as common stepper motors. 

`mini_servo_plate_bracket()` generates a chamfered grid plate with a mini
servo opening and mounting holes. Set `grid_columns` and `grid_rows` for the
plate size, and `axle_grid_column` and `axle_grid_row` for the servo axle's
position on the 10 mm grid. Check that the selected position leaves enough
material around the servo mounting holes.

## Motion Parts

Motion parts currently include wheels and spur gears. Planned additions include worm gears, rack gears, chain and sprocket, tank tracks, and parametric end affectors like robot grippers.

## Specialty Parts

`grow_light_clip()` snaps into opposite side channels on a 21.4 mm square grow
light and slides onto a strengthened truss strut perpendicular to the light.
The clip's bridge sits 8 mm above the light by default, with slightly inward
angled 2 mm-thick wings for grip.
Slide the closed tube onto the strut before attaching the strut to its hubs.
The default orientation is for printing; use `print_orientation=false` for
assembly. Adjust `back_gap`, `light_clearance`, `channel_clearance`, and
`strut_clearance` as needed. Verify the clip's fit and retention with a test
print; the tube may need support material.

The straight and helix marble tracks and the older flower pot and tray design
are archived in the separate `prpol-dev` repository. They are not included in
the active library.

`flower_pot()` is a separate design for one 100 mm truss
cube. Its tray rests on an `internal_truss_panel()` at the bottom;
the tapered pot nests inside and fits between the upper hubs, with its rim
20 mm above them by default. Omit the top-face diagonal strut. An internal
step supports the pot 10 mm above the tray floor, with a 3 mm lip above the
step by default. The tray's bottom outer edge is not chamfered. Water can
reach the soil through the drainage holes once it
rises to the pot floor. The default layout places the parts side by side for
printing; use `assembled=true` to
preview them together. For a cube with bottom hub centers at
`[0, 0, 0]`, `[100, 0, 0]`, `[0, 100, 0]`, and `[100, 100, 0]`,
position the assembled pair at `[50, 50, 10]`. The pot's upper corner faces
match the nominal hub face width and meet the inward-facing hub surfaces;
`hub_clearance` defaults to `0` and can be adjusted for the fit.
`tray_gap` controls the pot-to-tray clearance.
Use `generate_measuring_cup=true` to add a cup alongside the parts. Filled to
the rim, it holds 95% of the modeled tray capacity outside the installed pot;
the calculation excludes the pot's drainage holes and interior. Its capacity
is echoed in mL when `echo_parameters=true`. Verify the printed cup's capacity
and check that the tray is watertight. Empty the tray before watering; water
already in the pot can still drain into it, so the cup cannot guarantee against
overflow. Physical fit and drainage should also be verified with a test print.

`truss_drawer()` is an experimental drawer and housing for a truss opening.
`truss_drawer()` makes one drawer housing that is one truss unit wide and high.
Set `depth_units` to 1 or 2 to span one or two truss units in depth.
Set `drawer_count=2` to divide it into upper and lower drawers; it defaults
to one full-height drawer.
Use `single_drawer_compartment_layout=[N, M]` to divide a single drawer into
N compartments across its width and M along its depth. For two drawers, use
`upper_drawer_compartment_layout` and `lower_drawer_compartment_layout`
independently. Each defaults to `[1, 1]` (no dividers). Counts must be positive
integers, and divider walls use the drawer wall thickness. When
`echo_parameters=true`, parameter values and brief descriptions are echoed.

The housing extends half a hub octagon side length (about 4.14 mm) beyond the
hub centers at each end and prints upright with its closed end on the bed.
The drawer openings have chamfered edges. The drawer prints separately with its
open side up. Its front has a top-loading
slot with a 1 mm insertion gap for a 50 x 20 mm paper label and a curved
horizontal handle with an octagonal profile below it. The handle's bottom
aligns with the drawer's bottom edge, and it may require print supports. The
label holder's top corners are chamfered.
Each compartment has a filleted front bottom edge so a small item can be slid
out and up with a finger; `drawer_fillet_radius` sets its radius (12 mm by
default, 0 for none). `single_drawer_fillets`, `upper_drawer_fillets`, and
`lower_drawer_fillets` turn the fillets on or off for each drawer.
Use `assembled=true` to preview them together and
`drawer_extension` to show all drawers pulled out. For independent positions,
set `drawer_extensions` to a list of distances in millimeters, upper drawer
first (for example, `[20, 0]` for two drawers). The list must have one value
per drawer, each between zero and the drawer depth; it overrides
`drawer_extension` when supplied. `hub_clearance` adjusts the
housing's hub-facing corner clearance, while `drawer_clearance` adjusts the
sliding fit. At the front and rear, the 6 mm housing walls have 3.2 mm
diagonal corner bores and 6 mm counterbores for 3 mm-high M3 socket-cap heads,
recessed 0.4 mm below flush. Use hubs with `do_nut_pockets=true` and the default
45-degree equatorial nut orientation. The rear wall is flush with the housing
and has corner access pockets for the rear screws that also provide air relief.
`rear_access_length` sets the pockets' depth into the housing.
The preview does not include screws, and hub proxies alone do not verify clearance with struts.
Check fit and
printability with the intended truss and a test print before use.

