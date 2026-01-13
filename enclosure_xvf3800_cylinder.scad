// Voice Assistant Speaker Enclosure - CYLINDRICAL DOWNFIRING
// For: ReSpeaker XMOS XVF3800 (Circular 4-Mic Array)
// + Dayton Audio ND91-4 + TPA3116D2 Amp

// ============================================
// DESIGN NOTES: XVF3800 + CYLINDER = PERFECT MATCH
// ============================================
// The circular XVF3800 board is ideal for a cylindrical enclosure:
// - 4 mics in circular pattern = true 360° pickup
// - 12 RGB LEDs in ring = beautiful illumination effect
// - Beamforming + DoA = can indicate voice direction
// - This design fully exploits the XVF3800's capabilities

// ============================================
// PARAMETRIC DIMENSIONS
// ============================================

// Main cylinder
ext_diameter = 130;             // External diameter
ext_height = 180;               // Total height
wall = 4;

// Aesthetic curves
top_dome_height = 18;           // Domed top
base_taper = 12;
lip_height = 3;

// Sound dispersion gap
base_gap = 20;
base_inner_diameter = 100;
base_feet_count = 3;
base_feet_width = 22;

// Driver: Dayton Audio ND91-4 (downfiring)
driver_cutout = 86;
driver_od = 104;
driver_screw_circle = 95;
driver_screw_dia = 3.5;
driver_recess = 4;

// Driver baffle
baffle_height = base_gap + 10;
baffle_thickness = 6;

// ReSpeaker XVF3800 (Circular board)
xvf3800_diameter = 72;          // Board diameter
xvf3800_height = 18;            // Height with XIAO ESP32S3
xvf3800_led_ring_inner = 56;    // LED ring inner diameter
xvf3800_led_ring_outer = 68;    // LED ring outer diameter
xvf3800_mic_ring_dia = 50;      // Mic positions diameter

// Top plate
top_plate_height = 15;
top_recess_depth = 8;

// Buttons
mute_button_dia = 10;
reset_button_dia = 6;

// Electronics bay
electronics_bay_height = 65;

// Ventilation
vent_slot_width = 3;
vent_slot_length = 35;
vent_count = 12;

// Connectors
barrel_jack_dia = 8;
barrel_jack_height = ext_height - 55;
usb_c_width = 12;
usb_c_height = 5;

// Tolerance
tol = 0.3;

// Quality
$fn = 100;

// ============================================
// CALCULATED VALUES
// ============================================

int_diameter = ext_diameter - 2*wall;
int_radius = int_diameter / 2;
ext_radius = ext_diameter / 2;

acoustic_chamber_height = ext_height - base_gap - top_plate_height - baffle_thickness - electronics_bay_height;
internal_volume_L = (PI * pow(int_radius, 2) * acoustic_chamber_height) / 1000000;

echo("=== XVF3800 CYLINDRICAL DOWNFIRING DESIGN ===");
echo("External diameter:", ext_diameter, "mm");
echo("External height:", ext_height, "mm");
echo("Estimated internal volume:", internal_volume_L, "L");
echo("Perfect match for circular XVF3800 board!");

// ============================================
// MODULES
// ============================================

module domed_top(diameter, dome_h) {
    scale([1, 1, dome_h / (diameter/4)])
        difference() {
            sphere(d = diameter, $fn=120);
            translate([0, 0, -diameter/2])
                cube([diameter + 10, diameter + 10, diameter], center=true);
        }
}

module tapered_cylinder(d_top, d_bottom, h) {
    cylinder(d1 = d_bottom, d2 = d_top, h = h, $fn=120);
}

module base_foot(width, depth, height) {
    hull() {
        translate([0, -width/2, 0])
            cylinder(d = depth, h = height, $fn=30);
        translate([0, width/2, 0])
            cylinder(d = depth, h = height, $fn=30);
    }
}

module slot(length, width, depth) {
    hull() {
        translate([-length/2 + width/2, 0, 0])
            cylinder(d = width, h = depth, $fn=25);
        translate([length/2 - width/2, 0, 0])
            cylinder(d = width, h = depth, $fn=25);
    }
}

// LED ring channel
module led_ring_channel(outer_d, inner_d, depth) {
    difference() {
        cylinder(d = outer_d, h = depth, $fn=100);
        translate([0, 0, -1])
            cylinder(d = inner_d, h = depth + 2, $fn=100);
    }
}

