// External Truss Panel - the user-facing external truss panel.
// Assembles a base panel (abstract_external_truss_panel, face Z1, normalized
// down by 100 in Z) with per-edge treatments and the grid hole pattern.
//
// edge_types - list of strings, one per edge, ordered [x0, x1, y0, y1].
//              Each entry is "plain", "concave", or "convex".
//              "plain":   nothing done to that edge.
//              "convex":  a convex edge strip is unioned onto it.
//              "concave": the edge is trimmed at 45 degrees so it can meet
//                         another concave edge cleanly. A concave edge also
//                         always omits its row of grid holes.
//
// do_grid_holes - whether the 10 mm grid of holes is cut at all.
// hyp_cutout_edges - which edges get diagonal strut access slots at their
//                    two corner hubs, ordered [x0, x1, y0, y1].
// echo_parameters - echo the module parameters to the console.

module external_truss_panel(
    edge_types = ["plain", "plain", "plain", "plain"],
    do_grid_holes = false,
    do_nut_bosses = false,
    hyp_cutout_edges = [false, false, false, false],
    do_companion_flat = false,
    echo_parameters = true
){
    _external_truss_panel(
        edge_types = edge_types,
        do_grid_holes = do_grid_holes,
        do_nut_bosses = do_nut_bosses,
        hyp_cutout_edges = hyp_cutout_edges,
        do_companion_flat = do_companion_flat,
        echo_parameters = echo_parameters,
        gaps = false
    );
}

