// In Revision

// ============================================================================
// HYP_STRUT / LEG_STRUT - USER-FACING MODULES
// ============================================================================
// The everyday entry points for generating struts. Canonical dimensions come
// from truss_canon(); struts are oriented for printing, with strengthening
// enabled by default.
// ============================================================================

module hyp_strut(echo_parameters = true, strengthened = true){
  if (echo_parameters) {
    echo(str("hyp_strut(strengthened=", strengthened, ")"));
  }
  translate([0, 0, 1.5])
  rotate([90, 0, 0])
  truss_canon(generate_hyp_strut=true, echo_parameters=false, strengthened=strengthened);
}

module leg_strut(echo_parameters = true, strengthened = true){
  if (echo_parameters) {
    echo(str("leg_strut(strengthened=", strengthened, ")"));
  }
  translate([0, 0, 1.5])
  rotate([90, 0, 0])
  truss_canon(generate_leg_strut=true, echo_parameters=false, strengthened=strengthened);
}

// ============================================================================
// ABSTRACT_STRUT - INTERMEDIATE MODULE
// ============================================================================
// Internal module used by truss_canon() to generate leg and hyp struts.
// Do not call directly - use truss_canon() or the wrappers above.
// Canonical dimensions come from truss_canon(); reinforcement is opt-in.
// ============================================================================

module abstract_strut(
    overall_length,
    base_radius_addendum,
    strut_body_width,
    strut_thickness,
    strut_legs_width,
    strut_toes_width,
    connection_depth,
    leg_separation,
    leg_separation_depth,
    cylinder_faces,
    strengthened = false,
    reinforcement_envelope = undef
){
    function reinforcement_taper(i, segments) = pow(sin(180 * i / segments), 2);

    module strut_end(){ //a repeated intermediate step consisting of full cylinder form of the end
       
            //bottom contact cylinder
            //cylinder(d = strut_toes_width, h = 1.5, $fn = cylinder_faces); 
            truss_clover_cam(base_radius = strut_toes_width/2,
                  base_radius_addendum = base_radius_addendum, 
                  cam_factor=0.25,
                  height=1.5,
                  point_count=60
                );
        
    }
    
    difference(){
        intersection(){
            cube([strut_body_width + 2, strut_thickness, overall_length * 2], center = true);
            union(){
                //main body cylinder. does not extend into connections.
                translate([0, 0, connection_depth + 1])
                cylinder(d = strut_body_width, h = overall_length - 2 - 2 * connection_depth, $fn = cylinder_faces);
                //legs cylinder
                cylinder(d = strut_legs_width, h = overall_length, $fn = cylinder_faces);
                //bottom T Section
                strut_end();
                //top T section 
                rotate(180,[0,1,0])translate([0,0,-overall_length])strut_end();
            }
        }
        //leg separation cuts
        cube([leg_separation, strut_thickness * 2, leg_separation_depth * 2], center = true);
        translate([0, 0, overall_length])
        cube([leg_separation, strut_thickness * 2, leg_separation_depth * 2], center = true);
    }

    if(strengthened){
        assert(reinforcement_envelope >= strut_body_width &&
               reinforcement_envelope >= strut_thickness &&
               overall_length > 2 * max(leg_separation_depth, connection_depth + 1),
               "Strut dimensions leave no room for reinforcement within the hub face.");

        cutoff = max(leg_separation_depth, connection_depth + 1);
        span = overall_length - 2 * cutoff;
        segments = 48;
        ridge_width = strut_thickness;
        ridge_base = strut_thickness / 2;
        ridge_height = reinforcement_envelope / 2 - ridge_base;
        flange_width = reinforcement_envelope / 2 + strut_thickness / 2;
        // Start inside the faceted body so the widening begins at the cutoff.
        flange_base = min(flange_width / 2, sqrt(max(0,
            pow(strut_body_width / 2 * cos(180 / cylinder_faces), 2) -
            pow(strut_thickness / 2, 2))));
        flange_growth = flange_width / 2 - flange_base;

        // The flange is printed flat; its ends vanish inside the original body.
        translate([0, strut_thickness / 2, 0])
        rotate([90, 0, 0])
        linear_extrude(height = strut_thickness)
        polygon(concat(
            [for(i = [0 : segments]) [flange_base + flange_growth * reinforcement_taper(i, segments), cutoff + span * i / segments]],
            [for(i = [segments : -1 : 0]) [-flange_base - flange_growth * reinforcement_taper(i, segments), cutoff + span * i / segments]]
        ));

        // +Y becomes upward when the strut is rotated into print orientation.
        translate([-ridge_width / 2, 0, 0])
        rotate([0, 90, 0])
        linear_extrude(height = ridge_width)
        polygon(concat(
            [[-cutoff, ridge_base], [-(overall_length - cutoff), ridge_base]],
            [for(i = [segments : -1 : 0]) [-(cutoff + span * i / segments), ridge_base + ridge_height * reinforcement_taper(i, segments)]]
        ));
    }
}

// ============================================================================
// ABSTRACT_CYLINDER_TOE_STRUT - ALTERNATE INTERMEDIATE MODULE
// ============================================================================
// Alternative strut with simpler toe geometry. Not currently used - kept for
// experiments. All parameters are required, like abstract_strut().
// ============================================================================

module abstract_cylinder_toe_strut(
    overall_length,
    strut_body_width,
    strut_thickness,
    strut_legs_width,
    strut_toes_width,
    connection_depth,
    leg_separation,
    leg_separation_depth,
    cylinder_faces
){
    module strut_end(){ //a repeated intermediate step consisting of full cylinder form of the end
       
            //bottom contact cylinder
            cylinder(d = strut_toes_width, h = 1.5, $fn = cylinder_faces); 
            
        
    }
    
    difference(){
        intersection(){
            cube([strut_body_width + 2, strut_thickness, overall_length * 2], center = true);
            union(){
                //main body cylinder. does not extend into connections.
                translate([0, 0, connection_depth + 1])
                cylinder(d = strut_body_width, h = overall_length - 2 - 2 * connection_depth, $fn = cylinder_faces);
                //legs cylinder
                cylinder(d = strut_legs_width, h = overall_length, $fn = cylinder_faces);
                //bottom T Section
                strut_end();
                //top T section 
                rotate(180,[0,1,0])translate([0,0,-overall_length])strut_end();
            }
        }
        //leg separation cuts
        cube([leg_separation, strut_thickness * 2, leg_separation_depth * 2], center = true);
        translate([0, 0, overall_length])
        cube([leg_separation, strut_thickness * 2, leg_separation_depth * 2], center = true);
    }
}

