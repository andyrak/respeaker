// Voice Assistant Speaker Enclosure - REFINED CUBE
// Aesthetic design with fully rounded edges and chamfers
// For: ReSpeaker Lite + Dayton Audio ND91-4 + TPA3116D2 Amp

// ============================================
// PARAMETRIC DIMENSIONS
// ============================================

// Wall thickness
wall = 4;
baffle_wall = 8;        // Thicker for driver mounting strength

// External dimensions
ext_width = 120;        // Slightly larger for better proportions
ext_depth = 120;
ext_height = 145;

// Aesthetic parameters
corner_r = 12;          // XY corner radius
edge_r = 6;             // Z edge fillet radius
top_chamfer = 3;        // Top edge chamfer
base_chamfer = 8;       // Bottom chamfer for floating look

// Driver: Dayton Audio ND91-4
driver_cutout = 86;
driver_od = 104;
driver_depth = 63;
driver_screw_circle = 95;
driver_screw_dia = 3.5;

// Grille design
grille_bar_width = 3;
grille_bar_spacing = 8;

// ReSpeaker Lite
respeaker_length = 88;
respeaker_width = 37;
respeaker_height = 12;

// Buttons
button_dia = 8;
button_spacing = 12;
button_offset_from_edge = 12;

// Electronics
amp_length = 55;
amp_width = 45;

// Connectors
barrel_jack_dia = 8;
audio_jack_dia = 7;

// Top plate
top_plate_height = 10;

// Fabric/grille frame
grille_frame_width = 8;

// Tolerance
tol = 0.3;

// ============================================
// MODULES
// ============================================

// Fully rounded box with filleted edges
module rounded_box(size, r_corner, r_edge) {
    hull() {
        for (x = [r_corner, size[0] - r_corner])
            for (y = [r_corner, size[1] - r_corner])
                for (z = [r_edge, size[2] - r_edge])
                    translate([x, y, z])
                        sphere(r = min(r_corner, r_edge), $fn=40);
        
        // Add cylinders for taller corners
        for (x = [r_corner, size[0] - r_corner])
            for (y = [r_corner, size[1] - r_corner])
                translate([x, y, r_edge])
                    cylinder(r = r_corner, h = size[2] - 2*r_edge, $fn=60);
    }
}

// Rounded box with chamfered base
module rounded_box_chamfered(size, r_corner, r_edge, base_cham) {
    hull() {
        // Main body
        translate([0, 0, base_cham])
            rounded_box([size[0], size[1], size[2] - base_cham], r_corner, r_edge);
        
        // Chamfered base (smaller footprint)
        translate([base_cham, base_cham, 0])
            rounded_box([size[0] - 2*base_cham, size[1] - 2*base_cham, base_cham + r_edge], 
                        r_corner - base_cham/2, r_edge/2);
    }
}

// Grille pattern
module grille_pattern(diameter, bar_w, bar_s) {
    intersection() {
        cylinder(d = diameter, h = 50, center = true, $fn=80);
        union() {
            for (i = [-10:10]) {
                translate([i * (bar_w + bar_s), 0, 0])
                    cube([bar_w, diameter + 10, 50], center = true);
            }
        }
    }
}

// Elegant mic slot
module mic_slot(length, width, depth) {
    hull() {
        translate([-length/2 + width/2, 0, 0])
            cylinder(d = width, h = depth, $fn=30);
        translate([length/2 - width/2, 0, 0])
            cylinder(d = width, h = depth, $fn=30);
    }
}

// ============================================
// MAIN BODY
// ============================================

module main_body_refined() {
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
        
        // Driver recess for flush mount
        translate([ext_width/2, ext_depth/2, baffle_wall - 3])
            cylinder(d = driver_od + 1, h = 4, $fn=100);
        
        // Driver screw holes with countersinks
        for (angle = [45, 135, 225, 315]) {
            translate([
                ext_width/2 + (driver_screw_circle/2) * cos(angle),
                ext_depth/2 + (driver_screw_circle/2) * sin(angle),
                -1
            ]) {
                cylinder(d = driver_screw_dia, h = baffle_wall + 2, $fn=20);
                // Countersink
                cylinder(d1 = 7, d2 = driver_screw_dia, h = 3, $fn=20);
            }
        }
        
        // Power barrel jack (rear, centered)
        translate([ext_width/2, ext_depth - wall/2, body_height - 30])
            rotate([-90, 0, 0])
                cylinder(d = barrel_jack_dia, h = wall + 2, center = true, $fn=30);
        
        // USB-C access hole (for ReSpeaker programming)
        translate([ext_width - wall/2, ext_depth/2, body_height - 20])
            rotate([0, 90, 0])
                hull() {
                    cylinder(d = 10, h = wall + 2, center = true, $fn=30);
                    translate([0, 0, 0])
                        cylinder(d = 10, h = wall + 2, center = true, $fn=30);
                }
        
