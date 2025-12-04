#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 6 January 2016 13:54:36
#----------

#---------- == Section
#========== == Function

#----------
# Triangle Determination
#----------

package TriangleDetermination;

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
our @EXPORT_OK = qw(triangleDetermination);
our @EXPORT = qw(triangleDetermination);

#==========
# Triangle determination
#==========
# Determines which equilateral triangle of a set of equilateral triangles a point is nearest to the centre of, so a point could be on the face of a triangle but still be closer to centre of another triangle, so this is mainly useful for convex regular 3D shapes.
#
# TODO Does it matter whether the triangles are equilateral? …
#
# Prototype:
# integer $triangle triangleDetermination(@point(float $x, float $y, float $z), float @xOfTriangleCentres, float @yOfTriangleCentres, float @zOfTriangleCentres)
sub triangleDetermination {
    
    # Get the arguments.
    my $x = $_[0][0];
    my $y = $_[0][1];
    my $z = $_[0][2];
    my $xOfTriangleCentres = $_[1];
    my $yOfTriangleCentres = $_[2];
    my $zOfTriangleCentres = $_[3];
    
    # Function variables.
    my $distance1;
    my $distance2;
    my $differenceFromXOfTriangleCentre1;
    my $differenceFromYOfTriangleCentre2;
    my $differenceFromZOfTriangleCentre3;
    my $triangle;
    
    #----------
    # Determine triangle.
    #---------- start
    # Which triangle face center is the closest to the given point is the triangle in which the given point is in.
    # TODO What does that mean? What is happening here? …
    
    # For the total number of faces of the icosahedron.
    for (my $i = 0; $i < length($xOfTriangleCentres); $i++) {
        
        # TODO Need to setup the global variables (if that is what they are) properly, or pass them as arguments.
        $differenceFromXOfTriangleCentre1 = $xOfTriangleCentres[$i] - $x;
        $differenceFromYOfTriangleCentre2 = $yOfTriangleCentres[$i] - $y;
        $differenceFromZOfTriangleCentre3 = $zOfTriangleCentres[$i] - $z;
        $distance2 = sqrt($differenceFromXOfTriangleCentre1**2 + $differenceFromYOfTriangleCentre2**2 + $differenceFromZOfTriangleCentre3**2); # squareRoot(x^2 + y^2 + z^2)
        
        if ($i = 0) { # The first distance is not set yet, so there is no point in a comparison.
            
            # Set the triangle
            $triangle = $i + 1; # Plus 1 because the array starts at 0.
            $distance1 = $distance2;
            
        } elsif ($distance2 < $distance1) {
            
            # Set the triangle
            $triangle = $i;
            $distance1 = $distance2;
            
        }
        
    }
    
    #----------
    # Determine triangle.
    #---------- end
    
    return $triangle;
    
}