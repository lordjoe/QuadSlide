include <common_params.scad>;
include <geom_helpers.scad>;
include <roundedcube.scad>;
include <new_holder.scad>;
include <joint.scad>;
// toothbrush_holder.scad

brush_diameter = 27;
sides = 25;
cube_size = brush_diameter + 4;


// final — renamed toothbrush_body() to avoid conflict with new_holder.scad::brush_holder()
// Rounded-square body for an electric toothbrush; bore matches brush_diameter.
// Companion pieces: brush_attach() (slide neck), brush_rest() (cradle), button_on() (cap).
module toothbrush_body() {
        scale([1,1,0.98]) {
     width = 15;
     inner_diameter = brush_diameter + 2; 
    xdist = holder_length /2;
    ydist = holder_length /4;
 
    xdist = brush_diameter /2;
    ydist = holder_length * 0.2;
    cube_size = brush_diameter + 4;
    difference() {
        union() {
           translate([-cube_size / 2,-cube_size / 2  ,0])
                roundedcube( [cube_size ,cube_size ,holder_length], radius = holder_diameter / 4 );
            translate([0, 3 + bottom_height + gap,0.52 * holder_length ])
                rotate([ -90, 90,0]) {
            
                joint_top();
            }
 
       }  
          translate([-cube_size * 0.0 ,-cube_size * 1.500,cube_size])
                  rotate([ -90, 90,0]) 
             cylinder(d = 10, h = 2 * cube_size);
       
       translate([-cube_size * 0.0,0  ,0])
                cylinder(d = brush_diameter, h = 100);
   translate([0,0,width / 2])
         cube([14,inner_diameter ,width],center = true);                 

        rotate([ 0, 0,90]) {
            // holder screw and head
            translate([5,xdist ,ydist])
                rotate([90,0,0]) 
                    screw("#8",  length =cube_size );
//           translate([0,screw_head_inset + xdist ,ydist])
//                rotate([90,0,0]) 
//                      cylinder( d = screw_head_d, h =   10, $fn = sides);

          // holder screw and head
             translate([5,xdist ,  holder_length - ydist])
                rotate([90,0,0]) 
                     screw("#8",  length =cube_size );
 //           translate([0,screw_head_inset + xdist ,   holder_length - ydist])
 //               rotate([90,0,0]) 
//                    cylinder( d = screw_head_d, h =   10, $fn = sides);
        }
     }
 }
}


// final — male slide neck + hirth joint bottom; glues to the back of toothbrush_body().
module brush_attach() {
    scale([1,1,0.98])
    union() {
        rotate([180,0,0])
         slide_attach(height = 2);
        joint_bottomX();
    }
}



// final — storage cradle that the toothbrush_body() rests in when not mounted on the slide.
module brush_rest() {
    height = 20;
    width = cube_size +  28;
    depth = holder_length + 20;
    cut_factor = 0.8;
     difference() {
         roundedcube( [width ,depth ,height] );
        translate([holder_length * 0.24,depth * 0.9,height * 0.2 ])
            rotate([ 90,0,0]) 
             scale([1.01,1.01,1.01])
                roundedcube( [cube_size ,cube_size ,holder_length], radius = holder_diameter / 4 );
         
          translate([holder_length * 0.5,depth * 1.2,height * 0.9 ])
            rotate([ 90,0,0]) 
                cylinder(h = 50,  d = brush_diameter);
           rotate([-90,0,0])
            atCorners(width,depth,0.15  );  
        }
}

// 
// Structure to turn on 
// brush
module button_onX() {
    push_inlet = 4;
    thickness = 3;
    inner_diameter = brush_diameter + 2; //26;
    cone_length = 25;
    cone_end = 20;
    barrel_length = 28;
    
    union() {
        difference() {
            // outer surface
            union() {
                cylinder(h = barrel_length, d= inner_diameter + 2 * thickness, $fn =sides);
                translate([0,0,cone_length * 1.1])
                   cylinder(h = cone_length, r2 = thickness + cone_end /2,
                              r1= thickness + inner_diameter * 0.5 , $fn =sides);
            }

            // inner surface
            union() {
                cylinder(h = barrel_length, d= inner_diameter, $fn =sides);
                translate([0,0,cone_length * 1.1])
                   cylinder(h = cone_length, r2 = cone_end /2, r1=inner_diameter * 0.5 , $fn =sides);
           translate([inner_diameter * 0.5,0,40])
                cube([30,14,80], center = true);
             
               
            }
        }
        // peg to push
        translate([0,-inner_diameter * 0.4,2])
            rotate([90,0,0])
                cylinder(h = inner_diameter * 0.19, d= push_inlet, $fn =sides);
    }
    
}

// final — base tray with an upward-projecting barrel that presses the toothbrush power button.
module button_on() {
    height = 20;
    width = cube_size +  20;
    depth = holder_length + 20;
    cut_factor = 0.8;
     difference() {
         union() {
             roundedcube( [width ,depth ,height] );
             translate([width * 0.5 ,depth * 0.8,height* 1.75])
              rotate([90,-90,0])
                    button_onX();
         }



           rotate([-90,0,0])
            atCorners(width,depth,0.15  );  
        }
}

//brush_attach();
//button_on();
//toothbrush_body();
