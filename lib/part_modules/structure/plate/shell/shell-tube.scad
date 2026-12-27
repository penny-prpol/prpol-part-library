// In Revision

module shell_tube(dimensions=[3,3,3], plate_thickness=2.5, chamfer_depth=global_default_chamfer_depth,hole_diameter=global_default_hole_diameter,hole_faces=20,echo_parameters=true,
    hole_pattern="sparse"){
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "shell_tube: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("shell_tube(dimensions=", dimensions, ", plate_thickness=", plate_thickness, ", chamfer_depth=", chamfer_depth, ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces, ", hole_pattern=", hole_pattern, ")"));
    }
    bodyWidth = dimensions[0] * 10 + 2* plate_thickness;
    bodyLength = dimensions[1] * 10 + 2* plate_thickness;
    bodyHeight = dimensions[2] * 10;
    bodyDims = [bodyWidth,bodyLength,bodyHeight];

    difference(){
        //starting body is a chamfered cube
        global_chamfer_cube(dimensions = bodyDims,chamfer_depth = chamfer_depth);
        //a centered cutting cube creates tube shape
        translate([bodyWidth/2,bodyLength/2,0]){
        cube([dimensions[0]*10,dimensions[1]*10,bodyHeight*3],center=true);
        }
        plate_hole_grid(
            dimensions = dimensions,
            body_dimensions = bodyDims,
            hole_diameter = hole_diameter,
            hole_faces = hole_faces,
            hole_pattern = hole_pattern,
            faces = [false, true, true],
            offset = [plate_thickness, plate_thickness, 0]
        );

    }
}
