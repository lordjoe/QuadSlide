// new_holder.scad
// Cylindrical tool holders for fork, brush, knife, push-rod, and pod tools.
// Each holder is a rounded body with a slide_attach() neck on the side
// and tool-specific through-holes / screws to grip the implement.
//
// PRINTABLE FINALS (bottom of file):
//   brush_holder()  — large cylindrical bore for a brush handle
//   fork_holder()   — angled slot for fork tines (degrees=0)
//   push_holder()   — 6mm push-rod bore (degrees=1)
//   knife_holder()  — 90-degree rotated slot for knife handle
//   pod_holder()    — same geometry as push_holder
//
// NOTE: params_quadbrace.scad was removed — it was a copy-paste artifact
//       from 1Quadbrace; all parameters needed here come from slide_holder.scad.

include <geom_helpers.scad>;
include <slide_holder.scad>;
include <roundedcube.scad>;


holder_diameter       = 25;    // outer diameter of the cylindrical holder body
holder_minimum_height = 6;     // scale_factor numerator — sets minimum tool slot height
holder_thick          = 3;     // wall thickness around holder_diameter
holder_length         = 60;    // overall Z height of the holder (printed standing up)
screwdriver_hole_d    = 6;     // pusher access hole diameter
screw_head_d          = 11;    // countersink diameter for #8 screw head
screw_head_inset      = 3;     // depth of countersink pocket
outer_diameter        = holder_diameter + 2 * holder_thick;  // outer wall diameter
rest_width            = 50;    // fork_rest1 Y width
rest_height           = 25;    // fork_rest1 Z height

// Box-shaped slot for gripping a tool handle.
// scale_factor controls slot height (scale_factor = holder_minimum_height / holder_diameter).
module rod(scale_factor) {
    translate([-holder_diameter * 0.4, 0, 0])
        cube([holder_diameter * 0.7, 0.6 * scale_factor * holder_diameter, holder_length]);
}




// Core holder body: rounded square column with slide_attach() on the side and
// a rotated rod() slot subtracted for the tool channel.
// degrees — rotation of the rod slot (0 = fork/brush, 90 = knife, 1 = push-rod mode)
// scale_factor — slot height ratio (use holder_minimum_height / holder_diameter)
module holder(degrees, scale_factor) {
    difference() {
        union() {
            // Main column body
            translate([-holder_diameter / 2, -holder_diameter / 2, 0])
                roundedcube([holder_diameter, holder_diameter, holder_length], radius = holder_diameter / 4);
            // Slide attachment neck — placed at mid-height on the +Y face, rotated flat
            translate([0, bottom_height + gap, holder_length / 2])
                rotate([-90, 90, 0])
                    slide_attach();
        }
        // degrees==1 → bore a 6mm push-rod channel through center
        if(degrees == 1) {
            translate([-holder_diameter * 0.0, 0, 0])
                cylinder(d = 6, h = 100);
        }
        // Tool slot cut at the specified rotation angle
        rotate([0, 0, degrees])
            rod(scale_factor);
    }
}




