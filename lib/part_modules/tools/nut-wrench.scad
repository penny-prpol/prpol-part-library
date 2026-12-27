// Not Yet Productive
// Nut Wrench — Tool for tightening M3 nuts in PRPOL assemblies
//
// A cylindrical socket with a hex pocket for the nut and a 3.3mm
// thruhole for the bolt, with a flat handle extending from the base.

module nut_wrench(
    nut_width = global_default_nut_width,
    nut_clearance = 0.3,
    socket_depth = 3,
    socket_wall = 1.5,
    socket_height = 20,
    thruhole_diameter = 3.4,
    handle_length = 60,
    handle_width = 12,
    handle_thickness = 5,
    chamfer_depth = global_default_chamfer_depth,
    echo_parameters = true
){
    if (echo_parameters) {
        echo(str("nut_wrench(nut_width=", nut_width, ", nut_clearance=", nut_clearance, ", socket_depth=", socket_depth, ", socket_wall=", socket_wall, ", socket_height=", socket_height, ", thruhole_diameter=", thruhole_diameter, ", handle_length=", handle_length, ", handle_width=", handle_width, ", handle_thickness=", handle_thickness, ", chamfer_depth=", chamfer_depth, ")"));
    }
    $fn = 30;

    // Hex socket: circumscribed diameter from nut width, clearance added
    // here at the cut.
    nut_circumscribed = nut_width / cos(30) + nut_clearance;
    socket_outer_d = nut_circumscribed + socket_wall * 2;

    difference(){
        union(){
            // Chamfered socket cylinder — bicone minkowski gives a
            // uniform 45° chamfer all around both rims.
            global_chamfer_cylinder(
                d = socket_outer_d,
                h = socket_height,
                chamfer_depth = chamfer_depth
            );

            // Chamfered flat handle extending from the base.
            translate([0, -socket_outer_d / 2, 0])
            global_chamfer_cube(
                dimensions = [handle_length, socket_outer_d, handle_thickness],
                chamfer_depth = chamfer_depth
            );
        }

        // Hex pocket from the top
        translate([0, 0, socket_height - socket_depth])
        cylinder(d = nut_circumscribed, h = socket_depth + 1, $fn = 6);

        // Thruhole through entire cylinder
        translate([0, 0, -1])
        cylinder(d = thruhole_diameter, h = socket_height + 2);
    }
}
