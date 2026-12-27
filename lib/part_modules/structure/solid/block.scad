// In Revision

module block(dimensions=[3,3,3],
            do_nut_pockets = true,
            nut_thickness=global_default_nut_thickness,
            nut_width=global_default_nut_width,
            nut_clearance=global_default_nut_clearance,
            chamfer_depth=global_default_chamfer_depth,
            hole_diameter=global_default_hole_diameter,
            hole_faces=20,
            echo_parameters=true,
            hole_pattern="sparse",
            _hole_clearance_pockets=[])
{
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "block: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("block(dimensions=", dimensions, ", do_nut_pockets=", do_nut_pockets, ", nut_thickness=", nut_thickness, ", nut_width=", nut_width, ", nut_clearance=", nut_clearance, ", chamfer_depth=", chamfer_depth, ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces, ", hole_pattern=", hole_pattern, ")"));
    }
   

$fn=hole_faces;

body_width = dimensions[0]*10;
body_length = dimensions[1]*10;
body_height = dimensions[2]*10;
body_dims = [body_width, body_length, body_height];

nut_circumscribed_diameter = nut_width / cos(30);

nut_pocket_width = nut_thickness + nut_clearance;
nut_pocket_length = nut_width + nut_clearance;
nut_pocket_height = 5 + nut_circumscribed_diameter/2 + 1;
nut_pocket_dims = [nut_pocket_width, nut_pocket_length, nut_pocket_height];
nut_pocket_x_positions = [10, body_width - 10];
pockets_on_x = do_nut_pockets && dimensions[0] > 1;
nut_pocket_z_positions = concat(dimensions[2] > 1 ? [-1] : [], [body_height - nut_pocket_height + 1]);
own_nut_pockets = pockets_on_x ? [
    for (x = nut_pocket_x_positions)
    for (i = [0 : dimensions[1] - 1])
    for (z = nut_pocket_z_positions)
        [[x - nut_pocket_width / 2, 5 + 10 * i - nut_pocket_length / 2, z],
         nut_pocket_dims, 0]
] : [];
nut_pockets = concat(own_nut_pockets, _hole_clearance_pockets);

difference(){
    global_chamfer_cube(body_dims,chamfer_depth);
    
    //hole pattern along XZ plane
    for(i = [0:dimensions[0]-1]){
        for(j = [0:dimensions[2]-1]){
            translate([5+10*i,0,5+10*j])
            rotate(90,[1,0,0])
            cylinder(h=body_length*3,d=hole_diameter,center=true);
        }
    }
    
    //hole pattern along XY plane
    for(i = [0:dimensions[0]-1]){
        for(j = [0:dimensions[1]-1]){
            translate([5+10*i,5+10*j,0])
            cylinder(h=body_height*3,d=hole_diameter,center=true);
        }
    }
    
    //hole pattern along YZ plane
    for(i = [0:dimensions[1]-1]){
        for(j = [0:dimensions[2]-1]){
            translate([0,5+10*i,5+10*j])
            rotate(90,[0,1,0])
            cylinder(h=body_width*3,d=hole_diameter,center=true);
        }
    }

    if (hole_pattern == "dense") {
        for (i = [0 : 2 * dimensions[0] - 2])
            for (j = [0 : 2 * dimensions[2] - 2]) {
                x = 5 + 5 * i;
                z = 5 + 5 * j;
                if ((i % 2 != 0 || j % 2 != 0) &&
                    solid_hole_clear_of_pockets([x, 0, z], [x, body_length, z], hole_diameter / 2, nut_pockets))
                translate([x, 0, z])
                rotate(90, [1, 0, 0])
                cylinder(h = body_length * 3, d = hole_diameter, center = true);
            }
        for (i = [0 : 2 * dimensions[0] - 2])
            for (j = [0 : 2 * dimensions[1] - 2]) {
                x = 5 + 5 * i;
                y = 5 + 5 * j;
                on_nut_pocket_column = pockets_on_x &&
                    (x == nut_pocket_x_positions[0] || x == nut_pocket_x_positions[1]);
                if ((i % 2 != 0 || j % 2 != 0) &&
                    !on_nut_pocket_column &&
                    solid_hole_clear_of_pockets([x, y, 0], [x, y, body_height], hole_diameter / 2, nut_pockets))
                translate([x, y, 0])
                cylinder(h = body_height * 3, d = hole_diameter, center = true);
            }
        for (i = [0 : 2 * dimensions[1] - 2])
            for (j = [0 : 2 * dimensions[2] - 2]) {
                y = 5 + 5 * i;
                z = 5 + 5 * j;
                if ((i % 2 != 0 || j % 2 != 0) &&
                    solid_hole_clear_of_pockets([0, y, z], [body_width, y, z], hole_diameter / 2, nut_pockets))
                translate([0, y, z])
                rotate(90, [0, 1, 0])
                cylinder(h = body_width * 3, d = hole_diameter, center = true);
            }
    }
    for (pocket = own_nut_pockets)
        translate(pocket[0])
        cube(pocket[1]);
    
}
}

