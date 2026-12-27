// The housing opens in +Z; +Y is the top of the installed drawer.
module truss_drawer(
    depth_units = 1,
    hub_clearance = 0.1,
    drawer_clearance = 0.3,
    housing_wall_thickness = 6,
    housing_floor_thickness = 3,
    rear_access_length = 10,
    drawer_wall_thickness = 2.4,
    drawer_end_thickness = 2.4,
    drawer_count = 1,
    assembled = false,
    drawer_extension = 0,
    echo_parameters = true,
    single_drawer_compartment_layout = [1, 1],
    upper_drawer_compartment_layout = [1, 1],
    lower_drawer_compartment_layout = [1, 1],
    drawer_extensions = undef,
    drawer_fillet_radius = 12,
    single_drawer_fillets = true,
    upper_drawer_fillets = true,
    lower_drawer_fillets = true
) {
    layout_width = 1;
    layout_height = 1;
    drawers = drawer_count == 1
        ? [[0, 0, 1, 1, 1, 0]]
        : [[0, 0, 1, 1, 2, 0], [0, 0, 1, 1, 2, 1]];
    hub_width = 20;
    hub_chamfer = 5.857;
    hub_spacing = 100;
    hub_octagon_side_length = hub_width * tan(22.5);
    corner_cut = hub_octagon_side_length / sqrt(2);
    edge_inset = (hub_width - hub_chamfer + sqrt(2) * hub_clearance - corner_cut) / 2;
    housing_width = hub_spacing - 2 * edge_inset;
    housing_height = hub_spacing - 2 * edge_inset;
    housing_depth = depth_units * hub_spacing + hub_octagon_side_length;
    drawer_depth = housing_depth - housing_floor_thickness - 2 * drawer_clearance;
    extensions = is_undef(drawer_extensions)
        ? [for (box = drawers) drawer_extension]
        : drawer_extensions;
    drawer_inset = housing_wall_thickness + drawer_clearance;
    inner_inset = drawer_inset + drawer_wall_thickness;
    inner_width = hub_spacing - 2 * edge_inset - 2 * inner_inset;
    inner_corner_cut = corner_cut - (2 - sqrt(2)) * inner_inset;
    drawer_width = hub_spacing - 2 * edge_inset - 2 * drawer_inset;
    drawer_corner_cut = corner_cut - (2 - sqrt(2)) * drawer_inset;
    drawer_top = drawer_width / 2 - drawer_corner_cut;
    opening_chamfer = global_default_chamfer_depth;
    label_width = 50;
    label_height = 20;
    label_clearance = 0.2;
    label_border = 1.2;
    label_slot_depth = 1;
    label_face_overlap = 2.5;
    label_corner_chamfer = global_default_chamfer_depth;
    label_slot_width = label_width + 2 * label_clearance;
    label_frame_width = label_slot_width + 2 * label_border;
    label_frame_depth = label_slot_depth + label_border;
    label_bottom = -label_height / 2;
    label_top = label_height / 2 + label_clearance;
    label_frame_bottom = label_bottom - label_border;
    pull_diameter = 12;
    pull_grip_length = 24;
    pull_bend_radius = 10;
    pull_overlap = 0.1;
    pull_depth = pull_bend_radius + pull_diameter / 2;
    pull_half_height = pull_diameter / 2 * cos(22.5);
    pull_half_width = max(label_frame_width / 2,
                          pull_grip_length / 2 + pull_bend_radius + pull_diameter / 2);
    screw_cap_height = 3;
    screw_cap_diameter = 5.5;
    screw_cap_recess = 0.4;
    screw_counterbore_depth = screw_cap_height + screw_cap_recess;
    screw_counterbore_diameter = screw_cap_diameter + 0.5;
    counterbore_inward_overcut = 2;
    rear_pocket_width = screw_counterbore_diameter + 2;
    rear_pocket_length = 40;
    hub_depth_offset = hub_octagon_side_length / 2;
    hub_corner_radius = sqrt(2) *
        (hub_spacing / 2 - hub_width / 2 + hub_chamfer / 2) - hub_clearance;
    corner_wall_inner_radius = hub_corner_radius - housing_wall_thickness;
    counterbore_center_radius = corner_wall_inner_radius +
        (screw_counterbore_depth - counterbore_inward_overcut) / 2;

    assert(depth_units == 1 || depth_units == 2,
           "truss_drawer: depth_units must be 1 or 2.");
    assert(drawer_count == 1 || drawer_count == 2,
           "truss_drawer: drawer_count must be 1 or 2.");
    assert(is_list(extensions) && len(extensions) == drawer_count,
           "truss_drawer: drawer_extensions must have one value per drawer.");
    for (extension = extensions)
        assert(is_num(extension) && extension >= 0 && extension <= drawer_depth,
               "truss_drawer: each drawer extension must be between zero and the drawer depth.");
    assert(is_num(drawer_fillet_radius) && drawer_fillet_radius >= 0,
           "truss_drawer: drawer_fillet_radius must be zero or positive.");
    assert(is_bool(single_drawer_fillets) && is_bool(upper_drawer_fillets) &&
           is_bool(lower_drawer_fillets),
           "truss_drawer: the drawer fillet flags must be true or false.");
    for (layout = [single_drawer_compartment_layout,
                   upper_drawer_compartment_layout,
                   lower_drawer_compartment_layout])
        assert(valid_compartment_layout(layout),
               "truss_drawer: compartment layouts must contain two positive integers.");
    assert(hub_clearance >= 0 && drawer_clearance > 0 &&
           housing_wall_thickness > 0 && housing_floor_thickness > 0 &&
           drawer_wall_thickness > 0 && drawer_end_thickness > 0,
           "truss_drawer: clearances and thicknesses must be positive, except hub_clearance may be zero.");
    assert(rear_access_length > max(housing_floor_thickness,
                                    hub_depth_offset + screw_counterbore_diameter / 2) &&
           housing_wall_thickness >= screw_counterbore_depth + 2 &&
           rear_access_length < housing_depth,
           "truss_drawer: rear access pockets must reach past the rear counterbores and fit within the housing, and the wall must leave at least 2 mm behind the screw counterbores.");
    assert(edge_inset > 0 && inner_corner_cut > 0 &&
           inner_width > 2 * inner_corner_cut &&
           pull_half_width < drawer_width / 2 - drawer_corner_cut &&
           drawer_depth > 2 * drawer_end_thickness &&
           drawer_extension >= 0 && drawer_extension <= drawer_depth,
           "truss_drawer: dimensions leave insufficient space for the drawer or its extension.");

    function box_left(box) = -layout_width * hub_spacing / 2 + box[0] * hub_spacing;
    function box_right(box) = box_left(box) + box[2] * hub_spacing;
    function box_top(box) = layout_height * hub_spacing / 2 -
        box[1] * hub_spacing - box[5] * box[3] * hub_spacing / box[4];
    function box_bottom(box) = box_top(box) - box[3] * hub_spacing / box[4];
    function drawer_left(box) = max(
        box_left(box) + housing_wall_thickness / 2 + drawer_clearance,
        -housing_width / 2 + housing_wall_thickness + drawer_clearance
    );
    function drawer_right(box) = min(
        box_right(box) - housing_wall_thickness / 2 - drawer_clearance,
        housing_width / 2 - housing_wall_thickness - drawer_clearance
    );
    function drawer_bottom(box) = max(
        box_bottom(box) + housing_wall_thickness / 2 + drawer_clearance,
        -housing_height / 2 + housing_wall_thickness + drawer_clearance
    );
    function drawer_front_top(box) = min(
        box_top(box) - housing_wall_thickness / 2 - drawer_clearance,
        housing_height / 2 - housing_wall_thickness - drawer_clearance
    );
    function drawer_wall_top(box) =
        box[5] > 0 ? drawer_front_top(box) :
        box[1] > 0 || box[2] > 1 ?
            min(drawer_front_top(box),
                box_top(box) - hub_width / 2 - hub_clearance -
                    housing_wall_thickness - drawer_clearance) :
            min(drawer_front_top(box),
                box_top(box) - edge_inset - drawer_inset - drawer_corner_cut);
    function label_x(box) = (drawer_left(box) + drawer_right(box)) / 2;
    function label_y(box) =
        min((drawer_bottom(box) + drawer_front_top(box)) / 2 - label_frame_bottom,
            drawer_front_top(box) - label_top - 0.5);
    function pull_center_y(box) = drawer_bottom(box) + pull_half_height;
    function valid_compartment_layout(layout) =
        is_list(layout) && len(layout) == 2
        ? is_num(layout[0]) && is_num(layout[1])
            ? layout[0] >= 1 && layout[1] >= 1 &&
              floor(layout[0]) == layout[0] && floor(layout[1]) == layout[1]
            : false
        : false;
    function drawer_has_fillets(box) =
        drawer_count == 1 ? single_drawer_fillets :
        box[5] == 0 ? upper_drawer_fillets : lower_drawer_fillets;
    function compartment_layout(box) =
        drawer_count == 1 ? single_drawer_compartment_layout :
        box[5] == 0 ? upper_drawer_compartment_layout : lower_drawer_compartment_layout;

    for (box = drawers) {
        layout = compartment_layout(box);
        assert(drawer_right(box) - drawer_left(box) > 2 * pull_half_width &&
               label_y(box) + label_top + pull_overlap < drawer_front_top(box) &&
               label_y(box) + label_frame_bottom - label_frame_depth >
                   pull_center_y(box) + pull_half_height &&
               drawer_wall_top(box) > drawer_bottom(box) + drawer_wall_thickness,
               "truss_drawer: a drawer is too small for its walls or label pull.");
        assert(drawer_right(box) - drawer_left(box) -
                   (layout[0] + 1) * drawer_wall_thickness > 0 &&
               drawer_depth - 2 * drawer_end_thickness -
                   (layout[1] - 1) * drawer_wall_thickness > 0,
               "truss_drawer: compartment layout leaves no space between divider walls.");
    }

    if (echo_parameters) {
        echo(str("truss_drawer(depth_units=", depth_units,
                 ", hub_clearance=", hub_clearance,
                 ", drawer_clearance=", drawer_clearance,
                 ", housing_wall_thickness=", housing_wall_thickness,
                 ", housing_floor_thickness=", housing_floor_thickness,
                 ", rear_access_length=", rear_access_length,
                 ", drawer_wall_thickness=", drawer_wall_thickness,
                 ", drawer_end_thickness=", drawer_end_thickness,
                 ", assembled=", assembled,
                 ", drawer_extension=", drawer_extension,
                 ", drawer_count=", drawer_count,
                 ", echo_parameters=", echo_parameters,
                 ", single_drawer_compartment_layout=", single_drawer_compartment_layout,
                 ", upper_drawer_compartment_layout=", upper_drawer_compartment_layout,
                 ", lower_drawer_compartment_layout=", lower_drawer_compartment_layout,
                 ", drawer_extensions=", drawer_extensions,
                 ", drawer_fillet_radius=", drawer_fillet_radius,
                 ", single_drawer_fillets=", single_drawer_fillets,
                 ", upper_drawer_fillets=", upper_drawer_fillets,
                 ", lower_drawer_fillets=", lower_drawer_fillets, ")"));
        echo("  depth_units: housing depth in truss units (1 or 2).");
        echo("  hub_clearance: clearance around hubs, in mm.");
        echo("  drawer_clearance: clearance between drawers and housing, in mm.");
        echo("  housing_wall_thickness: housing side and shelf thickness, in mm.");
        echo("  housing_floor_thickness: housing back wall thickness, in mm.");
        echo("  rear_access_length: rear screw pocket depth into the housing, in mm.");
        echo("  drawer_wall_thickness: drawer side and divider thickness, in mm.");
        echo("  drawer_end_thickness: drawer front and back thickness, in mm.");
        echo("  drawer_count: one full-height drawer or two stacked drawers.");
        echo("  assembled: show drawers in the housing instead of the print layout.");
        echo("  drawer_extension: distance to pull drawers out in assembled view, in mm.");
        echo("  drawer_extensions: optional list of individual extensions, upper drawer first.");
        echo("  echo_parameters: print parameter values and descriptions.");
        echo("  single_drawer_compartment_layout: [width, depth] compartment counts for one drawer.");
        echo("  upper_drawer_compartment_layout: [width, depth] compartment counts for the upper drawer.");
        echo("  lower_drawer_compartment_layout: [width, depth] compartment counts for the lower drawer.");
        echo("  drawer_fillet_radius: fillet at the front bottom edge of each compartment, in mm; 0 for none.");
        echo("  single_drawer_fillets: whether to fillet the single drawer's compartments.");
        echo("  upper_drawer_fillets: whether to fillet the upper drawer's compartments.");
        echo("  lower_drawer_fillets: whether to fillet the lower drawer's compartments.");
    }

    module profile() {
        difference() {
            square([housing_width, housing_height], center = true);
            for (column = [0 : layout_width])
                for (row = [0 : layout_height])
                    if (column == 0 || column == layout_width ||
                        row == 0 || row == layout_height)
                        translate([
                            (column - layout_width / 2) * hub_spacing,
                            (row - layout_height / 2) * hub_spacing
                        ])
                        offset(delta = hub_clearance)
                        polygon([
                            [-hub_width / 2 + hub_chamfer, -hub_width / 2],
                            [hub_width / 2 - hub_chamfer, -hub_width / 2],
                            [hub_width / 2, -hub_width / 2 + hub_chamfer],
                            [hub_width / 2, hub_width / 2 - hub_chamfer],
                            [hub_width / 2 - hub_chamfer, hub_width / 2],
                            [-hub_width / 2 + hub_chamfer, hub_width / 2],
                            [-hub_width / 2, hub_width / 2 - hub_chamfer],
                            [-hub_width / 2, -hub_width / 2 + hub_chamfer]
                        ]);
        }
    }

    module opening(box) {
        intersection() {
            offset(delta = -housing_wall_thickness)
            profile();

            translate([box_left(box) + housing_wall_thickness / 2,
                       box_bottom(box) + housing_wall_thickness / 2])
            square([box_right(box) - box_left(box) - housing_wall_thickness,
                    box_top(box) - box_bottom(box) - housing_wall_thickness]);
        }
    }

    module drawer_profile(box) {
        offset(delta = -drawer_clearance)
        opening(box);
    }

    module housing() {
        difference() {
            linear_extrude(height = housing_depth)
            profile();

            for (box = drawers) {
                translate([0, 0, housing_floor_thickness])
                linear_extrude(
                    height = housing_depth - housing_floor_thickness + 1
                )
                opening(box);

                hull() {
                    translate([0, 0, housing_depth - opening_chamfer - 0.1])
                    linear_extrude(height = 0.1)
                    opening(box);

                    translate([0, 0, housing_depth + 0.1])
                    linear_extrude(height = 0.1)
                    offset(delta = opening_chamfer + 0.1)
                    opening(box);
                }
            }

            for (x_side = [-1, 1])
                for (y_side = [-1, 1])
                    rotate(atan2(y_side, x_side), [0, 0, 1])
                    translate([corner_wall_inner_radius - rear_pocket_length - 1,
                               -rear_pocket_width / 2, -1])
                    cube([rear_pocket_length + 1, rear_pocket_width, rear_access_length + 1]);

            for (hub_index = [0, depth_units])
                for (x_side = [-1, 1])
                    for (y_side = [-1, 1])
                        corner_screw_bore(x_side, y_side, hub_index);
        }
    }

    module corner_screw_bore(x_side, y_side, hub_index) {
        hub_center = [
            x_side * hub_spacing / 2,
            y_side * hub_spacing / 2,
            hub_index * hub_spacing + hub_depth_offset
        ];
        screw_axis = [-y_side, x_side, 0];
        counterbore_center = [
            x_side * counterbore_center_radius / sqrt(2),
            y_side * counterbore_center_radius / sqrt(2),
            hub_index * hub_spacing + hub_depth_offset
        ];

        translate(hub_center)
        rotate(90, screw_axis)
        cylinder(h = 40, d = global_default_hole_diameter,
                 center = true, $fn = 20);

        translate(counterbore_center)
        rotate(90, screw_axis)
        cylinder(h = screw_counterbore_depth + counterbore_inward_overcut + 0.2,
                 d = screw_counterbore_diameter, center = true, $fn = 32);
    }

    module drawer(box) {
        union() {
            difference() {
                linear_extrude(height = drawer_depth)
                drawer_profile(box);

                translate([box_left(box) - 1, drawer_wall_top(box), drawer_end_thickness])
                cube([box_right(box) - box_left(box) + 2, housing_height + hub_spacing,
                      drawer_depth - drawer_end_thickness + 1]);

                translate([0, 0, drawer_end_thickness])
                linear_extrude(height = drawer_depth - 2 * drawer_end_thickness)
                union() {
                    offset(delta = -drawer_wall_thickness)
                    drawer_profile(box);

                    translate([drawer_left(box) + drawer_wall_thickness,
                               min(drawer_wall_top(box) - (sqrt(2) - 1) * drawer_wall_thickness,
                                   drawer_front_top(box) - drawer_wall_thickness - 0.1)])
                    square([drawer_right(box) - drawer_left(box) - 2 * drawer_wall_thickness,
                            housing_height + hub_spacing]);
                }
            }

            drawer_dividers(box);
            drawer_fillets(box);

            translate([label_x(box), label_y(box), 0])
            label_pull(pull_center_y(box) - label_y(box));
        }
    }

    module drawer_dividers(box) {
        layout = compartment_layout(box);
        compartment_width = (drawer_right(box) - drawer_left(box) -
                             (layout[0] + 1) * drawer_wall_thickness) / layout[0];
        compartment_depth = (drawer_depth - 2 * drawer_end_thickness -
                             (layout[1] - 1) * drawer_wall_thickness) / layout[1];
        divider_overlap = 0.1;

        if (layout[0] > 1 || layout[1] > 1)
        intersection() {
            linear_extrude(height = drawer_depth)
            drawer_profile(box);

            union() {
                if (layout[0] > 1)
                    for (index = [1 : layout[0] - 1])
                        translate([drawer_left(box) + drawer_wall_thickness +
                                   index * compartment_width + (index - 1) * drawer_wall_thickness,
                                   drawer_bottom(box), drawer_end_thickness - divider_overlap])
                        cube([drawer_wall_thickness, drawer_wall_top(box) - drawer_bottom(box),
                              drawer_depth - 2 * drawer_end_thickness + 2 * divider_overlap]);

                if (layout[1] > 1)
                    for (index = [1 : layout[1] - 1])
                        translate([drawer_left(box), drawer_bottom(box),
                                   drawer_end_thickness + index * compartment_depth +
                                   (index - 1) * drawer_wall_thickness])
                        cube([drawer_right(box) - drawer_left(box),
                              drawer_wall_top(box) - drawer_bottom(box), drawer_wall_thickness]);
            }
        }
    }

    // A concave fillet in each compartment's front bottom corner lets a finger
    // slide a small object out and up.
    module drawer_fillets(box) {
        layout = compartment_layout(box);
        compartment_depth = (drawer_depth - 2 * drawer_end_thickness -
                             (layout[1] - 1) * drawer_wall_thickness) / layout[1];
        floor_y = drawer_bottom(box) + drawer_wall_thickness;
        radius = min(drawer_fillet_radius, compartment_depth,
                     drawer_wall_top(box) - floor_y);
        overlap = 0.1;

        if (radius > 0 && drawer_has_fillets(box))
        intersection() {
            linear_extrude(height = drawer_depth)
            drawer_profile(box);

            for (index = [0 : layout[1] - 1])
                translate([drawer_right(box), 0,
                           drawer_end_thickness +
                           index * (compartment_depth + drawer_wall_thickness)])
                rotate(-90, [0, 1, 0])
                linear_extrude(height = drawer_right(box) - drawer_left(box))
                translate([0, floor_y])
                difference() {
                    translate([-overlap, -overlap])
                    square([radius + overlap, radius + overlap]);

                    translate([radius, radius])
                    circle(r = radius, $fn = 48);
                }
        }
    }

    module label_pull(pull_y) {
        // The label loads from +Y; the lower ramps build up from the front face.
        module ramped_prism(x_start, width, projection) {
            translate([x_start, 0, 0])
            rotate(90, [0, 1, 0])
            linear_extrude(height = width)
            polygon([
                [-pull_overlap, label_frame_bottom - projection],
                [projection, label_frame_bottom],
                [projection, label_top],
                [-pull_overlap, label_top]
            ]);
        }

        union() {
            difference() {
                ramped_prism(-label_frame_width / 2, label_frame_width, label_frame_depth);

                translate([-label_slot_width / 2, label_bottom, -label_slot_depth])
                cube([label_slot_width, label_top - label_bottom + 1, label_slot_depth + 1]);

                translate([-label_slot_width / 2 + label_face_overlap,
                           label_bottom + label_face_overlap, -label_frame_depth - 1])
                cube([label_slot_width - 2 * label_face_overlap,
                      label_top - label_bottom - label_face_overlap + 1,
                      label_frame_depth + 2]);

                for (side = [-1, 1]) {
                    scale([side, 1, 1])
                    translate([0, 0, -label_frame_depth - 1])
                    linear_extrude(height = label_frame_depth + 2)
                    polygon([
                        [label_frame_width / 2 - label_corner_chamfer - 1, label_top + 1],
                        [label_frame_width / 2 + 1, label_top + 1],
                        [label_frame_width / 2 + 1, label_top - label_corner_chamfer - 1]
                    ]);

                    scale([side, 1, 1])
                    translate([0, 0, -label_frame_depth - 1])
                    linear_extrude(height = label_frame_depth - label_slot_depth + 1.1)
                    polygon([
                        [label_slot_width / 2 - label_face_overlap - 1,
                         label_top - label_corner_chamfer - 1],
                        [label_slot_width / 2 - label_face_overlap - 1, label_top + 1],
                        [label_slot_width / 2 - label_face_overlap + label_corner_chamfer + 1,
                         label_top + 1]
                    ]);
                }
            }

            translate([-pull_grip_length / 2 - pull_overlap,
                       pull_y, -pull_bend_radius + pull_overlap])
            rotate(90, [0, 1, 0])
            rotate(22.5, [0, 0, 1])
            cylinder(h = pull_grip_length + 2 * pull_overlap,
                     d = pull_diameter, $fn = 8);

            for (side = [-1, 1])
                scale([side, 1, 1])
                translate([pull_grip_length / 2, pull_y, pull_overlap])
                rotate(90, [1, 0, 0])
                rotate(-90, [0, 0, 1])
                rotate_extrude(angle = 90, convexity = 4, $fn = 48)
                translate([pull_bend_radius, 0])
                rotate(22.5)
                circle(d = pull_diameter, $fn = 8);
        }
    }

    housing();
    if (assembled) {
        for (index = [0 : len(drawers) - 1])
            translate([0, 0, housing_depth - drawer_clearance + extensions[index]])
            rotate(180, [0, 1, 0])
            mirror([1, 0, 0])
            drawer(drawers[index]);
    } else {
        for (index = [0 : len(drawers) - 1])
            translate([housing_width + 10,
                       drawer_depth / 2 + index * (drawer_depth + pull_depth + 10),
                       -drawer_bottom(drawers[index])])
            rotate(90, [1, 0, 0])
            translate([-label_x(drawers[index]), 0, 0])
            drawer(drawers[index]);
    }

}
