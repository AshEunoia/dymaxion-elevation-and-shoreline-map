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
# TODO Separate the time and logging into a separate script …

#----------
# Includes.
#----------
use DBI;
use strict;
use warnings;

#----------
# Command line arguments.
#----------
my $commandLineFileInput = $ARGV[0];
my $commandLineFileOutput = $ARGV[1];

#----------
# Time and logging.
#---------- start
# TODO Fix this, there needs to be an easy way to log (start and end), and have nested logs (starts and ends within starts and ends … An array of active log starts (with names), when a log ends it is removed from the list, each list item has a name and a start time …

my $time;

#==========
# Get long time
#==========
# Prototype:
# void function getLongTime(opt int $time)
sub getLongTime {
    
    if ($_[0]) {
        return strftime("%d %B %Y %H:%M:%S", localtime($_[0]));
    } else {
        return strftime("%d %B %Y %H:%M:%S", localtime(time));
    }
    
}

#==========
# timeDifference
#==========
# Prototype:
# array function timeDifference(int $lastTime, int $thisTime)
sub timeDifference {
    
    # Get arguments.
    my $lastTime = $_[0];
    my $thisTime = $_[1];
    
    my $hours;
    my $minutes;
    my $seconds;
    my $theTime;
    my $timeDifference;
    
    $timeDifference = $thisTime - $lastTime;
    $hours = floor($timeDifference / 60 / 60);
    $timeDifference = $timeDifference - ($hours * 60 * 60);
    $minutes = floor($timeDifference / 60);
    $seconds = $timeDifference - ($minutes * 60);
    if ($seconds == 0) {
        $seconds = "<1";
    }
    
    my @timeDifferences = ($hours, $minutes, $seconds);
    
    # TODO Is the '\ \b' necessary, could it not be '$hours\hours' for example? …
    return @timeDifferences;
    
}

# Associative array.
#
# Prototype:
# $name -> $time
my %logs;

#==========
# Log begin
#==========
# Logs the start of a section of a programme.
#
# Prototype:
# void function logBegin(string $name, string $message)
sub logBegin {
    
    # Get arguments.
    my $message = $_[1]; # TODO Better way of writing this? …
    my $name = $_[0]; # TODO Better way of writing this? …

    # Print.
    $time = time;
    my $longTime = getLongTime($time);
    print "$longTime $message\n";
    
    # Add the log beginning to the @logs array.
    $logs{$name} = $time;
    
}

#==========
# Log done
#==========
# Logs the completion of a section of a programme.
#
# Prototype:
# void function logDone(string $name)
sub logDone {
    
    # Get argument.
    my $name = $_[0];
    
    # Get and delete the last time from the @logs array.
    my $lastTime = $logs{$name};
    delete($logs{$name});
    
    # Print.
    my @timeDifference = timeDifference($lastTime, time);
    my $hours = $timeDifference[0];
    my $minutes = $timeDifference[1];
    my $seconds = $timeDifference[2];
    print "Done. +$hours\ \bhours $minutes\ \bminutes $seconds\ \bseconds\n";
    
}

#----------
# Time and logging.
#---------- end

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

logDone("open");

#----------
# Open original XYZ.
#---------- end

#----------
# Create the DB file.
#---------- start
# Create the '.db' file if it does not already exist.
#
# TODO Convert to a function and place it into a separate script so more than one 'use'd files can use the open database …

logBegin("create", "Creating DB file.");

my $databaseFile = $commandLineFileOutput;

# TODO Confirm overwrite on the command line? The name is given by the user, so surely they know that it will be overwritten? Confirm anyway …
$time = getLongTime;
system("sqlite3", $databaseFile);
if ( $? == -1 ) { # TODO Better way of doing error handling? Using unless for example …
    
    print "$time Command failed: $!\n";
    
}
else {
    
    printf "$time Command exited with value %d", $? >> 8;
    
}

logDone("create");

#----------
# Create the DB file.
#---------- end

# Connect to the database.
my $databaseHandle = DBI->connect("dbi:SQLite:dbname=$databaseFile","","",{ RaiseError => 1}) or die $DBI::errstr; # TODO Better error handling with unless? …

#----------
# The loop.
#---------- start

logBegin("loop", "Converting.");

# Create table if it doesn't already exist, and create columns id (int) x (int) y (int) z (int) if they don't already exist.
$databaseHandle->do("DROP TABLE IF EXISTS xyz"); # TODO Should it continue where it left off? …
$databaseHandle->do("CREATE TABLE xyz(id INT PRIMARY KEY, x INT, y INT, z INT)");

# TODO Assign each xyz value in the '.xyz' file to a row if it does not already exist, and give it an incremental ID.
my $lineNumber = 0;
my $x = 0;
my $y = 0;
my $z = 0;
my $id = 0;
my @lineValues;

# Variables for the progress counter.
for (<XYZ>); # Find the total number of lines for the progress.
my $lineNumbers = $.; # Total line numbers in the XYZ file.
my $percentProgress = 0; # Percent done.
my $progress = 0; # Number of pixels done.
my $percentTotal = 0; # Percentage progress.
my $progressString; # Progress output string.
my $percent = $lineNumbers / 100;
my $percentCount = $percent; # Counts down from a full perset of the data.
my $counterReset = 100; # At what number of values to reset the counter.
my $counter = $counterReset; # Counts down from $counterReset.
my $progressLastTime;
my $progressThisTime = time;
my @progressTimeDifference;

while (<XYZ>) { # For every line of the xyz.
    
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
        
        #----------
        # Progress logging.
        #---------- start
        # Display time and progress percentage.
        #
        # TODO Convert this to a function? (It's used in more than one file) …
        
        $percentCount--;
        $counter--;
        if ($pixelCounter == 0 || $percentCount <= 0) { # Display per $counter or on the percent (useful if $counter is big or the image is small).
            
            $counter = $counterReset;
            
            # If at a full percent enter time taken and a new line.
            if ($percentCount <= 0) {
                
                $percentCount = $percent + $percentCount; # $percentCount might be minus because of $counter, so if it is, add the negative values to $percentCount.
                
                $progressLastTime = $progressThisTime;
                $progressThisTime = time;
                @progressTimeDifference = timeDifference($progressLastTime, $progressThisTime);
                print " Done. +$progressTimeDifference[0]\ \bhours $progressTimeDifference[1]\ \bminutes $progressTimeDifference[2]\ \bseconds\n";
                
            } else {
                
                # Clear percentage progress.
                print "\b" x length($progressString) if defined $progressString; # TODO Better way of updating the output? …
                
            }
            
            $percentTotal = ($progress/$lineNumbers) * 100;
            $percentTotal = sprintf("%.3f", $percentTotal);
            $time = getLongTime;
            $progressString = "$time $percentTotal%";
            print "$progressString";
            
        }
        
        #----------
        # Progress logging.
        #---------- end
        
    }
    
    $lineNumber++;
    
}

$progressLastTime = $progressThisTime;
$progressThisTime = time;
@progressTimeDifference = timeDifference($progressLastTime, $progressThisTime);
print " Done. +$progressTimeDifference[0]\ \bhours $progressTimeDifference[1]\ \bminutes $progressTimeDifference[2]\ \bseconds\n";

# Close the file.
close XYZ;

# Disconnect from the database.
$databaseHandle->disconnect();

logDone("loop");

#----------
# The loop.
#---------- end

logDone("convert");
