#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 6 January 2016 13:40:30
#----------

#---------- == Section
#========== == Function

#----------
# Degrees to Radians
#----------

package DegreesToRadians;

#----------
# Includes.
#----------
use strict;
use warnings;
use Math::Trig;
use Exporter;

#----------
# Export.
#----------
our @ISA = qw(Exporter);
our @EXPORT_OK = qw(degreesToRadians);
our @EXPORT = qw(degreesToRadians);

#==========
# Degrees to radians
#==========
# Convert angles in degrees into angles in radians.
#
# Prototype:
# float $radians degreesToRadians(float $degrees)
sub degreesToRadians {
    
    # Get arguments.
    my $degrees = $_[0];
    
    my $circumference; # 2 pi * radius (where the radius is 1 here).
    my $radian1; # 1 degree in radians.
    
    #----------
    # Do the conversion.
    #----------
    # Using the formula '2 * pi * r / 360 * $degrees'.
    $circumference = 2 * 3.14159265358979323846; # Get the circumference, using '2 * pi * r', where the radius is 1, so not included.
    $radian1 = $circumference / 360; # Divide the circumference by 360 to get 1 degree in radians.
    return $radian1 * $degrees;
    
}