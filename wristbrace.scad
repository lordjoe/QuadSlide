include <common_params.scad>;
include <geom_helpers.scad>;
include <slide_holder.scad>;
include <joint.scad>;
// ============================================
// wristbrace.scad
// Two printable parts:
//   holder_plate()  — flat mounting plate with countersunk strap holes.
//                     Attaches the QuadSlide assembly to a wrist splint.
//   brace()         — sine-wave swept wrist band with strap slots and a
//                     rectangular cutout so the MainBox/slide_holder plate
//                     sits flush against the arm surface.
//
// The sine wave sweep (sweep()) creates the ergonomic curve of the band.
// ============================================

$fn = 64;

brace_width = 80;
brace_height = 12;
strap_height = 3;
strap_width = 30;
angle = 6;

// ---- Parameters ----
cube_size = [6, brace_height, brace_width];   // size of swept cube
length = 120;            // total length of sweep (X direction)
amplitude = 3;          // sine wave height
wavelength = 120;         // sine wavelength
steps = 50;              // number of segments (higher = smoother)
cutout_thick = 1.06 * (main_thick + top_thick);
cutout_length = plate_y;
cutout_height = 15; 
// Sweep cube_size along a sine wave running in X.
// Each step places a cube aligned to the local tangent of the wave,
// creating a smooth continuous band via the union of overlapping segments.
module sweep() {
    union() {
        for (i = [0 : steps-1]) {
            t1 = i / steps;
            t2 = (i + 1) / steps;

            x1 = t1 * length;
            x2 = t2 * length;

            y1 = amplitude * sin(360 * x1 / wavelength);
            y2 = amplitude * sin(360 * x2 / wavelength);

            // Rotate each segment cube to align with the sine wave tangent
            angle = atan2(y2 - y1, x2 - x1);

            translate([x1, y1, 0])
                rotate([0, 0, angle])
                    cube(cube_size, center=true);
        }
    }
}



module strap_hole() {
    cube([strap_width ,strap_height, brace_width]);
}

module brace_end() {
    scale([0.5,1,1])
    rotate([0,90,90])
    cylinder(d = brace_width,  h= brace_height, $fn= 100);
}

module whole_brace1() {
    union() {
    sweep();
    translate([0,-brace_height /2,0])
       brace_end();
    translate([length,-brace_height * 0.5,0])
       brace_end();
    }
}
 
module whole_brace2 () {
   difference() {
     whole_brace1();  
    translate([8,2,-brace_width * 0.5 ])
       strap_hole();
    translate([length -  1.2 * strap_width ,-3,-brace_width * 0.5])
       strap_hole();
    }
}

module whole_brace  () {
   difference() {
     whole_brace2();  
    translate([0,brace_height,0])
       whole_brace2();
    translate([0,-brace_height,0])
       whole_brace2();
    }
}

module hole_cutout(d2 = 7,d1 = 4) {
    h1 = 10;
    h2 = 3;
    h3 = 20;
    rotate([90,0,0])
    union() {
        cylinder(d= d1, h = h1, $fn=30);
        translate([0,0,h1])
            cylinder(r1=d1 / 2, r2= d2 /2, h = h2, $fn=30);
        translate([0,0,h1 + h2 ])
            cylinder(d=d2, h = h3, $fn=30);
    }
}    

module atCorners(width,depth,insetw ,d1= 4,d2  = 7 ) {
    insetd = insetw;
    union() {
        translate([width *  insetw ,0 ,depth *  insetd ])
            hole_cutout(d2,d1);
        translate([width *   insetw ,0 ,depth * (1- insetd) ] )
           hole_cutout(d2,d1);
        translate([width * (1- insetw),0  ,depth *   insetd  ])
           hole_cutout(d2,d1);
        translate([width * (1- insetw) ,0 ,depth * (1- insetd) ])
           hole_cutout(d2,d1);
    }
}

// final
module holder_plate(d1 = 4)
{
    holder_height = 10;
    difference(){
    translate([0,0,-holder_height /2])
       roundedcube([plate_depth,plate_width,holder_height]);
     translate([0,0,-holder_height ])
        cube([plate_depth,plate_width,holder_height]);
        rotate([  -90, 0,0])
        
     translate([0,8,0])
        atCorners(plate_depth,plate_width,0.12,d1,d1);
   }        
}

// 2. THE TOP HALF — teeth up (same as bottom), flat face at bottom, screw enters from bottom
module joint_topX() {
    nteeth = 16;
    difference() {
        union() {
            cylinder(h=joint_h, r=outer_r);
            // Teeth point UP, same orientation as joint_bottom
            translate([0, 0, joint_h])
                hirth(n=nteeth, or=outer_r, ir=inner_r, tooth_angle=anglea);

            // Attached Arm
          //  translate([outer_r, -5, 0]) cube([40, 10, joint_h]);
        }

        // Clearance hole for screw shaft through full height
       // cylinder(h=joint_h + 10, r=2.7, center=true);

        // Flat head countersink on the flat (bottom) face — screw enters from here
     }
}
module holder_receiver(d1 = 2) {
    difference() {
    union() {
        holder_plate(d1);
        translate([ plate_depth /2 + + outer_r * 0, plate_width /2 + outer_r * 0,2])
               rotate([  -10, 0,0]) 
                    joint_topX();
    }
        translate([plate_depth /2 + + outer_r * 0, plate_width /2 + outer_r * 0,-1])
            rotate([180-angle, 0, 0])
                screw_hole("M5", head="flat", l=joint_h + 15, anchor=TOP);
    }

}


// 1. THE BOTTOM HALF
module joint_bottomX() {
     nteeth = 16;
   oversize = 1.12;
    difference() {
        union() {
            cylinder(h=joint_h, r=outer_r);
            // Move teeth to sit on top of the base. 
            // hirth() is the confirmed module in joiners.scad
            translate([0, 0, joint_h])
                hirth(n=nteeth, or=outer_r, ir=inner_r , tooth_angle = anglea);
        }
        
        // Printed M5 threads — screw drives directly into bottom
        translate([0, 0, joint_h + 0.01])
               scale([oversize,oversize,1])
           screw("M5",   l=joint_h + 4, anchor=TOP);
    }
}

module slide_receiver() {
    union() {
         slide_holder();
        translate([  0, plate_width /2 + outer_r * 0,2])
               rotate([ 180 - angle, 0,0]) 
                    joint_bottomX();
   }
}


module box_cutout() {
    scale([1.01,1.01,1.01])
 union() {
     translate([plate_depth/2,-plate_thick/2,plate_width /2])
     cube([plate_depth,plate_thick,plate_width], center = true);
      atCorners(plate_depth,plate_width,0.12);
 }

}

// final
module brace() {
    difference() {
         whole_brace();
      translate([0.3 * wavelength,  -plate_thick  - 0.5, -0.3*  brace_width])
        rotate([  0,-90,-188])
          box_cutout();
    }
}

 translate([0,50,plate_width /2])
rotate([  0,-90, 0])
  slide_receiver(); 

//holder_plate(d1=2.5);
holder_receiver(); 
//slide_receiver(); 
