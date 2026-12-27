include <prpol-header.scad>

/*

================== GETTING STARTED ==================

STEP 1: Choose a part
Replace the command below with any part from the quick 
examples below, or visit prpol.org/docs for a full list.
A printable reference of the part modules and their parameters
is included with this library: manual_v1.0.0.pdf

STEP 2: Render the part
After changing a command, press F6 (or click the render
button below the viewport window) to render the part.

STEP 3: Export for 3D printing
Once you like what you see, go to:
  File > Export > Export as STL
Then save the file - it's ready to print!

*/

// Edit this line - replace with any command from below:
shell_bin();




/*
Quick Examples: 

flat_angle(angle = 120);
waffle_plate();
flat(dimensions=[5,5]);
shell_bin(dimensions=[3,4,2]);
block(dimensions=[2,2,1]);
hub();
leg_strut();
hyp_strut();

Find full documentation at prpol.org/docs

============ note on prpol-header.scad ============

The 'include <prpol-header.scad>' in line 1 of this file
makes the modules defined in the prpol
openscad library available to this file.
Without it, this file has no way of 'knowing' 
any of the prpol modules.

If you want to create another .scad file that also
uses the prpol openscad library, you will need to 
use a similar include statement. 

If you create the new .scad file somewhere other than 
the top level of the prpol-part-library folder, 
(the same location as this file)
you will have to use a relative or absolute file path to 
prpol-header.scad inside the < > symbols.

For example if you create a folder inside the
prpol-part-library folder called 'my_projects',
and you create a .scad file in it called my-robot.scad,
you could type as the first line:
'include <../prpol-header.scad>' which 
is a relative filepath, or use the absolute file path
for prpol-header.scad.
*/


