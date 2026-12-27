// ============================================================================
// GLOBAL DEFAULT VARIABLES
// ============================================================================
// A deliberately small set of shared canonical defaults. Parameter defaults
// across the library should reference these instead of hardcoding values.
// ============================================================================

// Library version (SemVer). Bump before cutting a release — the
// release script and the STL core zip name read this value.
prpol_version = [1, 0, 0];

global_default_hole_diameter = 3.2;
global_default_nut_width = 5.5;
global_default_nut_thickness = 2.6;
global_default_nut_clearance = 0.4;
global_default_chamfer_depth = 0.75;

//calculated values

global_default_captive_nut_pocket_diameter = 
    global_hexagon_inscribed_diameter_to_circumscribed_diameter(
        global_default_nut_width
    )
    + global_default_nut_clearance;

global_default_captive_nut_pocket_height = 
    global_default_nut_thickness + global_default_nut_clearance;