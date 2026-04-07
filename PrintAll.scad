// PrintAll.scad
// Renders any combination of QuadSlide parts arranged on the print bed.
//
// USAGE
//   • Set  print_all = true   to render every part at once.
//   • Set  print_all = false  and flip individual flags to render a subset.
//   • Increase  gap  if parts still touch after slicing.
//
// FINALS in this project:
//   From slide_holder.scad        → slide_holder(), attach_print()
//   From new_holder.scad          → brush_holder(), fork_holder(), push_holder(),
//                                    knife_holder(), pod_holder(),
//                                    fork_rest(), new_rest()
//   From wristbrace.scad          → holder_plate(), brace()
//   From toothbrush_holder.scad   → toothbrush_body(), brush_attach(),
//                                    brush_rest(), button_on()
//
// Layout: four rows
//   Row 0 — slide_holder | attach_print | holder_plate
//   Row 1 — brush_holder | fork_holder  | push_holder | knife_holder | pod_holder
//   Row 2 — brace
//   Row 3 — fork_rest | new_rest | toothbrush_body | brush_attach | brush_rest | button_on

include <common_params.scad>;

use <slide_holder.scad>;
use <new_holder.scad>;
use <wristbrace.scad>;
use <toothbrush_holder.scad>;
use <joint.scad>;

// ── Selection ─────────────────────────────────────────────────────────────────
print_all              = true;

// Row 0
print_slide_holder     = false;
print_attach           = false;
print_holder_plate     = false;

// Row 1
print_brush_holder     = false;
print_fork_holder      = false;
print_push_holder      = false;
print_knife_holder     = false;
print_pod_holder       = false;

// Row 2
print_brace            = false;

// Row 3 — rests and toothbrush parts
print_fork_rest        = false;
print_new_rest         = false;
print_toothbrush_body  = false;
print_brush_attach     = false;
print_brush_rest       = false;
print_button_on        = false;

// ── Spacing ───────────────────────────────────────────────────────────────────
gap = 5;   // mm between parts on the bed

// ── Estimated footprints (X × Y) ──────────────────────────────────────────────
// Conservative — widen if parts overlap in the slicer.

fp_slide_holder_x  = 42;   // plate_width 40 + clearance
fp_slide_holder_y  = 52;   // plate_depth 50 + clearance

fp_attach_x        = 22;   // width 19.8 + clearance (square cross-section)
fp_attach_y        = 22;

fp_holder_plate_x  = 52;   // plate_depth 50 + clearance
fp_holder_plate_y  = 42;   // plate_width 40 + clearance

fp_holder_x        = 36;   // outer_diameter 31 + slide_attach protrusion ~35
fp_holder_y        = 36;

fp_brace_x         = 125;  // sweep length 120 + end caps
fp_brace_y         = 85;   // brace_width 80 + clearance

fp_fork_rest_x     = 70;   // holder_length 60 + barriers
fp_fork_rest_y     = 55;   // rest_width 50 + clearance

fp_new_rest_x      = 55;   // width 50 + clearance
fp_new_rest_y      = 85;   // depth 80 + clearance

fp_toothbrush_x    = 35;   // cube_size ~31 + clearance
fp_toothbrush_y    = 35;

fp_brush_attach_x  = 36;   // slide_attach + joint footprint
fp_brush_attach_y  = 36;

fp_brush_rest_x    = 85;   // depth 80 + clearance
fp_brush_rest_y    = 55;   // width ~50 + clearance

fp_button_on_x     = 60;   // width ~55 + clearance
fp_button_on_y     = 80;   // depth ~75 + clearance

// ── Part wrappers ──────────────────────────────────────────────────────────────
// Each module shifts its part into the positive-XY / Z≥0 region before
// the layout translate is applied.

// Female receiver plate — originates at X=-plate_width/2, Y=0, Z=0.
module part_SlideHolder() {
    translate([fp_slide_holder_x/2, 0, 0])
        slide_holder();
}

// Male slide attachment — centered at origin in XY, Z=0 at base.
module part_Attach() {
    translate([fp_attach_x/2, fp_attach_y/2, 0])
        attach_print();
}

// Wrist-mount plate — originates at X=0, Y=0, Z=-holder_height/2.
// Translate +5 in Z to put base on bed.
module part_HolderPlate() {
    translate([0, 0, 5])
        holder_plate();
}

// Cylindrical tool holders — body centered at origin in XY, Z=0 at base.
module part_BrushHolder() {
    translate([fp_holder_x/2, fp_holder_y/2, 0])
        brush_holder();
}

module part_ForkHolder() {
    translate([fp_holder_x/2, fp_holder_y/2, 0])
        fork_holder();
}

