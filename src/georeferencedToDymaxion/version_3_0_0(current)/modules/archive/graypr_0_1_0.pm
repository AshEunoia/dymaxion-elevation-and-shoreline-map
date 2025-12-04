#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 5 January 2016 01:08:17
#----------

#---------- == Section
#========== == Function

#----------
# Georeferenced To Dymaxion DB
#----------
# Converts a georeferenced database triangulated irregular network (TIN) to a Dymaxion map.
#
# Prototype:
# perl xyzToDb.pl … TODO
#
# TODO Function and commandline argument validation …
# TODO Remove the database connecting and convert the conversion to a function so they can be placed in other scripts.

#----------
# Includes.
#----------
use strict;
use warnings;
use Logging;
use Math::Trig;

my $time;

# This program contains the Dymaxion map coordinate transformation routines for converting longitude/latitude points to (X, Y) points on the Dymaxion map.
#
# This version uses the exact transformation equations.
#
# TODO Fix this: "NOTE: In C, array indexing starts with element zero (0). I choose to start my array indexing with elemennt one (1) so all arrays are defined one element longer than they need to be."

#----------
# Global variables accessable to all procedures.
#----------
extern double v_x[13], v_y[13], v_z[13];
extern double center_x[21], center_y[21], center_z[21];
extern double garc, gt, gdve, gel;

#----------
# Function declarations.
#----------
# TODO Don't need this in Perl.
void rotate(double angle, double *x, double *y);
void r2(int axis, double alpha, double *x, double *y, double *z);
void convert_s_t_p(double lng, double lat, double *x, double *y);
void s_to_c(double theta, double phi, double *x, double *y, double *z);
void c_to_s(double *theta, double *phi, double x, double y, double z);
void s_tri_info(double x, double y, double z,
		 int *tri, int *lcd);
void dymax_point(int tri, int lcd,
		 double x, double y, double z,
		 double *dx, double *dy);

#----------
# Functions.
#---------- start

#==========
# Dymaxify longitude and lattitude
#==========
# Converts a longitude and lattitude coordinate to a Dymaxion x and y coordinate with a distortion proportion for rho (height) manipulation.
#
# Prototype:
# (float $x, float $y, float $distortion) dymaxifyLongitudeAndLattitude(float $longitude, float $lattitude)
sub dymaxifyLongitudeAndLattitude {
    
    # Get the arguments.
    my $longitude = $_[0];
    my $lattitude = $_[1];
    
    # Function variables.
    my @thetaAndPhi; # ($theta, $phi).
    my @cartesianCoordinates; # ($x, $y, $z).
    my @triangles; # ($triangle, $subTriangle).
    my @xAndY; # ($x, $y, $distortion).
    
    #----------
    # Convert the longitude and lattitude to spherical coordinates.
    #----------
    # Where (rho = 1, theta, phi), and where the angles are given in radians.
    $thetaAndPhi = convertLongitudeAndLattitudeToSphericalCoordinates($longitude, $lattitude);
    
    #----------
    # Convert the spherical coordinates into 3 cartesian coordinates (x, y, z).
    #----------
    $cartesianCoordinates = sphericalToCartesianCoordinates($thetaAndPhi[0], $thetaAndPhi[1]);
    
    #----------
    # Triangle determination.
    #----------
    # Determine which of the 20 spherical icosahedron triangles, and the 6 sub triangles the point is in.
    $triangles = triangleDetermination($cartesianCoordinates[0], $cartesianCoordinates[1], $cartesianCoordinates[2]);
    
    #----------
    # Determine the corresponding Fuller map plane (x, y) point.
    #----------
    $xAndYAndDistortion = dymaxifyPoint($triangles[0], $triangles[1], $cartesianCoordinates[0], $cartesianCoordinates[1], $cartesianCoordinates[2]);
    
    # TODO Create another version of dymaxifyPoint that does not calculate the distortion.
    return $xAndYAndDistortion;

}

#==========
# Convert lattitude and longitude to spherical polar coordinates
#==========
# Convert longitude, lattitude point into spherical polar coordinates with a radius of 1.
# Angles are given in radians.
#
# Prototype:
# (float $theta, float $phi) convertLongitudeAndLattitudeToSphericalCoordinates(float $longitude, float $lattitude)
sub convertLongitudeAndLattitudeToSphericalCoordinates {
    
    # Get the arguments.
    my $longitude = $_[0];
    my $lattitude = $_[1];
    
    # Function variables.
    my $theta;
    my $phi;
    
    #----------
    # The conversion.
    #----------
    # TODO What is happening here? (What is the formula?) …
    $theta = 90 - $lattitude ;
    $phi = $longitude;
    if ($longitude < 0) { $phi = $longitude + 360; }
    $theta = degreesToRadians($theta);
    $phi = degreesToRadians($phi);
    
    return ($theta, $phi);

}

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

