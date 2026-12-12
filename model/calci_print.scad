// ==========================================
//   CALCULATOR: V12 (3-ZONE STEPPED DESIGN)
// ==========================================

/* --- [1. MAIN PCB MEASUREMENTS] --- */
pcb_width = 118;        
pcb_height = 167.5;     
pcb_thickness = 1.6;    

mount_hole_inset_x = 2.0; 
mount_hole_inset_y = 2.0;

/* --- [2. COMPONENT POSITIONS] --- */
lcd_y_pos = 53;       
lcd_w = 98;           
lcd_h = 42;           

keypad_x_center = 23.375; 
keypad_y_center = -15.75; 
btn_spacing_x = 12.5; 
btn_spacing_y = 15.24; 
btn_size = 7;        

ic_x_pos = -34;
ic_y_pos = -5;
ic_w = 14;            
ic_h = 43;            

usb_w = 17.0;
usb_h = 11.2;
usb_z_from_pcb = 5.0; 

/* --- [3. CHASSIS DESIGN (The 3-Zone Step)] --- */
wall = 2.0;           
corner_r = 4;         
base_inner_depth = 15;

// Heights
lid_lcd_h = 13.8;                       // High (LCD)
lid_key_h = 3.8;                        // Low (Buttons)
lid_ic_h  = (lid_lcd_h + lid_key_h) / 2; // Mid (IC) - Halfway height

// Split Locations
split_y = 19;   // Horizontal line separating LCD from the rest
split_x = -23;  // Vertical line separating IC (Left) from Buttons (Right)

/* --- [4. HARDWARE & TOLERANCES] --- */
boss_outer_r = 4.0;       
screw_bite_r = 1.4;       
screw_clear_r = 1.7;      
screw_head_r = 3.0;       
screw_head_depth = 3.0;   

btn_clearance = 0.8;      
hatch_clearance = 0.6;
lid_lip_clearance = 1.8;  
lid_lip_depth = 1.5;      

hatch_flange_extra = 4.0; 
hatch_flange_thick = 1.2; 
pry_slot_r = 2.5;         

btn_total_h = 4.5;        
btn_flange_h = 1.0;       
btn_flange_extra = 2.5;   
btn_nub_r = 2.0;          
btn_nub_h = 1.2;          


// ==========================================
//   RENDER CONTROLS
// ==========================================

//print_base();

// Case Lid
translate([0,0, base_inner_depth]) 
print_lid();

// Hatch - Lifted to the new IC Plateau height
translate([ic_x_pos, ic_y_pos+5, base_inner_depth + lid_ic_h + 15]) rotate([-45, 0, 0]) 
print_ic_hatch(target_h = lid_key_h-2);

// Buttons
translate([0, 0, base_inner_depth + lid_key_h + 5]) 
print_buttons_set();


$fn = 60; // smoothness, don't touch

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

module print_base() {
    boss_x = pcb_width/2 - mount_hole_inset_x;
    boss_y = pcb_height/2 - mount_hole_inset_y;

    difference() {
        union() {
            difference() {
                linear_extrude(base_inner_depth) 
                    rounded_rect_2d(pcb_width + wall*2, pcb_height + wall*2, corner_r);
                translate([0,0,wall]) 
                    linear_extrude(base_inner_depth+1) 
                    rounded_rect_2d(pcb_width, pcb_height, corner_r - (wall/2));
            }
            for(x=[-1,1]) for(y=[-1,1]) {
                translate([x*boss_x, y*boss_y, wall])
                    cylinder(r=boss_outer_r, h=base_inner_depth - wall);
            }
        }
        for(x=[-1,1]) for(y=[-1,1]) {
            translate([x*boss_x, y*boss_y, wall]) cylinder(r=screw_bite_r, h=base_inner_depth);
        }
        translate([0, -(pcb_height/2 + wall/2), wall + usb_z_from_pcb + pcb_thickness])
            usb_hole();
    }
}

