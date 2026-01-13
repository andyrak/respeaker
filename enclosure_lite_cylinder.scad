// Voice Assistant Speaker Enclosure - CYLINDRICAL DOWNFIRING
// Sleek cylindrical design with 360° sound dispersion
// For: ReSpeaker Lite + Dayton Audio ND91-4 + TPA3116D2 Amp

// ============================================
// DESIGN CONCEPT
// ============================================
// - Speaker fires downward into acoustic chamber
// - Sound exits through gap around base (360° dispersion)
// - Electronics in middle section
// - ReSpeaker/mic array on top
// - Similar aesthetic to Echo Studio / HomePod

// ============================================
// PARAMETRIC DIMENSIONS
// ============================================

// Main cylinder
ext_diameter = 125;         // External diameter
ext_height = 175;           // Total height
wall = 4;                   // Wall thickness

// Aesthetic curves
top_dome_height = 15;       // Domed top
base_taper = 10;            // Base tapers slightly inward
lip_height = 3;             // Decorative lip

// Sound dispersion gap
base_gap = 18;              // Height of sound exit gap
base_inner_diameter = 95;   // Inner support cylinder diameter
base_feet_count = 3;        // Number of support feet
base_feet_width = 20;       // Width of each foot

// Driver: Dayton Audio ND91-4 (downfiring)
driver_cutout = 86;
driver_od = 104;
driver_screw_circle = 95;
driver_screw_dia = 3.5;
driver_recess = 4;          // Recess for flush mount

// Driver baffle (internal platform)
baffle_height = base_gap + 8;   // Height of driver platform from ground
baffle_thickness = 6;

// ReSpeaker Lite
respeaker_length = 88;
respeaker_width = 37;

// Top plate
top_plate_height = 12;
top_recess_depth = 6;

// Buttons
button_dia = 8;
button_spacing = 14;

// Electronics bay
electronics_bay_height = 60;    // Space for amp + buck converter

// Ventilation
vent_slot_width = 3;
vent_slot_length = 30;
vent_count = 8;

// Power/audio connectors
barrel_jack_dia = 8;
barrel_jack_height = ext_height - 50;

// Tolerance
tol = 0.3;

// Quality
$fn = 80;

// ============================================
// CALCULATED VALUES
// ============================================

int_diameter = ext_diameter - 2*wall;
int_radius = int_diameter / 2;
ext_radius = ext_diameter / 2;

// Internal volume (rough calculation)
acoustic_chamber_height = ext_height - base_gap - top_plate_height - baffle_thickness - electronics_bay_height;
internal_volume_L = (PI * pow(int_radius, 2) * acoustic_chamber_height) / 1000000;

echo("=== CYLINDRICAL DOWNFIRING DESIGN ===");
echo("External diameter:", ext_diameter, "mm");
echo("External height:", ext_height, "mm");
echo("Estimated internal volume:", internal_volume_L, "L");

// ============================================
// MODULES
// ============================================

// Domed cylinder top
module domed_top(diameter, dome_h) {
    scale([1, 1, dome_h / (diameter/4)])
        difference() {
            sphere(d = diameter, $fn=100);
            translate([0, 0, -diameter/2])
                cube([diameter + 10, diameter + 10, diameter], center=true);
        }
}

// Tapered cylinder section
module tapered_cylinder(d_top, d_bottom, h) {
    cylinder(d1 = d_bottom, d2 = d_top, h = h, $fn=100);
}

// Support feet for base
module base_foot(width, depth, height) {
    hull() {
        translate([0, -width/2, 0])
            cylinder(d = depth, h = height, $fn=30);
        translate([0, width/2, 0])
            cylinder(d = depth, h = height, $fn=30);
    }
}

// Elongated slot
module slot(length, width, depth) {
    hull() {
        translate([-length/2 + width/2, 0, 0])
            cylinder(d = width, h = depth, $fn=25);
        translate([length/2 - width/2, 0, 0])
            cylinder(d = width, h = depth, $fn=25);
    }
}

// ============================================
// MAIN BODY
// ============================================

