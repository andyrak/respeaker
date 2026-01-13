// Voice Assistant Speaker Enclosure - REFINED CUBE
// For: ReSpeaker XMOS XVF3800 (Circular 4-Mic Array)
// + Dayton Audio ND91-4 + TPA3116D2 Amp

// ============================================
// KEY DIFFERENCE: XVF3800 vs ReSpeaker Lite
// ============================================
// - XVF3800: Circular board (~70mm diameter), 4 mics, 12 RGB LEDs in ring
// - ReSpeaker Lite: Rectangular (35x86mm), 2 mics, 1 RGB LED
// - XVF3800 has 360° voice pickup with beamforming
// - XVF3800 better suits the cylindrical design but works in cube too

// ============================================
// PARAMETRIC DIMENSIONS
// ============================================

// Wall thickness
wall = 4;
baffle_wall = 8;

// External dimensions (larger to accommodate circular board)
ext_width = 130;
ext_depth = 130;
ext_height = 150;

// Aesthetic parameters
corner_r = 14;
edge_r = 6;
top_chamfer = 3;
base_chamfer = 10;
lip_height = 3;

// Driver: Dayton Audio ND91-4
driver_cutout = 86;
driver_od = 104;
driver_depth = 63;
driver_screw_circle = 95;
driver_screw_dia = 3.5;

// ReSpeaker XVF3800 (Circular board)
xvf3800_diameter = 72;          // Estimated board diameter
xvf3800_height = 18;            // Height with XIAO ESP32S3 attached
xvf3800_led_ring_dia = 60;      // LED ring diameter (inner)
xvf3800_led_ring_outer = 68;    // LED ring outer diameter
xvf3800_mic_positions = 4;      // 4 mics in circular pattern
xvf3800_mic_ring_dia = 50;      // Mic positions diameter

// Buttons (on the XVF3800)
mute_button_dia = 10;
reset_button_dia = 6;

// Electronics
amp_length = 55;
amp_width = 45;

// Connectors
barrel_jack_dia = 8;
usb_c_width = 10;
usb_c_height = 4;

// Top plate
top_plate_height = 12;

// Grille
grille_bar_width = 3;
grille_bar_spacing = 8;

// Tolerance
tol = 0.3;

// ============================================
// MODULES
// ============================================

module rounded_box(size, r_corner, r_edge) {
    hull() {
        for (x = [r_corner, size[0] - r_corner])
            for (y = [r_corner, size[1] - r_corner])
                for (z = [r_edge, size[2] - r_edge])
                    translate([x, y, z])
                        sphere(r = min(r_corner, r_edge), $fn=40);
        
        for (x = [r_corner, size[0] - r_corner])
            for (y = [r_corner, size[1] - r_corner])
                translate([x, y, r_edge])
                    cylinder(r = r_corner, h = size[2] - 2*r_edge, $fn=60);
    }
}

module rounded_box_chamfered(size, r_corner, r_edge, base_cham) {
    hull() {
        translate([0, 0, base_cham])
            rounded_box([size[0], size[1], size[2] - base_cham], r_corner, r_edge);
        
        translate([base_cham, base_cham, 0])
            rounded_box([size[0] - 2*base_cham, size[1] - 2*base_cham, base_cham + r_edge], 
                        r_corner - base_cham/2, r_edge/2);
    }
}

// LED ring diffuser pattern
module led_ring_diffuser(outer_d, inner_d, segments, depth) {
    difference() {
        cylinder(d = outer_d, h = depth, $fn=80);
        translate([0, 0, -1])
            cylinder(d = inner_d, h = depth + 2, $fn=80);
    }
}

// ============================================
// MAIN BODY
// ============================================

module main_body_xvf3800() {
    body_height = ext_height - top_plate_height;
    
