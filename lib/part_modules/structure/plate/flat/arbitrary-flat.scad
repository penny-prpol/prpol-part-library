// ─────────────────────────────────────────────────────────────────────────────
// arbitrary flat
//
// Builds a flat plate from a text layout: an array of strings containing two
// characters. "X" places a 10 x 10 flat unit with the standard 3.2 mm hole in
// its middle, "O" leaves a blank 10 x 10 space.
//
// The array may hold any number of strings and the strings may be any length,
// but every string must be the same length (the module asserts this). Reading
// order: layout[0] is the row at y = 0, read left to right along +X.
//
// The body is a union of chamfered rectangular pieces: one per maximal
// horizontal run of "X" cells and one per maximal vertical run. Every cell is covered
// by two overlapping pieces, so no piece edge ever lands on an interior
// surface line: there are no V-grooves, and every true outer edge keeps the
// standard chamfer. Small square plugs fill the chamfer dimples where run
// pieces cross at interior grid corners with all four cells filled. All
// holes are cut once at the end, after the piece union is evaluated, so
// overlapping pieces never leave duplicate hole walls behind.
//
// The sparse pattern places holes at filled cell centers. The dense pattern
// adds holes between adjacent filled cells and at corners shared by four.


module arbitrary_flat(
    layout = [
        "XXXXX",
        "OOOXO",
        "XOOXO",
        "XXXXO",
        "XOXXX"
    ],
    plate_thickness = 2.5,
    chamfer_depth = global_default_chamfer_depth,
    hole_diameter = global_default_hole_diameter,
    hole_faces = 20,
    echo_parameters = true,
    hole_pattern = "sparse"
){
    assert(hole_pattern == "sparse" || hole_pattern == "dense",
        "arbitrary_flat: hole_pattern must be \"sparse\" or \"dense\".");
    if (echo_parameters) {
        structure_echo_hole_pattern_options();
        echo(str("arbitrary_flat(layout=[...], plate_thickness=", plate_thickness, ", chamfer_depth=", chamfer_depth, ", hole_diameter=", hole_diameter, ", hole_faces=", hole_faces, ", hole_pattern=", hole_pattern, ")"));
    }
    row_count = len(layout);
    column_count = len(layout[0]);

    row_lengths = [for (row = layout) len(row)];
    assert(max(row_lengths) == min(row_lengths),
        "\narbitrary_flat: every string in layout must be the same length.");

    for (row = layout)
        for (cell = row)
            assert(cell == "X" || cell == "O",
                "\narbitrary_flat: layout may only contain \"X\" and \"O\".");

    // Length of the horizontal run of "X" cells starting at start_column of row.
    function horizontal_run_length(row, start_column, length) =
        (start_column + length < column_count && row[start_column + length] == "X")
            ? horizontal_run_length(row, start_column, length + 1)
            : length;

    // Length of the vertical run of "X" cells starting at start_row of column_index.
    function vertical_run_length(start_row, column_index, length) =
        (start_row + length < row_count && layout[start_row + length][column_index] == "X")
            ? vertical_run_length(start_row, column_index, length + 1)
            : length;

    difference(){
        //render() collapses the piece union into one evaluated geometry so
        //the CSG normalizer never applies its (x + y) - z rewrite to the
        //grid corner holes, which would blow past its element limit on
        //large layouts
        render()
        union(){
            // Horizontal pieces: one per maximal run in each row.
            for (row_index = [0 : row_count - 1]) {
                row = layout[row_index];
                for (column_index = [0 : column_count - 1]) {
                    is_run_start = row[column_index] == "X"
                        && (column_index == 0 || row[column_index - 1] != "X");
                    if (is_run_start) {
                        translate([column_index * 10, row_index * 10, 0])
                        global_chamfer_cube(
                            dimensions = [10 * horizontal_run_length(row, column_index, 0),
                                          10, plate_thickness],
                            chamfer_depth = chamfer_depth
                        );
                    }
                }
            }

            // Vertical pieces: one per maximal run in each column. They
            // overlap the horizontal pieces, so every interior piece edge
            // is covered and no V-groove remains where pieces would
            // otherwise meet.
            for (column_index = [0 : column_count - 1]) {
                for (row_index = [0 : row_count - 1]) {
                    is_run_start = layout[row_index][column_index] == "X"
                        && (row_index == 0 || layout[row_index - 1][column_index] != "X");
                    if (is_run_start) {
                        translate([column_index * 10, row_index * 10, 0])
                        global_chamfer_cube(
                            dimensions = [10, 10 * vertical_run_length(row_index, column_index, 0),
                                          plate_thickness],
                            chamfer_depth = chamfer_depth
                        );
                    }
                }
            }

            // ── Dimple plugs ──────────────────────────────────────────────
            // Where a horizontal and a vertical run piece cross at an interior
            // grid corner with all four surrounding cells filled, their edge
            // chamfers overlap and leave a dimple shaped like half of the
            // chamfering octahedron.  A small square plug of plate height
            // restores the surface.
            plug = [2 * chamfer_depth, 2 * chamfer_depth, plate_thickness];

            if (row_count > 1 && column_count > 1)
            for (row_index = [1 : row_count - 1]) {
                for (column_index = [1 : column_count - 1]) {
                    all_four_filled =
                        layout[row_index][column_index] == "X"
                        && layout[row_index - 1][column_index] == "X"
                        && layout[row_index][column_index - 1] == "X"
                        && layout[row_index - 1][column_index - 1] == "X";
                    if (all_four_filled) {
                        translate([column_index * 10, row_index * 10, plate_thickness / 2])
                        cube(plug, center = true);
                    }
                }
            }
        }

        // Cut each hole once after the piece union is evaluated.
        for (row_index = [0 : row_count - 1]) {
            for (column_index = [0 : column_count - 1]) {
                if (layout[row_index][column_index] == "X") {
                    right_filled = column_index + 1 < column_count
                        && layout[row_index][column_index + 1] == "X";
                    next_row_filled = row_index + 1 < row_count
                        && layout[row_index + 1][column_index] == "X";
                    diagonal_filled = row_index + 1 < row_count
                        && column_index + 1 < column_count
                        && layout[row_index + 1][column_index + 1] == "X";
                    hole_offsets = concat(
                        [[5, 5]],
                        hole_pattern == "dense" && right_filled ? [[10, 5]] : [],
                        hole_pattern == "dense" && next_row_filled ? [[5, 10]] : [],
                        hole_pattern == "dense" && right_filled && next_row_filled
                            && diagonal_filled ? [[10, 10]] : []
                    );

                    for (offset = hole_offsets)
                    translate([column_index * 10 + offset[0], row_index * 10 + offset[1], 0])
                    cylinder(
                        h = plate_thickness * 3,
                        d = hole_diameter,
                        center = true,
                        $fn = hole_faces
                    );
                }
            }
        }
    }
}
