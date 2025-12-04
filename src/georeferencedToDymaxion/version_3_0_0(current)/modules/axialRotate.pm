#!/usr/bin/perl

#----------
# Using code by: Robert W. Gray
# Written by: Kalcifer Kandari
# Date: 6 January 2016 15:10:45
#----------

#---------- == Section
#========== == Function

#----------
# Axial Rotate
#----------

package AxialRotate;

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
our @EXPORT_OK = qw(axialRotate);
our @EXPORT = qw(axialRotate);

#==========
# Axial rotate
#==========
# Rotate a 3 cartesian point about a specific axis.
#
# Prototype:
# (float $x, float $y, float $z) axialRotate(float $axis, float $alpha, (float $x, float $y, float $z));
void axialRotate {
    
    # Get the arguments;
    my $axis = $_[0]; # One of the 3 axis, x = 0, y = 1, or z = 2.
    my $alpha = $_[1]; # TODO What is the alpha? Is it the angle of rotation? Why is it called the alpha? …
    my $x = $_[2][0];
    my $y = $_[2][1];
    my $z = $_[2][2];
    
    # Function variables.
    my $holderX = $x;
    my $holderY = $y;
    my $holderZ = $z;
    
    if ($axis == 0) {
        
        $y = $holderY * cos($alpha) + $holderZ * sin($alpha);
        $z = $holderZ * cos($alpha) - $holderY * sin($alpha);
        
    }
    
    if ($axis == 1) {
        
        $x = $holderX * cos($alpha) - $holderZ * sin($alpha);
        $z = $holderX * sin($alpha) + $holderZ * cos($alpha);
        
    }
    
    if ($axis == 2) {
        
        $x = $holderX * cos($alpha) + $holderY * sin($alpha);
        $y = $holderY * cos($alpha) - $holderX * sin($alpha);
        
    }
    
    return ($x, $y, $z);
    
}