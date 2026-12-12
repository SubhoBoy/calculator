// ==========================================
//   CALCULATOR: STEPPED CHASSIS V5 (PERFECTED)
// ==========================================

/* [1. GLOBAL MEASUREMENTS] */
pcb_width = 100;      
pcb_height = 150;     
wall = 2.0;           
corner_r = 4;         

/* [2. COMPONENT POSITIONS] */
lcd_y_pos = 40;       
lcd_w = 98;           
lcd_h = 42;           

keypad_y_center = -37; 
btn_spacing = 15.24;   
btn_size = 10;         
btn_clearance = 0.8;   

/* [3. Z-HEIGHTS] */
base_depth = 25;      
lid_lcd_h = 12;       
lid_key_h = 2;        
slope_len = 10;        
split_y = 15;         

// ==========================================
//   RENDER CONTROLS
// ==========================================

print_base();

// Set translation to exactly 'base_depth' so it sits flush!
translate([0,0, base_depth]) print_lid();


// ==========================================
//   MODULES
// ==========================================

$fn = 60; 

module rounded_rect_2d(w, h, r) {
    offset(r=r) square([w-2*r, h-2*r], center=true);
}

module usb_c_hole() {
    // 9mm x 3.2mm obround (standard USB-C clearance)
    w = 9.0;
    h = 3.2;
    r = h / 2;
    hull() {
        translate([-w/2 + r, 0, 0]) rotate([90,0,0]) cylinder(r=r, h=20, center=true);
        translate([w/2 - r, 0, 0]) rotate([90,0,0]) cylinder(r=r, h=20, center=true);
    }
}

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
            usb_c_hole();
    }
    
    // PCB Standoffs
//    for(x=[-1,1]) for(y=[-1,1]) {
//        translate([x*(pcb_width/2 - 5), y*(pcb_height/2 - 5), wall])
//            difference() {
//                cylinder(r=3.5, h=5);
//                cylinder(r=1.5, h=10); 
//            }
//    }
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
            
        // Keypad Grid
        start_x = -((5-1) * btn_spacing) / 2;
        start_y = -((5-1) * btn_spacing) / 2;
        
        translate([0, keypad_y_center, -5])
        for (r = [0:4]) {
            for (c = [0:4]) {
                translate([start_x + c*btn_spacing, start_y + r*btn_spacing, 0])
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