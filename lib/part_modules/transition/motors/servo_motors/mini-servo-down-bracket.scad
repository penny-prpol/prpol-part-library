// Mini servo down bracket.
// It's called that because it points the servo output shaft "down"
// towards the surface it's mounted to.
// Grid plate that mounts a mini servo to the PRPOL grid (defaults to a
// 4x4 plate).

module mini_servo_down_bracket(
    grid_columns = 4,
    grid_rows = 4,
    plate_thickness = 5,
    screw_spacing = 27.5,
    axle_position = 8.25,
    servo_box_width = 12.11,
    servo_box_length = 22.53,
    mount_hole_diameter = 2.1,
    grid_hole_diameter = global_default_hole_diameter,
    axle_grid_column = 3,
    axle_grid_row = 2,
    echo_parameters = true,
    chamfer_depth = global_default_chamfer_depth
){
    if (echo_parameters) {
        echo(str("mini_servo_down_bracket(grid_columns=", grid_columns, ", grid_rows=", grid_rows, ", plate_thickness=", plate_thickness, ", screw_spacing=", screw_spacing, ", axle_position=", axle_position, ", servo_box_width=", servo_box_width, ", servo_box_length=", servo_box_length, ", mount_hole_diameter=", mount_hole_diameter, ", grid_hole_diameter=", grid_hole_diameter, ", axle_grid_column=", axle_grid_column, ", axle_grid_row=", axle_grid_row, ", chamfer_depth=", chamfer_depth, ")"));
    }
    $fn = 15;

    raised_width = 40;
    raised_start_y = 20;
    raised_length = 20;
    raised_height = 20;
    nut_ceiling_thickness = 5;

    assert(chamfer_depth > 0 &&
           2 * chamfer_depth < min(grid_columns * 10, grid_rows * 10, plate_thickness,
                                   raised_width, raised_length, raised_height),
           "chamfer_depth must be positive and less than half of each body dimension");

    difference(){
        union(){
            global_chamfer_cube(
                dimensions = [grid_columns * 10, grid_rows * 10, plate_thickness],
                chamfer_depth = chamfer_depth
            );
            translate([0, raised_start_y, 0])
            global_chamfer_cube(
                dimensions = [raised_width, raised_length, raised_height],
                chamfer_depth = chamfer_depth
            );
        }

        _mini_servo_plate_cutouts(
            grid_columns = grid_columns,
            grid_rows = grid_rows,
            screw_spacing = screw_spacing,
            axle_position = axle_position,
            servo_box_width = servo_box_width,
            servo_box_length = servo_box_length,
            mount_hole_diameter = mount_hole_diameter,
            grid_hole_diameter = grid_hole_diameter,
            axle_grid_column = axle_grid_column,
            axle_grid_row = axle_grid_row
        );

        if (plate_thickness < raised_height)
        for (i = [0:grid_columns-1]){
            for (j = [0:grid_rows-1]){
                x = 5 + i * 10;
                y = 5 + j * 10;
                if (x < raised_width && y > raised_start_y &&
                    y < raised_start_y + raised_length &&
                    _mini_servo_has_grid_hole(i, j, axle_grid_column, axle_grid_row)){
                    translate([x, y, -1])
                    cylinder(
                        d = global_default_captive_nut_pocket_diameter,
                        h = raised_height - nut_ceiling_thickness + 1,
                        $fn = 6
                    );
                }
            }
        }
    }
}

function _mini_servo_has_grid_hole(i, j, axle_grid_column, axle_grid_row) =
    !(j == axle_grid_row - 1 &&
      (i == axle_grid_column - 3 || i == axle_grid_column));

module _mini_servo_plate_cutouts(
    grid_columns, grid_rows, screw_spacing, axle_position,
    servo_box_width, servo_box_length, mount_hole_diameter,
    grid_hole_diameter, axle_grid_column, axle_grid_row, cut_height = 100
){
    axle_x_position = (axle_grid_column * 10) - 5;
    axle_y_position = (axle_grid_row * 10) - 5;

    translate([axle_x_position, axle_y_position, 0]){
        translate([axle_position, 0, 0])
        cylinder(d=mount_hole_diameter, h=cut_height, center=true);

        translate([axle_position - screw_spacing, 0, 0])
        cylinder(d=mount_hole_diameter, h=cut_height, center=true);

        translate([axle_position - screw_spacing / 2, 0, 0])
        cube([servo_box_length + 1, servo_box_width + 1, cut_height], center=true);
    }

    for (i = [0:grid_columns-1]){
        for (j = [0:grid_rows-1]){
            if (_mini_servo_has_grid_hole(i, j, axle_grid_column, axle_grid_row)){
                translate([5+i*10, 5+j*10, 0])
                cylinder(d=grid_hole_diameter, h=cut_height, center=true);
            }
        }
    }
}