// Adds pusher access bore and front screw holes to holder().
// The large bore (screwdriver_hole_d) goes front-to-back at mid-height for assembly access.
// A smaller through-hole at the back allows a retaining pin.
module holder_with_holes2(degrees,scale_factor) {
    difference() {
           holder(degrees,scale_factor);
        
   
           
       // hole to screw in pusher 
           translate([0,outer_diameter/3,holder_length /2]) {
            rotate([90,0,0]) 
                cylinder( d = screwdriver_hole_d, h =   outer_diameter, $fn = 100);
            translate([0,-outer_diameter /3,0 ])
                rotate([90,0,0]) 
                    cylinder( d = 1.5 *screwdriver_hole_d, h =   outer_diameter /2 , $fn = 100);
           }
            
        translate([0,outer_diameter ,holder_length /2])
            rotate([90,0,0]) 
                cylinder( d = screwdriver_hole_d /2, h =   2 * outer_diameter, $fn = 100);
 }
}
        
 
// final
// piece with hols for ousher and threaded holes for screws to hold a brush
module brush_holder (  ) {
      scale([1,1,0.98]) {

    xdist = holder_length /2;
    ydist = holder_length /4;
 
    xdist = outer_diameter /2;
    ydist = holder_length * 0.2;
    difference() {
        union() {
           translate([-holder_diameter / 2,-holder_diameter / 2  ,0])
                roundedcube( [holder_diameter ,holder_diameter ,holder_length], radius = holder_diameter / 4 );
            translate([0,  bottom_height + gap,holder_length /2])
                rotate([ -90, 90,0]) {
            
                slide_attach();
            }
        }  
        translate([-holder_diameter * 0.0,0  ,0])
                cylinder(d = 17, h = 100);
 
        rotate([ 0, 0, 0]) {   // brush is round — no slot rotation needed
            // holder screw and head
            translate([0,xdist ,ydist])
                rotate([90,0,0])
                    screw("#8",  length =outer_diameter );
           translate([0,screw_head_inset + xdist ,ydist])
                rotate([90,0,0])
                      cylinder( d = screw_head_d, h =   10, $fn = 100);

          // holder screw and head
             translate([0,xdist ,  holder_length - ydist])
                rotate([90,0,0])
                     screw("#8",  length =outer_diameter );
            translate([0,screw_head_inset + xdist ,   holder_length - ydist])
                rotate([90,0,0])
                    cylinder( d = screw_head_d, h =   10, $fn = 100);
        }
     }
 }
}


// Adds two #8 screw holes with countersinks (at 20% and 80% of holder_length)
// to holder_with_holes2() for clamping the tool handle.
module holder_with_holes (degrees,scale_factor) {
    xdist = outer_diameter /2;
    ydist = holder_length * 0.2;
    difference() {
        holder_with_holes2(degrees,scale_factor);
        rotate([ 0, 0,degrees]) {
            // holder screw and head
            translate([0,xdist ,ydist])
                rotate([90,0,0]) 
                    screw("#8",  length =outer_diameter );
           translate([0,screw_head_inset + xdist ,ydist])
                rotate([90,0,0]) 
                      cylinder( d = screw_head_d, h =   10, $fn = 100);

          // holder screw and head
             translate([0,xdist ,  holder_length - ydist])
                rotate([90,0,0]) 
                     screw("#8",  length =outer_diameter );
            translate([0,screw_head_inset + xdist ,   holder_length - ydist])
                rotate([90,0,0]) 
                    cylinder( d = screw_head_d, h =   10, $fn = 100);
        }
     }
}

// piece with holes for ousher and threaded holes for screws to hold fork


// final
module fork_holder() {
    holder_with_holes(0,holder_minimum_height / holder_diameter);
}

// final
module push_holder() {
    scale([1,1,0.98])
    holder_with_holes(1,holder_minimum_height / holder_diameter);
}

// final
module knife_holder() {
    scale([1,1,0.98])
    holder_with_holes(90,holder_minimum_height / holder_diameter);
}

// final
module pod_holder() {
    scale([1,1,0.98])
    holder_with_holes(1,holder_minimum_height / holder_diameter);
}

// Mounting cradle that the holder rests on when not in use.
// Semicircular channel carved at mid-height for the holder body,
// four corner screw holes for attaching to a board.
module fork_rest1() {
     width = rest_width;
     height = rest_height;
     screw_hole = 6;
     offset = 5;
    difference() { 
     cube([holder_length,width,height]);
        
       // space for the holder
       translate([0,width / 2,height ])
            rotate([ 0,90,0]) 
                 cylinder( d = outer_diameter, h = holder_length, $fn = 100);
        
        // holes on the corner for screws
        translate([offset,offset,0 ])
            rotate([ 0,0,0]) 
                 cylinder(d = screw_hole, h = 2 * height, $fn=100); 
        translate([holder_length - offset,offset,0 ])
            rotate([ 0,0,0]) 
                 cylinder(d = screw_hole, h = 2 * height, $fn=100); 
        translate([offset,  width - offset,0 ])
            rotate([ 0,0,0]) 
                 cylinder(d = screw_hole, h = 2 * height, $fn=100); 
        translate([holder_length - offset, width - offset,0 ])
            rotate([ 0,0,0]) 
                 cylinder(d = screw_hole, h = 2 * height, $fn=100); 
        
   }
}


