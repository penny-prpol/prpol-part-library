module _truss_panel_convex_edge(
    edge,
    hub_width = 20,
    hub_spacing = 100,
    thickness = 4,
    chamfer_depth = global_default_chamfer_depth
){
    half_hub_width = hub_width / 2;
    hub_proxy_width = hub_width + 0.2;
    centering_distance = -hub_width / 2;
    hub_octagon_side_length = hub_width * tan(22.5);
    half_side_length = hub_octagon_side_length / 2;
    hub_octagon_triangle_leg = hub_octagon_side_length / sqrt(2);
    chamfering_block_height = half_side_length + chamfer_depth;
    profile_points = [
        [0, half_side_length],
        [0, half_hub_width],
        [half_side_length, half_hub_width],
        [half_hub_width, half_side_length],
        [half_hub_width, 0],
        [half_side_length, 0],
        [half_side_length, half_side_length]
    ];

    module panel_geometry() {
        render()
        difference(){
            rotate(180)
            linear_extrude(height=100)
            polygon(profile_points);

            for (z = [0, 100])
                translate([centering_distance, centering_distance, centering_distance + z])
                global_chamfer_cube(
                    dimensions = [hub_proxy_width, hub_proxy_width, hub_proxy_width],
                    chamfer_depth = hub_octagon_triangle_leg
                );

            translate([-50,-50,0])
            cube([100,100,chamfering_block_height]);

            translate([-50,-50,hub_spacing - chamfering_block_height])
            cube([100,100,chamfering_block_height]);
        }
    }

    assert(edge == "001011" || edge == "101111" ||
           edge == "001101" || edge == "011111",
           "_truss_panel_convex_edge: unsupported edge.");
    if(edge == "001011"){
        translate([0,0,hub_spacing])
        rotate(90,[0,1,0])
        rotate(-90,[1,0,0])
        rotate(-90,[0,0,1])
        panel_geometry();
    } else if(edge == "101111"){
        translate([hub_spacing,0,hub_spacing])
        rotate(180,[0,1,0])
        rotate(-90,[1,0,0])
        rotate(-90,[0,0,1])
        panel_geometry();
    } else if(edge == "001101"){
        translate([0,0,hub_spacing])
        rotate(-90,[1,0,0])
        rotate(90,[0,1,0])
        rotate(90,[0,0,1])
        panel_geometry();
    } else {
        translate([0,hub_spacing,hub_spacing])
        rotate(180,[1,0,0])
        rotate(90,[0,1,0])
        rotate(90,[0,0,1])
        panel_geometry();
    }
}
