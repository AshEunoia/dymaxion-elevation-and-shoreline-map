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
# TODO Function and commandline argument validation …
# TODO Remove the database connecting and convert the conversion to a function so they can be placed in other scripts.

#----------
# Includes.
#----------
use strict;
use warnings;
use Math::Trig;

# The functions of this file have been gutted and moved into their own modules.