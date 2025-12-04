#!/usr/bin/perl

#----------
# Written by: Kalcifer Kandari
# Date: 31 December 2015 05:21:59
#----------

#---------- == Section
#========== == Function

#----------
# Convert XYZ to Database
#----------
# Converts a 2.5D '.xyz' point cloud, where each x and y can only appear once and must be integers and are ordered x -> y, to an indexed SQLite database for quick processing, mainly for faster lookups.
#
# Prototype:
# perl xyzToDb.pl … TODO
#
# TODO Function and commandline argument validation …
# TODO Remove the database connecting and convert the conversion to a function so they can be placed in other scripts … Input XYZ and DB

#----------
# Includes.
#----------
use strict;
use warnings;
use DBI;
use Logging;

my $time;

#----------
# Command line arguments.
#----------
my $commandLineFileInput = $ARGV[0];
my $commandLineFileOutput = $ARGV[1];

print "\n";
logBegin("convert", "Converting XYZ file to DB file.");

#----------
# Open original XYZ.
#---------- start

logBegin("open", "Opening XYZ.");

# Open XYZ.
$time = getLongTime;
unless(open XYZ, '<', $commandLineFileInput or die $!) {
    
    die "$time Unable to open $commandLineFileInput\n";
    
}

logDone("open", "Done opening XYZ.");

#----------
# Open original XYZ.
#---------- end

my $databaseFile = $commandLineFileOutput;

# Convert XYZ to DB.
my $databaseHandle = xyzToDb(XYZ, $databaseFile);

#----------
# Close original XYZ.
#----------
logBegin("close", "Closing XYZ file.");
close XYZ;
logDone("close", "Done closing XYZ file.");

#----------
# Disconnect from the database.
#---------- start
logBegin("disconnect", "Disconnecting from $databaseFile.");
$databaseHandle->disconnect();
logDone("disconnect", "Done disconnecting from $databaseFile.");

logDone("loop", "Done converting.");

#----------
# The loop.
#---------- end

logDone("convert", "Done converting XYZ file to DB file.");