#==========
# Arithmatic mean
#==========
# Returns the average of the arguments.
#
# Prototype:
# float $arithmaticMean arithmaticMean(float $number, … )
sub arithmaticMean {
    
    # Get the arguments.
    my @numbers = $_;
    
    # Function variables.
    my $summed;
    my $counter = 0;
    
    while ($_) {
        
        $summed = $summed + $numbers[$counter];
        
        $counter++;
        
    }
    
    return $summed / length($numbers);
    
}

#==========
# Triangle centre
#==========
# Returns the centre of a triangle in 3D space.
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
    
    # Function variables.
    my $xMean;
    my $yMean;
    my $zMean;
    my $magn; # TODO What does this stand for? …
    my $centreX;
    my $centreY;
    my $centreZ;
    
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

#==========
# Initialise variables
#==========
# Initialises the global variables which includes the vertex coordinates and mid-face coordinates.
#
# TODO Should there be global variables, or are these for certain individual functions (in their modules)? …
#
# Prototype:
#
sub initialiseVariables {
   
    my $i;
    my $theta, $phi;
    my @icosahedronXVertices;
    my @icosahedronYVertices;
    my @icosahedronZVertices;
    my @triangles;
    my @triangleCentre;
    my @triangleCentres;
    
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
    $icosahedronXVertices[9] = -0.995009439436241649;
    $icosahedronYVertices[9] =  0.091347795276427931;
    $icosahedronZVertices[9] = -0.040147175877166645;
    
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
    $triangles = ((0, 1, 2), (0, 2, 3), (0, 3, 4), (0, 4, 5), (0, 1, 5), (1, 2, 7), (7, 2, 8), (8, 2, 3), (9, 8, 3), (4, 9, 3), (4, 10, 9), (4, 5, 10), (10, 5, 6), (6, 5, 1), (7, 6, 1), (11, 8, 7), (11, 8, 9), (11, 10, 9), (11, 10, 6), (11, 7, 6));
    
    #----------
    # Calculate mid face coordinates.
    #---------- start
    
    # For every triangle in the $triangles array.
    for (my $i = 0; $i < length($triangles); $i+) {
        
        # Using the values in the $triangles array as the position of the $icosahedronXVertices, etc. arrays, calculate the centre of the triangles.
        $triangleCentre = triangleCentre($icosahedronXVertices[$triangles[$i][0]],$icosahedronXVertices[$triangles[$i][1]], $icosahedronXVertices[$triangles[$i][2]], $icosahedronYVertices[$triangles[$i][0]], $icosahedronYVertices[$triangles[$i][1]], $icosahedronYVertices[$triangles[$i][2]], $icosahedronZVertices[$triangles[$i][0]], $icosahedronZVertices[$triangles[$i][1]], $icosahedronZVertices[$triangles[$i][2]]);
        
        # Then place the result in the xOfTriangleCentres, etc. arrays.
        $xOfTriangleCentres[$i] = $triangleCentre[0];
        $yOfTriangleCentres[$i] = $triangleCentre[1];
        $zOfTriangleCentres[$i] = $triangleCentre[2];
        
    }
    
    #----------
    # Calculate mid face coordinates.
    #---------- end
    
    #----------
    # Initialise global variables.
    #---------- start
    # TODO What is this? …
    
    $arc = 2 * $asin( sqrt( 5 - sqrt(5)) / sqrt(10) );
    $t = $arc / 2;
    
    $dve = sqrt( 3 + sqrt(5) ) / sqrt( 5 + sqrt(5) );
    $el = sqrt(8) / sqrt(5 + sqrt(5));
    
    #----------
    #
    #---------- end
    
    #----------
    #
    #----------
    # TODO Need to return the values of the face centres.
    
}

