#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 6 January 2016 15:09:37
#----------

#---------- == Section
#========== == Function

#----------
# Rotate 2D
#----------

package Rotate2D;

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
our @EXPORT_OK = qw(rotate2D);
our @EXPORT = qw(rotate2D);

#==========
# Rotate 2D
#==========
# Rotate the point to the correct orientation in xy plane.
#
# TODO How does this work (what is happening here)? About what axis is the rotation? …
#
# Prototype:
# (float $x, float $y) rotate2D(float $angle, float $x, float $y);
sub rotate2D {
    
    # Get the arguments.
    my $angle = $_[0];
    my $x = $_[1];
    my $y = $_[2];
    
    # Function variables.
    my $holderX = $x;
    my $holderY = $y;
    
    $angle = degreesToRadians(angle);
    $x = $holderX * cos($angle) - $holderY * sin($angle);
    $y = $holderX * sin($angle) + $holderY * cos($angle);
    
    return ($x, $y);
    
}
