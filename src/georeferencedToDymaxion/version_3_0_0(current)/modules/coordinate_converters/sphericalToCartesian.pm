#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 6 January 2016 13:51:23
#----------

#---------- == Section
#========== == Function

#----------
# Spherical to Cartesian
#----------

package SphericalToCartesian;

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
our @EXPORT_OK = qw(sphericalToCartesian);
our @EXPORT = qw(sphericalToCartesian);

#==========
# Spherical to cartesian
#==========
# Coverts spherical coordinates (rho = 1, theta, phi) to cartesian coordinates, where the angles are given in radians.
#
# Prototype:
# (float $x, float $y, float $z) sphericalToCartesianCoordinates(float $theta, float $phi)
sub sphericalToCartesian {
    
    # Get the arguments.
    my $theta = $_[0];
    my $phi = $_[1];
    
    # Function variables.
    my $x;
    my $y;
    my $z;
    
    #----------
    # Conversion.
    #----------
    $x = sin($theta) * cos($phi);
    $y = sin($theta) * sin($phi);
    $z = cos($theta);
    
    return ($x, $y, $z);
    
}