module waffle_plate(
    cell_dimensions=[5,5,2], //the dimensions of each unit cell
    layout_dimensions = [3,3], //how many cells wide and long 
    plate_thickness=2,
    chamfer_depth=global_default_chamfer_depth,
    hole_diameter=global_default_hole_diameter,
    hole_faces=20,
    echo_parameters=true,
    hole_pattern="sparse"
){
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "waffle_plate: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("waffle_plate(cell_dimensions=", cell_dimensions, ", layout_dimensions=", layout_dimensions, ", plate_thickness=", plate_thickness, ", chamfer_depth=", chamfer_depth, ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces, ", hole_pattern=", hole_pattern, ")"));
    }
    overall_dimensions = [
        cell_dimensions[0] * layout_dimensions[0],
        cell_dimensions[1] * layout_dimensions[1],
        cell_dimensions[2]
    ];
    body_dimensions = [
        cell_dimensions[0] * 10 * layout_dimensions[0],
        cell_dimensions[1] * 10 * layout_dimensions[1],
        cell_dimensions[2] * 10
    ];
    main_cutout_dimensions = [
        cell_dimensions[0] * 10 - 2 * plate_thickness,
        cell_dimensions[1] * 10 - 2 * plate_thickness,
        cell_dimensions[2] * 10 * 3 //arbitrary amount strictly larger than the height
    ];

    xz_trimming_body_dimensions = [
        main_cutout_dimensions[0],
        (plate_thickness / 2) + 1,
        cell_dimensions[2] * 10 * 3 //arbitrary amount strictly larger than the height
    ];

    interior_yz_trimming_body_dimensions = [
        (plate_thickness / 2) + 1,
        main_cutout_dimensions[1] + plate_thickness,
        cell_dimensions[2] * 10 * 3 //arbitrary amount strictly larger than the height
    ];

    end_yz_trimming_body_dimensions = [
        (plate_thickness / 2) + 1,
        main_cutout_dimensions[1] + (plate_thickness / 2),
        cell_dimensions[2] * 10 * 3 //arbitrary amount strictly larger than the height
    ];

    single_yz_trimming_body_dimensions = [
        (plate_thickness / 2) + 1,
        main_cutout_dimensions[1],
        cell_dimensions[2] * 10 * 3 //arbitrary amount strictly larger than the height
    ];

    difference(){
        global_chamfer_cube(
            dimensions = body_dimensions,
            chamfer_depth = chamfer_depth
        );

        //main cutout pockets
        for(i = [0:layout_dimensions[0] - 1]){
            for(j = [0:layout_dimensions[1] - 1]){
                translate([
                    plate_thickness + (main_cutout_dimensions[0] + plate_thickness * 2) * i,
                    plate_thickness + (main_cutout_dimensions[1] + plate_thickness * 2) * j,
                    plate_thickness 
                ])
                cube(main_cutout_dimensions);
            }
        }

        //trimming the interior walls with xz trimming bodies
        if(layout_dimensions[1] > 1)
        for(i = [0:layout_dimensions[0] - 1]){
            for(j = [0:layout_dimensions[1] - 2]){
                translate([
                    plate_thickness + (main_cutout_dimensions[0] + plate_thickness * 2) * i,
                    plate_thickness + (main_cutout_dimensions[1] + plate_thickness * 2) * j + main_cutout_dimensions[1] - 1,
                    plate_thickness
                ])
                cube(xz_trimming_body_dimensions);

                translate([
                    plate_thickness + (main_cutout_dimensions[0] + plate_thickness * 2) * i,
                    plate_thickness + (main_cutout_dimensions[1] + plate_thickness * 2) * j + main_cutout_dimensions[1] - 1 + xz_trimming_body_dimensions[1] + plate_thickness,
                    plate_thickness
                ])
                cube(xz_trimming_body_dimensions);
            }
        }

        //trimming the interior walls with yz trimming bodies

        if(layout_dimensions[0] > 1)
        for(i = [0:layout_dimensions[0] - 2]){
            //if the y layout dimension is 1 :
            if(layout_dimensions[1] == 1){
                translate([
                (
                    -single_yz_trimming_body_dimensions[0] + 
                    plate_thickness + main_cutout_dimensions[0] + 
                    (plate_thickness / 2) +
                    i * (2 * plate_thickness + main_cutout_dimensions[0])
                ),
                plate_thickness,
                plate_thickness
            ])
            cube(single_yz_trimming_body_dimensions);

            translate([
                (
                    -single_yz_trimming_body_dimensions[0] + 
                    plate_thickness + main_cutout_dimensions[0] + 
                    (plate_thickness / 2) +
                    single_yz_trimming_body_dimensions[0] +
                    plate_thickness +
                    i * (2 * plate_thickness + main_cutout_dimensions[0])
                ),
                plate_thickness,
                plate_thickness
            ])
            cube(single_yz_trimming_body_dimensions);
            }
            //beginning single
            if(layout_dimensions[1] > 1){
                translate([
                (
                    -end_yz_trimming_body_dimensions[0] + 
                    plate_thickness + main_cutout_dimensions[0] + 
                    (plate_thickness / 2) +
                    i * (2 * plate_thickness + main_cutout_dimensions[0])
                ),
                plate_thickness,
                plate_thickness
            ])
            cube(end_yz_trimming_body_dimensions);

            translate([
                (
                    -end_yz_trimming_body_dimensions[0] + 
                    plate_thickness + main_cutout_dimensions[0] + 
                    (plate_thickness / 2) +
                    end_yz_trimming_body_dimensions[0] +
                    plate_thickness +
                    i * (2 * plate_thickness + main_cutout_dimensions[0])
                ),
                plate_thickness,
                plate_thickness
            ])
            cube(end_yz_trimming_body_dimensions);
            }
            

            //interior for loop
            if(layout_dimensions[1] > 2)
            for(j = [1:layout_dimensions[1] - 2]){
                translate([
                    (
                        -interior_yz_trimming_body_dimensions[0] + 
                        plate_thickness + main_cutout_dimensions[0] + 
                        (plate_thickness / 2) +
                        i * (2 * plate_thickness + main_cutout_dimensions[0])
                    ),
                    plate_thickness + j * (interior_yz_trimming_body_dimensions[1] + plate_thickness) - plate_thickness / 2,
                    plate_thickness
                ])
                cube(interior_yz_trimming_body_dimensions);

                translate([
                    (
                        -interior_yz_trimming_body_dimensions[0] + 
                        plate_thickness + main_cutout_dimensions[0] + 
                        (plate_thickness / 2) +
                        end_yz_trimming_body_dimensions[0] +
                        plate_thickness +
                        i * (2 * plate_thickness + main_cutout_dimensions[0])
                    ),
                    plate_thickness + j * (interior_yz_trimming_body_dimensions[1] + plate_thickness) - plate_thickness / 2,
                    plate_thickness
                ])
                cube(interior_yz_trimming_body_dimensions);
            }

            //end single
            if(layout_dimensions[1] > 1){
                translate([
                (
                    -end_yz_trimming_body_dimensions[0] + 
                    plate_thickness + main_cutout_dimensions[0] + 
                    (plate_thickness / 2) +
                    i * (2 * plate_thickness + main_cutout_dimensions[0])
                ),
                body_dimensions[1] - plate_thickness - end_yz_trimming_body_dimensions[1],
                plate_thickness
            ])
            cube(end_yz_trimming_body_dimensions);

            translate([
                (
                    -end_yz_trimming_body_dimensions[0] + 
                    plate_thickness + main_cutout_dimensions[0] + 
                    (plate_thickness / 2) +
                    end_yz_trimming_body_dimensions[0] +
                    plate_thickness +
                    i * (2 * plate_thickness + main_cutout_dimensions[0])
                ),
                body_dimensions[1] - plate_thickness - end_yz_trimming_body_dimensions[1],
                plate_thickness
            ])
            cube(end_yz_trimming_body_dimensions);
            }
            
        }

        plate_hole_grid(
            dimensions = overall_dimensions,
            body_dimensions = body_dimensions,
            hole_diameter = hole_diameter,
            hole_faces = hole_faces,
            hole_pattern = hole_pattern,
            wall_spacing = [cell_dimensions[0] * 10, cell_dimensions[1] * 10]
        );

    }
    
    
}