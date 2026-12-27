function solid_rotate_point(point, angle) = [
    point[0] * cos(angle) - point[1] * sin(angle),
    point[0] * sin(angle) + point[1] * cos(angle),
    point[2]
];

function solid_segment_intersects_box(start, end, lower, upper, axis = 0, t_min = 0, t_max = 1) =
    axis == 3 ? true :
    let(delta = end[axis] - start[axis])
    abs(delta) < 0.000001 ?
        start[axis] >= lower[axis] && start[axis] <= upper[axis] &&
        solid_segment_intersects_box(start, end, lower, upper, axis + 1, t_min, t_max) :
    let(
        first = (lower[axis] - start[axis]) / delta,
        second = (upper[axis] - start[axis]) / delta,
        next_min = max(t_min, min(first, second)),
        next_max = min(t_max, max(first, second))
    )
    next_min <= next_max &&
        solid_segment_intersects_box(start, end, lower, upper, axis + 1, next_min, next_max);

// Each pocket is [local minimum, size, rotation about Z].
// Expanding its box by the hole radius conservatively protects its edges.
function solid_hole_clear_of_pockets(start, end, radius, pockets) =
    len([
        for (pocket = pockets)
        let(
            local_start = solid_rotate_point(start, -pocket[2]),
            local_end = solid_rotate_point(end, -pocket[2]),
            lower = [for (axis = [0 : 2]) pocket[0][axis] - radius],
            upper = [for (axis = [0 : 2]) pocket[0][axis] + pocket[1][axis] + radius]
        )
        if (solid_segment_intersects_box(local_start, local_end, lower, upper)) 1
    ]) == 0;