module part_PushHolder() {
    translate([fp_holder_x/2, fp_holder_y/2, 0])
        push_holder();
}

module part_KnifeHolder() {
    translate([fp_holder_x/2, fp_holder_y/2, 0])
        knife_holder();
}

module part_PodHolder() {
    translate([fp_holder_x/2, fp_holder_y/2, 0])
        pod_holder();
}

// Wrist brace — sweep runs X=0→120, brace_width=80mm in Z (printed on side).
// Translate +40 in Z so base is on the bed.
module part_Brace() {
    translate([0, fp_brace_y/2, 40])
        brace();
}

// Fork holder rest/cradle — flat, Z=0 at base.
module part_ForkRest() {
    translate([0, 0, 0])
        fork_rest();
}

// Alternative holder rest (new design) — flat, Z=0 at base.
module part_NewRest() {
    translate([0, 0, 0])
        new_rest();
}

// Toothbrush body — tall square column, Z=0 at base.
module part_ToothbrushBody() {
    translate([fp_toothbrush_x/2, fp_toothbrush_y/2, 0])
        toothbrush_body();
}

// Slide neck + hirth joint — Z=0 at base.
module part_BrushAttach() {
    translate([fp_brush_attach_x/2, fp_brush_attach_y/2, 0])
        brush_attach();
}

// Toothbrush storage cradle — flat, Z=0 at base.
module part_BrushRest() {
    translate([0, 0, 0])
        brush_rest();
}

// Power-button presser — flat base with upward barrel.
module part_ButtonOn() {
    translate([0, 0, 0])
        button_on();
}

// ── Layout positions ───────────────────────────────────────────────────────────

// Row 0 — flat plates
y_row0          = 0;
x_slide_holder  = 0;
x_attach        = x_slide_holder + fp_slide_holder_x + gap;
x_holder_plate  = x_attach       + fp_attach_x       + gap;

// Row 1 — tool holders (tall cylindrical parts, printed standing up)
y_row1          = fp_slide_holder_y + gap;
x_brush         = 0;
x_fork          = x_brush + fp_holder_x + gap;
x_push          = x_fork  + fp_holder_x + gap;
x_knife         = x_push  + fp_holder_x + gap;
x_pod           = x_knife + fp_holder_x + gap;

// Row 2 — wrist brace (large flat sweep, laid on its side)
y_row2          = y_row1 + fp_holder_x + gap;
x_brace         = 0;

// Row 3 — rests and toothbrush parts
y_row3          = y_row2 + fp_brace_y + gap;
x_fork_rest     = 0;
x_new_rest      = x_fork_rest     + fp_fork_rest_x   + gap;
x_toothbrush    = x_new_rest      + fp_new_rest_x     + gap;
x_brush_attach  = x_toothbrush   + fp_toothbrush_x   + gap;
x_brush_rest    = x_brush_attach  + fp_brush_attach_x + gap;
x_button_on     = x_brush_rest   + fp_brush_rest_x   + gap;

// ── Conditional render ─────────────────────────────────────────────────────────
module show_if(flag) { if (print_all || flag) children(); }

// Row 0
show_if(print_slide_holder)
    translate([x_slide_holder, y_row0, 0]) part_SlideHolder();

show_if(print_attach)
    translate([x_attach, y_row0, 0]) part_Attach();

show_if(print_holder_plate)
    translate([x_holder_plate, y_row0, 0]) part_HolderPlate();

// Row 1
show_if(print_brush_holder)
    translate([x_brush, y_row1, 0]) part_BrushHolder();

show_if(print_fork_holder)
    translate([x_fork, y_row1, 0]) part_ForkHolder();

show_if(print_push_holder)
    translate([x_push, y_row1, 0]) part_PushHolder();

show_if(print_knife_holder)
    translate([x_knife, y_row1, 0]) part_KnifeHolder();

show_if(print_pod_holder)
    translate([x_pod, y_row1, 0]) part_PodHolder();

// Row 2
show_if(print_brace)
    translate([x_brace, y_row2, 0]) part_Brace();

// Row 3
show_if(print_fork_rest)
    translate([x_fork_rest, y_row3, 0]) part_ForkRest();

show_if(print_new_rest)
    translate([x_new_rest, y_row3, 0]) part_NewRest();

show_if(print_toothbrush_body)
    translate([x_toothbrush, y_row3, 0]) part_ToothbrushBody();

show_if(print_brush_attach)
    translate([x_brush_attach, y_row3, 0]) part_BrushAttach();

show_if(print_brush_rest)
    translate([x_brush_rest, y_row3, 0]) part_BrushRest();

show_if(print_button_on)
    translate([x_button_on, y_row3, 0]) part_ButtonOn();
