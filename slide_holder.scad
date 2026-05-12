
include <common_params.scad>;
include <geom_helpers.scad>;
include <roundedcube.scad>;
// slide_holder.scad
// Parametric slide-and-lock attachment system.
//
// Two printable parts:
//   slide_attach()  — the male piece; glues/screws to a tool holder.
//                     Neck+lip profile slides into the receiver from the open
//                     end of the slot, then locks in the cross-pocket at the far end.
//   slide_holder()  — the female receiver plate; mounts to a surface.
//                     Contains a T-slot (wide lower cavity + narrow upper passage)
//                     running in Y, a 90-degree cross-pocket at the stop end, and
//                     an angled approach ramp at the entry end.
//
// Assembly: insert slide_attach into slide_holder from the -Y end, push to +Y stop,
//           then twist 90 degrees to lock into the cross-pocket.
// Magnet in both parts provides tactile detent at the locked position.

// ── Cross-section geometry ────────────────────────────────────────────────────
// The slot has three zones stacked in Z (bottom = groove floor):
//   1. Lower cavity  : full width,   height = lip_h      — flange rides here
//   2. Neck passage  : width-2*indent, height = gap      — constriction keeps flange captured
//   3. Surface       : solid plate top
width  = 19.8 ;       // overall width of the slide_attach flange and slot
depth  = width;       // depth equals width (square cross-section)
gap    = 2.8;         // neck zone height — also the travel clearance
indent = 2;           // how much narrower the neck is vs the flange, per side
bottom_height = 6;    // height of the base body below the neck on slide_attach
lip_height = 3.5;       // flange thickness on slide_attach = lower cavity height in slot

magnet_diameter = 8;   // 8mm dia × 2.8mm N52 disc magnet
magnet_height = 2.8;
magnet_separation= 4;  // center-to-center offset from slot axis (single magnet, centered)

// ── Receiver plate (slide_holder) dimensions ─────────────────────────────────
plate_width  = 40;     // X extent of the receiver plate
plate_depth  = 50;     // Y extent of the receiver plate
plate_thick  = 10;     // Z thickness of the receiver plate
stop_wall    = 7;      // solid material remaining at the +Y end beyond the slot stop
margin = 0.9;          // extra clearance added to cavity cuts (avoids zero-thickness walls)

y_stop     = plate_depth - stop_wall;   // Y where slot ends
slot_depth = lip_height + gap;      // total depth from plate top surface
lip_h      = lip_height;                       // lip height at top surface
z_bot      = plate_thick - slot_depth;  // flat floor of slot


// Single magnet pocket — used as a cutout (difference) for the magnet recess.
module magnet() {
    cylinder(d = magnet_diameter, h = magnet_height, $fn = 100);
}

// Four magnets at ±magnet_separation offsets — 2×2 quad arrangement (unused in current design).
module magnets4() {
    union() {
    translate([-magnet_separation,-magnet_separation,0])
        magnet();
    translate([-magnet_separation, magnet_separation,0])
        magnet();
    translate([ magnet_separation,-magnet_separation,0])
        magnet();
    translate([ magnet_separation, magnet_separation,0])
        magnet();
    }
}

// Single centered magnet — used in slide_holder() and slide_attach().
module magnets() {
    union() {
         magnet();
      }
}

// Tapered ramp block at the slot entry (-Y end).
// A slight 2-degree rotation on the lower half creates a chamfer so
// slide_attach guides itself into the slot without needing precise alignment.
module  approach_plate() {
    w = 2.2 * width;
    h = 50;
    translate([-w/2, 0,0])
    difference() {
         roundedcube([w, y_stop * 0.8, slot_depth]);
        rotate([2,0,0])
          translate([0,-0,-h])
              cube([h,h,h]);
    }
}

// Approach ramp with oval cut-outs on each side to create a funnel mouth.
// Subtracted from the receiver plate at the -Y entry end.
module approach() {
    diam  = 70;
    height = 30;
    x_factor = 0.28;
    x_scale = 0.42;
    fx = 0.50;
    difference() {
        approach_plate();
          translate([-diam * x_factor,diam * fx, 0 ])
            scale([x_scale,1,1])
              cylinder( d = diam,h = height, $fn = 100);
          translate([ diam * x_factor,diam * fx, 0 ])
            scale([x_scale,1,1])
              cylinder( d = diam,h = height, $fn = 100);
    }
}

