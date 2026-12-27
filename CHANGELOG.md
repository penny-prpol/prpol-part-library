# Changelog

All notable changes to PRPOL are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/), and the library uses
[Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-26

This release has all the basic structural elements planned for the part system. Development post-1.0 will focus on adding more Transition parts.

### Added
- `block_cee()`, `block_vee()`, `block_sofa()`, `block_corner()`,
  `block_bin()`, `block_tube()`, and `block_tee()` provide shaped block
  parts with 10 mm-thick features and sparse or dense hole grids.
- `grow_light_clip()` attaches a grooved 21.4 mm square grow light to a
  strengthened truss strut.
- `right_triangle()` and `arbitrary_triangle()` provide rounded triangular
  frames with grid and side-aligned hole patterns, respectively.
- `regular_polygon()` provides rounded regular-polygon frames with
  evenly spaced side holes and optional spokes.
- `flat_diagonal_brace()` provides a rounded flat brace for the diagonal block
  grid.
- `block_diagonal_brace()` braces a block T-junction with grid-aligned
  45-degree end connections and a diagonal cross-hole pattern.
- Experimental `truss_drawer()` housing and drawer for one-unit-wide and
  one-unit-high truss openings up to two units deep, with an integrated label
  slot and pull, an option for a vertically split drawer pair, configurable
  interior compartments with filleted front bottom edges, independent drawer
  extensions in assembled previews, and diagonal counterbored screw holes with rear
  access pockets that also provide air relief.
- `two_hub_anchor_plate()` and `four_hub_anchor_plate()` provide grid plates
  with two or four integral hubs at standard truss spacing.
- `flower_pot()` provides a tapered pot and tray sized for the
  inside of a single truss cube with an internal bottom panel and matching
  upper hub-facing corners, an internal step supporting the pot,
  and an optional matching measuring cup.
- `mini_servo_plate_bracket()`: a chamfered grid plate with adjustable size
  and servo axle position.
- Reinforced form for `leg_strut()` and `hyp_strut()`, adding a tapered
  T-beam reinforcement while retaining the original ends.
- New hollow plate parts: `hollow_bin()`, `hollow_cee()`, `hollow_corner()`,
  `hollow_sofa()`, `hollow_tube()`, and `hollow_vee()`, hollowed-out
  counterparts of the shell parts whose maximum extents line up exactly
  with the same nominally-sized `block()` part. Walls are
  `plate_thickness` thick, with a choice of sparse 10 mm or dense 5 mm hole
  grids.
- `waffle_plate()`, a plate built from a grid of unit cells where every
  resulting wall is `plate_thickness` thick, with sparse 10 mm or dense 5 mm
  hole grids. Holes centered on internal cell walls are omitted.
- `external_truss_panel()` restored to the library.
- `internal_truss_panel()` for the interior of a truss cube and
  `twist_rivet()` for attaching panels to hubs, with a chamfered cap.
- `flat()` accepts `do_holes=false` to omit the grid holes.
- `prpol.scad`, a self-contained, single-file version of the library.

### Changed
- `block_cee()` now defaults to nut pockets behind the standard holes on both
  XZ faces. Disable them with `do_nut_pockets=false`; pockets require at least
  two units of Y depth.
- `block_vee()`, `block_tee()`, and `block_tube()` also default to nut pockets
  behind their end-face holes. Pockets require two units of depth along the
  hole axis and can be disabled with `do_nut_pockets=false`.
- Standard chamfers now default to 0.75 mm across the library, except for
  features requiring a specific geometry.
- One-unit-wide `flat()` parts now have rounded ends.
- `hub()`, `truss_canon()`, and `truss_set()` accept `nut_pocket_type="A"`
  (the default, with orthogonal equatorial pockets) or `"B"` (rotated 45
  degrees). Enable pockets with `do_nut_pockets=true`.
- Hub through-holes use the orthogonal equatorial positions for nutless hubs
  and the original nut orientation; with rotated nut pockets, equatorial
  through-holes rotate to match. The polar through-hole remains in every
  configuration.
- `hub()`, `truss_canon()`, and `truss_set()` now default to no hub nut
  pockets; set `do_nut_pockets=true` to include them.
- `flat()` retains its 10 mm hole grid by default; use
  `hole_pattern="dense"` for a 5 mm grid.
- `arbitrary_flat()` accepts `hole_pattern="dense"` for a 5 mm grid wherever
  neighboring filled cells provide material around the additional holes. The
  default grid retains 10 mm spacing.
- `flat_angle()` and `flat_frame()` accept `hole_pattern="dense"` for 5 mm
  spacing; the default sparse pattern retains 10 mm spacing.
- Shell parts retain their 10 mm hole grids by default;
  `hole_pattern="dense"` selects 5 mm grids.
- `block()`, `block_angle()`, and `block_frame()` accept
  `hole_pattern="dense"` for 5 mm spacing, omitting additional holes that
  could intersect enabled nut pockets. The sparse pattern remains the default.
  In `block()`, dense vertical holes also skip the nut-pocket X columns.
- `leg_strut()` and `hyp_strut()` now default to `strengthened=true`; use
  `strengthened=false` for the original slim form.
- `leg_strut()` and `hyp_strut()` now generate struts flat on the XY plane,
  ready for printing.
- `mini_servo_down_bracket()`: replace the horizontal holes with bottom-entry
  hexagonal nut pockets on raised-section grid holes, leaving 5 mm above them.
- `mini_servo_down_bracket()`: chamfer the plate and raised section, with an
  adjustable `chamfer_depth` (default 0.75 mm).
- Shell parts renamed to `shell_bin()`, `shell_cee()`, `shell_corner()`,
  `shell_sofa()`, `shell_tube()`, and `shell_vee()` from `bin()`, `cee()`,
  `corner()`, `sofa()`, `tube()`, and `vee()`. Update any module calls
- `arbitrary_flat()` holes now preview cleanly without duplicate walls.
- `global-variables.scad` moved from `lib/global_basal_modules/internal/`
  to the top level of the library and is now included directly by
  `prpol-header.scad`. Update any include paths pointing at the old location
- `flat_angle()`, `flat_frame()`, `shell_bin()`, `shell_corner()`,
  `shell_sofa()`, `shell_tube()`, and `shell_vee()`: the default
  `hole_faces` is now 20 (was 15), so bolt holes render rounder by
  default
- `nut_wrench()` and `truss_canon()`: the default `nut_width` is now
  `global_default_nut_width` (was `global_default_nut_width + 0.2`), making
  nut sockets slightly tighter by default
- `my-first-project.scad`: restored the default example module call and
  revised the comments for clarity
- `truss_set()` accepts `strengthened` to select reinforced or slim struts.
- Positional arguments have changed in `flat()`, `hub()`, `truss_set()`,
  `truss_canon()`, and `block_frame()`. Update existing positional calls to
  use named arguments, especially for `echo_parameters` and nut settings.

### Removed
- `strut_wrench()` is no longer included in the library.
- `straight_marble_track()` and `helix_marble_track()` are no longer included
  in the library.
- `block_frame()`: the `frame_thickness` parameter is removed. The beam
  width is now fixed at 10 mm inside the module

### Fixed
- `block()` omits nut pockets when X is only one unit wide, avoiding partial
  pockets in the side faces.
- `hub()` and `truss_set()`: `nut_thickness` and `nut_width` could not be
  adjusted from the user-facing modules — both parameters are now exposed on
  `hub()` and `truss_set()` and passed through to `truss_canon()`. Both
  modules also gained a `nut_clearance` parameter
- New global defaults `global_default_nut_thickness` (2.6) and
  `global_default_nut_clearance` (0.2) — nut pocket defaults across the
  library now reference these instead of hardcoded values
- `nut_clearance` now affects nut pocket dimensions consistently.
- `block_frame()`: nut pockets now add `nut_clearance` to both pocket
  dimensions, matching `block()`
- `flat()` bolt holes now pass fully through thicker plates.

## [0.3.0] - 2026-09-16

### Added
- Every public part module now has an `echo_parameters` parameter (default
  `true`): rendering a part echoes the fully-parameterized module call to the
  OpenSCAD console, so the console line is the exact recipe for the part.
  Pass `echo_parameters = false` to silence it
- `plain_spur_gear()`: `spoke_width` parameter
- `helix_marble_track()`: `separation_distance` and `do_support_piece`
  parameters — the support piece can now be omitted or positioned further away
- `catapult_scoop()`: `scoop_extrude_radius` and `bolt_hole_diameter`
  parameters

### Changed
- OpenSCAD previews now show the same level of detail as final renders
- `mini_servo_plate_bracket()` renamed to `mini_servo_down_bracket()`
- The plate category is now divided into `shell` and `flat` parts
- `captive_bearing_flange()`: the default `mount_style` is now `"center"`
  (was `"end"`)
- `mini_servo_gear()`: the gear body now comes from `plain_spur_gear()`,
  adding spokes and matching the rest of the gear family

### Removed
- Truss panels (`square_truss_panel`, `rectangle_truss_panel`,
  `triangle_truss_panel`, `convex_edge_panel`, `concave_edge_panel`) are not
  included in this release — they will return with an improved hub connection
  in a future version
- `mini_servo_gear_bracket()` (the gear-slot servo bracket)
- The sinusoid marble track is not included in this release — it will return
  after further review and testing

### Fixed
- `arbitrary_flat()`: small surface dimples where four filled cells met in a
  block — the top surface is now smooth
- Struts: the clover-cam profile at the strut ends was missing from the
  geometry — restored
- `solid_wheel()`: nut pocket moved further from the bore, matching the gears
- Cylindrical chamfering improved in `nut_wrench()`
- Sharp edges chamfered in `catapult_scoop`
- Duplicate parameter definitions removed from `solid_wheel()`,
  `catapult_scoop()`, and `block_angle()` — the duplicates were compile
  errors that prevented those modules from rendering

## [0.2.0] - 2026-08-30

### Added
- Specialty catapult parts: `catapult_scoop()` and `catapult_projectile()`
- Marble track parts: `straight_marble_track()`, `sinusoid_marble_track()`,
  `helix_marble_track()`
- STL core library samplers for the catapult scoop and projectile

## [0.1.0] - 2026-08-24

First versioned release. The library is pre-1.0: module names, parameters, and
folder locations may still change between releases.

### Added
- Single include file to load the whole library: `prpol-header.scad`
- Global defaults: `global_default_hole_diameter`, `global_default_nut_width`,
  and `prpol_version`
- Reusable building-block modules: chamfered cubes and cylinders, polyhedra
  primitives, and trough extrusions
- Truss system: `hub()`, `hyp_strut()`, `leg_strut()`, `truss_set()`, and
  `truss_canon()` as the single source of canonical dimensions
- Universal mounting parts: `slot_plate()`, `slot_bracket()`, `spacer()`
- Gears: `plain_spur_gear()`, `compound_spur_gear()`,
  `intermittent_spur_gear()`
- `arbitrary_flat()` plates from a text layout
- STL core library — a sampler set of ready-to-print STLs
- Style guide documenting the library conventions

