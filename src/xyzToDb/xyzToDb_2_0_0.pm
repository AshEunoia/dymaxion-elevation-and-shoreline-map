#!/usr/bin/perl

#----------
# Written by: Kalcifer Kandari
# Date: 29 December 2015 23:02:19
#----------

#---------- == Section
#========== == Function

#----------
# XYZ to Database
#----------
# Converts a 2.5D '.xyz' point cloud, where each x and y can only appear once and must be integers and are ordered x -> y, to an indexed SQLite database for quick processing, mainly for faster lookups.
#
# Prototype:
# perl xyzToDb.pl … TODO
#
# TODO Function and commandline argument validation …
# TODO Remove the database connecting and convert the conversion to a function so they can be placed in other scripts … Input XYZ and DB

package xyzToDb;

#----------
# Includes.
#----------
use strict;
use warnings;
use DBI;
use Logging;
use Exporter;

#----------
# Export.
#----------
our @ISA = qw(Exporter);
our @EXPORT_OK = qw(xyzToDb);
our @EXPORT = qw(xyzToDb);

my $time;

#==========
# XYZ to database
#==========
# Prototype:
# databaseHandle function xyztoDb(file FILE, string $databaseFileName)
sub xyzToDb {
    
    my $xyz = $_[0];
    my $db = $_[1];
    
    #----------
    # Create the DB file.
    #---------- start
    # Create the '.db' file if it does not already exist.
    #
    # TODO Convert to a function and place it into a separate script so more than one 'use'd files can use the open database …
    
    logBegin("create", "Creating DB file.");
    
    # TODO Confirm overwrite on the command line? The name is given by the user, so surely they know that it will be overwritten? Confirm anyway …
    $time = getLongTime;
    system("sqlite3", $db);
    if ( $? == -1 ) { # TODO Better way of doing error handling? Using unless for example …
        
        print "$time Command failed: $!\n";
        
    }
    else {
        
        printf "$time Command exited with value %d", $? >> 8;
        
    }
    
    logDone("create", "Done creating DB file.");
    
    #----------
    # Create the DB file.
    #---------- end
    
    #----------
    # Connect to the database.
    #----------
    logBegin("connect", "Connecting to $db.");
    my $databaseHandle = DBI->connect("dbi:SQLite:dbname=$db","","",{ RaiseError => 1}) or die $DBI::errstr; # TODO Better error handling with unless? …
    logDone("connect", "Done connecting to $db.");
    
    logBegin("loop", "Converting.");
    
    #----------
    # Create the tabel.
    #----------
    # Create table if it doesn't already exist, and create columns id (int) x (int) y (int) z (int) if they don't already exist.
    $databaseHandle->do("DROP TABLE IF EXISTS xyz"); # TODO Should it continue where it left off? …
    $databaseHandle->do("CREATE TABLE xyz(id INT PRIMARY KEY, x INT, y INT, z INT)");
    
    #----------
    # The loop.
    #---------- start
    
    # TODO Assign each xyz value in the '.xyz' file to a row if it does not already exist, and give it an incremental ID.
    my $lineNumber = 0;
    my $x = 0;
    my $y = 0;
    my $z = 0;
    my $id = 0;
    my @lineValues;
    
    # Setup the progress logger.
    for (<xyz>); # Find the total number of lines for the progress logger.
    my $totalLoops = $.; # Total line numbers in the XYZ file.
    my $percent = $totalLoops / 100; # 1 percent of loops.
    my $counterReset = 100; # At what number of values to reset the counterToLog, and what number of loops to update the progress. Should be less than 1 percent
    my $loopProgressArray = (
    "counterTo1Percent", $percent, # Counts down from a full percent of the data.
    "counterReset", $counterReset, # At what number of values to reset the counterToLog, and what number of loops to display the progress. Should be less than 1 percent
    "counterToLog", $counterReset, # Counts down from $counterReset.
    "progressThisTime", time
    )
    
    while (<xyz>) { # For every line of the xyz.
        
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
            $databaseHandle->do("INSERT INTO xyz VALUES($id, $x, $y, $z)");
            
            #----------
            # Insert.
            #---------- start
            
            # Progress logging
            $loopProgressArray = loopProgress($loopProgressArray, $totalLoops, $percent);
            
        }
        
        $lineNumber++;
        
    }
    
    logDone("loop", "Done converting.");
    
    #----------
    # The loop.
    #---------- end
    
    return $databaseHandle;
    
}