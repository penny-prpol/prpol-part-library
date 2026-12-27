// In Revision

module flat_frame(dimensions=[3,3], plate_thickness=2.5, chamfer_depth=global_default_chamfer_depth,hole_diameter=global_default_hole_diameter,hole_faces=20,echo_parameters=true,hole_pattern="sparse"){
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "flat_frame: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("flat_frame(dimensions=", dimensions, ", plate_thickness=", plate_thickness, ", chamfer_depth=", chamfer_depth, ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces, ", hole_pattern=", hole_pattern, ")"));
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
        global_chamfer_cube(bodyDims,chamfer_depth);
        
        translate([10,10,-10])
        cube([bodyWidth-20, bodyLength-20, 50]);
        
        for(i = [0:hole_columns-1]){
            for(j = [0:hole_rows-1]){
                x = 5 + hole_spacing * i;
                y = 5 + hole_spacing * j;
                // Keep holes away from the cutout and its corners.
                if (bodyWidth <= 20 || bodyLength <= 20 ||
                    x <= 5 || x >= bodyWidth - 5 ||
                    y <= 5 || y >= bodyLength - 5)
                translate([x,y,0]){
                    cylinder(h = plate_thickness*3, d = hole_diameter, center = true, $fn = hole_faces);
                }
            }
        }
    }
}
