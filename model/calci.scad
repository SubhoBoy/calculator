/* Most params shld be here */

// global
pcb_width = 118;      
pcb_height = 167.5;     
wall = 2.0;           
corner_r = 4;         

// LCD
lcd_y_pos = 53;       
lcd_w = 98;           
lcd_h = 42;           

// Keypad
keypad_x_center = 11.5;  
keypad_y_center = -27; 
btn_spacing = 15.24;   
btn_size = 6;         
btn_clearance = 0.8;   

// IC
ic_x_pos = -41;
ic_y_pos = -37;
ic_w = 18;
ic_h = 45;

// USB Hole
usb_w = 9.0;
usb_h = 3.2;

// Heights
base_depth = 15;      
lid_lcd_h = 13.1;       
lid_key_h = 2;        
slope_len = 10;        
split_y = 15;         

// Renderingg

//print_base();

// base_depth => Flush no yyyyy
translate([0,0, base_depth]) print_lid();
//translate([ic_x_pos, ic_y_pos+5, base_depth + lid_key_h + 15]) rotate([-45,0,0]) print_ic_hatch();
//translate([0, 0, base_depth + lid_key_h -3]) print_buttons_set();

$fn = 60; 

// Auxiliaries

module rounded_rect_2d(w, h, r) {
    offset(r=r) square([w-2*r, h-2*r], center=true);
}

module usb_hole() {
    r = usb_h / 2;
    hull() {
        translate([-usb_w/2 + r, 0, 0]) rotate([90,0,0]) cylinder(r=r, h=20, center=true);
        translate([usb_w/2 - r, 0, 0]) rotate([90,0,0]) cylinder(r=r, h=20, center=true);
    }
}

// Main

module print_base() {
    boss_x = pcb_width/2 - 2;
    boss_y = pcb_height/2 - 2;

    difference() {
        union() {
            // Main Shell
            difference() {
                linear_extrude(base_depth) 
                    rounded_rect_2d(pcb_width + wall*2, pcb_height + wall*2, corner_r);
                translate([0,0,wall]) 
                    linear_extrude(base_depth+1) 
                    rounded_rect_2d(pcb_width, pcb_height, corner_r-2);
            }
            // Corner Bosses 
            for(x=[-1,1]) for(y=[-1,1]) {
                translate([x*boss_x, y*boss_y, wall])
                    cylinder(r=4, h=base_depth - wall);
            }
        }
        
        // Base Screw Holes
        for(x=[-1,1]) for(y=[-1,1]) {
            translate([x*boss_x, y*boss_y, wall])
                cylinder(r=1.4, h=base_depth);
        }
        
        // Proper USB-C Cutout
        // Centered perfectly on the bottom wall, just above the floor
        translate([0, -(pcb_height/2 + wall/2), wall + 5 + 1.6])
            usb_hole();
    }
    

}

module print_lid() {
    boss_x = pcb_width/2 - 2;
    boss_y = pcb_height/2 - 2;
    hole_w = btn_size + btn_clearance;
    
    difference() {
        union() {
            // By building strictly upward from Z=0, we eliminate all math dips
            intersection() {
                linear_extrude(50)
                    rounded_rect_2d(pcb_width + wall*2, pcb_height + wall*2, corner_r);
                    
                union() {
                    // High Plateau 
                    translate([-500, split_y, 0]) 
                        cube([1000, 500, lid_lcd_h]);
                        
                    // Low Valley 
                    translate([-500, -500, 0]) 
                        cube([1000, 500 + split_y - slope_len, lid_key_h]);
                        
                    // The Ramp 
                    hull() {
                        translate([-500, split_y - 0.1, 0]) cube([1000, 0.1, lid_lcd_h]);
                        translate([-500, split_y - slope_len, 0]) cube([1000, 0.1, lid_key_h]);
                    }
                }
            }
            
            // Inner Alignment Lip 
            translate([0,0, -1.5])
                 linear_extrude(1.5) rounded_rect_2d(pcb_width-0.8, pcb_height-0.8, corner_r-2);
        }

        // --- CUTOUTS ---
        
        // LCD
        translate([0, lcd_y_pos, -5]) cube([lcd_w, lcd_h, 50], center=true);
            
        // ATmega IC Hole
        translate([ic_x_pos, ic_y_pos, -5])
            cube([ic_w, ic_h, 50], center=true);
            
        // Keypad Grid
        start_x = keypad_x_center - ((5-1) * btn_spacing) / 2;
        start_y = keypad_y_center - ((5-1) * btn_spacing) / 2;
        
        for (r = [0:4]) {
            for (c = [0:4]) {
                translate([start_x + c*btn_spacing, start_y + r*btn_spacing, -5])
                    cube([hole_w, hole_w, 50], center=true);
            }
        }
        
        // Lid Screw Clearance & Countersinks
        for(x=[-1,1]) for(y=[-1,1]) {
            translate([x*boss_x, y*boss_y, -5]) cylinder(r=1.7, h=50); 
            
            // Only countersink the thick LCD side
            if (y == 1) { 
                translate([x*boss_x, y*boss_y, lid_lcd_h - 3]) cylinder(r=3, h=10); 
            }
        }
    }
}

module print_ic_hatch() {
    // 0.4mm clearance so it slides in and out easily
    plug_w = ic_w - 0.4;
    plug_h = ic_h - 0.4;
    
    difference() {
        union() {
            // The flange (sits on top of the case to hide the seam)
            translate([0, 0, lid_key_h])
                cube([ic_w + 4, ic_h + 4, 1.2], center=true);
                
            // The inner plug (drops into the hole)
            translate([0, 0, lid_key_h/2])
                cube([plug_w, plug_h, lid_key_h], center=true);
        }
        
        // Fingernail pry slot on the bottom edge
        translate([0, -(ic_h/2 + 2), lid_key_h + 0.5])
            cylinder(r=2.5, h=5, center=true);
    }
}

module print_buttons_set() {
    start_x = keypad_x_center - ((5-1) * btn_spacing) / 2;
    start_y = keypad_y_center - ((5-1) * btn_spacing) / 2;
    
    for (r = [0:4]) {
        for (c = [0:4]) {
            translate([start_x + c*btn_spacing, start_y + r*btn_spacing, 0])
                single_button();
        }
    }
}

module single_button() {
    // Total height of the button block
    total_h = 4.5; 
    // Thickness of the wide lip at the bottom
    flange_h = 1.0; 
    // Size of the lip (must be larger than btn_size + btn_clearance!)
    flange_size = btn_size + 2.5; 
    
    union() {
        // The visible top part of the button
        translate([0,0,flange_h + (total_h - flange_h)/2])
            cube([btn_size, btn_size, total_h - flange_h], center=true);
            
        // The flange that stops it falling out
        translate([0,0, flange_h/2])
            cube([flange_size, flange_size, flange_h], center=true);
            
        // Optional: Small nub to concentrate force on the tactile switch
        translate([0,0,-0.5])
             cylinder(r=2, h=1, center=true);
    }
}
