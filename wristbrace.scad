include <common_params.scad>;
include <geom_helpers.scad>;
include <slide_holder.scad>;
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

module hole_cutout(d1 = 4) {
    h1 = 10;
    h2 = 3;
    h3 = 20;
    d2 = 7;
    rotate([90,0,0])
    union() {
        cylinder(d= d1, h = h1, $fn=30);
        translate([0,0,h1])
            cylinder(r1=d1 / 2, r2= d2 /2, h = h2, $fn=30);
        translate([0,0,h1 + h2 ])
            cylinder(d=d2, h = h3, $fn=30);
    }
}    

module atCorners(width,depth,insetw ,d1= 4 ) {
    insetd = insetw;
    union() {
    translate([width *  insetw ,0 ,depth *  insetd ])
        hole_cutout(d1);
    translate([width *   insetw ,0 ,depth * (1- insetd) ] )
       hole_cutout(d1);
    translate([width * (1- insetw),0  ,depth *   insetd  ])
       hole_cutout(d1);
    translate([width * (1- insetw) ,0 ,depth * (1- insetd) ])
       hole_cutout(d1);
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
        atCorners(plate_depth,plate_width,0.12,d1);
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

//translate([29,0,0])
//holder_plate(d1=2.5);
//brace();
 
 