// Shared implementation for the external and internal panel variants.
module _external_truss_panel(
    edge_types = ["plain", "plain", "plain", "plain"],
    do_grid_holes = false,
    do_nut_bosses = false,
    hyp_cutout_edges = [false, false, false, false],
    do_companion_flat = false,
    gaps = false,
    echo_parameters = true
){
    //hub dimensions defer to the defaults of abstract_external_truss_panel()
    hub_width = 20;
    hub_spacing = 100;

    hub_octagon_side_length = hub_width * tan(22.5);
    
    panel_width = hub_spacing - hub_octagon_side_length;

    hub_octagon_triangle_leg = hub_octagon_side_length / sqrt(2);

    if (echo_parameters) {
        echo(str("external_truss_panel(edge_types=", edge_types, ", do_grid_holes=", do_grid_holes, ", do_nut_bosses=", do_nut_bosses, ", hyp_cutout_edges=", hyp_cutout_edges, ", do_companion_flat=", do_companion_flat, ")"));
        echo("  edge_types entries: \"plain\", \"concave\", or \"convex\", ordered [x0, x1, y0, y1]");
        echo("  optional attachment features (pick one): do_grid_holes=true for a 10 mm hole grid,");
        echo("  or do_nut_bosses=true for five bosses with captive nuts that mount things to the");
        echo("  inside face while keeping the outer face smooth.");
        echo("  do_companion_flat=true emits an 8x8 flat, the largest flat that can be mounted to this panel");
        echo("  in its nut bosses form.");
    }

    //nut boss positions and other nut boss settings
    nut_boss_positions = [
        [50,20,0],
        [20,50,0],
        [50,50,0],
        [50,80,0],
        [80,50,0]
    ];

    nut_boss_height = 20 - hub_octagon_triangle_leg;
    nut_boss_diameter = 10;

    //internal parameters for base panel and edge treatments
    thickness = 4;
    chamfer_depth = global_default_chamfer_depth;

    //boss "pretty" details: a chamfer on the cylinder rims and a straight
    //(conical) fillet around the base where the boss meets the panel. the boss
    //is embedded `thickness` deep in the panel, so its root sits `thickness`
    //below the boss top.
    nut_boss_chamfer_depth = global_default_chamfer_depth;
    nut_boss_fillet_height = 1;
    nut_boss_fillet_base_diameter = nut_boss_diameter + 2 * nut_boss_fillet_height;
    nut_boss_root_z = -hub_octagon_side_length / 2 + nut_boss_height - thickness;

    

    //hole grid parameters. hole centers sit on the 10 mm grid aligned to the
    //world origin. The 0 and hub_spacing positions would cut half-holes into
    //the panel edges, so they are skipped.
    grid_hole_spacing = 10;
    grid_hole_start = grid_hole_spacing;
    grid_hole_count = hub_spacing / grid_hole_spacing - 1;
    grid_hole_margin = global_default_hole_diameter / 2 + 1;

    //bracket exclusion zone bounds, measured from each corner toward the
    //panel center. mirrors the hard defaults in abstract_external_truss_panel().
    bracket_plate_thickness = 10;
    bracket_buttress_width = hub_width * tan(22.5) + 8;
    bracket_zone_start = hub_width / 2 - grid_hole_margin;
    bracket_zone_end = hub_width / 2 + bracket_plate_thickness + grid_hole_margin;
    bracket_zone_half_width = bracket_buttress_width / 2 + grid_hole_margin;

    //true if a grid hole at (hx, hy) would overlap a corner connection bracket
    function in_bracket_zone(hx, hy) =
        let(
            s = sqrt(2),
            d0 = (hx + hy) / s,
            t0 = (hy - hx) / s,
            d1 = (hub_spacing - hx + hy) / s,
            t1 = (hx + hy - hub_spacing) / s,
            d2 = (2 * hub_spacing - hx - hy) / s,
            t2 = (hx - hy) / s,
            d3 = (hx + hub_spacing - hy) / s,
            t3 = (hub_spacing - hx - hy) / s
        )
        (d0 > bracket_zone_start && d0 < bracket_zone_end && abs(t0) < bracket_zone_half_width) ||
        (d1 > bracket_zone_start && d1 < bracket_zone_end && abs(t1) < bracket_zone_half_width) ||
        (d2 > bracket_zone_start && d2 < bracket_zone_end && abs(t2) < bracket_zone_half_width) ||
        (d3 > bracket_zone_start && d3 < bracket_zone_end && abs(t3) < bracket_zone_half_width);

    //concave edges always drop their edge row of holes
    concave_edges = [
        for (i = [0 : 3])
        (edge_types[i] == "concave")
    ];

    //convex edge strip codes for the four edges of the top face, ordered
    //[x0, x1, y0, y1].
    convex_edge_codes = ["001011", "101111", "001101", "011111"];

    //hyp strut access slot dimensions
    hyp_cutout_diameter = 6;
    hyp_cutout_length = 10;
    hyp_cutout_height = 60;

    //a single diagonal strut access slot, extending in the -x direction
    //from a corner on the x0 edge
    module hyp_slot_x0(){
        hull(){
            rotate(45,[0,1,0])
            cylinder(d = hyp_cutout_diameter, h = hyp_cutout_height, $fn = 24);

            translate([-hyp_cutout_length,0,0])
            rotate(45,[0,1,0])
            cylinder(d = hyp_cutout_diameter, h = hyp_cutout_height, $fn = 24);
        }
    }

    //a single diagonal strut access slot, extending in the -y direction
    //from a corner on the y0 edge
    module hyp_slot_y0(){
        hull(){
            rotate(45,[-1,0,0])
            cylinder(d = hyp_cutout_diameter, h = hyp_cutout_height, $fn = 24);

            translate([0,-hyp_cutout_length,0])
            rotate(45,[-1,0,0])
            cylinder(d = hyp_cutout_diameter, h = hyp_cutout_height, $fn = 24);
        }
    }
    if(do_companion_flat == true){
        flat([8,8]);
    }
    rotate(180,[0,-1,0]) //rotate to printing orientation
    difference(){
        union(){
            //the base panel
            translate([0,0,-100])
            abstract_external_truss_panel(
                face = "Z1",
                gaps = gaps,
                thickness = thickness,
                chamfer_depth = chamfer_depth
            );

            //optional nut bosses
            if(do_nut_bosses == true){
                for(i = [0:4]){
                    
                    translate(nut_boss_positions[i])
                    difference(){
                        union(){
                            //the boss body, chamfered at both rims
                            translate([0,0,-hub_octagon_side_length / 2])
                            global_chamfer_cylinder(
                                h = nut_boss_height,
                                d = nut_boss_diameter,
                                chamfer_depth = nut_boss_chamfer_depth,
                                $fn = 30
                            );

                            //straight fillet around the base of the boss: a
                            //conical frustum blending the panel into the boss
                            translate([0,0,nut_boss_root_z - nut_boss_fillet_height])
                            cylinder(
                                d1 = nut_boss_diameter,
                                d2 = nut_boss_fillet_base_diameter,
                                h = nut_boss_fillet_height,
                                $fn = 30
                            );
                        }

                        cylinder(h=nut_boss_height * 4,d=global_default_hole_diameter,$fn=30,center=true);
                        cylinder(
                            h=global_default_captive_nut_pocket_height,
                            d=global_default_captive_nut_pocket_diameter,
                            $fn=6,
                            center=false
                        );
                    }
                }
            }
            //convex edge strips
            for(i = [0 : 3]){
                if(edge_types[i] == "convex"){
                    translate([0,0,-100])
                    _truss_panel_convex_edge(
                        edge = convex_edge_codes[i],
                        thickness = thickness,
                        chamfer_depth = chamfer_depth
                    );
                }
            }
        }

        //concave edge trims (45 degree bevel wedges)
        if(edge_types[0] == "concave"){
            rotate(45,[0,1,0])
            translate([-200,-200,-200])
            cube([200,400,400]);
        }
        if(edge_types[1] == "concave"){
            translate([100,0,0])
            mirror([1,0,0])
            rotate(45,[0,1,0])
            translate([-200,-200,-200])
            cube([200,400,400]);
        }
        if(edge_types[2] == "concave"){
            rotate(90,[0,0,1])
            rotate(45,[0,1,0])
            translate([-200,-200,-200])
            cube([200,400,400]);
        }
        if(edge_types[3] == "concave"){
            translate([0,100,0])
            mirror([0,1,0])
            rotate(90,[0,0,1])
            rotate(45,[0,1,0])
            translate([-200,-200,-200])
            cube([200,400,400]);
        }

        //diagonal strut access slots at the corner hubs of each selected
        //edge, grouped per edge as visually verified:
        //x0 edge: slots E (origin) and G (0,100)
        //x1 edge: slots F (100,0) and H (100,100)
        //y0 edge: slots A (origin) and C (100,0)
        //y1 edge: slots B (0,100) and D (100,100)
        if(hyp_cutout_edges[0] == true){
            translate([0,0,0])
            hyp_slot_y0();

            translate([0,hub_spacing,0])
            rotate(180,[0,0,1])
            hyp_slot_y0();
        }
        if(hyp_cutout_edges[1] == true){
            translate([hub_spacing,0,0])
            hyp_slot_y0();

            translate([hub_spacing,hub_spacing,0])
            rotate(180,[0,0,1])
            hyp_slot_y0();
        }
        if(hyp_cutout_edges[2] == true){
            translate([0,0,0])
            hyp_slot_x0();

            translate([hub_spacing,0,0])
            rotate(180,[0,0,1])
            hyp_slot_x0();
        }
        if(hyp_cutout_edges[3] == true){
            translate([0,hub_spacing,0])
            hyp_slot_x0();

            translate([hub_spacing,hub_spacing,0])
            rotate(180,[0,0,1])
            hyp_slot_x0();
        }

        //grid holes through the panel body, skipping the corner bracket
        //zones and the edge rows of concave edges
        if(do_grid_holes == true){
            for(i = [0 : grid_hole_count - 1]){
                for(j = [0 : grid_hole_count - 1]){
                    hx = grid_hole_start + i * grid_hole_spacing;
                    hy = grid_hole_start + j * grid_hole_spacing;

                    //is this hole on the edge row of a concave edge?
                    on_x0_row = (i == 0) && (concave_edges[0] == true);
                    on_x1_row = (i == grid_hole_count - 1) && (concave_edges[1] == true);
                    on_y0_row = (j == 0) && (concave_edges[2] == true);
                    on_y1_row = (j == grid_hole_count - 1) && (concave_edges[3] == true);

                    if(in_bracket_zone(hx, hy) == false &&
                       on_x0_row == false && on_x1_row == false &&
                       on_y0_row == false && on_y1_row == false){
                        translate([hx, hy, 8])
                        cylinder(h = 50, d = global_default_hole_diameter, center = true, $fn = 20);
                    }
                }
            }
        }
    }
}