// Countersunk screw hole: narrow shaft (d1) → tapered transition → wide head pocket (d2).
// Oriented along -Y so it goes through a wall face.
module hole_cutout() {
    h1 = 10;   // shaft length
    h2 = 3;    // taper transition length
    h3 = 20;   // head pocket depth (oversized to ensure full clearance)
    d1 = 4;    // shaft diameter
    d2 = 9;    // head pocket diameter
    rotate([90,0,0])
    union() {
        cylinder(d= d1, h = h1, $fn=30);
        translate([0,0,h1])
            cylinder(r1=d1 / 2, r2= d2 /2, h = h2, $fn=30);
        translate([0,0,h1 + h2 ])
            cylinder(d=d2, h = h3, $fn=30);
    }
}    

module atCorners(width,depth,insetw  ) {
    insetd = insetw;
    union() {
    translate([width *  insetw ,0 ,depth *  insetd ])
        hole_cutout();
    translate([width *   insetw ,0 ,depth * (1- insetd) ] )
       hole_cutout();
    translate([width * (1- insetw),0  ,depth *   insetd  ])
       hole_cutout();
    translate([width * (1- insetw) ,0 ,depth * (1- insetd) ])
       hole_cutout();
    }
}


// final
module new_rest() {
    height = 20;
    width = 50;
    depth = 80;
    cut_factor = 0.8;
    difference() {
        roundedcube([width,depth,height]);
        translate([holder_length * 0.4,depth * 0.9,height * 0.8 ])
            rotate([ 90,0,0]) 
             scale([1.01,1.01,1.01])
                  holder(0,holder_minimum_height / holder_diameter);
        translate([ width * 0.27,-40, 0.8 * height])
            cube([cut_factor * holder_diameter,2* holder_length,  0.3 * holder_diameter]);
       translate([ width * 0.40,-40, 1.3 * height])
        rotate([0,90,0])
            cube([cut_factor * holder_diameter,2* holder_length,  0.3 * holder_diameter]);
        rotate([-90,0,0])
            atCorners(width,depth,0.15  );  
        }
}

// final
module brush_rest() {
    height = 28;
    width = 50;
    depth = 80;
    cut_factor = 0.8;
    difference() {
        roundedcube([width,depth,height]);
        translate([holder_length * 0.4,depth * 0.9,height * 0.8 ])
            rotate([ 90,0,0]) 
             scale([1.01,1.01,1.01])
                  holder(0,holder_minimum_height / holder_diameter);
        translate([ width * 0.27,-40, 0.8 * height])
            cube([cut_factor * holder_diameter,2* holder_length,  0.3 * holder_diameter]);
       translate([ width * 0.40,-40, 1.3 * height])
        rotate([0,90,0])
            cube([cut_factor * holder_diameter,2* holder_length,  0.3 * holder_diameter]);
        rotate([-90,0,0])
            atCorners(width,depth,0.15  );  
        }
}

// final
module fork_rest() {
     width = rest_width;
     height = rest_height;
     end_width = 4;
     union() {
         fork_rest1();
         // barriers for the ends
         translate([-2 * end_width,0,0 ])
             cube([end_width,width,0.6 * height ]);
         translate([-end_width,0,0 ])
             cube([end_width,width,0.4 * height ]);
        translate([rest_width + 2.5 * end_width,0,0 ])
             cube([end_width,width, 0.4 * height  ]);
          translate([rest_width + 3.5 * end_width,0,0 ])
             cube([60,width, 0.6 * height  ]);
       
         // peg to go in the screw hole
         translate([holder_length /2,width/2,0]) 
            cylinder(d = 1.3 * screwdriver_hole_d , h =  0.65 * height , $fn = 100);
   }
      
 }

 
module print_rest() {
  intersection() {
       translate([-30,-25,0]) {
      fork_rest(); 
       }
      cylinder(r=1200, h=60, center=true, $fn=128);
  }
 }
 
 
module print_holder()  {
difference() {
        new_rest();
     translate([holder_diameter / 2,holder_length * 1.2  ,4])
         rotate([90,0,0])
                roundedcube( [holder_diameter ,holder_diameter ,holder_length], radius = holder_diameter / 4 );
   

}
}


// brush_holder();
//brush_rest();
// when printed the vertical dimension is a little longer
//
//  push_holder();
 //new_rest();

//knife_holder();






























































































