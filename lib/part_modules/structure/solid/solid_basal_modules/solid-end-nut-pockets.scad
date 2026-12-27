// Each hole is [pocket center, access axis, outside surface coordinate].
function solid_end_nut_pockets(holes, hole_axis, nut_thickness, nut_width, nut_clearance) =
    let(
        pocket_thickness = nut_thickness + nut_clearance,
        pocket_length = nut_width + nut_clearance,
        pocket_depth = 5 + nut_width / cos(30) / 2 + 1
    )
    [
        for (hole = holes)
        let(
            center = hole[0],
            access_axis = hole[1],
            surface = hole[2],
            size = [for (axis = [0 : 2])
                axis == hole_axis ? pocket_thickness :
                axis == access_axis ? pocket_depth : pocket_length],
            origin = [for (axis = [0 : 2])
                axis == access_axis ?
                    (surface < center[axis] ? surface - 1 : surface - pocket_depth + 1) :
                    center[axis] - size[axis] / 2]
        )
        [origin, size, 0]
    ];

function solid_end_pocket_positions(depth) =
    depth == 20 ? [10] : [10, depth - 10];
