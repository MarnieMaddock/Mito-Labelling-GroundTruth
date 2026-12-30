/*
============================================================
MITOCHONDRIAL MORPHOLOGY ANNOTATION FOR FIJI
============================================================

Author: Marnie Maddock
Version: 1.0.0
Institution: University of Wollongong
Contact: mmaddock@uow.edu.au; mlm715@uowmail.edu.au

DESCRIPTION
-----------
A semi-automated Fiji/ImageJ macro for manual mitochondrial
morphology annotation and ground-truth dataset generation.

The macro sequentially displays individual mitochondrial
objects, collects user-defined morphology classifications,
and exports annotations alongside geometric measurements.

INPUT
-----
A pre-segmented, two-dimensional binary mitochondrial image
with foreground mitochondria on a black background.

MORPHOLOGY CLASSES
------------------
p = Punctate
s = Swollen
r = Rod
n = Network

Objects that cannot be confidently classified may be left
unlabelled.

OUTPUT
------
CSV file containing particle measurements and manually
assigned mitochondrial morphology labels.

REQUIREMENTS
------------
- Fiji/ImageJ
- Analyze Skeleton (2D/3D) plugin

APPLICATIONS
------------
- Ground-truth dataset generation for supervised machine learning
- Inter-annotator agreement analysis


============================================================
*/

// Check if an image is open
if (nImages() == 0) {
    waitForUser("No image is open. Please open an image and re-run the macro.");
    exit();
}

//save original title
	og_title = getTitle();
	// Remove the ".tif" if it exists in the title (prevents double .tif extension)
	cleanTitle = replace(og_title, ".tif", "");
	
	//Dialog box to save user name
	Dialog.create("Write Your Name");
	DDialog.addString("Annotator name or ID", "Marnie");
	Dialog.show();

	user_name = Dialog.getString();
	
	//Duplicate Image and save name of duplicate. This image is used for analyze particles
	run("Duplicate...", " ");
	wait(1000);
	dupe_title = getTitle();
	
	// ===== Skeletonization & Topology Tagging =====
	selectWindow(og_title);
	// Convert the binary image to its skeleton
	run("Skeletonize");
	// Analyze the skeleton in 2D/3D, calculate metrics, and display tagged result
	run("Analyze Skeleton (2D/3D)", "prune=none calculate display");
	
	// save widnow name
	skeleton_title = getTitle();

	// Keep Skeleton Results
	selectWindow("Results");
	IJ.renameResults("Skeleton results");
	wait(500); //pause to ensure rename completes
	
   	// ===== Extract & Save Skeleton ROIs =====
   	// turn each connected skeleton segment (or “label”) into its own ROI
    // Select all pixels in the skeleton image
	run("Select All");
	// Compute statistics over the entire selection to get max value
	getStatistics(area, mean, min, max, std, histogram);
		
	for (b = 1; b < max+1; b++) { //loop through pixel 1 to max
		 setThreshold(b-0.5 , b+0.5); // select only integers
		 run("Create Selection"); // create ROI
		 roiManager("Add"); //save to manager
	}

	// Display all ROIs with their labels overlaid
	roiManager("Show All with labels");
	wait(500); // pause for ROI to catch up
	
	// === Particle Analysis on the skeletonized duplicate ===
	// Select binary window for analyze particles
	selectWindow(dupe_title);

	// Configure measurements to include all relevant shape descriptors
	run("Set Measurements...", "area centroid center perimeter bounding fit shape feret's display add redirect=None decimal=8");
	// Run particle analysis, showing the count mask, clearing previous, summarizing and adding results
	run("Analyze Particles...", "  show=[Overlay Masks] display clear add");
	wait(500); // Give Fiji time to finish the analysis

	
	// 1) Switch back to the original binary
selectWindow(skeleton_title);

// 2) (Optional) hide any old drawing
roiManager("Show None");
//run("Select All");
// 3) Pick a color for your ROIs
roiManager("Set Color", "cyan");
// 4) Draw all your skeleton ROIs, with labels
roiManager("Show All with labels");


// 4) Bring up the Results table and count rows
selectWindow("Results");
count = nResults();
if (count == 0) {
    exit("No particles detected. Ensure Analyze Particles is run successfully.");
}

// 5) Create the “Morphology” column header (only needs to run once)
setResult("Morphology", 0, "");

// Define padding (adjust as needed, e.g., 10 pixels)
padding = 10;

// Define position for image window (adjust these values as needed)
imageX = 50;   // pixels from left of the screen
imageY = 100;  // pixels from top of the screen

// 6) Loop through each ROI for zoom-in, draw, annotate, and save
for (i = 0; i < count; i++) {
    // a) Select the i-th ROI from the ROI Manager
    roiManager("Select", i);

    // b) Get its bounding box
    getSelectionBounds(x, y, w, h);
	
	// c) Expand the bounding box slightly to zoom out
	newX = maxOf(x - padding, 0);
	newY = maxOf(y - padding, 0);
	newW = minOf(w + 2 * padding, getWidth() - newX);
	newH = minOf(h + 2 * padding, getHeight() - newY);
    
    // d) Zoom to that rectangle
    //makeRectangle(x, y, w, h);
    makeRectangle(newX, newY, newW, newH);
    run("To Selection");  // zooms the view to your ROI :contentReference[oaicite:0]{index=0}
    wait(200);

// d) Bring our image window to the front
    selectWindow(skeleton_title);

setLocation(imageX, imageY);   // Moves window away from dialog


    Dialog.create("Annotate Morphology");
Dialog.addMessage("r = rod\np = punctate\ns = swollen\nn = network\nNot Sure? Leave Blank\nPress Enter or OK");
Dialog.addString("(Mitochondrion #" + (i + 1) + ")", "");
Dialog.show();
morph = Dialog.getString();

    // g) Write it back into the Results table
    setResult("Morphology", i, morph);
    updateResults();

    // h) Return to original scale before next iteration
    run("Original Scale");
}
selectWindow("Results");
dir = getDirectory("Choose Directory to Save Results");
filename = "Annotate_Results_" + user_name + "_" + cleanTitle + ".csv";
saveAs("Results", dir + filename);

close("*");
close("Skeleton results");
close("ROI Manager");
close("Results");
exit("Completed Successfully");
