//   Calci V12


// Ovr
pcb_width = 118;        
pcb_height = 167.5;     
pcb_thickness = 1.6;
lip_thickness = 3.0;
wire = 5;

mount_hole_inset_x = 2.0; 
mount_hole_inset_y = 2.0;

ledge_width = 9.1;
ledge_z_clearance = 9; // inside floor to top of ledge
ledge_thickness = 2.0;
//9,7 => 8.5,6.5
clamp_length = 20;     // How long the clamp is along the Y axis
clamp_bite_left = 9;     // How far it pokes out from the wall to grab the PCB
clamp_bite_right = 5; 
clamp_embedded = 1.0; // How far it sinks into the wall (for manifold geometry)

// Components
lcd_y_pos = 53;       
lcd_w = 98;           
lcd_h = 42;           

//keypad_x_center = 23.375;
//keypad_x_center = 10.875; 
//keypad_x_center = 15.375; 
keypad_x_center = 12.625;
keypad_y_center = -15.75; 
btn_spacing_x = 12.5; 
btn_spacing_y = 15.24; 
btn_size = 8;        

ic_x_pos = -34;
ic_y_pos = -5;
ic_w = 16;            
ic_h = 50;            

usb_w = 17.0;
usb_h = 11.2;
usb_z_from_pcb = 5.0+ledge_z_clearance-wire; 

// The Delta Squad
wall = 1.2;           
corner_r = 4;         
base_inner_depth = 15+ledge_z_clearance-wire;
min_lid_depth = 1.9;

// Heights
//lid_lcd_h = 13.8; // High (LCD)
lid_lcd_h = 8.8; // High (LCD)
lid_key_h = 3.8; // Low (Buttons)
lid_ic_h  = 8.8; // Mid (IC)

// Split Locations
split_y = 23;   // Horizontal line separating LCD from the rest
split_x = -23;  // Vertical line separating IC from Buttons

// screws, clearances
boss_outer_r = 3.2;       
screw_bite_r = 1.4;       
screw_clear_r = 1.7;      
screw_head_r = 2.8;       
screw_head_depth = 3.0;   

btn_clearance = 0.8;      
hatch_clearance = 0.6;
lid_lip_clearance = 1.8;  
lid_lip_depth = 1.5;
boss_pocket_clearance = 0.4;

hatch_flange_extra = 4.0; 
hatch_flange_thick = 1.2; 
pry_slot_r = 2.5;         

btn_total_h = 12.5;        
btn_flange_h = 1.0;       
btn_flange_extra = 2.5;   
btn_nub_r = 2.0;          
btn_nub_h = 1.2;          
wall_b = 1.2; // button thickness


// Rendering
print_base();

// Case Lid
//translate([0,0, base_inner_depth+2]) 
//translate([0,0,lid_lip_depth])
//print_lid();

// Hatch
//translate([ic_x_pos, ic_y_pos+5, base_inner_depth + lid_ic_h+15]) rotate([-45, 0, 0]) 
//translate([70,0,lid_key_h]) rotate([180, 0, 0])
//print_ic_hatch(target_h = lid_key_h);

// Buttons
//translate([0, 0, base_inner_depth - lid_key_h+1.3 ]) 
//translate([0,0,btn_total_h]) rotate([180, 0, 0])
//print_buttons_set();

$fn = 60; // smoothness and quality, don't touch

// total dims are w,h oly, just rounding is r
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

module ledge_keepouts() {
    translate([-pcb_width/2, 17.5, ledge_z_clearance/2]) cube([ledge_width*4, 121, ledge_z_clearance + 2], center=true);
    