module print_lid() {
    boss_x = pcb_width/2 - mount_hole_inset_x;
    boss_y = pcb_height/2 - mount_hole_inset_y;
    hole_w = btn_size + btn_clearance;
    cut_depth = 50; 
    
    difference() {
        union() {
            intersection() {
                linear_extrude(cut_depth)
                    rounded_rect_2d(pcb_width + wall*2, pcb_height + wall*2, corner_r);
                
                // --- THE 3-ZONE STEPPED TOP ---
                union() {
                    // 1. TOP SECTION (LCD)
                    translate([-500, split_y, 0]) cube([1000, 400, lid_lcd_h]);
                    
                    // 2. BOTTOM-LEFT SECTION (IC Mid-Step)
                    translate([-500, -500, 0]) 
                        cube([500 + split_x, 500 + split_y, lid_ic_h]);
                    
                    // 3. BOTTOM-RIGHT SECTION (Keypad Low-Valley)
                    translate([split_x, -500, 0]) 
                        cube([500 - split_x, 500 + split_y, lid_key_h]);
                }
            }
            
            // Inner Alignment Lip 
            translate([0,0, -lid_lip_depth])
                 linear_extrude(lid_lip_depth) 
                 rounded_rect_2d(pcb_width - lid_lip_clearance, pcb_height - lid_lip_clearance, corner_r - (wall/2));
        }

        // --- CUTOUTS ---
        translate([0, lcd_y_pos, 0]) cube([lcd_w, lcd_h, cut_depth], center=true);
        translate([ic_x_pos, ic_y_pos, 0]) cube([ic_w, ic_h, cut_depth], center=true);
            
        start_x = keypad_x_center - ((5-1) * btn_spacing_x) / 2;
        start_y = keypad_y_center - ((5-1) * btn_spacing_y) / 2;
        for (r = [0:4]) {
            for (c = [0:4]) {
                translate([start_x + c*btn_spacing_x, start_y + r*btn_spacing_y, 0])
                    cube([hole_w, hole_w, cut_depth], center=true);
            }
        }
        
        for(x=[-1,1]) for(y=[-1,1]) {
            translate([x*boss_x, y*boss_y, 0]) cylinder(r=screw_clear_r, h=cut_depth, center=true); 
            if (y == 1) { 
                translate([x*boss_x, y*boss_y, lid_lcd_h - screw_head_depth]) 
                    cylinder(r=screw_head_r, h=cut_depth); 
            }
        }
    }
}

module print_ic_hatch(target_h = 2.0) {
    plug_w = ic_w - hatch_clearance;
    plug_h = ic_h - hatch_clearance;
    
    difference() {
        union() {
            // The flange sits on whatever section height we pass in
            translate([0, 0, target_h])
                cube([ic_w + hatch_flange_extra, ic_h + hatch_flange_extra, hatch_flange_thick], center=true);
            // The plug fills the depth of that section
            translate([0, 0, target_h/2])
                cube([plug_w, plug_h, target_h], center=true);
        }
        translate([0, -(ic_h/2 + 2), target_h + 0.5]) cylinder(r=pry_slot_r, h=5, center=true);
    }
}

module print_buttons_set() {
    start_x = keypad_x_center - ((5-1) * btn_spacing_x) / 2;
    start_y = keypad_y_center - ((5-1) * btn_spacing_y) / 2;
    for (r = [0:4]) {
        for (c = [0:4]) {
            translate([start_x + c*btn_spacing_x, start_y + r*btn_spacing_y, 0])
                single_button();
        }
    }
}

module single_button() {
    flange_size = btn_size + btn_flange_extra; 
    union() {
        translate([0,0, btn_flange_h + (btn_total_h - btn_flange_h)/2])
            cube([btn_size, btn_size, btn_total_h - btn_flange_h], center=true);
        translate([0,0, btn_flange_h/2])
            cube([flange_size, flange_size, btn_flange_h], center=true);
        translate([0,0, -btn_nub_h/2])
             cylinder(r=btn_nub_r, h=btn_nub_h, center=true);
    }
}