// PRINTABLE PART — male slide piece that attaches to a tool holder.
// Profile (Z from bottom): base → neck (constriction) → lip (flange).
// The lip slides into the lower cavity of slide_holder(); the neck passes
// through the narrow upper passage; the base sits below the plate surface.
// Magnet is recessed into the top of the lip for snap-detent at the locked position.
module slide_attach(height = bottom_height) {
    difference() {
        union() {
            // Base (bottom body) — sits proud of mounting surface
            translate([-width/2, -depth/2, 0])
                cube([width, depth, height + 0.5]);
            // Neck — narrowed on all four sides; rides in the slot passage
            translate([-(width/2 - indent), -(depth/2 - indent), height])
                cube([width - 2*indent, depth - 2*indent, gap]);
            // Lip (top flange) — full width again; captured under slot ceiling
            translate([-width/2, -depth/2, height + gap])
                roundedcube([width, depth, lip_height]);
        }
        // Magnet pocket at top of lip (flush or very slightly recessed)
        translate([0, 0, height + gap + lip_height - magnet_height])
            magnets();
    }
}

// Step 1: plate with the wide lower cavity of the Y-direction slot.
module slide_holder1() {
    difference() {
        translate([-plate_width/2, 0, 0])
            roundedcube([plate_width, plate_depth, plate_thick]);

        // Wide lower cavity — full flange width, height = lip_h.
        // Runs from Y=0 to Y=y_stop; stopped by solid material beyond y_stop.
        translate([-width * 0.5, 0, z_bot])
            cube([width, y_stop, lip_h + margin]);
    }
}

// Step 2: add the narrow upper passage of the Y-direction slot.
// Together with step 1 this forms the complete T-slot cross-section.
module slide_holder2() {
    difference() {
        slide_holder1();
        // Neck passage — only (width - 2*indent) wide, full slot_depth tall.
        translate([-(width/2 - indent), 0, z_bot])
            cube([width - 2*indent, y_stop, slot_depth + margin]);
    }
}

// Step 3: add the wide lower cavity of the cross-pocket (X direction lock).
// The cross-pocket sits at the +Y end of the slot and is oriented 90 degrees.
module slide_holder3() {
    difference() {
        slide_holder2();
        // Wide lower cavity of the lock pocket (runs in X).
        translate([width/2, y_stop - depth - 4, z_bot])
            cube([gap, depth + 4, lip_h + margin]);
    }
}

// Step 4: add the narrow upper passage of the cross-pocket.
module slide_holder4() {
    difference() {
        slide_holder3();
        // Neck passage of the lock pocket (X direction).
        translate([width/2 - indent, y_stop - depth -1, z_bot])
            cube([gap, 2 + depth - 2*indent, slot_depth + margin]);
    }
}

// Step 5: add retaining lip at the +Y back wall of the slot so the flange
// cannot exit from the back end.
module slide_holder5 () {
    union() {
        slide_holder4();
        translate([2 -width /2 , y_stop -  lip_height, plate_thick - 0.5 * lip_height])
            cube([width, lip_height, 0.5 * lip_height]);
    }
}

// Step 6: add magnet pocket at the base of the cross-pocket (lock position).
// Magnet aligns with the one in slide_attach() when fully inserted and rotated.
module slide_holder6 () {
    difference() {
        slide_holder5();
        translate([width* 0.38 - indent, y_stop - depth/2, z_bot + 0.3 - magnet_height])
            magnets();
    }
}

// Four #6 screw holes for mounting slide_holder() to a surface.
// Positioned at fractional offsets from the plate corners.
module screw_holes(size = "#6") {
    frac = 0.15;
    frac2 = 0.1;
       screw_len = plate_thick + 5;
       translate([-0.5 * plate_width,0,0])
    union() {
        translate([frac * plate_width,frac2 * plate_depth,0])
            rotate([0,0,0]) 
                     screw(size,  length =screw_len );
       translate([frac * plate_width,(1 - frac2) * plate_depth,0])
            rotate([0,0,0]) 
                     screw(size,  length =screw_len );
       translate([(1 -frac) * plate_width,frac2 * plate_depth,0])
            rotate([0,0,0]) 
                     screw(size,  length =screw_len );
       translate([(1 -frac) * plate_width,(1 - frac2) * plate_depth,0])
            rotate([0,0,0]) 
                     screw(size,  length =screw_len );
 
    }
}



// Step 7: subtract mounting screw holes.
module slide_holder7 (size = "#6") {
    difference() {
        slide_holder6();
        screw_holes(size);
    }
}

// PRINTABLE PART — final female receiver plate. ← FINAL
// Complete T-slot receiver with approach ramp, lock pocket, magnet, and mounting holes.
// Print flat (Z up). Pair with slide_attach() on the tool holder.
module slide_holder (size = "#6") {
    difference() {
        slide_holder7(size);
        // Approach ramp — funnel at the -Y entry end to guide slide_attach in.
        translate([0, -y_stop * 0.05 , z_bot ])
            approach();
    }
}

// PRINTABLE PART — male slide attachment piece. ← FINAL
// Glue or screw to the back of a tool holder, then slide into slide_holder().
module attach_print(size = "#6") {
    slide_attach(bottom_height);
}

//slide_holder("m3");
 do_print = false;
 if(do_print)  {
     attach_print("m3");
     translate([plate_width + 5, 0, 0])
         slide_holder();
 }
 