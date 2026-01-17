use <modules.scad>
$fn = 64;

tol = 0.4;

band_width = 20;
band_thickness = 1;

slide_thickness = 1;
slide_width = 6;
snap_thickness = 1.5;
snap_chamfer=0.75;

mount_thickness = 1;
roller_diameter = 6;
roller_thickness = 2;

module band_mount(){
    
    difference(){
        translate([0,-(band_thickness)/2,0]) linear_extrude(slide_width) square([band_width+slide_thickness*2+tol,band_thickness+slide_thickness+tol], center=true);
        linear_extrude(slide_width+tol) square([band_width+tol,band_thickness+tol], center = true);        
    }   
}

module roller_mount() {
    
    snap_width = roller_diameter-roller_thickness/2-tol*2;
    
    snap_x = (band_width+slide_thickness*2+tol-mount_thickness*2)/2;
    snap_y = 0;
    //snap_z = slide_width/2-(snap_width)/6;
    snap_z = slide_width/2;

    difference(){
        union(){
            translate([0,-(slide_width)/4,0]) linear_extrude(slide_width) square([band_width+slide_thickness*2+tol,slide_width/2], center=true);
            translate([0,0,slide_width/2]) rotate([0,90,0]) cylinder(h=band_width+slide_thickness*2+tol, d=slide_width, center=true);
        }
        
        translate([0,mount_thickness,0]) linear_extrude(slide_width) square([band_width+slide_thickness*2+tol-mount_thickness*2,slide_width], center=true);
        
        // Roller cutout
        translate([0,snap_y,snap_z]) rotate([0,90,0]) cylinder(h=band_width+slide_thickness*2+tol-mount_thickness*2, d=roller_diameter+tol, center=true);
    }
        
    // Roller snap L
    translate([snap_x,snap_y,snap_z]) rotate([0,90,0]) chamfered_cylinder(snap_width, snap_thickness, snap_chamfer); 
    
    // Roller snap R
    translate([-snap_x,snap_y,snap_z]) rotate([0,90,0]) chamfered_cylinder(snap_width, snap_thickness, snap_chamfer); 
}


module roller() {
     
    difference(){
        chamfered_cylinder(roller_diameter,band_width-mount_thickness/2, snap_chamfer);
        //cylinder(h=band_width-mount_thickness/2, d=roller_diameter, center=true);
        cylinder(h=band_width+tol, d=roller_diameter-roller_thickness+tol, center=true);
        
        translate([0,0,0]) for(i=[1:1:6]){
          rotate([0,0,i*60]){
            translate( [roller_diameter/2-roller_thickness/4,0,0])
              rotate([90,0,90])
                centered_diamonds(i);
                //linear_extrude(1)
                  //text(str(i),valign="center",halign="center", size=roller_diameter/2);
            }
          }         
        

    }
}

module centered_diamonds(max) {
    sq_size = roller_diameter/2;
    spacing = sq_size;
    
    translate([0,(spacing*(max-1))/2,0]) grid_layout(spacing, 1, max) {
        linear_extrude(1) rotate([0,0,45]) square(center=true,sq_size/2);
    }
    
    /*
    for (i=[1:1:max]){
        linear_extrude(1) rotate([0,0,45]) square(center=true,sq_size/2);
    }*/
    
}

module assembly() {
    union(){
        roller_mount();
        translate([0,-(band_thickness+tol)/2-(slide_width)/2,0]) band_mount();
        
    }
}

//assembly();
roller();
//translate([0,mount_thickness/2,slide_width/2]) rotate([0,90,0]) roller();