module main_body_cylinder() {
    difference() {
        union() {
            // Main cylinder with slight taper at base
            hull() {
                // Top section (full diameter)
                translate([0, 0, base_gap + base_taper])
                    cylinder(d = ext_diameter, h = ext_height - base_gap - base_taper - top_plate_height);
                
                // Base section (slightly tapered)
                translate([0, 0, base_gap])
                    cylinder(d = ext_diameter - base_taper, h = base_taper);
            }
            
            // Decorative lip near top
            translate([0, 0, ext_height - top_plate_height - lip_height - 10])
                difference() {
                    cylinder(d = ext_diameter + 2, h = lip_height, $fn=100);
                    translate([0, 0, -1])
                        cylinder(d = ext_diameter - 4, h = lip_height + 2, $fn=100);
                }
            
            // Base support feet (spanning the gap)
            for (i = [0:base_feet_count-1]) {
                rotate([0, 0, i * (360/base_feet_count) + 60])
                    translate([ext_diameter/2 - 15, 0, 0])
                        base_foot(base_feet_width, 15, base_gap);
            }
            
            // Inner support ring at base (connects feet, holds baffle)
            cylinder(d = base_inner_diameter + 10, h = base_gap, $fn=80);
        }
        
        // Hollow out main cavity
        translate([0, 0, baffle_height + baffle_thickness])
            cylinder(d = int_diameter, h = ext_height, $fn=100);
        
        // Hollow out base support ring (leave enough for baffle mount)
        translate([0, 0, -1])
            cylinder(d = base_inner_diameter - 10, h = base_gap + baffle_thickness + 2, $fn=80);
        
        // Sound exit channels between feet
        for (i = [0:base_feet_count-1]) {
            rotate([0, 0, i * (360/base_feet_count) + 60 + (360/base_feet_count/2)])
                translate([0, 0, 0])
                    rotate([0, 0, 0])
                        intersection() {
                            difference() {
                                cylinder(d = ext_diameter + 10, h = base_gap - 3, $fn=80);
                                cylinder(d = base_inner_diameter, h = base_gap, $fn=80);
                            }
                            // Limit to sector
                            rotate([0, 0, -(360/base_feet_count)/2 + 10])
                                cube([ext_diameter, ext_diameter, base_gap], center=false);
                        }
        }
        
        // Top plate recess
        translate([0, 0, ext_height - top_plate_height])
            cylinder(d = int_diameter + tol, h = top_plate_height + 1, $fn=100);
        
        // Locating lip recess for top plate
        translate([0, 0, ext_height - top_plate_height - top_recess_depth])
            cylinder(d = int_diameter - 10, h = top_recess_depth + 1, $fn=100);
        
        // Ventilation slots (upper area for electronics cooling)
        for (i = [0:vent_count-1]) {
            rotate([0, 0, i * (360/vent_count)])
                translate([ext_radius - wall/2, 0, ext_height - top_plate_height - electronics_bay_height/2])
                    rotate([0, 90, 0])
                        slot(vent_slot_length, vent_slot_width, wall + 2);
        }
        
        // Power barrel jack hole
        translate([ext_radius - wall/2, 0, barrel_jack_height])
            rotate([0, 90, 0])
                cylinder(d = barrel_jack_dia, h = wall + 2, center=true, $fn=30);
        
        // USB access hole (opposite side)
        rotate([0, 0, 180])
            translate([ext_radius - wall/2, 0, barrel_jack_height - 15])
                rotate([0, 90, 0])
                    slot(12, 8, wall + 2);
    }
}

// ============================================
// DRIVER BAFFLE (internal part)
// ============================================

module driver_baffle() {
    difference() {
        union() {
            // Main baffle platform
            cylinder(d = base_inner_diameter - 2, h = baffle_thickness, $fn=80);
            
            // Reinforcement ring
            translate([0, 0, baffle_thickness])
                difference() {
                    cylinder(d = driver_od + 15, h = 4, $fn=80);
                    translate([0, 0, -1])
                        cylinder(d = driver_od - 5, h = 6, $fn=80);
                }
        }
        
        // Driver cutout (fires downward)
        translate([0, 0, -1])
            cylinder(d = driver_cutout, h = baffle_thickness + 10, $fn=100);
        
        // Driver recess
        translate([0, 0, baffle_thickness - driver_recess])
            cylinder(d = driver_od + 1, h = driver_recess + 1, $fn=100);
        
        // Screw holes
        for (angle = [45, 135, 225, 315]) {
            translate([
                (driver_screw_circle/2) * cos(angle),
                (driver_screw_circle/2) * sin(angle),
                -1
            ])
                cylinder(d = driver_screw_dia, h = baffle_thickness + 10, $fn=20);
        }
    }
}

// ============================================
// TOP PLATE
// ============================================

module top_plate_cylinder() {
    plate_dia = int_diameter - tol;
    