    difference() {
        // Outer shell with chamfered base
        rounded_box_chamfered([ext_width, ext_depth, body_height], corner_r, edge_r, base_chamfer);
        
        // Inner cavity
        translate([wall, wall, baffle_wall])
            rounded_box([ext_width - 2*wall, ext_depth - 2*wall, body_height - baffle_wall + 1], 
                        corner_r - wall, edge_r - wall/2);
        
        // Driver cutout
        translate([ext_width/2, ext_depth/2, -1])
            cylinder(d = driver_cutout, h = baffle_wall + 2, $fn=100);
        
        // Driver recess
        translate([ext_width/2, ext_depth/2, baffle_wall - 3])
            cylinder(d = driver_od + 1, h = 4, $fn=100);
        
        // Driver screw holes
        for (angle = [45, 135, 225, 315]) {
            translate([
                ext_width/2 + (driver_screw_circle/2) * cos(angle),
                ext_depth/2 + (driver_screw_circle/2) * sin(angle),
                -1
            ]) {
                cylinder(d = driver_screw_dia, h = baffle_wall + 2, $fn=20);
                cylinder(d1 = 7, d2 = driver_screw_dia, h = 3, $fn=20);
            }
        }
        
        // Decorative lip cutout
        translate([0, 0, body_height - 15])
            difference() {
                translate([-1, -1, 0])
                    cube([ext_width + 2, ext_depth + 2, lip_height]);
                translate([3, 3, -1])
                    rounded_box([ext_width - 6, ext_depth - 6, lip_height + 2], corner_r - 3, 1);
            }
        
        // Power barrel jack (rear)
        translate([ext_width/2, ext_depth - wall/2, body_height - 30])
            rotate([-90, 0, 0])
                cylinder(d = barrel_jack_dia, h = wall + 2, center = true, $fn=30);
        
        // USB-C access (side) - for XVF3800's USB-C port
        translate([ext_width - wall/2, ext_depth/2, body_height - 25])
            rotate([0, 90, 0])
                hull() {
                    translate([0, -usb_c_width/4, 0])
                        cylinder(d = usb_c_height + 2, h = wall + 2, center = true, $fn=20);
                    translate([0, usb_c_width/4, 0])
                        cylinder(d = usb_c_height + 2, h = wall + 2, center = true, $fn=20);
                }
        
        // Top plate recess
        translate([wall/2 + tol, wall/2 + tol, body_height - 8])
            rounded_box([ext_width - wall - 2*tol, ext_depth - wall - 2*tol, 9], 
                        corner_r - wall/2, 3);
    }
    
    // Internal standoffs for amp
    translate([wall + 10, wall + 10, baffle_wall])
        for (x = [0, amp_length - 5])
            for (y = [0, amp_width - 5])
                translate([x, y, 0])
                    difference() {
                        cylinder(d1 = 10, d2 = 8, h = 20, $fn=25);
                        translate([0, 0, -1])
                            cylinder(d = 2.5, h = 22, $fn=15);
                    }
}

// ============================================
// TOP PLATE FOR XVF3800
// ============================================

module top_plate_xvf3800() {
    plate_inset = wall/2 + tol;
    plate_width = ext_width - wall - 2*tol;
    plate_depth = ext_depth - wall - 2*tol;
    