    translate([-26.5, pcb_height/2, ledge_z_clearance/2]) cube([77, ledge_width*4, ledge_z_clearance + 2], center=true);
    translate([pcb_width/2-7.5, pcb_height/2, ledge_z_clearance/2]) cube([16, ledge_width*4, ledge_z_clearance + 2], center=true);
    translate([pcb_width/2, -5, ledge_z_clearance/2]) cube([ledge_width*4, 80, ledge_z_clearance + 2], center=true);
    translate([pcb_width/2, -79, ledge_z_clearance/2]) cube([ledge_width*4, 10, ledge_z_clearance + 2], center=true);
    translate([0, -pcb_height/2, ledge_z_clearance/2]) cube([usb_w+4, ledge_width*4, ledge_z_clearance + 2], center=true);
    translate([-pcb_width/2, -pcb_height/2, ledge_z_clearance/2]) cube([usb_w+4, ledge_width*4, ledge_z_clearance + 2], center=true);
}

module pcb_support_ledge() {
    // A 45-degree chamfer means the height of the angle equals the width
    chamfer_h = ledge_width; 
    
    // Calculate where the bottom of the chamfer starts on the Z axis
    start_z = ledge_z_clearance - ledge_thickness - chamfer_h;
    
    // Calculate boss coordinates (same logic as print_base)
    boss_x = pcb_width/2 - mount_hole_inset_x;
    boss_y = pcb_height/2 - mount_hole_inset_y;

    difference() {
        // Position the entire ledge structure
        translate([0, 0, start_z]) {
            difference() {
                // 1. Solid outer boundary block
                linear_extrude(ledge_thickness + chamfer_h)
                    rounded_rect_2d(pcb_width, pcb_height, corner_r - (wall/2));

                // 2. Subtract the carefully shaped inner void
                union() {
                    // A. The 45-degree chamfer void
                    hull() {
                        translate([0, 0, -0.1])
                            linear_extrude(0.1)
                            rounded_rect_2d(pcb_width, pcb_height, corner_r - (wall/2));
                        
                        translate([0, 0, chamfer_h])
                            linear_extrude(0.1)
                            rounded_rect_2d(
                                pcb_width - (ledge_width * 2), 
                                pcb_height - (ledge_width * 2), 
                                max(0.1, corner_r - (wall/2) - ledge_width)
                            );
                    }
                    
                    // B. The straight vertical void for the flat part of the shelf
                    translate([0, 0, chamfer_h - 0.1])
                        linear_extrude(ledge_thickness + 0.2)
                        rounded_rect_2d(
                            pcb_width - (ledge_width * 2), 
                            pcb_height - (ledge_width * 2), 
                            max(0.1, corner_r - (wall/2) - ledge_width)
                        );
                }
            }
        }
        
        // 3. Carve out the user-defined wire gaps
        ledge_keepouts();
        
        // 4. NEW: Carve away the ledge around the screw bosses!
        for(x=[-1,1]) for(y=[-1,1]) {
            translate([x*boss_x, y*boss_y, 0])
                // Add 0.5mm extra clearance so the ledge doesn't fuse awkwardly into the boss
                cylinder(r=boss_outer_r + 0.5, h=100, center=true);
        }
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
            //translate([0, 0, wall]) 
            //    pcb_support_ledge();
            for(x=[-1,1]) for(y=[-1,1]) {
                translate([x*boss_x, y*boss_y, wall])
                    cylinder(r=boss_outer_r, h=base_inner_depth - wall);
            }
            
            translate([keypad_x_center+2*btn_spacing_x, lcd_y_pos, wall])
                cylinder(r=4, h=ledge_z_clearance);
            translate([keypad_x_center-2*btn_spacing_x, lcd_y_pos, wall])
                cylinder(r=4, h=ledge_z_clearance);
            translate([keypad_x_center-4*btn_spacing_x, clamp_y_pos, wall])
                cylinder(r=4, h=ledge_z_clearance);
            translate([keypad_x_center+2*btn_spacing_x, clamp_y_pos, wall])
                cylinder(r=4, h=ledge_z_clearance);
            
            clamp_height = ledge_z_clearance + pcb_thickness + 1; 
            clamp_y_pos = -boss_y + 20; 
            
            // Left Clamp
            clamp_w_l = clamp_bite_left + clamp_embedded;
            translate([
                - (pcb_width/2 - clamp_bite_left + clamp_w_l/2), 
                clamp_y_pos, 
                wall + clamp_height/2
            ])
            cube([clamp_w_l, clamp_length, clamp_height], center=true);

            // Right Clamp
            clamp_w_r = clamp_bite_right + clamp_embedded;
            translate([
                (pcb_width/2 - clamp_bite_right + clamp_w_r/2), 
                clamp_y_pos, 
                wall + clamp_height/2
            ])
            cube([clamp_w_r, clamp_length, clamp_height], center=true);
        }
        for(x=[-1,1]) for(y=[-1,1]) {
            translate([x*boss_x, y*boss_y, wall]) cylinder(r=screw_bite_r, h=base_inner_depth);
        }
        translate([0, -(pcb_height/2 + wall/2), wall + usb_z_from_pcb + pcb_thickness])
            usb_hole();
    }
}

