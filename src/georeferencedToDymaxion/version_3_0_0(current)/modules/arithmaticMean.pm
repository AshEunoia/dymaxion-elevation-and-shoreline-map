#!/usr/bin/perl

#----------
# Written by: Kalcifer Kandari
# Date: 6 January 2016 13:47:27
#----------

#---------- == Section
#========== == Function

#----------
# Arithmatic mean
#----------

package ArithmaticMean;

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
our @EXPORT_OK = qw(arithmaticMean);
our @EXPORT = qw(arithmaticMean);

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