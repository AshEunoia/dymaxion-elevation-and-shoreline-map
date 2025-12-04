#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 8 January 2016 17:42:20
#----------

#---------- == Section
#========== == Function

#----------
# Dymaxify Point
#----------

package DymaxifyPoint;

#----------
# Includes.
#----------
use strict;
use warnings;
use Exporter;
use Math::Trig;
use AxialRotate;
use CartesianToSpherical;
use Rotate2D;

#----------
# Export.
#----------
our @ISA = qw(Exporter);
our @EXPORT_OK = qw(dymaxifyPoint);
our @EXPORT = qw(dymaxifyPoint);

#==========
# Dymaxify point
#==========
#
# Prototype:
# (float $dymaxionX, float $dymaxionY, float $distortion) dymaxifyPoint(integer $triangle[0], integer $subTriangle[1], float @xYZ, float @icosahedronXVertices, float @icosahedronYVertices, float @icosahedronZVertices, float $xOfTriangleCentres, float $yOfTriangleCentres, float $zOfTriangleCentres);
sub dymaxifyPoint {
    
    # Get the arguments.
    my $triangle = $_[0]; # Which Dymaxion regular icosahedral triangle the point is in.
    my $subTriangle = $_[1]; # Which sub triangle the point within the $triangle.
    my @xYZ = $_[2]
    my @icosahedronXVertices = $_[3];
    my @icosahedronYVertices = $_[4];
    my @icosahedronZVertices = $_[5];
    my $xOfTriangleCentre = $_[6];
    my $yOfTriangleCentre = $_[7];
    my $zOfTriangleCentre = $_[8];
    
    #----------
    # Function variables.
    #---------- start
    
    # Axis of rotation.
    my $axis;
    
    # Vertex of the triangle being rotated.
    my $vertex;
    
    my @longitudeAndLatitude;
    
    # Coordinate holder variables.
    my @holderCoordinate1; # (x, y, z).
    my @holderCoordinate2; # (x, y, z).
    
    # The template spherical triangle point projected onto the secondary plane triangle requires a vector (a coordinate and the origin) to be 'reduced', this is the coefficient that will do that.
    my $vectorScaler;
    
    my $sqrtOf3 = sqrt(3); # No need to calculate this more than once. This doesn't even need to be calculated in the code.
    
    #----------
    # Triangular coordinates.
    #---------- start
    
    # Spherical triangle coordinates edge point intersect.
    my $a1Spherical;
    my $a2Spherical;
    my $a3Spherical;
    
    # Equilateral triangle coordinates edge point intersect.
    my $a1Equilateral;
    my $a2Equilateral;
    my $a3Equilateral;
    
    # The point on the equivalent regular icosahedral triangle for the template spherical triangle in 3D Euclidean space.
    my $xEquilateral;
    my $yEquilateral;
    my $zEquilateral;
    
    # The overall distortion of the point as the distance from the origin to $zSpherical divided by the distance of the origin to $zEquilateral.
    my $distortion;
    
    # The final Dymaxion 2 cartesian coordinate.
    my $dymaxionPointX;
    my $dymaxionPointZ;
    
    #----------
    # Triangular coordinates.
    #---------- end
    
    #----------
    # Function variables.
    #---------- end
    
    #----------
    # Choose vertex
    #---------- start
    # In order to rotate the given point into the template spherical triangle, we need the spherical coordinates of the center of the face and one of the face vertices. So set up which vertex to use.
    #
    # TODO Better way of doing this? …
    
    if ($triangle == 1) {
        
        $vertex = 1;
        
    } elsif ($triangle == 2) {
        
        $vertex = 1;
        
    } elsif ($triangle == 3) {
        
        $vertex = 1;
        
    } elsif ($triangle == 4) {
        
        $vertex = 1;
        
    } elsif ($triangle == 5) {
        
        $vertex = 1;
        
    } elsif ($triangle == 6) {
        
        $vertex = 2;
        
    } elsif ($triangle == 7) {
        
        $vertex = 3;
        
    } elsif ($triangle == 8) {
        
        $vertex = 3;
        
    } elsif ($triangle == 9) {
        
        $vertex = 4;
        
    } elsif ($triangle == 10) {
        
        $vertex = 4;
        
    } elsif ($triangle == 11) {
        
        $vertex = 5;
        
    } elsif ($triangle == 12) {
        
        $vertex = 5;
        
    } elsif ($triangle == 13) {
        
        $vertex = 6;
        
    } elsif ($triangle == 14) {
        
        $vertex = 2;
        
    } elsif ($triangle == 15) {
        
        $vertex = 2;
        
    } elsif ($triangle == 16) {
        
        $vertex = 8;
        
    } elsif ($triangle == 17) {
        
        $vertex = 9;
        
    } elsif ($triangle == 18) {
        
        $vertex =10;
        
    } elsif ($triangle == 19) {
        
        $vertex = 11;
        
    } elsif ($triangle == 20) {
        
        $vertex = 8;
        
    }
    
    #----------
    # Choose vertex
    #---------- end
    
    $holderCoordinate1[0] = $xYZ[0];
    $holderCoordinate1[1] = $xYZ[1];
    $holderCoordinate1[2] = $xYZ[2];
    
    $holderCoordinate2[0] = $icosahedronXVertices[$vertex];
    $holderCoordinate2[1] = $icosahedronYVertices[$vertex];
    $holderCoordinate2[2] = $icosahedronZVertices[$vertex];
    
    # Get the spherical coordinates of the centre of icosahedral triangle to be rotated.
    # TODO Is it necessary to calculate the centre of all the icosahedral triangles if only one is used? The centre of the triangles are needed to determine which point the triangle is in, which is done in triangleDetermination().
    $longitudeAndLatitude = cartesianToSpherical($xOfTriangleCentre, $yOfTriangleCentre, $zOfTriangleCentre);
    
    #----------
    # Rotate the point to the template spherical triangle.
    #---------- start
    
    $axis = 3;
    $holderCoordinate1 = axialRotate($axis, $longitudeAndLatitude[0], $holderCoordinate1);
    $holderCoordinate2 = axialRotate($axis, $longitudeAndLatitude[0], $holderCoordinate2);
    
    $axis = 2;
    $holderCoordinate1 = axialRotate($axis, $longitudeAndLatitude[1],$holderCoordinate1);
    $holderCoordinate2 = axialRotate($axis, $longitudeAndLatitude[1], $holderCoordinate2);
    
    $longitudeAndLatitude = cartesianToSpherical($xHolder1, $yHolder1, $zHolder1);
    $longitudeAndLatitude[0] = $longitudeAndLatitude[0] - degreesToRadians(90);
    
    $axis = 3;
    $holderCoordinate1 = axialRotate($axis,$longitudeAndLatitude[0],$holderCoordinate1);
    
    #----------
    # Rotate the point to the template spherical triangle.
    #---------- end
    
    #----------
    # Exact transformation equations.
    #---------- start
    
    $zEquilateral = sqrt(1 - $holderCoordinate1[0]**2 - $holderCoordinate1[1]**2); # The template spherical triangle point only depends on x and y because rho is 1, so (x^2 + y^2 + z^2 = 1), so (z = sqrt(1 - x^2 - y^2)).
    $vectorScaler = sqrt(5 + 2 * sqrt(5)) / ($zSpherical * sqrt(15)); # This formula is the result of getting the edge length of the regular icosahedron using the Pythagorean Theorem.
    
    $xEquilateral = $holderCoordinate1[0] * $vectorScaler;
    $yEquilateral = $holderCoordinate1[1] * $vectorScaler;
    $zEquilateral = $holderCoordinate1[2] * $vectorScaler;
    
    # TODO Make some of these square roots constants.
    
    # a1' = 2 * y' / sqrt(3) + (EL / 3).
    $a1Equilateral = 2 * $yEquilateral / $sqrtOf3 + ($secondaryXYPlaneTriangleEdgeLength / 3);
    # a2' = x' - y'/ sqrt(3) + (EL / 3).
    $a2Equilateral = $xEquilateral - ($yEquilateral / $sqrtOf3) + ($secondaryXYPlaneTriangleEdgeLength / 3);
    # a31 = (EL / 3) - x' - (y' / sqrt(3)).
    $a3Equilateral = ($secondaryXYPlaneTriangleEdgeLength / 3) - $xEquilateral - ($yEquilateral / $sqrtOf3);
    
    # a1 = a + arctan((a1' - EL / 2) / DVE).
    $a1Spherical = $halfTemplateSphericalTriangleEdgeLength + atan(($a1Equilateral - 0.5 * $secondaryXYPlaneTriangleEdgeLength) / $centreVolumeToIcosahedronMidEdgeDistance);
    # a2 = a + arctan((a2' - EL / 2) / DVE).
    $a2Spherical = $halfTemplateSphericalTriangleEdgeLength + atan(($a2Equilateral - 0.5 * $secondaryXYPlaneTriangleEdgeLength) / $centreVolumeToIcosahedronMidEdgeDistance);
    # a3 = a + arctan((a3' - EL / 2) / DVE).
    $a3Spherical = $halfTemplateSphericalTriangleEdgeLength + atan(($a3Equilateral - 0.5 * $secondaryXYPlaneTriangleEdgeLength) / $centreVolumeToIcosahedronMidEdgeDistance);
    
    # This is the point on the equivalent regular icosahedral triangle for the template spherical triangle in spherical coordinates.
    # x" = 0.5 * (a2 - a3).
    $xEquilateral = 0.5 * ($a2Spherical - $a3Spherical);
    # y" = (1 / (2 * sqrt(3))) * (2 * a1 - a2 - a3).
    $yEquilateral = (1 / (2 * sqrt(3))) * (2 * $a1Spherical - $a2Spherical - $a3Spherical);
    # Pythagoras to the centre of the triangle, using that as the adjacent and the opposite as $z, calculate the hypotenuse to the origin.
    $zEquilateral = sqrt(sqrt($xEquilateral**2 - yEquilateral**2)**2 - $z**2);
    
    $distortion = 1 / $zEquilateral; # The height can be timesed by this to apply the Dymaxion distortion.
    
    #----------
    # Exact transformation equations.
    #---------- end
    
    # Re-scale so plane triangle edge length is 1.
    $xYZ[0] = $xEquilateral / $templateSphericalTriangleEdgeLength;
    $xYZ[1] = $yEquilateral / $templateSphericalTriangleEdgeLength;
    
    #----------
    # Rotate and translate to correct position on the Dymaxion plane.
    #---------- start
    
    if ($triangle == 1) {
        
        $xYZ = rotate2D(240, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 2;
        $dymaxionPointY = $xYZ[1] + 7 / (2 * $sqrtOf3);
        
    } elsif ($triangle == 2) {
        
        $xYZ = rotate2D(300, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 2;
        $dymaxionPointY = $xYZ[1] + 5 / (2 * $sqrtOf3);
        
    } elsif ($triangle == 3) {
        
        $xYZ = rotate2D(0, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 2.5;
        $dymaxionPointY = $xYZ[1] + 2 / $sqrtOf3;
        
    } elsif ($triangle == 4) {
        
        $xYZ = rotate2D(60, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 3;
        $dymaxionPointY = $xYZ[1] + 5 / (2 * $sqrtOf3) ;
        
    } elsif ($triangle == 5) {
        
        $xYZ = rotate2D(180, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 2.5;
        $dymaxionPointY = $xYZ[1] + 4 * $sqrtOf3 / 3;
        
    } elsif ($triangle == 6) {
        
        $xYZ = rotate2D(300, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 1.5;
        $dymaxionPointY = $xYZ[1] + 4 * $sqrtOf3 / 3;
        
    } elsif ($triangle == 7) {
        
        $xYZ = rotate2D(300, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 1;
        $dymaxionPointY = $xYZ[1] + 5 / (2 * $sqrtOf3) ;
        
    } elsif ($triangle == 8) {
        
        $xYZ = rotate2D(0, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 1.5;
        $dymaxionPointY = $xYZ[1] + 2 / $sqrtOf3;
        
    } elsif ($triangle == 9) {
        
        if ($subTriangle > 2) {
            
            $xYZ = rotate2D(300, $xYZ[0], $xYZ[1]);
            $dymaxionPointX = $xYZ[0] + 1.5;
            $dymaxionPointY = $xYZ[1] + 1 / $sqrtOf3;
            
        } else {
            
            $xYZ = rotate2D(0, $xYZ[0], $xYZ[1]);
            $dymaxionPointX = $xYZ[0] + 2;
            $dymaxionPointY = $xYZ[1] + 1 / (2 * $sqrtOf3);
            
        }
        
    } elsif ($triangle == 10) {
        
        $xYZ = rotate2D(60, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 2.5;
        $dymaxionPointY = $xYZ[1] + 1 / $sqrtOf3;
        
    } elsif ($triangle == 11) {
        
        $xYZ = rotate2D(60, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 3.5;
        $dymaxionPointY = $xYZ[1] + 1 / $sqrtOf3;
        
    } elsif ($triangle == 12) {
        
        $xYZ = rotate2D(120, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 3.5;
        $dymaxionPointY = $xYZ[1] + 2 / $sqrtOf3;
        
    } elsif ($triangle == 13) {
        
        $xYZ = rotate2D(60, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 4;
        $dymaxionPointY = $xYZ[1] + 5 / (2 * $sqrtOf3);
        
    } elsif ($triangle == 14) {
        
        $xYZ = rotate2D(0, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 4;
        $dymaxionPointY = $xYZ[1] + 7 / (2 * $sqrtOf3) ;
        
    } elsif ($triangle == 15) {
        
        $xYZ = rotate2D(0, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 5;
        $dymaxionPointY = $xYZ[1] + 7 / (2 * $sqrtOf3) ;
        
    } elsif ($triangle == 16) {
        
        if ($subTriangle < 4) {
            
            $xYZ = rotate2D(60, $xYZ[0], $xYZ[1]);
            $dymaxionPointX = $xYZ[0] + 0.5;
            $dymaxionPointY = $xYZ[1] + 1 / $sqrtOf3;
            
        } else {
            
            $xYZ = rotate2D(0, $xYZ[0], $xYZ[1]);
            $dymaxionPointX = $xYZ[0] + 5.5;
            $dymaxionPointY = $xYZ[1] + 2 / $sqrtOf3;
            
        }
        
    } elsif ($triangle == 17) {
        
        $xYZ = rotate2D(0, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 1;
        $dymaxionPointY = $xYZ[1] + 1 / (2 * $sqrtOf3);
        
    } elsif ($triangle == 18) {
        
        $xYZ = rotate2D(120, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 4;
        $dymaxionPointY = $xYZ[1] + 1 / (2 * $sqrtOf3);
        
    } elsif ($triangle == 19) {
        
        $xYZ = rotate2D(120, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 4.5;
        $dymaxionPointY = $xYZ[1] + 2 / $sqrtOf3;
        
    } elsif ($triangle == 20) {
        
        $xYZ = rotate2D(300, $xYZ[0], $xYZ[1]);
        $dymaxionPointX = $xYZ[0] + 5;
        $dymaxionPointY = $xYZ[1] + 5 / (2 * $sqrtOf3);
        
    }
    
    #----------
    # Rotate and translate to correct position on the Dymaxion plane.
    #---------- end
    
    return ($dymaxionX, $dymaxionY, $distortion);
    
}