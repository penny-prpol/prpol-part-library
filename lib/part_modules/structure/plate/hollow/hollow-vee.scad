//under the new hexagonal hole scheme, it is important to note:
//the diameter value passed to cylinder() is the cylinder's 
//circumscribed diameter.

module hollow_vee(
    dimensions=[3,3,3],
    plate_thickness=2,
    chamfer_depth=global_default_chamfer_depth,
    hole_diameter=global_default_hole_diameter,
    hole_faces=20,
    echo_parameters=true,
    hole_pattern="sparse"
){
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "hollow_vee: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("hollow_vee(dimensions=", dimensions, ", plate_thickness=", plate_thickness, ", chamfer_depth=", chamfer_depth, ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces, ", hole_pattern=", hole_pattern, ")"));
    }
    body_dimensions = dimensions * 10;

    difference(){
        global_chamfer_cube( //the main body
            dimensions = body_dimensions,
            chamfer_depth = chamfer_depth
        );

        translate([ //position the cutting cube
            plate_thickness,
            -10, //overshoots past both length ends so the opening runs the full length
            plate_thickness
        ])
        cube([ //internal void cutting cube
            body_dimensions[0] * 2, //overcuts past the +X face so no ghost wall appears
            body_dimensions[1] * 2, //arbitrary amount strictly larger than the length
            body_dimensions[2] * 2 //arbitrary amount strictly larger than the height
        ]);

        plate_hole_grid(
            dimensions = dimensions,
            body_dimensions = body_dimensions,
            hole_diameter = hole_diameter,
            hole_faces = hole_faces,
            hole_pattern = hole_pattern,
            faces = [true, false, true]
        );

    }
}
