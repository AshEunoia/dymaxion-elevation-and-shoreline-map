#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 6 January 2016 13:50:02
#----------

#---------- == Section
#========== == Function

#----------
# Triangle Centre
#----------

package TriangleCentre;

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
our @EXPORT_OK = qw(triangleCentre);
our @EXPORT = qw(triangleCentre);

#==========
# Triangle centre
#==========
# Returns the centre 3 cartesian coordinate of an equilateral triangle of 3 cartesian coordinates.
#
# TODO What formula is this using? …
#
# Prototype:
# (float $centreX, float $centreY, float $centreZ) triangleCentre(float $x, float $x, float $x, float $y, float $y, float $y, float $z, float $z, float $z)
sub triangleCentre {
    
    # Get the arguments.
    my @xValues = ($_[0], $_[1], $_[2]);
    my @yValues = ($_[3], $_[4], $_[5]);
    my @zValues = ($_[6], $_[7], $_[8]);
    
    #----------
    # Function variables.
    #---------- start
    
    # These are holder variables.
    my $xMean;
    my $yMean;
    my $zMean;
    
    my $magn; # TODO What does this stand for? …
    
    # These are the return variables.
    my $centreX;
    my $centreY;
    my $centreZ;
    
    #----------
    # Function variables.
    #---------- end
    
    # Average the coordinate values of the vertices of the triangle separately, x, then y, then z.
    $xMean = arithmaticMean($xValues[0], $xValues[2], $xValues[3]); # (x'1'+ x'2' + x'3') / 3
    $yMean = arithmaticMean($yValues[1], $yValues[2], $yValues[3]); # (y'1'+ y'2' + y'3') / 3
    $zMean = arithmaticMean($zValues[1], $zValues[2], $zValues[3]); # (z'1'+ z'2' + z'3') / 3
    
    # TODO What is this formula? It looks like the root mean square, but not quite … It looks like the mean distance of x, y, and z from the origin is being determined (rho), but why is it called $magn? …
    $magn = sqrt($xMean**2 + $yMean**2 + $zMean**2); # squareRoot(x^2 + y^2 + z^2)
    
    $centreX = $xMean / magn;
    $centreY = $yMean / magn;
    $centreZ = $zMean / magn;
    
    return ($centreX, $centreY, $centreZ);
    
}