// ============================================
// MAIN BODY
// ============================================

module main_body_xvf3800_cylinder() {
    difference() {
        union() {
            // Main cylinder with elegant taper
            hull() {
                // Top section (full diameter)
                translate([0, 0, base_gap + base_taper])
                    cylinder(d = ext_diameter, h = ext_height - base_gap - base_taper - top_plate_height, $fn=120);
                
                // Base section (tapered)
                translate([0, 0, base_gap])
                    cylinder(d = ext_diameter - base_taper, h = base_taper, $fn=120);
            }
            
            // Decorative accent ring near top
            translate([0, 0, ext_height - top_plate_height - 12])
                difference() {
                    cylinder(d = ext_diameter + 3, h = lip_height, $fn=120);
                    translate([0, 0, -1])
                        cylinder(d = ext_diameter - 2, h = lip_height + 2, $fn=120);
                }
            
            // Base support feet
            for (i = [0:base_feet_count-1]) {
                rotate([0, 0, i * (360/base_feet_count) + 60])
                    translate([ext_diameter/2 - 18, 0, 0])
                        base_foot(base_feet_width, 18, base_gap);
            }
            
            // Inner support ring
            cylinder(d = base_inner_diameter + 12, h = base_gap, $fn=100);
        }
        
        // Hollow main cavity
        translate([0, 0, baffle_height + baffle_thickness])
            cylinder(d = int_diameter, h = ext_height, $fn=120);
        
        // Hollow base support ring
        translate([0, 0, -1])
            cylinder(d = base_inner_diameter - 12, h = base_gap + baffle_thickness + 2, $fn=100);
        
        // Sound exit channels between feet (elegant arches)
        for (i = [0:base_feet_count-1]) {
            rotate([0, 0, i * (360/base_feet_count) + 60 + (360/base_feet_count/2)])
                intersection() {
                    difference() {
                        cylinder(d = ext_diameter + 10, h = base_gap - 3, $fn=100);
                        cylinder(d = base_inner_diameter + 8, h = base_gap, $fn=100);
                    }
                    rotate([0, 0, -(360/base_feet_count)/2 + 12])
                        cube([ext_diameter, ext_diameter, base_gap], center=false);
                }
        }
        
        // Top plate recess
        translate([0, 0, ext_height - top_plate_height])
            cylinder(d = int_diameter + tol, h = top_plate_height + 1, $fn=120);
        
        // Locating lip recess
        translate([0, 0, ext_height - top_plate_height - top_recess_depth])
            cylinder(d = int_diameter - 12, h = top_recess_depth + 1, $fn=100);
        
        // Ventilation slots (elegant vertical slits)
        for (i = [0:vent_count-1]) {
            rotate([0, 0, i * (360/vent_count)])
                translate([ext_radius - wall/2, 0, ext_height - top_plate_height - electronics_bay_height/2])
                    rotate([0, 90, 0])
                        slot(vent_slot_length, vent_slot_width, wall + 2);
        }
        
        // Power barrel jack
        translate([ext_radius - wall/2, 0, barrel_jack_height])
            rotate([0, 90, 0])
                cylinder(d = barrel_jack_dia, h = wall + 2, center=true, $fn=30);
        
        // USB-C access (for XVF3800 USB port) - opposite side
        rotate([0, 0, 180])
            translate([ext_radius - wall/2, 0, barrel_jack_height - 18])
                rotate([0, 90, 0])
                    slot(usb_c_width, usb_c_height + 2, wall + 2);
        
        // 3.5mm audio jack access (XVF3800 has this)
        rotate([0, 0, 90])
            translate([ext_radius - wall/2, 0, barrel_jack_height - 35])
                rotate([0, 90, 0])
                    cylinder(d = 8, h = wall + 2, center=true, $fn=25);
    }
}

// ============================================
// DRIVER BAFFLE
// ============================================