module lid_stepped_blank() {
    // Finalest boundary
    bound_w = pcb_width + wall * 4; 
    bound_h = pcb_height + wall * 4;

    intersection() {
        // Ovr
        linear_extrude(lid_lcd_h + 5) 
            rounded_rect_2d(pcb_width + wall*2, pcb_height + wall*2, corner_r);
        
        union() {
            // LCD: split_y to top
            translate([-bound_w/2, split_y, 0]) 
                cube([bound_w, bound_h, lid_lcd_h]);
            
            // IC : bottom edge, up to split_y, right to split_x
            translate([-bound_w/2, -bound_h/2, 0]) 
                cube([bound_w/2 + split_x, bound_h, lid_ic_h]);
                
            // Keypad :split_x to right 
            translate([split_x, -bound_h/2, 0]) 
                cube([bound_w, bound_h, lid_key_h]);
        }
    }
}

module print_lid() {
    boss_x = pcb_width/2 - mount_hole_inset_x;
    boss_y = pcb_height/2 - mount_hole_inset_y;
    hole_w = btn_size + btn_clearance;
    cut_depth = 50; 
    screw_x_offset = -(ic_w/2 + 4);
    difference() {
        union() {
        lid_stepped_blank();

        // IC boss
        translate([ic_x_pos + screw_x_offset, ic_y_pos, 0])
            cylinder(r=boss_outer_r, h=lid_ic_h);
        //Alignment Lip
        translate([0,0, -lid_lip_depth])
                 linear_extrude(lid_lip_depth) 
                 rounded_rect_2d(pcb_width - lid_lip_clearance, pcb_height - lid_lip_clearance, corner_r - (wall/2));
        }
        // hollowing
        difference() {
        union() {
            
        translate([0,0, -lid_lip_depth*2])
                 linear_extrude(lid_lip_depth+5-min_lid_depth) 
                 rounded_rect_2d(pcb_width - lid_lip_clearance-lip_thickness, pcb_height - lid_lip_clearance-lip_thickness, corner_r - (wall/2)); //ovr
            
            translate([-18,pcb_height/2, -lid_lip_depth*2]) linear_extrude(lid_lip_depth+1.499)
            square([2+(pcb_width - lid_lip_clearance-lip_thickness)/2,100],center=true); //lcd pins
            
            translate([0,-pcb_height/2, -lid_lip_depth*2]) linear_extrude(lid_lip_depth+1.499)
            square([(pcb_width - lid_lip_clearance-lip_thickness)/7,100],center=true); // usb
            
            translate([-pcb_width/2,-10, -lid_lip_depth*2]) linear_extrude(lid_lip_depth+1.499)
            square([100,(pcb_height - lid_lip_clearance-lip_thickness)/8],center=true); // clock
        }
        //translate([keypad_x_center,keypad_y_center, -lid_lip_depth*100]) linear_extrude(lid_lip_depth*200) square([btn_spacing_x*5,btn_spacing_y*5],center=true); // keypad unhollow: temp? TODO
    }
        //LCD Hole
        translate([0, lcd_y_pos, -1]) 
            cube([lcd_w, lcd_h, 50], center=true);
            
        //IC Hatch Hole
        translate([ic_x_pos, ic_y_pos, -1]) 
            cube([ic_w, ic_h, 50], center=true);
        translate([ic_x_pos + screw_x_offset, ic_y_pos, 0])
            cylinder(r=screw_bite_r, h=cut_depth, center=true); 
        //Button Grid
        start_x = keypad_x_center - ((5-1) * btn_spacing_x) / 2;
        start_y = keypad_y_center - ((5-1) * btn_spacing_y) / 2;
        for (r = [0:4]) {
            for (c = [0:4]) {
                translate([start_x + c*btn_spacing_x, start_y + r*btn_spacing_y, 0])
                    cube([hole_w, hole_w, cut_depth], center=true);
            }
        }
        
        // Screw boss clearance in lower alignment lip
        for (x_dir = [-1, 1]) {
    for (y_dir = [-1, 1]) {
        translate([
            x_dir * (pcb_width/2 - mount_hole_inset_x), 
            y_dir * (pcb_height/2 - mount_hole_inset_y), 
            -lid_lip_depth-0.1  // Start slightly below Z=0 to ensure a clean cut (otherwise starts cutting base for some reason)
        ])

            cylinder(r=boss_outer_r + boss_pocket_clearance, h=lid_lip_depth+0.1    ); // Compensate for the 0.1 above
        }
    }
        //Screw Holes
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
    
    // Position the screw 4mm past the left edge of the opening
    screw_x_offset = -(ic_w/2 + 4); 
    
    difference() {
        union() {
            // The standard symmetric flange
            translate([0, 0, target_h])
                cube([ic_w + hatch_flange_extra, ic_h + hatch_flange_extra, hatch_flange_thick], center=true);
                
            // --- UPDATED: Smooth, rounded tab for the screw ---
            translate([0, 0, target_h]) {
                hull() {
                    // A thin sliver embedded inside the left edge of the main flange
                    translate([-(ic_w/2 + hatch_flange_extra/2 - 0.1), 0, 0])
                        cube([0.1, 10, hatch_flange_thick], center=true);
                        
                    // The perfectly rounded outer edge, centered on the screw
                    translate([screw_x_offset, 0, 0])
                        cylinder(d=10, h=hatch_flange_thick, center=true);
                }
            }
                
            // The plug fills the depth of that section
            translate([0, 0, target_h/2])
                cube([plug_w, plug_h, target_h], center=true);
        }
        
        // The original pry slot at the bottom
        translate([0, -(ic_h/2 + 2), target_h + 0.5]) 
            cylinder(r=pry_slot_r, h=5, center=true);

        // The single left-side screw hole
        translate([screw_x_offset, 0, 0]) {
            // Main clearance hole
            cylinder(r=screw_clear_r, h=50, center=true);
            // Recess for the screw head to sit flush
            translate([0, 0, target_h + hatch_flange_thick/2 - 0.5])
                cylinder(r=screw_head_r, h=5);
        }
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
    difference() {
    union() {
        translate([0,0, btn_flange_h + (btn_total_h - btn_flange_h)/2])
            cube([btn_size, btn_size, btn_total_h - btn_flange_h], center=true);
        translate([0,0, btn_flange_h/2])
            cube([flange_size, flange_size, btn_flange_h], center=true);
        translate([0,0, -btn_nub_h/2])
             cylinder(r=btn_nub_r, h=btn_nub_h, center=true);
    }
    translate([0, 0, btn_flange_h + (btn_total_h - btn_flange_h - wall_b)/2])
            cube([btn_size - 2*wall_b, btn_size - 2*wall_b, btn_total_h - btn_flange_h - wall_b + 0.1], center=true);
}
}
