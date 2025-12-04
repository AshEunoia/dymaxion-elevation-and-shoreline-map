#!/usr/bin/perl

#----------
# Written by: Kalcifer Kandari
# Date: 31 December 2015 05:43:08
#----------

#---------- == Section
#========== == Function

#----------
# Neighbour Generation
#----------
# Generates neighbours for every point in a 2.5D '.db' point cloud, where each x and y can only appear once and must be integers and are ordered x -> y.
#
# Prototype:
# perl xyzToDb.pl … TODO
#
# TODO Function and commandline argument validation …
# TODO Remove the database connecting and convert the conversion to a function so they can be placed in other scripts …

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
# Connect to the database.
#---------- start

logBegin("connect", "Connecting to $databaseFile.");

my $databaseFile = $commandLineFileInput;

my $databaseHandle = DBI->connect("dbi:SQLite:dbname=$databaseFile","","",{ RaiseError => 1}) or die $DBI::errstr; # TODO Better error handling with unless? …

logDone("connect", "Done connecting to $databaseFile.");

#----------
# Connect to the database.
#---------- end

#----------
# The loop.
#---------- start

logBegin("loop", "Converting.");

# TODO Get x and y extremes.
# TODO Find all direct neighbours of every point (topLeft, topMiddle, topRight, middleLeft, middleRight, bottomLeft, bottomMiddle, bottomRight, TODO AND ALL THE POINTS FOR 3D voxels AS WELL).
# TODO Find the value with the lowest x with the highest y.
# TODO All neighbours, do nothing more.
# TODO No neighbours, do nothing more.
# TODO If only a corner neighbour is missing, do nothing more.
# TODO Otherwise check the elligible 2nd tier neighbours and follow the straight lines checking the whether the next point exists and whether it has a neighbour that aligns. TODO CHECK IF IT IS AT A RIGHT ANGLE, where step connecting shoudl not happen … Should it happen at all? …
# TODO Could create a finite state machine of direct neighbours? …






# TODO Assign each xyz value in the '.xyz' file to a row if it does not already exist, and give it an incremental ID.
my $lineNumber = 0;
my $x = 0;
my $y = 0;
my $z = 0;
my $id = 0;
my @lineValues;

# Setup the progress logger.

# TODO Find out how many rows are in the table.
my $totalLoops = $.; # Total line numbers in the XYZ file.


my $percent = $totalLoops / 100; # 1 percent of loops.
my $counterReset = 100; # At what number of values to reset the counterToLog, and what number of loops to update the progress. Should be less than 1 percent
my $loopProgressArray = (
"counterTo1Percent", $percent, # Counts down from a full percent of the data.
"counterReset", $counterReset, # At what number of values to reset the counterToLog, and what number of loops to display the progress. Should be less than 1 percent
"counterToLog", $counterReset, # Counts down from $counterReset.
"progressThisTime", time
)

while (<XYZ>) { # For every row in the DB.
    
    if ($lineNumber) { # Except the first.
        
        #----------
        # Insert.
        #---------- start
        # Create the id and extract the x, y, and z values from the XYZ line, then create a new row, inserting the values of the xyz line into the cells.
        
        @lineValues = split(' ', $_); # $_ is the line from the XYZ file, split it by spaces.
        $x = @lineValues[0];
        $y = @lineValues[1];
        $z = @lineValues[2];
        $id = $lineNumber - 1; # Starts at 0. Need to minus 1 because of the 'x y z' line in the XYZ file.
        
        # Create a new row and insert the values of the xyz line into the cells.
        $databaseHandle->do("UPDATE INTO xyz VALUES($id, $x, $y, $z)");
        
        #----------
        # Insert.
        #---------- start
        
        # Progress logging
        $loopProgressArray = loopProgress($loopProgressArray, $totalLoops, $percent);
        
    }
    
    $lineNumber++;
    
}

# Close the file.
logBegin("close", "Closing XYZ file.");
close XYZ;
logDone("close", "Done closing XYZ file.");

# Disconnect from the database.
logBegin("disconnect", "Disconnecting from $databaseFile.");
$databaseHandle->disconnect();
logDone("disconnect", "Done disconnecting from $databaseFile.");

logDone("loop", "Done converting.");

#----------
# The loop.
#---------- end

logDone("convert", "Done converting XYZ file to DB file.");