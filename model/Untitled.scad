keypad_x_center = 12.625;
keypad_y_center = -15.75;
btn_spacing_x = 12.5;
btn_spacing_y = 15.24;
btn_size = 5.8;        // ✅ changed from 8 to 5.8mm (0.6cm)
btn_total_h = 12.5; // 12.5 10.00
btn_flange_h = 1.0;
btn_flange_extra = 2.5;
btn_nub_r = 3.0;     // ✅ changed from 2.0 to 3.0mm (0.3cm)
btn_nub_h = 1.2;
wall_b = 1.2;

$fn=60;
// ✅ Upside down + black color applied at top level
//color("black")
translate([0,0,btn_total_h])
union() {
rotate([180, 0, 0])
print_buttons_set();

rotate([180,0,0])
    translate([0,10,0])
union() {
translate([-16,30,0])
single_button1();
translate([0,30,0])
    single_button1();
    translate([16,30,0])
single_button1();
translate([32,30,0])
    single_button1();
    translate([48,30,0])
    single_button1();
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
            // Main button body above flange
            translate([0, 0, btn_flange_h + (btn_total_h - btn_flange_h) / 2])
                cube([btn_size, btn_size, btn_total_h - btn_flange_h], center=true);
            // Flange at base
            translate([0, 0, btn_flange_h / 2])
                cube([flange_size, flange_size, btn_flange_h], center=true);
            // Nub below button
            translate([0, 0, -btn_nub_h / 2])
                cylinder(r=btn_nub_r, h=btn_nub_h, center=true);
        }
        // Hollow interior
        translate([0, 0, btn_flange_h + (btn_total_h - btn_flange_h - wall_b) / 2])
            cube([btn_size - 2*wall_b, btn_size - 2*wall_b, btn_total_h - btn_flange_h - wall_b + 0.1], center=true);
    }
}

btn_size1 = 8;        
btn_total_h1 = 12.5;        
btn_flange_h1 = 1.0;       
btn_flange_extra1 = 2.5;   
btn_nub_r1 = 2.0;          
btn_nub_h1 = 1.2;          
wall_b1 = 1.2; // button thickness

module single_button1() {
    flange_size1 = btn_size1 + btn_flange_extra1; 
    difference() {
    union() {
        translate([0,0, btn_flange_h1 + (btn_total_h1 - btn_flange_h1)/2])
            cube([btn_size1, btn_size1, btn_total_h1 - btn_flange_h1], center=true);
        translate([0,0, btn_flange_h1/2])
            cube([flange_size1, flange_size1, btn_flange_h1], center=true);
        translate([0,0, -btn_nub_h1/2])
             cylinder(r=btn_nub_r1, h=btn_nub_h1, center=true);
    }
    translate([0, 0, btn_flange_h1 + (btn_total_h1 - btn_flange_h1 - wall_b1)/2])
            cube([btn_size1 - 2*wall_b1, btn_size1 - 2*wall_b1, btn_total_h1 - btn_flange_h1 - wall_b1 + 0.1], center=true);
}
}