#==========
# Spherical to cartesian coordinates
#==========
# Coverts spherical coordinates (rho = 1, theta, phi) to cartesian coordinates, where the angles are given in radians.
#
# Prototype:
# (float $x, float $y, float $z) sphericalToCartesianCoordinates(float $theta, float $phi)
sub sphericalToCartesianCoordinates {
    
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

#==========
# Cartesian to spherical coordinates
#==========
# Converts 3 cartesian coordinates into spherical polar coordinates, where the angles are given in radians.
#
# TODO Why are there 3 inputs, but only 2 outputs, what about rho? …
# TODO Why are the outputs called lattitude and longitude and not rho, theta, and phi? …
# TODO Is $lattitude phi, and $longitude theta, where rho is set at 1?
#
# Prototype:
# (float $longitude, float $lattitude) cartesianToSphericalCoordinates(float $x, float $y, float, $z)
sub cartesianToSphericalCoordinates {
    
    # Get the arguments.
    my $x = $_[0];
    my $y = $_[1];
    my $z = $_[2];
    
    my $a;
    
    #----------
    # Conversion.
    #---------- start
    # TODO How does this work? …
    
    $lattitude = acos($z); # $lattitude = the arc or inverse cosine of $z.
    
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
    
    return ($longitude, $lattitude);

}

#==========
# Triangle determination
#==========
# Determine which triangle and sub triangle the point is in.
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
    for (my $i = 0; $i <= 19; $i++) {
        
        # TODO Need to setup the global variables (if that is what they are) properly, or pass them as arguments.
        $differenceFromXOfTriangleCentre1 = $xOfTriangleCentres[$i] - $x;
        $differenceFromYOfTriangleCentre2 = $yOfTriangleCentres[$i] - $y;
        $differenceFromZOfTriangleCentre3 = $zOfTriangleCentres[$i] - $z;
        $distance2 = sqrt($differenceFromXOfTriangleCentre1**2 + $differenceFromYOfTriangleCentre2**2 + $differenceFromZOfTriangleCentre3**2); # squareRoot(x^2 + y^2 + z^2)
        
        if ($i = 0) { # The first distance is not set yet, so there is no point in a comparison.
            
            # Set the triangle
            $triangle = $i;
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

#==========
# Sub triangle determination
#==========
# Determine which triangle and sub triangle the point is in.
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

#==========
# Triangle determination
#==========
#
# Prototype:
# dymaxifyPoint($triangles[0], $triangles[1], $cartesianCoordinates[0], $cartesianCoordinates[1], $cartesianCoordinates[2]);
sub dymaxifyPoint {
    
    # Get the arguments.
    my $triangle = $_[0];
    my $subTriangle = $_[1];
    my $x = $_[2][0];
    my $y = $_[2][1];
    my $z = $_[2][2];
    my @icosahedronXVertices = $_[3];
    my @icosahedronYVertices = $_[4];
    my @icosahedronZVertices = $_[5];
    my @xOfTriangleCentres = $_[6];
    my @yOfTriangleCentres = $_[7];
    my @zOfTriangleCentres = $_[8];
    
    # Function variables.
    my $axis;
    my $vertex;
    my @longitudeAndLattitude;
    my $xHolder1;
    my $yHolder1;
    my $zHolder1;
    my $xHolder2;
    my $yHolder2;
    my $zHolder2;
    
    my $s; # TODO What does $s stand for? …
    my $gx;
    my $gy;
    my $gz;
    my $a1;
    my $a2;
    my $a3;
    my $a1p;
    my $a2p;
    my $a3p;
    my $xp;
    my $yp;
    my $zp;
    
    # In order to rotate the given point into the template spherical triangle, we need the spherical coordinates of the center of the face and one of the face vertices. So set up which vertex to use.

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
    
    $xHolder1 = $x;
    $yHolder1 = $y;
    $zHolder1 = $z;
    
    $xHolder2 = $icosahedronXVertices[$vertex];
    $yHolder2 = $icosahedronYVertices[$vertex];
    $zHolder2 = $icosahedronZVertices[$vertex];
    
    $longitudeAndLattitude = cartesianToSphericalCoordinates(@xOfTriangleCentres[$triangle], @yOfTriangleCentres[$triangle], @zOfTriangleCentres[$triangle]);
    
    # TODO
    $axis = 3;
    r2(axis,hlng,&h0x,&h0y,&h0z);
    r2(axis,hlng,&h1x,&h1y,&h1z);
    
    $axis = 2;
    r2(axis,hlat,&h0x,&h0y,&h0z);
    r2(axis,hlat,&h1x,&h1y,&h1z);
    
    $longitudeAndLattitude = cartesianToSphericalCoordinates($xHolder1,$yHolder1,$zHolder1);
    $longitudeAndLattitude[0] = $longitudeAndLattitude[0] - degreesToRadians(90);
    
    $axis = 3;
    r2(axis,hlng,&h0x,&h0y,&h0z);
    
    #----------
    # Exact transformation equations.
    #---------- start
    
    gz = sqrt(1 - h0x * h0x - h0y * h0y);
    gs = sqrt( 5 + 2 * sqrt(5) ) / ( gz * sqrt(15) );
    
    gxp = h0x * gs ;
    gyp = h0y * gs ;

    ga1p = 2 * gyp / sqrt(3) + (gel / 3) ;
    ga2p = gxp - (gyp / sqrt(3)) + (gel / 3);
    ga3p = (gel / 3) - gxp - (gyp / sqrt(3));

    ga1 = gt + atan( (ga1p - 0.5 * gel) / gdve);
    ga2 = gt + atan( (ga2p - 0.5 * gel) / gdve);
    ga3 = gt + atan( (ga3p - 0.5 * gel) / gdve);

    gx = 0.5 * (ga2 - ga3);

    gy = (1 / (2 * sqrt(3))) * (2 * ga1 - ga2 - ga3);
    
    #----------
    # Exact transformation equations.
    #---------- end

    /* Re-scale so plane triangle edge length is 1. */

    x = gx / garc;
    y = gy / garc;

    /* rotate and translate to correct position          */

  switch (tri)
   {
     case  1: rotate(240.0,&x, &y);
	      *px = x + 2.0; *py = y + 7.0 / (2.0 * sqrt(3)) ; break;
     case  2: rotate(300.0, &x, &y); *px = x + 2.0;
              *py = y + 5.0 / (2.0 * sqrt(3)) ; break;
     case  3: rotate(0.0, &x, &y);
             *px = x + 2.5; *py = y + 2.0 / sqrt(3); break;
     case  4: rotate(60.0, &x, &y);
              *px = x + 3; *py = y + 5.0 / (2.0 * sqrt(3)) ; break;
     case  5: rotate(180.0, &x, &y);
	      *px = x + 2.5; *py = y + 4.0 * sqrt(3) / 3; break;
     case  6: rotate(300.0, &x, &y);
              *px = x + 1.5; *py = y + 4.0 * sqrt(3) / 3; break;
     case  7: rotate(300.0, &x, &y);
              *px = x + 1.0; *py = y + 5.0 / (2.0 * sqrt(3)) ; break;
     case  8: rotate(0.0, &x, &y);
              *px = x + 1.5; *py = y + 2.0 / sqrt(3); break;
     case  9: if (lcd > 2)
	      {
	      rotate(300.0, &x, &y);
	      *px = x + 1.5; *py = y + 1.0 / sqrt(3);
	      }
	      else
	      {
	      rotate(0.0, &x, &y);
	      *px = x + 2.0; *py = y + 1.0 / (2.0 * sqrt(3));
	      }
	      break;

     case 10: rotate(60.0, &x, &y);
              *px = x + 2.5; *py = y + 1.0 / sqrt(3); break;
     case 11: rotate(60.0, &x, &y);
              *px = x + 3.5; *py = y + 1.0 / sqrt(3); break;
     case 12: rotate(120.0, &x, &y);
              *px = x + 3.5; *py = y + 2.0 / sqrt(3); break;
     case 13: rotate(60.0, &x, &y);
              *px = x + 4.0; *py = y + 5.0 / (2.0 * sqrt(3)); break;
     case 14: rotate(0.0, &x, &y);
	      *px = x + 4.0; *py = y + 7.0 / (2.0 * sqrt(3)) ; break;
     case 15: rotate(0.0, &x, &y);
	      *px = x + 5.0; *py = y + 7.0 / (2.0 * sqrt(3)) ; break;
     case 16: if (lcd < 4)
	      {
		rotate(60.0, &x, &y);
		*px = x + 0.5; *py = y + 1.0 / sqrt(3);
	       }
	       else
	       {
		rotate(0.0, &x, &y);
		*px = x + 5.5; *py = y + 2.0 / sqrt(3);
	       }
	       break;
     case 17: rotate(0.0, &x, &y);
	      *px = x + 1.0; *py = y + 1.0 / (2.0 * sqrt(3)); break;
     case 18: rotate(120.0, &x, &y);
              *px = x + 4.0; *py = y + 1.0 / (2.0 * sqrt(3)); break;
     case 19: rotate(120.0, &x, &y);
              *px = x + 4.5; *py = y + 2.0 / sqrt(3); break;
     case 20: rotate(300.0, &x, &y);
              *px = x + 5.0; *py = y + 5.0 / (2.0 * sqrt(3)); break;

   } /* end switch statement */

}


void rotate(double angle, double *x, double *y)
{
  /* Rotate the point to correct orientation in XY-plane. */

  double ha, hx, hy ;

  ha = radians(angle);
  hx = *x;
  hy = *y;
  *x = hx * cos(ha) - hy * sin(ha);
  *y = hx * sin(ha) + hy * cos(ha);

} /* end rotate procedure */


void r2(int axis, double alpha, double *x, double *y, double *z)
{
  /* Rotate a 3-D point about the specified axis.         */

  double a, b, c;

  a = *x;
  b = *y;
  c = *z;
  if (axis == 1)
  {
   *y = b * cos(alpha) + c * sin(alpha);
   *z = c * cos(alpha) - b * sin(alpha);
  }

  if (axis == 2)
  {
   *x = a * cos(alpha) - c * sin(alpha);
   *z = a * sin(alpha) + c * cos(alpha);
  }

  if (axis == 3)
  {
   *x = a * cos(alpha) + b * sin(alpha);
   *y = b * cos(alpha) - a * sin(alpha);
  }

} /* end of r2 */

#----------
# Functions.
#---------- end