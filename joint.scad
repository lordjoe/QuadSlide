// Use specific includes to ensure modules are found
include <BOSL2/std.scad>
include <BOSL2/joiners.scad>
include <BOSL2/screws.scad>

$fn = 64;
teeth = 40; 
outer_r = 15;
inner_r = 5;  
angle=140;
joint_h = 6;  
base = 3;
anglea = 120;

// 1. THE BOTTOM HALF
module joint_bottomX() {
    oversize = 1.04;
    difference() {
        union() {
            cylinder(h=joint_h, r=outer_r);
            // Move teeth to sit on top of the base. 
            // hirth() is the confirmed module in joiners.scad
            translate([0, 0, joint_h])
                hirth(n=teeth, or=outer_r, ir=inner_r , tooth_angle = anglea);
        }
        
        // Printed M5 threads — screw drives directly into bottom
        translate([0, 0, joint_h + 0.01])
               scale([oversize,oversize,1])
           screw("M5",   l=joint_h + 4, anchor=TOP);
    }
}

// 2. THE TOP HALF — teeth up (same as bottom), flat face at bottom, screw enters from bottom
module joint_top() {
    difference() {
        union() {
            cylinder(h=joint_h, r=outer_r);
            // Teeth point UP, same orientation as joint_bottom
            translate([0, 0, joint_h])
                hirth(n=teeth, or=outer_r, ir=inner_r, tooth_angle=anglea);

            // Attached Arm
          //  translate([outer_r, -5, 0]) cube([40, 10, joint_h]);
        }

        // Clearance hole for screw shaft through full height
        cylinder(h=joint_h + 2, r=2.7, center=true);

        // Flat head countersink on the flat (bottom) face — screw enters from here
        translate([0, 0, -0.01])
            rotate([180, 0, 0])
                screw_hole("M5", head="flat", l=joint_h + 1, anchor=TOP);
     }
}

module joint_bottom() {
    r = 3.0;
    l = 90;
    difference() {
       joint_bottomX();
       translate([0.2, 0, 0.4 * l])
            rotate([180, 0, 0])
            cylinder(h = l, r2= r *0.1, r1 = r);
    }
}

// View the top half elevated
 

// --- VISUALIZATION ---
//joint_bottom();
//translate([3 * outer_r,0,0])
// joint_top();