// In Revision

module flat(
    dimensions=[3,3],
    plate_thickness=2.5,
    chamfer_depth=global_default_chamfer_depth,
    hole_diameter=global_default_hole_diameter,
    hole_faces=20,
    do_holes=true,
    echo_parameters=true,
    hole_pattern="sparse")
    {
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "flat: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("flat(dimensions=", dimensions, ", plate_thickness=", plate_thickness, ", chamfer_depth=", chamfer_depth, ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces, ", do_holes=", do_holes, ", hole_pattern=", hole_pattern, ")"));
    }
    bodyWidth = dimensions[0] * 10;
    bodyLength = dimensions[1] * 10;
    bodyHeight = plate_thickness;
    bodyDims = [bodyWidth,bodyLength,bodyHeight];
    hole_spacing = hole_pattern == "sparse" ? 10 : 5;
    hole_columns = (bodyWidth - 10) / hole_spacing + 1;
    hole_rows = (bodyLength - 10) / hole_spacing + 1;

    //Part Generating Code
    difference(){
        if (dimensions[0] == 1 || dimensions[1] == 1) {
            $fn = 30;
            hull()
                for (center = [[5, 5], [bodyWidth - 5, bodyLength - 5]])
                    translate([center[0], center[1], 0])
                    if (chamfer_depth > 0)
                        global_chamfer_cylinder(d = 10, h = bodyHeight,
                                                chamfer_depth = chamfer_depth);
                    else
                        cylinder(d = 10, h = bodyHeight);
        } else {
            global_chamfer_cube(dimensions=bodyDims,chamfer_depth=chamfer_depth);
        }

        // Hole centers stay at least 5 mm from each plate edge.
        if (do_holes)
        for(i = [0:hole_columns-1]){
            for(j = [0:hole_rows-1]){
                translate([5+hole_spacing*i,5+hole_spacing*j,0]){
                    cylinder(h = bodyHeight * 3, d = hole_diameter, center = true, $fn = hole_faces);
                }
            }
        }
    }

}
