#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 5 January 2016 01:08:17
#----------

#---------- == Section
#========== == Function

#----------
# Georeferenced To Dymaxion
#----------

package GeoreferencedToDymaxion;

#----------
# Includes.
#----------
use strict;
use warnings;
use Exporter;
use TriangleCentre;
use LongLatToSpherical;
use SphericalToCartesian;
use TriangleDetermination;
use DymaxifyPoint;

#----------
# Export.
#----------
our @ISA = qw(Exporter);
our @EXPORT_OK = qw(georeferencedToDymaxion);
our @EXPORT = qw(georeferencedToDymaxion);

#==========
# Georeferenced to dymaxion
#==========
# Converts a longitude and latitude coordinate to a Dymaxion x and y coordinate with a distortion proportion for rho (height) manipulation.
#
# Converts a georeferenced point, longitude and latitude, to a Dymaxion map coordinate.
#
# The conversion converts a sphere to regular icosahedron, then unfolds it. To do this the sphere is divided into 20 spherical triangles where the vertices of those triangles are in exactly the same positions as the vertices of the icosahedron face triangles. Spherical triangle edges are the intersect into the sphere of the triangular plane created by two of the vertices of the icosahedral triangles and the centre of the sphere, taken to be the origin, extending outward from the centre. The point on the sphere is rotated to a 'template spherical triangle', the centre of which is at (0, 0, 1), which is then converted to an equilateral triangle with the same edge length as the template spherical triangle, this is then scaled down, where the z is then discarded, rotated on 'Dymaxion plane' from (0, 0) to the corresponding position for the icosahedral triangle that the original point was in.
# In summary, there is a lot of Pythagorean theorem and trigonometry involved, neither of which are particularly complicated in and of themselves.
# For more information on the equations read the article of the original writer 'Exact Transformation Equations for Fuller's World Map' http://www.utpjournals.press/doi/pdf/10.3138/1677-3273-Q862-1885 .
#
# From the original code comments "This program contains the Dymaxion map coordinate transformation routines for converting longitude/latitude points to (X, Y) points on the Dymaxion map."
# "This version uses the exact transformation equations."
#
# The following, which was the case in the original code, is no longer the case. "NOTE: In C, array indexing starts with element zero (0). I choose to start my array indexing with element one (1) so all arrays are defined one element longer than they need to be."
#
# Prototype:
# perl xyzToDb.pl … TODO
#
# TODO Function and command line argument validation …
# TODO Remove the database connecting and convert the conversion to a function so they can be placed in other scripts.
#
# Prototype:
# (float $x, float $y, float $distortion) dymaxifyLongitudeAndLatitude(float $longitude, float $latitude)
sub georeferencedToDymaxion {
    
    # Get the arguments.
    my $longitude = $_[0];
    my $latitude = $_[1];
    
    #----------
    # Function variables.
    #---------- start
    
    my @thetaAndPhi; # ($theta, $phi).
    my @cartesianCoordinates; # ($x, $y, $z).
    my @triangles; # ($triangle, $subTriangle).
    my @xAndYAndDistortion; # ($x, $y, $distortion).
    my @icosahedronXVertices; # Icosahedron x vertices.
    my @icosahedronYVertices; # Icosahedron y vertices.
    my @icosahedronZVertices; # Icosahedron z vertices.
    my @triangleVertices; # Vertices of all the triangles separately.
    my @triangleCentre; # A holder variable.
    my @triangleCentres; # The centres of all the triangles of the icosahedron.
    
    #----------
    # Cartesian coordinates for the 12 vertices of icosahedron.
    #---------- start
    
    # Vertex 1.
    $icosahedronXVertices[0]  =  0.420152426708710003;
    $icosahedronYVertices[0]  =  0.078145249402782959;
    $icosahedronZVertices[0]  =  0.904082550615019298;
    
    # Vertex 2.
    $icosahedronXVertices[1]  =  0.995009439436241649;
    $icosahedronYVertices[1]  = -0.091347795276427931;
    $icosahedronZVertices[1]  =  0.040147175877166645;
    
    # Vertex 3.
    $icosahedronXVertices[2]  =  0.518836730327364437;
    $icosahedronYVertices[2]  =  0.835420380378235850;
    $icosahedronZVertices[2]  =  0.181331837557262454;
    
    # Vertex 4.
    $icosahedronXVertices[3]  = -0.414682225320335218;
    $icosahedronYVertices[3]  =  0.655962405434800777;
    $icosahedronZVertices[3]  =  0.630675807891475371;
    
    # Vertex 5.
    $icosahedronXVertices[4]  = -0.515455959944041808;
    $icosahedronYVertices[4]  = -0.381716898287133011;
    $icosahedronZVertices[4]  =  0.767200992517747538;
    
    # Vertex 6.
    $icosahedronXVertices[5]  =  0.355781402532944713;
    $icosahedronYVertices[5]  = -0.843580002466178147;
    $icosahedronZVertices[5]  =  0.402234226602925571;
    
    # Vertex 7.
    $icosahedronXVertices[6]  =  0.414682225320335218;
    $icosahedronYVertices[6]  = -0.655962405434800777;
    $icosahedronZVertices[6]  = -0.630675807891475371;
    
    # Vertex 8.
    $icosahedronXVertices[7]  =  0.515455959944041808;
    $icosahedronYVertices[7]  =  0.381716898287133011;
    $icosahedronZVertices[7]  = -0.767200992517747538;
    
    # Vertex 9.
    $icosahedronXVertices[8]  = -0.355781402532944713;
    $icosahedronYVertices[8]  =  0.843580002466178147;
    $icosahedronZVertices[8]  = -0.402234226602925571;
    
    # Vertex 10.
    $icosahedronXVertices[9]  = -0.995009439436241649;
    $icosahedronYVertices[9]  =  0.091347795276427931;
    $icosahedronZVertices[9]  = -0.040147175877166645;
    
    # Vertex 11.
    $icosahedronXVertices[10] = -0.518836730327364437;
    $icosahedronYVertices[10] = -0.835420380378235850;
    $icosahedronZVertices[10] = -0.181331837557262454;
    
    # Vertex 12.
    $icosahedronXVertices[11] = -0.420152426708710003;
    $icosahedronYVertices[11] = -0.078145249402782959;
    $icosahedronZVertices[11] = -0.904082550615019298;
    
    #----------
    # Cartesian coordinates for the 12 vertices of icosahedron.
    #---------- end
    
    # ((n, n, n), … ), where n is the position in the $icosahedronXVerteices, etc. arrays.
    # TODO There might be an easier way to automatically go through these using a loop without needing this array.
    $triangleVertices = ((0, 1, 2), (0, 2, 3), (0, 3, 4), (0, 4, 5), (0, 1, 5), (1, 2, 7), (7, 2, 8), (8, 2, 3), (9, 8, 3), (4, 9, 3), (4, 10, 9), (4, 5, 10), (10, 5, 6), (6, 5, 1), (7, 6, 1), (11, 8, 7), (11, 8, 9), (11, 10, 9), (11, 10, 6), (11, 7, 6));
    
    #----------
    # Calculate mid face coordinates.
    #---------- start
    
    # For every triangle in the $triangleVertices array.
    for (my $i = 0; $i < length($triangleVertices); $i+) {
        
        # Using the values in the $triangleVertices array as the position of the $icosahedronXVertices, etc. arrays, calculate the centre of the triangles.
        $triangleCentre = triangleCentre($icosahedronXVertices[$triangleVertices[$i][0]],$icosahedronXVertices[$triangleVertices[$i][1]], $icosahedronXVertices[$triangleVertices[$i][2]], $icosahedronYVertices[$triangleVertices[$i][0]], $icosahedronYVertices[$triangleVertices[$i][1]], $icosahedronYVertices[$triangleVertices[$i][2]], $icosahedronZVertices[$triangleVertices[$i][0]], $icosahedronZVertices[$triangleVertices[$i][1]], $icosahedronZVertices[$triangleVertices[$i][2]]);
        
        # Then place the result in the xOfTriangleCentres, etc. arrays.
        $xOfTriangleCentres[$i] = $triangleCentre[0];
        $yOfTriangleCentres[$i] = $triangleCentre[1];
        $zOfTriangleCentres[$i] = $triangleCentre[2];
        
    }
    
    #----------
    # Calculate mid face coordinates.
    #---------- end
    
    #----------
    # Basic dymaxion transformation equation constants.
    #---------- start
    # These values are determined using basic Pythagorean theorem and trigonometry using the information that the globe sphere is a unit sphere, and the length of an edge of a regular icosahedron.
    #
    # TODO What is the orientation of the globe and icosahedron with respect to the x, y, z planes? …
    
    $templateSphericalTriangleEdgeLength = 2 * asin(sqrt(5 - sqrt(5)) / sqrt(10)); # The length of an edge of the spherical template triangle and the the edge length of the XY-plane triangle. Also known as ARC.
    $halfTemplateSphericalTriangleEdgeLength = $templateSphericalTriangleEdgeLength / 2; # Also known as t, or a.
    
    $centreVolumeToIcosahedronMidEdgeDistance = sqrt(3 + sqrt(5) ) / sqrt( 5 + sqrt(5)); # The distance from the centre volume to a mid edge point of the icosahedron. Also known as DVE.
    $secondaryXYPlaneTriangleEdgeLength = sqrt(8) / sqrt(5 + sqrt(5)); # Edge length of the secondary equilateral triangle. Also known as EL.
    
    #----------
    # Basic dymaxion transformation equation constants.
    #---------- end
    
    #----------
    # Function variables.
    #---------- end
    
    # Both spherical and 3 cartesian coordinates are useful for their own reasons and generally one is more useful than the other for certain mathematic functions.
    
    #----------
    # Convert the longitude and latitude to spherical coordinates.
    #----------
    # Where (rho = 1, theta, phi), and where the angles are given in radians.
    # This is useful for trigonometry, and essentially converts what are 2D coordinates to 3D spherical coordinates.
    $thetaAndPhi = longLatToSpherical($longitude, $latitude);
    
    #----------
    # Convert the spherical coordinates into 3 cartesian coordinates (x, y, z).
    #----------
    # This essentially converts the 3D spherical coordinates to 3D cartesians coordinates.
    $cartesianCoordinates = sphericalToCartesian($thetaAndPhi[0], $thetaAndPhi[1]);
    
    #----------
    # Triangle determination.
    #----------
    # Determine which of the 20 spherical icosahedron triangles, and the 6 sub triangles the point is in.
    #
    # This returns integers. Which triangle the point is in decides how the point will be rotated around the centre of that triangle and how that centre will be rotated around the origin to the template spherical triangle for Dymaxion transformation.
    $triangles = triangleDetermination($cartesianCoordinates[0], $cartesianCoordinates[1], $cartesianCoordinates[2]);
    
    #----------
    # Determine the corresponding Fuller map plane (x, y) point.
    #----------
    $xAndYAndDistortion = dymaxifyPoint(($triangle[0], $subTriangle[1], $cartesianCoordinates, $icosahedronXVertices, $icosahedronYVertices, $icosahedronZVertices, $xOfTriangleCentres, $yOfTriangleCentres, $zOfTriangleCentres);
    
    # TODO Create another version of dymaxifyPoint that does not calculate the distortion.
    return $xAndYAndDistortion;
    
}