module driver_baffle_xvf3800() {
    difference() {
        union() {
            // Main baffle
            cylinder(d = base_inner_diameter - 4, h = baffle_thickness, $fn=100);
            
            // Reinforcement ring
            translate([0, 0, baffle_thickness])
                difference() {
                    cylinder(d = driver_od + 16, h = 4, $fn=100);
                    translate([0, 0, -1])
                        cylinder(d = driver_od - 6, h = 6, $fn=100);
                }
        }
        
        // Driver cutout
        translate([0, 0, -1])
            cylinder(d = driver_cutout, h = baffle_thickness + 10, $fn=120);
        
        // Driver recess
        translate([0, 0, baffle_thickness - driver_recess])
            cylinder(d = driver_od + 1, h = driver_recess + 1, $fn=120);
        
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
// TOP PLATE - SHOWCASES THE LED RING
// ============================================

module top_plate_xvf3800_cylinder() {
    plate_dia = int_diameter - tol;
    
    difference() {
        union() {
            // Main plate
            cylinder(d = plate_dia, h = top_plate_height - top_dome_height/2, $fn=120);
            
            // Elegant domed top
            translate([0, 0, top_plate_height - top_dome_height/2])
                domed_top(plate_dia, top_dome_height);
            
            // Locating ring
            translate([0, 0, -top_recess_depth + 1])
                cylinder(d = int_diameter - 12 - tol, h = top_recess_depth, $fn=100);
        }
        
        // XVF3800 circular board pocket
        translate([0, 0, top_plate_height - 6])
            cylinder(d = xvf3800_diameter + 2, h = 10, $fn=100);
        
        // LED RING WINDOW - The star feature!
        // This creates a beautiful illuminated ring effect
        translate([0, 0, -top_recess_depth - 1])
            led_ring_channel(xvf3800_led_ring_outer + 6, xvf3800_led_ring_inner - 6, 
                            top_plate_height + top_dome_height + 2);
        
        // Central mic array opening
        translate([0, 0, -top_recess_depth - 1])
            cylinder(d = xvf3800_mic_ring_dia + 8, h = top_plate_height + top_dome_height + 2, $fn=80);
        
        // Additional acoustic ports for each mic (subtle)
        for (angle = [0, 90, 180, 270]) {
            translate([
                (xvf3800_mic_ring_dia/2) * cos(angle),
                (xvf3800_mic_ring_dia/2) * sin(angle),
                -top_recess_depth - 1
            ])
                cylinder(d = 5, h = top_plate_height + top_dome_height + 2, $fn=20);
        }
        
        // Mute button (prominent, easy to find)
        translate([xvf3800_diameter/2 + 5, 0, 0]) {
            translate([0, 0, -top_recess_depth - 1])
                cylinder(d = mute_button_dia, h = top_plate_height + top_dome_height + 2, $fn=30);
            // Tactile ring
            translate([0, 0, top_plate_height])
                cylinder(d = mute_button_dia + 6, h = top_dome_height, $fn=35);
        }
        
        // Reset button (small, recessed - needs pin to press)
        translate([-(xvf3800_diameter/2 + 5), 0, -top_recess_depth - 1])
            cylinder(d = reset_button_dia, h = top_plate_height + 5, $fn=20);
        
        // Mounting screws (hidden under dome curve)
        for (angle = [45, 135, 225, 315]) {
            translate([
                (plate_dia/2 - 15) * cos(angle),
                (plate_dia/2 - 15) * sin(angle),
                -top_recess_depth - 1
            ]) {
                cylinder(d = 3.2, h = top_plate_height + 2, $fn=20);
                cylinder(d1 = 7, d2 = 3.2, h = 3, $fn=20);
            }
        }
    }
    
    // LED ring support ridge (holds diffuser)
    translate([0, 0, top_plate_height - 5])
        difference() {
            cylinder(d = xvf3800_led_ring_outer + 10, h = 2, $fn=100);
            translate([0, 0, -1])
                cylinder(d = xvf3800_led_ring_outer + 4, h = 4, $fn=100);
        }
}

// ============================================
// LED RING DIFFUSER - BEAUTIFUL GLOW EFFECT
// ============================================

module led_ring_diffuser_xvf3800() {
    // Print in translucent white or frosted clear
    difference() {
        cylinder(d = xvf3800_led_ring_outer + 5, h = 4, $fn=100);
        translate([0, 0, -1])
            cylinder(d = xvf3800_led_ring_inner - 4, h = 6, $fn=100);
        
        // Subtle segmentation for 12 LEDs
        for (i = [0:11]) {
            rotate([0, 0, i * 30 + 15])
                translate([(xvf3800_led_ring_inner + xvf3800_led_ring_outer)/4, 0, 1])
                    cube([10, 0.5, 4], center=true);
        }
    }
}

// ============================================
// ELECTRONICS SHELF
// ============================================

module electronics_shelf_xvf3800() {
    shelf_dia = int_diameter - 6;
    
    difference() {
        union() {
            // Main shelf
            cylinder(d = shelf_dia, h = 4, $fn=100);
            
            // Amp board standoffs
            for (angle = [30, 150]) {
                rotate([0, 0, angle])
                    for (r = [18, 40])
                        translate([r, 0, 0])
                            difference() {
                                cylinder(d = 8, h = 22, $fn=20);
                                translate([0, 0, -1])
                                    cylinder(d = 2.5, h = 24, $fn=15);
                            }
            }
            
            // Buck converter mount area
            rotate([0, 0, 270])
                translate([25, 0, 0])
                    difference() {
                        cylinder(d = 30, h = 8, $fn=30);
                        translate([0, 0, 4])
                            cylinder(d = 25, h = 5, $fn=30);
                    }
        }
        
        // Center wire routing hole
        cylinder(d = 45, h = 10, $fn=60);
        
        // Weight reduction
        for (angle = [0:45:359]) {
            rotate([0, 0, angle + 22.5])
                translate([shelf_dia/2 - 18, 0, -1])
                    cylinder(d = 18, h = 6, $fn=25);
        }
    }
}

// ============================================
// RENDER
// ============================================

// Main body
color("DarkSlateGray") main_body_xvf3800_cylinder();

// Driver baffle
translate([0, 0, base_gap])
    color("DimGray") driver_baffle_xvf3800();

// Top plate
translate([ext_diameter + 50, 0, 0])
    color("SlateGray") top_plate_xvf3800_cylinder();

// LED diffuser ring
translate([ext_diameter + 50, ext_diameter + 30, 0])
    color("White", 0.6) led_ring_diffuser_xvf3800();

// Electronics shelf
translate([0, ext_diameter + 50, 0])
    color("Gray") electronics_shelf_xvf3800();

// ============================================
// ASSEMBLED VIEW
// ============================================
/*
color("DarkSlateGray", 0.85) main_body_xvf3800_cylinder();

translate([0, 0, base_gap])
    color("DimGray") driver_baffle_xvf3800();

translate([0, 0, baffle_height + baffle_thickness + acoustic_chamber_height - 5])
    color("Gray", 0.7) electronics_shelf_xvf3800();

translate([0, 0, ext_height - top_plate_height])
    color("SlateGray", 0.9) top_plate_xvf3800_cylinder();

// Ghost XVF3800 board
%translate([0, 0, ext_height - top_plate_height + top_plate_height - 8])
    cylinder(d = xvf3800_diameter, h = xvf3800_height, $fn=60);
*/

// ============================================
// PRINT & ASSEMBLY NOTES
// ============================================
/*
XVF3800 CYLINDRICAL DESIGN - PRINT NOTES:

The XVF3800's circular form factor makes this the ideal enclosure!

1. MAIN BODY:
   - Print upright (feet on build plate)
   - Tree supports for internal overhangs
   - Layer height: 0.2mm
   - Infill: 25%
   - Walls: 4 perimeters

2. TOP PLATE:
   - Print dome-side down for best surface
   - Supports for button holes and LED ring window
   - The LED ring window can be printed with support interface
   
3. LED DIFFUSER RING:
   - Print in translucent white PETG or clear
   - 100% infill for best light diffusion
   - 0.1mm layer height for smooth finish

4. DRIVER BAFFLE:
   - Print flat, higher infill (40%)

5. ELECTRONICS SHELF:
   - Print flat, standard settings

ASSEMBLY ORDER:
1. Install driver in baffle
2. Insert baffle into base ring
3. Route speaker wires up
4. Install electronics shelf
5. Mount TPA3116D2 and buck converter
6. Wire: 12V split to amp + buck (5V) → XVF3800
7. Connect XVF3800 audio out (3.5mm or I2S) to amp
8. Connect amp → driver
9. Insert LED diffuser ring
10. Place XVF3800 in top plate pocket
11. Attach top plate with screws

WIRING FOR XVF3800:
- XVF3800 has onboard 3.5mm jack AND JST speaker connector
- Can use either for audio output to the amp
- USB-C for power (5V) OR use the 5V pad
- I2S available if using with XIAO ESP32S3

LED RING EFFECT:
- The 12 WS2812 LEDs create stunning effects
- DoA mode shows voice direction!
- Can be controlled via XIAO ESP32S3
*/
