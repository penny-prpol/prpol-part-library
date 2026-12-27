// The light runs along Y, with its back at Z = 0 and its sides below it.
module grow_light_clip(
    light_clearance = 0,
    channel_clearance = 0,
    strut_clearance = 0.2,
    wall_thickness = 2,
    clip_length = 16,
    tube_length = 16,
    print_orientation = true,
    echo_parameters = true,
    back_gap = 8
) {
    light_width = 20.5;
    channel_offset = 3.2;
    channel_width = 1.7;
    channel_depth = 1.5;
    strut_thickness = 3;
    strut_envelope = 20 * tan(22.5);
    strut_flange_half_width = strut_envelope / 4 + strut_thickness / 4;
    strut_center_offset = (pow(strut_envelope / 2, 2) -
                           pow(strut_flange_half_width, 2)) /
                          (strut_envelope + strut_thickness);
    strut_radius = sqrt(pow(strut_thickness / 2, 2) +
                        pow(strut_envelope / 2 - strut_center_offset, 2));
    tube_inner_radius = strut_radius + strut_clearance;
    tube_outer_radius = tube_inner_radius + wall_thickness;
    tube_center_z = back_gap + wall_thickness + tube_outer_radius -
                    min(1.5, 0.75 * wall_thickness);
    jaw_inner_x = light_width / 2 + light_clearance;
    tab_tip_x = light_width / 2 - channel_depth + channel_clearance;
    tab_top = -channel_offset - channel_clearance;
    tab_bottom = -channel_offset - channel_width + channel_clearance;
    jaw_bottom = tab_bottom;
    jaw_inward_bend = 0.3;
    bend_chamfer = 0.6;
    jaw_top_at_tab = jaw_inner_x - jaw_inward_bend *
                     (back_gap - tab_top) / (back_gap - jaw_bottom);

    assert(is_num(light_clearance) && light_clearance >= 0 &&
           is_num(channel_clearance) && channel_clearance >= 0 &&
           2 * channel_clearance < channel_width && channel_clearance < channel_depth &&
           is_num(strut_clearance) && strut_clearance > 0 &&
           is_num(back_gap) && back_gap >= 0 &&
           is_num(wall_thickness) && wall_thickness >= 1 &&
           is_num(clip_length) && clip_length >= 2 * tube_outer_radius &&
           is_num(tube_length) && tube_length > 0 &&
           tube_length <= 2 * (jaw_inner_x + wall_thickness),
           "grow_light_clip: invalid clearances or dimensions; clip length must cover the tube diameter and the tube must fit on the back.");

    if (echo_parameters)
        echo(str("grow_light_clip(light_clearance=", light_clearance,
                 ", channel_clearance=", channel_clearance,
                 ", strut_clearance=", strut_clearance,
                 ", wall_thickness=", wall_thickness,
                 ", clip_length=", clip_length,
                 ", tube_length=", tube_length,
                 ", print_orientation=", print_orientation,
                 ", back_gap=", back_gap, ")"));

    module clip_geometry() {
        union() {
            difference() {
                union() {
                    translate([-jaw_inner_x - wall_thickness, -clip_length / 2, back_gap])
                    cube([2 * (jaw_inner_x + wall_thickness), clip_length, wall_thickness]);

                    for (side = [-1, 1])
                        scale([side, 1, 1]) {
                            translate([0, clip_length / 2, 0])
                            rotate(90, [1, 0, 0])
                            linear_extrude(height = clip_length) {
                                polygon([
                                    [jaw_inner_x - jaw_inward_bend, jaw_bottom],
                                    [jaw_inner_x - jaw_inward_bend + wall_thickness, jaw_bottom],
                                    [jaw_inner_x + wall_thickness, back_gap + 0.1],
                                    [jaw_inner_x, back_gap + 0.1]
                                ]);
                                polygon([
                                    [jaw_inner_x - jaw_inward_bend + 0.1, jaw_bottom],
                                    [tab_tip_x, (tab_bottom + tab_top) / 2],
                                    [tab_tip_x, tab_top],
                                    [jaw_top_at_tab + 0.1, tab_top]
                                ]);
                            }
                        }
                }

                for (side = [-1, 1])
                    scale([side, 1, 1])
                    translate([0, clip_length / 2 + 1, 0])
                    rotate(90, [1, 0, 0])
                    linear_extrude(height = clip_length + 2)
                    polygon([
                        [jaw_inner_x + wall_thickness - bend_chamfer - 1,
                         back_gap + wall_thickness + 1],
                        [jaw_inner_x + wall_thickness + 1, back_gap + wall_thickness + 1],
                        [jaw_inner_x + wall_thickness + 1,
                         back_gap + wall_thickness - bend_chamfer - 1]
                    ]);
            }

            translate([-tube_length / 2, 0, tube_center_z])
            rotate(90, [0, 1, 0])
            difference() {
                cylinder(h = tube_length, r = tube_outer_radius, $fn = 64);
                translate([0, 0, -1])
                cylinder(h = tube_length + 2, r = tube_inner_radius, $fn = 64);
            }
        }
    }

    if (print_orientation)
        translate([0, 0, clip_length / 2])
        rotate(-90, [1, 0, 0])
        clip_geometry();
    else
        clip_geometry();
}
