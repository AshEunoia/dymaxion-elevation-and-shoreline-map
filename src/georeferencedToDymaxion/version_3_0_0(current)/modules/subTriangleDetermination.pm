#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 6 January 2016 13:56:11
#----------

#---------- == Section
#========== == Function

#----------
# Sub Triangle Determination
#----------

package SubTriangleDetermination;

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
our @EXPORT_OK = qw(subTriangleDetermination);
our @EXPORT = qw(subTriangleDetermination);

#==========
# Sub triangle determination
#==========
# Determine which sub triangle of a larger equilateral triangle a point is closest to the vertex of, where the larger equilateral triangles are divided equally into 6 smaller sub triangles. Closeness to faces is not taken into account. Mainly useful for convex 3D shapes.
#
# TODO Does it matter whether the triangle are equilateral? …
#
# Prototype:
# integer $subTriangle subTriangleDetermination(integer $triangle, @point(float $x, float $y, float $z), float @icosahedronXVertices, float @icosahedronYVertices, float @icosahedronZVertices)
sub subTriangleDetermination {
    
    # Get the arguments.
    my $triangle = $_[0];
    my $x = $_[1][0];
    my $y = $_[1][1];
    my $z = $_[1][2];
    my @icosahedronXVertices = $_[2];
    my @icosahedronYVertices = $_[3];
    my @icosahedronZVertices = $_[4];
    
    # Function variables.
    my $triangleVertex1;
    my $triangleVertex2;
    my $triangleVertex3;
    my $distance1;
    my $distance2;
    my $distance3;
    my $distanceFromTriangleVertex1;
    my $distanceFromTriangleVertex2;
    my $distanceFromTriangleVertex3;
    my $subTriangle;
    
    #----------
    # Determine sub triangle.
    #---------- start
    
    # TODO Better way of doing this? …
    if      ($triangle == 0) {
        
        $triangleVertex1 =  0;
        $triangleVertex2 =  2;
        $triangleVertex3 =  1;
        
    } elsif ($triangle == 1) {
        
        $triangleVertex1 =  0;
        $triangleVertex2 =  3;
        $triangleVertex3 =  2;
        
    } elsif ($triangle == 2) {
        
        $triangleVertex1 =  0;
        $triangleVertex2 =  4;
        $triangleVertex3 =  3;
        
    } elsif ($triangle == 3) {
        
        $triangleVertex1 =  0;
        $triangleVertex2 =  5;
        $triangleVertex3 =  4;
        
    } elsif ($triangle == 4) {
        
        $triangleVertex1 =  0;
        $triangleVertex2 =  1;
        $triangleVertex3 =  5;
        
    } elsif ($triangle == 5) {
        
        $triangleVertex1 =  1;
        $triangleVertex2 =  2;
        $triangleVertex3 =  7;
        
    } elsif ($triangle == 6) {
        
        $triangleVertex1 =  2;
        $triangleVertex2 =  8;
        $triangleVertex3 =  7;
        
    } elsif ($triangle == 7) {
        
        $triangleVertex1 =  2;
        $triangleVertex2 =  3;
        $triangleVertex3 =  8;
        
    } elsif ($triangle == 8) {
        
        $triangleVertex1 =  3;
        $triangleVertex2 =  9;
        $triangleVertex3 =  8;
        
    } elsif ($triangle == 9) {
        
        $triangleVertex1 =  3;
        $triangleVertex2 =  4;
        $triangleVertex3 =  9;
        
    } elsif ($triangle == 10) {
        
        $triangleVertex1 =  4;
        $triangleVertex2 = 10;
        $triangleVertex3 =  9;
        
    } elsif ($triangle == 11) {
        
        $triangleVertex1 =  4;
        $triangleVertex2 =  5;
        $triangleVertex3 = 10;
        
    } elsif ($triangle == 12) {
        
        $triangleVertex1 =  5;
        $triangleVertex2 =  6;
        $triangleVertex3 = 10;
        
    } elsif ($triangle == 13) {
        
        $triangleVertex1 =  1;
        $triangleVertex2 =  6;
        $triangleVertex3 =  5;
        
    } elsif ($triangle == 14) {
        
        $triangleVertex1 =  1;
        $triangleVertex2 =  7;
        $triangleVertex3 =  6;
        
    } elsif ($triangle == 15) {
        
        $triangleVertex1 =  7;
        $triangleVertex2 =  8;
        $triangleVertex3 = 11;
        
    } elsif ($triangle == 16) {
        
        $triangleVertex1 =  8;
        $triangleVertex2 =  9;
        $triangleVertex3 = 11;
        
    } elsif ($triangle == 17) {
        
        $triangleVertex1 =  9;
        $triangleVertex2 = 10;
        $triangleVertex3 = 11;
        
    } elsif ($triangle == 18) {
        
        $triangleVertex1 = 10;
        $triangleVertex2 =  6;
        $triangleVertex3 = 11;
        
    } elsif ($triangle == 19) {
        
        $triangleVertex1 =  7;
        $triangleVertex2 = 11;
        $triangleVertex3 =  6;
        
    }
    
    $distanceFromTriangleVertex1 = $x - $icosahedronXVertices[$triangleVertex1];
    $distanceFromTriangleVertex2 = $y - $icosahedronYVertices[$triangleVertex1];
    $distanceFromTriangleVertex3 = $z - $icosahedronZVertices[$triangleVertex1];
    $distance1 = sqrt($distanceFromTriangleVertex1**2 + $distanceFromTriangleVertex2**2 + $distanceFromTriangleVertex3**2); # squareRoot(x^2, y^2, x^2).
    
    $distanceFromTriangleVertex1 = $x - $icosahedronXVertices[$triangleVertex2];
    $distanceFromTriangleVertex2 = $y - $icosahedronYVertices[$triangleVertex2];
    $distanceFromTriangleVertex3 = $z - $icosahedronZVertices[$triangleVertex2];
    $distance2 = sqrt($distanceFromTriangleVertex1**2 + $distanceFromTriangleVertex2**2 + $distanceFromTriangleVertex3**2);# squareRoot(x^2, y^2, x^2).
    
    $distanceFromTriangleVertex1 = $x - $icosahedronXVertices[$triangleVertex3];
    $distanceFromTriangleVertex2 = $y - $icosahedronYVertices[$triangleVertex3];
    $distanceFromTriangleVertex3 = $z - $icosahedronZVertices[$triangleVertex3];
    $distance3 = sqrt($distanceFromTriangleVertex1**2 + $distanceFromTriangleVertex2**2 + $distanceFromTriangleVertex3**2);# squareRoot(x^2, y^2, x^2).
    
    if ( ($distance1 <= $distance2) && ($distance2 <= $distance3) ) { $subTriangle = 1; }
    if ( ($distance1 <= $distance3) && ($distance3 <= $distance2) ) { $subTriangle = 6; }
    if ( ($distance2 <= $distance1) && ($distance1 <= $distance3) ) { $subTriangle = 2; }
    if ( ($distance2 <= $distance3) && ($distance3 <= $distance1) ) { $subTriangle = 3; }
    if ( ($distance3 <= $distance1) && ($distance1 <= $distance2) ) { $subTriangle = 5; }
    if ( ($distance3 <= $distance2) && ($distance2 <= $distance1) ) { $subTriangle = 4; }
    
    #----------
    # Determine sub triangle.
    #---------- end
    
    return $subTriangle;
    
}