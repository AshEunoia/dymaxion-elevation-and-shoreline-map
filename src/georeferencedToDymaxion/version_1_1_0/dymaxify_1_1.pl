# Originally written by Schuyler D. Erle
# Edited by  on 4 June 2015 22:07:58

#!/usr/bin/perl

use Imager;
use Imager::File::TIFF; # Install using "# env "ARCHFLAGS=-arch x86_64" cpan -i Image::File::TIFF" on OSX Yosemite (https://rt.cpan.org/Public/Bug/Display.html?id=88039).
use Geo::Dymaxion;
use strict;
use warnings;

my $cmdLnArg = $ARGV[0];

# Open original image (must be an equirectangular projection).
my $src = Imager->new;
$src->open( file => "$cmdLnArg" ) # TODO Use command line argument for filename.
	or die $src->errstr;
my ($width, $height) = ($src->getwidth, $src->getheight); # Get the width and height of the original image.

# Generate Dymaxion coordinates from dimensions of the original image.
my $dymax = Geo::Dymaxion->new( $width, $height );

# TODO What does this do?
# Create the destination image filled with white? …
my $dest = Imager->new( xsize => $width, ysize => $height );
$dest->box( xmin => 0,  ymin => 0, 
	    xmax => $width, ymax => $height,
	    color => [255, 255, 255, 0],
	    filled => 1 );

# TODO What does this do?
# Create a mask image filled with white? …
my $mask = Imager->new( xsize => $width, ysize => $height, channels => 1 );
$mask->box( xmin => 0,  ymin => 0, 
	    xmax => $width, ymax => $height,
	    color => [255],
        filled => 1 );

# TODO In order to do only part, the start and end equirectangular coordinates that are used in the loop would just need to be limited. The total combined original image dimensions would only be used by the Dymaxion coordinate convertion? … file totalx totaly boundx boundy

# For every y coordinate starting from the bottom until it reaches the height of the original image.
for (my $y = 0; $y < $height; $y++) {
    # Calculate the current equirectangular lattitude based on the height of the original image.
    my $lat    = 90 - ($y / $height) * 180;
    # For every x coordinate starting at the left until it reaches the width of the original image.
    for (my $x = 0; $x < $width; $x++) {
        # Calculate the current equirectangular longditude based on the width of the original image.
        my $lon    = ($x / $width) * 360 - 180;
        # Generate the current Dymaxion lattitude and longditude x and y based on the equirectangular lattitude and longditude.
        my ($x1, $y1) = $dymax->plot( $lat, $lon );
        
        # Get the equirectangular pixel from the original image.
        my $color = $src->getpixel( x => $x, y => $y );
        # TODO What does this do?
        # Create a box 9^2 pixels and then fill it? …
        $dest->box( xmin => $x1 - 1, ymin => $y1 - 1,
		    xmax => $x1 + 1, ymax => $y1 + 1,
		    color => $color, filled => 1 );
        # TODO What did this do?
        #$dest->circle( x =>  $x1, y => $y1, r => 1.25,
        #	       aa => 1, filled => 1, color => $color );
        # TODO What does this do?
        # Set the colour of the pixel at the Dymaxion coordinates as black, which removes the extra pixels of the box created earlier? (Bilinear interpolation? … ) …
        $mask->setpixel( x => $x1, y => $y1, color => 0 );
        # TODO What does this do?
        # Apply the mask? …
        $dest->masked( mask => $mask );
    }
}

$dest->write( file => "test.tif", tiff_compression => 'lzw' )
	or die $dest->errstr;