    difference() {
        union() {
            // Main plate with domed top
            cylinder(d = plate_dia, h = top_plate_height - top_dome_height/2, $fn=100);
            
            // Domed top
            translate([0, 0, top_plate_height - top_dome_height/2])
                domed_top(plate_dia, top_dome_height);
            
            // Locating ring
            translate([0, 0, -top_recess_depth + 1])
                cylinder(d = int_diameter - 10 - tol, h = top_recess_depth, $fn=80);
        }
        
        // ReSpeaker pocket (rectangular in circular plate)
        translate([-respeaker_length/2, -respeaker_width/2, top_plate_height - 5])
            cube([respeaker_length, respeaker_width, 10]);
        
        // Mic array - central elongated slot
        translate([0, 0, -top_recess_depth])
            slot(50, 10, top_plate_height + top_dome_height);
        
        // Additional mic ports
        for (angle = [60, -60]) {
            rotate([0, 0, angle])
                translate([25, 0, -top_recess_depth])
                    cylinder(d = 5, h = top_plate_height + top_dome_height, $fn=20);
        }
        
        // Mute button (front-ish position)
        rotate([0, 0, -20])
            translate([30, 0, 0]) {
                translate([0, 0, -top_recess_depth - 1])
                    cylinder(d = button_dia, h = top_plate_height + top_dome_height + 2, $fn=25);
                // Button ring recess
                translate([0, 0, top_plate_height])
                    cylinder(d = button_dia + 5, h = top_dome_height, $fn=30);
            }
        
        // User button
        rotate([0, 0, 20])
            translate([30, 0, 0]) {
                translate([0, 0, -top_recess_depth - 1])
                    cylinder(d = button_dia, h = top_plate_height + top_dome_height + 2, $fn=25);
                translate([0, 0, top_plate_height])
                    cylinder(d = button_dia + 5, h = top_dome_height, $fn=30);
            }
        
        // LED ring (around center)
        translate([0, 0, top_plate_height - 3])
            difference() {
                cylinder(d = 45, h = top_dome_height + 5, $fn=60);
                cylinder(d = 38, h = top_dome_height + 5, $fn=60);
            }
        
        // Mounting screw holes
        for (angle = [0, 90, 180, 270]) {
            rotate([0, 0, angle])
                translate([plate_dia/2 - 12, 0, -top_recess_depth - 1]) {
                    cylinder(d = 3.2, h = top_plate_height + 2, $fn=20);
                    // Countersink from bottom
                    cylinder(d1 = 7, d2 = 3.2, h = 3, $fn=20);
                }
        }
    }
}

// ============================================
// ELECTRONICS SHELF (internal)
// ============================================

module electronics_shelf() {
    shelf_dia = int_diameter - 5;
    
    difference() {
        union() {
            // Main shelf
            cylinder(d = shelf_dia, h = 4, $fn=80);
            
            // Amp board standoffs
            for (angle = [30, 150]) {
                rotate([0, 0, angle])
                    for (r = [15, 35])
                        translate([r, 0, 0])
                            difference() {
                                cylinder(d = 8, h = 20, $fn=20);
                                translate([0, 0, -1])
                                    cylinder(d = 2.5, h = 22, $fn=15);
                            }
            }
        }
        
        // Center opening for wires
        cylinder(d = 40, h = 10, $fn=50);
        
        // Weight reduction cutouts
        for (angle = [0:60:359]) {
            rotate([0, 0, angle + 30])
                translate([shelf_dia/2 - 15, 0, -1])
                    cylinder(d = 15, h = 6, $fn=30);
        }
    }
}

// ============================================
// RENDER
// ============================================

// Main body
color("DarkSlateGray") main_body_cylinder();

// Driver baffle (positioned in base)
translate([0, 0, base_gap])
    color("DimGray") driver_baffle();

// Top plate (offset for viewing)
translate([ext_diameter + 40, 0, 0])
    color("SlateGray") top_plate_cylinder();

// Electronics shelf (offset for viewing)
translate([0, ext_diameter + 40, 0])
    color("Gray") electronics_shelf();

// ============================================
// ASSEMBLED VIEW (uncomment)
// ============================================
/*
color("DarkSlateGray", 0.85) main_body_cylinder();

// Internal baffle
translate([0, 0, base_gap])
    color("DimGray") driver_baffle();

// Electronics shelf (positioned above driver chamber)
translate([0, 0, baffle_height + baffle_thickness + acoustic_chamber_height - 5])
    color("Gray", 0.7) electronics_shelf();

// Top plate in position
translate([0, 0, ext_height - top_plate_height])
    color("SlateGray", 0.9) top_plate_cylinder();

// Ghost driver for reference
%translate([0, 0, base_gap + baffle_thickness - 63])
    cylinder(d = 104, h = 63, $fn=60);
*/

// ============================================
// PRINT NOTES
// ============================================

/*
PRINTING THE CYLINDRICAL DESIGN:

1. MAIN BODY:
   - Print upright (feet on build plate)
   - Supports needed for:
     * Internal overhangs
     * Barrel jack hole
     * Vent slots
   - Use tree supports for easier removal
   - Layer height: 0.2mm
   - Infill: 20-25%
   - Walls: 3-4 perimeters

2. DRIVER BAFFLE:
   - Print flat (driver opening up)
   - No supports needed
   - Higher infill (40%) for rigidity
   
3. TOP PLATE:
   - Print dome-side down
   - Supports for dome and button holes
   - Or split into two parts
   
4. ELECTRONICS SHELF:
   - Print flat
   - No supports
   
ASSEMBLY:
1. Install driver in baffle (facing down)
2. Drop baffle into base support ring
3. Route speaker wires up through center
4. Install electronics shelf
5. Mount amp and buck converter
6. Wire everything
7. Install ReSpeaker in top plate
8. Press-fit or screw top plate in place

ACOUSTIC NOTES:
- The downfiring design with 360° dispersion works well for room-filling sound
- Add damping material in the upper chamber
- Ensure the base gap is not obstructed
- The design creates a natural bass reflex effect through the base gap
*/