    difference() {
        union() {
            // Main plate with rounded top edges
            hull() {
                translate([0, 0, 0])
                    rounded_box([plate_width, plate_depth, top_plate_height - top_chamfer], 
                                corner_r - wall/2, 3);
                translate([top_chamfer/2, top_chamfer/2, top_plate_height - top_chamfer])
                    rounded_box([plate_width - top_chamfer, plate_depth - top_chamfer, top_chamfer], 
                                corner_r - wall/2 - top_chamfer/2, top_chamfer/2);
            }
            
            // Locating lip
            translate([tol, tol, -6])
                rounded_box([plate_width - 2*tol, plate_depth - 2*tol, 6.5], 
                            corner_r - wall/2 - tol, 2);
        }
        
        // XVF3800 circular board pocket (centered)
        translate([plate_width/2, plate_depth/2, top_plate_height - 5])
            cylinder(d = xvf3800_diameter + 2, h = 6, $fn=80);
        
        // LED ring window (translucent insert area)
        translate([plate_width/2, plate_depth/2, -7])
            difference() {
                cylinder(d = xvf3800_led_ring_outer + 4, h = top_plate_height + 8, $fn=80);
                translate([0, 0, -1])
                    cylinder(d = xvf3800_led_ring_dia - 4, h = top_plate_height + 10, $fn=80);
            }
        
        // Central mic array opening (covers all 4 mics)
        translate([plate_width/2, plate_depth/2, -7])
            cylinder(d = xvf3800_mic_ring_dia + 10, h = top_plate_height + 8, $fn=60);
        
        // Individual mic port holes (optional - for better acoustic transparency)
        for (angle = [0, 90, 180, 270]) {
            translate([
                plate_width/2 + (xvf3800_mic_ring_dia/2) * cos(angle),
                plate_depth/2 + (xvf3800_mic_ring_dia/2) * sin(angle),
                -7
            ])
                cylinder(d = 6, h = top_plate_height + 8, $fn=20);
        }
        
        // Mute button access
        translate([plate_width/2 + xvf3800_diameter/2 - 8, plate_depth/2, 0]) {
            translate([0, 0, -7])
                cylinder(d = mute_button_dia, h = top_plate_height + 8, $fn=25);
            // Button ring recess
            translate([0, 0, top_plate_height - 2])
                cylinder(d = mute_button_dia + 5, h = 3, $fn=30);
        }
        
        // Reset button access (smaller, recessed)
        translate([plate_width/2 - xvf3800_diameter/2 + 8, plate_depth/2, 0]) {
            translate([0, 0, -7])
                cylinder(d = reset_button_dia, h = top_plate_height + 8, $fn=20);
        }
        
        // Mounting screws
        for (pos = [[15, 15], [plate_width - 15, 15], 
                    [15, plate_depth - 15], [plate_width - 15, plate_depth - 15]]) {
            translate([pos[0], pos[1], -7]) {
                cylinder(d = 3.2, h = top_plate_height + 8, $fn=20);
                translate([0, 0, top_plate_height + 2])
                    cylinder(d1 = 3.2, d2 = 6, h = 3, $fn=20);
            }
        }
    }
    
    // LED ring support rim
    translate([plate_width/2, plate_depth/2, top_plate_height - 4])
        difference() {
            cylinder(d = xvf3800_led_ring_outer + 8, h = 2, $fn=80);
            translate([0, 0, -1])
                cylinder(d = xvf3800_led_ring_outer + 2, h = 4, $fn=80);
        }
}

// ============================================
// LED RING DIFFUSER INSERT
// ============================================

module led_diffuser_ring() {
    // Print in translucent/white filament
    difference() {
        cylinder(d = xvf3800_led_ring_outer + 3, h = 3, $fn=80);
        translate([0, 0, -1])
            cylinder(d = xvf3800_led_ring_dia - 2, h = 5, $fn=80);
        
        // Segmented look (optional)
        for (i = [0:11]) {
            rotate([0, 0, i * 30])
                translate([xvf3800_led_ring_dia/2 + 2, 0, -1])
                    cube([8, 1, 5]);
        }
    }
}

// ============================================
// RENDER
// ============================================

// Main body
color("DarkSlateGray") main_body_xvf3800();

// Top plate
translate([ext_width + 30, 0, 0])
    color("SlateGray") top_plate_xvf3800();

// LED diffuser ring (optional)
translate([ext_width + 30, ext_depth + 30, 0])
    color("White", 0.7) led_diffuser_ring();

// ============================================
// ASSEMBLED VIEW
// ============================================
/*
color("DarkSlateGray", 0.9) main_body_xvf3800();
translate([wall/2 + tol, wall/2 + tol, ext_height - top_plate_height])
    color("SlateGray", 0.9) top_plate_xvf3800();
*/

echo("=== XVF3800 CUBE DESIGN ===");
echo("External:", ext_width, "x", ext_depth, "x", ext_height, "mm");
echo("For circular XVF3800 board diameter:", xvf3800_diameter, "mm");
echo("Internal volume: ~", (ext_width-2*wall)*(ext_depth-2*wall)*(ext_height-top_plate_height-baffle_wall)/1000000, "L");
