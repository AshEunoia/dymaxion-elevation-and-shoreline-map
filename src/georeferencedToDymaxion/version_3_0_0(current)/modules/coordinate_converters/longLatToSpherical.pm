#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 6 January 2016 13:33:34
#----------

#---------- == Section
#========== == Function

#----------
# Longitude and Latitude To Spherical
#----------

package LongLatToSpherical;

#----------
# Includes.
#----------
use strict;
use warnings;
use Math::Trig;
use Exporter

#----------
# Export.
#----------
our @ISA = qw(Exporter);
our @EXPORT_OK = qw(longLatToSpherical);
our @EXPORT = qw(longLatToSpherical);

#==========
# Longitude and latitude to spherical
#==========
# Convert longitude, latitude point into spherical polar coordinates with a radius of 1.
# Angles are given in radians.
#
# Prototype:
# (float $theta, float $phi) convertLongitudeAndLatitudeToSphericalCoordinates(float $longitude, float $latitude)
sub longLatToSpherical {
    
    # Get the arguments.
    my $longitude = $_[0];
    my $latitude = $_[1];
    
    # Function variables.
    my $theta;
    my $phi;
    
    #----------
    # The conversion.
    #----------
    # TODO What is happening here? (What is the formula?) …
    $theta = 90 - $latitude ;
    $phi = $longitude;
    if ($longitude < 0) { $phi = $longitude + 360; }
    $theta = degreesToRadians($theta);
    $phi = degreesToRadians($phi);
    
    return ($theta, $phi);

}