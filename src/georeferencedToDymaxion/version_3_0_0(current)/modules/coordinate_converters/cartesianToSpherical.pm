#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 6 January 2016 13:52:58
#----------

#---------- == Section
#========== == Function

#----------
# Cartesian to Spherical
#----------

package CartesianToSpherical;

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
our @EXPORT_OK = qw(cartesianToSpherical);
our @EXPORT = qw(cartesianToSpherical);

#==========
# Cartesian to spherical
#==========
# Converts 3 cartesian coordinates into spherical polar coordinates, where the angles are given in radians.
#
# TODO Why are there 3 inputs, but only 2 outputs, what about rho? …
# TODO Why are the outputs called latitude and longitude and not rho, theta, and phi? …
# TODO Is $latitude phi, and $longitude theta, where rho is set at 1?
#
# Prototype:
# (float $longitude, float $latitude) cartesianToSphericalCoordinates(float $x, float $y, float, $z)
sub cartesianToSpherical {
    
    # Get the arguments.
    my $x = $_[0];
    my $y = $_[1];
    my $z = $_[2];
    
    my $a;
    
    #----------
    # Conversion.
    #---------- start
    # TODO How does this work? …
    
    $latitude = acos($z); # $latitude = the arc or inverse cosine of $z.
    
    # What is being determined here? The principal branch? …
    if ($x == 0 && $y >  0) { $longitude = degreesToRadians(90);  }
    if ($x == 0 && $y <  0) { $longitude = degreesToRadians(270); }
    if ($x >  0 && $y == 0) { $longitude = degreesToRadians(0);   }
    if ($x <  0 && $y == 0) { $longitude = degreesToRadians(180); }
    if ($x != 0 && $y != 0) {
        
        # Determine what $a is.
        # TODO What does $a stand for? …
        if ($x > 0 && $y > 0) { $a = degreesToRadians(0);   }
        if ($x < 0 && $y > 0) { $a = degreesToRadians(180); }
        if ($x < 0 && $y < 0) { $a = degreesToRadians(180); }
        if ($x > 0 && $y < 0) { $a = degreesToRadians(360); }
        
        $longitude = atan($y / $x) + $a; # atan is arctan which in the inverse function of tangent.
        
    }
    
    #----------
    # Conversion.
    #---------- end
    
    return ($longitude, $latitude);
    
}