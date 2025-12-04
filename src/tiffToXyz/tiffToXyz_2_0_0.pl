#!/usr/bin/perl

#----------
# Written by: Kalcifer Kandari
# Date: 23 June 2015 16:22:56
#----------

#---------- == Section
#========== == Function

#----------
# TIFF to XYZ
#----------
# Converts a greyscale TIFF with an alpha channel to an '.xyz' file that does not include points for pixels with a positive alpha channel.
#
# Prototype:
# perl tiffToXyz.pl … TODO
#
# TODO Function and commandline argument validation …

#----------
# Includes.
#----------
use strict;
use warnings;
use Imager;
use Imager::File::TIFF; # Install using "$ env "ARCHFLAGS=-arch x86_64" cpan -i Image::File::TIFF" on OSX Yosemite ( https://rt.cpan.org/Public/Bug/Display.html?id=88039 ).
use POSIX;
use Math::Round;
use Logging;

my $time;

#----------
# Command line arguments.
#----------
my $commandLineFileInput = $ARGV[0];
my $commandLineFileOutput = $ARGV[1];

print "\n";
logBegin("convert", "Converting TIFF file to XYZ file.");

#----------
# Open original image.
#---------- start

logBegin("open", "Opening image.");

# Open image.
my $image = Imager->new;
$image->open( file => "$commandLineFileInput" )
	or die $image->errstr;

logDone("open", " Done opening image.");

#----------
# Open original image.
#---------- end

# Get the width and height of the original image.
my ($width, $height) = ($image->getwidth, $image->getheight);

#----------
# Create the XYZ file.
#---------- start

logBegin("create", "Creating XYZ file.");

my $xyzFile = $commandLineFileOutput;

$time = getLongTime;
unless(open TIFF, '>'.$xyzFile) {
    
    die "$time Unable to create $commandLineFileOutput\n";
    
}

logDone("create", "Done creating XYZ file.");

#----------
# Create the XYZ file.
#---------- end

#----------
# The loop.
#---------- start

logBegin("loop", "Converting.");

my $r; # Red.
my $g; # Green.
my $b; # Blue.
my $a; # Alpha.

# Setup the progress logger.
my $totalLoops = $width * $height; # The total loops is the image area.
my $percent = $imageArea / 100; # How many pixels make up one percent of the image.
my $counterReset = 1000; # At what number of values to reset the counterToLog, and what number of loops to update the progress. Should be less than 1 percent
my $loopProgressArray = (
"counterTo1Percent", $percent, # Counts down from a full percent of the data.
"counterReset", $counterReset, # At what number of values to reset the counterToLog, and what number of loops to display the progress. Should be less than 1 percent
"counterToLog", $counterReset, # Counts down from $counterReset.
"progressThisTime", time
)

print TIFF "x y z\n";

# For every row starting from the bottom until it reaches the height of the original image.
for (my $y = 0; $y < $height; $y++) {
    
    # For every x coordinate starting at the left until it reaches the width of the original image.
    for (my $x = 0; $x < $width; $x++) {
        
        #----------
        # Conversion.
        #---------- start
        
        # Get the pixel from the original image.
        #
        # TODO Will this work for 16 bits per channel? …
        my $colour = $image->getpixel( x => $x, y => $y );
        ($r, $g, $b, $a) = $colour->rgba;
        # The greyscale channel is actually $r, and the alpha channel is actually $g. $b and $a are unused.
        my $greyscale = $r;
        my $alpha = $g;
        
        # If there is no alpha.
        if ($alpha == 255) {
            
            my $z = $greyscale;
            
            # TODO Write to xyz file once per certain amount of pixels, or continuously (every pixels)? … Continuously slower? …
            print TIFF "$x $y $z\n";
            
        }
        
        #----------
        # Conversion.
        #---------- end
        
        #----------
        # Progress logging.
        #---------- start
        # Display time and progress percentage.
        
        # Progress logging
        $loopProgressArray = loopProgress($loopProgressArray, $totalLoops, $percent);
        
        #----------
        # Progress logging.
        #---------- end
    }
}

logBegin("close", "Closing image.");
close TIFF;
logDone("close", "Done closing image.");

logDone("loop", "Done converting.");

#----------
# The loop.
#---------- end

logDone("convert", "Done converting TIFF file to XYZ file.");