        // Top plate recess
        translate([wall/2 + tol, wall/2 + tol, body_height - 6])
            rounded_box([ext_width - wall - 2*tol, ext_depth - wall - 2*tol, 7], 
                        corner_r - wall/2, 2);
    }
    
    // Internal standoffs for amp
    translate([wall + 8, wall + 8, baffle_wall])
        for (x = [0, amp_length - 5])
            for (y = [0, amp_width - 5])
                translate([x, y, 0])
                    difference() {
                        cylinder(d1 = 10, d2 = 8, h = 20, $fn=25);
                        translate([0, 0, -1])
                            cylinder(d = 2.5, h = 22, $fn=15);
                    }
    
    // Cable management clips
    translate([ext_width - wall - 15, ext_depth/2, baffle_wall])
        difference() {
            cylinder(d = 12, h = 15, $fn=25);
            translate([0, 0, 5])
                rotate([90, 0, 0])
                    cylinder(d = 6, h = 20, center = true, $fn=20);
        }
}

// ============================================
// TOP PLATE
// ============================================

module top_plate_refined() {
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
            translate([tol, tol, -5])
                rounded_box([plate_width - 2*tol, plate_depth - 2*tol, 5.5], 
                            corner_r - wall/2 - tol, 2);
        }
        
        // ReSpeaker pocket with rounded corners
        translate([plate_width/2 - respeaker_length/2, plate_depth/2 - respeaker_width/2, top_plate_height - 4])
            hull() {
                for (x = [3, respeaker_length - 3])
                    for (y = [3, respeaker_width - 3])
                        translate([x, y, 0])
                            cylinder(r = 3, h = 5, $fn=20);
            }
        
        // Mic array slot (elegant elongated opening)
        translate([plate_width/2, plate_depth/2, -1])
            mic_slot(60, 12, top_plate_height + 2);
        
        // Secondary mic openings
        translate([plate_width/2 - 30, plate_depth/2, -1])
            cylinder(d = 4, h = top_plate_height + 2, $fn=20);
        translate([plate_width/2 + 30, plate_depth/2, -1])
            cylinder(d = 4, h = top_plate_height + 2, $fn=20);
        
        // Mute button (with subtle ring recess)
        translate([plate_width/2 - respeaker_length/2 + button_offset_from_edge, plate_depth/2, 0]) {
            translate([0, 0, -6])
                cylinder(d = button_dia, h = top_plate_height + 7, $fn=25);
            translate([0, 0, top_plate_height - 1])
                cylinder(d = button_dia + 4, h = 2, $fn=30);
        }
        
        // User button
        translate([plate_width/2 - respeaker_length/2 + button_offset_from_edge + button_spacing, plate_depth/2, 0]) {
            translate([0, 0, -6])
                cylinder(d = button_dia, h = top_plate_height + 7, $fn=25);
            translate([0, 0, top_plate_height - 1])
                cylinder(d = button_dia + 4, h = 2, $fn=30);
        }
        
        // LED window (frosted diffuser area)
        translate([plate_width/2 + 20, plate_depth/2, top_plate_height - 2])
            cylinder(d = 10, h = 3, $fn=30);
        translate([plate_width/2 + 20, plate_depth/2, -6])
            cylinder(d = 6, h = top_plate_height + 5, $fn=25);
        
        // Mounting screws (hidden)
        for (pos = [[15, 15], [plate_width - 15, 15], 
                    [15, plate_depth - 15], [plate_width - 15, plate_depth - 15]]) {
            translate([pos[0], pos[1], -6]) {
                cylinder(d = 3.2, h = top_plate_height + 7, $fn=20);
                translate([0, 0, top_plate_height])
                    cylinder(d1 = 3.2, d2 = 6, h = 3, $fn=20);
            }
        }
    }
}

// ============================================
// GRILLE FRAME (clips over front)
// ============================================

module grille_frame_refined() {
    frame_size = ext_width - 2*base_chamfer;
    
    difference() {
        union() {
            // Outer frame
            difference() {
                rounded_box([frame_size, frame_size, 6], corner_r - base_chamfer/2, 2);
                translate([grille_frame_width, grille_frame_width, -1])
                    rounded_box([frame_size - 2*grille_frame_width, frame_size - 2*grille_frame_width, 8], 
                                corner_r - base_chamfer/2 - grille_frame_width, 1);
            }
            
            // Grille bars
            translate([frame_size/2, frame_size/2, 0])
                intersection() {
                    cylinder(d = frame_size - 2*grille_frame_width - 5, h = 6, $fn=80);
                    grille_pattern(frame_size, grille_bar_width, grille_bar_spacing);
                }
        }
        
        // Snap-fit clips cutouts (would add clips to body)
        for (x = [15, frame_size - 15])
            for (y = [frame_size/2])
                translate([x, y, -1])
                    cylinder(d = 4, h = 8, $fn=15);
    }
}

// ============================================
// RENDER
// ============================================

// Main body
color("SlateGray") main_body_refined();

// Top plate (offset for viewing)
translate([ext_width + 30, 0, 0])
    color("DimGray") top_plate_refined();

// Grille frame (optional)
translate([0, ext_depth + 30, 0])
    color("DarkGray") grille_frame_refined();

// ============================================
// ASSEMBLED VIEW (uncomment to see)
// ============================================
/*
color("SlateGray", 0.9) main_body_refined();
translate([wall/2 + tol, wall/2 + tol, ext_height - top_plate_height])
    color("DimGray", 0.9) top_plate_refined();
*/

echo("=== REFINED CUBE DESIGN ===");
echo("External:", ext_width, "x", ext_depth, "x", ext_height, "mm");
echo("Internal volume: ~", (ext_width-2*wall)*(ext_depth-2*wall)*(ext_height-top_plate_height-baffle_wall)/1000000, "L");
