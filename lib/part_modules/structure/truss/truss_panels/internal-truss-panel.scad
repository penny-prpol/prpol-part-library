// Internal Truss Panel - a panel for the interior of a truss structure.
// Provides a sheltered internal surface for mounting electronics.
// Uses the shared square panel implementation with the gaps form fixed on.
// The half-turn rotation puts the panel back in the original Z0 orientation.

module internal_truss_panel(
    do_grid_holes = true
){
    rotate(180,[1,1,0])
    _external_truss_panel(
        do_grid_holes = do_grid_holes,
        gaps = true
    );
}
