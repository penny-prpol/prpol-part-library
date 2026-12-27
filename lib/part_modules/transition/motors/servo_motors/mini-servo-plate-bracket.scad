// Flat grid plate for mounting a mini servo, with its axle at a chosen grid position.
module mini_servo_plate_bracket(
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
    chamfer_depth = global_default_chamfer_depth,
    echo_parameters = true
){
    if (echo_parameters) {
        echo(str("mini_servo_plate_bracket(grid_columns=", grid_columns, ", grid_rows=", grid_rows, ", plate_thickness=", plate_thickness, ", screw_spacing=", screw_spacing, ", axle_position=", axle_position, ", servo_box_width=", servo_box_width, ", servo_box_length=", servo_box_length, ", mount_hole_diameter=", mount_hole_diameter, ", grid_hole_diameter=", grid_hole_diameter, ", axle_grid_column=", axle_grid_column, ", axle_grid_row=", axle_grid_row, ", chamfer_depth=", chamfer_depth, ")"));
    }
    $fn = 15;

    difference(){
        global_chamfer_cube(
            dimensions = [grid_columns * 10, grid_rows * 10, plate_thickness],
            chamfer_depth = chamfer_depth
        );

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
            axle_grid_row = axle_grid_row,
            cut_height = 2 * plate_thickness + 2
        );
    }
}
