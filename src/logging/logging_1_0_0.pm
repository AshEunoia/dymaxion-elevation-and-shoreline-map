#!/usr/bin/perl

#----------
# Written by: Kalcifer Kandari
# Date: 30 December 2015 23:27:48
#----------

#---------- == Section
#========== == Function

#----------
# Logging
#----------
# Functions to log to standard out.
#
# Prototype:
# log("Message.");
# logBegin("name", "Message.");
# logDone("name");

package Logging;

#----------
# Includes.
#----------
use strict;
use warnings;
use Exporter;

#----------
# Export.
#----------
our @ISA = qw(Exporter);
our @EXPORT_OK = qw(getLongTime timeDifference logger logBegin logDone loopProgress);
our @EXPORT = qw(getLongTime timeDifference logger logBegin logDone loopProgress);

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
# Time difference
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
# Log
#==========
# Outputs a message to standard out with the date and time.
#
# Prototype:
# outputTextLength function log(string $message)
sub logger {
    
    # Get argument.
    my $message = $_[0]; # TODO Better way of writing this? …
    
    # Print.
    $time = time;
    my $longTime = getLongTime($time);
    my $outputText = "$longTime $message";
    print "$outputText\n";
    
    return length($outputText);
    
}

#==========
# Log begin
#==========
# Logs the start of a section of a programme with a message and the date and time to standard out.
#
# Prototype:
# void function logBegin(string $name, string $message)
sub logBegin {
    
    # Get arguments.
    my $message = $_[1];
    my $name = $_[0];

    # Print.
    logger("$message");
    
    # Add the log beginning to the @logs array.
    $logs{$name} = $time;
    
}

#==========
# Log done
#==========
# Logs the completion of a section of a programme with the date and time to standard out.
#
# Prototype:
# void function logDone(string $name, string $message)
sub logDone {
    
    # Get argument.
    my $message = $_[1];
    my $name = $_[0];
    
    # Get and delete the last time from the @logs array.
    my $lastTime = $logs{$name};
    delete($logs{$name});
    
    # Print.
    my @timeDifference = timeDifference($lastTime, time);
    my $hours = $timeDifference[0];
    my $minutes = $timeDifference[1];
    my $seconds = $timeDifference[2];
    logger("$message +$hours\ \bhours $minutes\ \bminutes $seconds\ \bseconds");
    
}

#----------
# Time and logging.
#---------- end

#==========
# Loop progress
#==========
# Logs the progress of a loop with the date and time to standard out.
# Requires an array to be set up before it can be called. This so there are as few calculations as possible in the functions, particularly unnecessary if statements, especially considering this function is meant to be run in loops.
#
# Prototype:
# void function loopProgress(string $name, string $message)
#
# Example of use:
#   my $totalLoops = 1000;
#   my $percent = $totalLoops / 100; # 1 percent of loops.
#   my $counterReset = 5; # At what number of values to reset the counterToLog, and what number of loops to display the progress. Should be less than 1 percent
#   my $loopProgressArray = (
#   "counterTo1Percent", $percent, # Counts down from a full percent of the data.
#   "counterReset", $counterReset, # At what number of values to reset the counterToLog, and what number of loops to display the progress. Should be less than 1 percent
#   "counterToLog", $counterReset, # Counts down from $counterReset.
#   "progressThisTime", time
#   )
#   while (condition) {
#
#       Some calculations;
#
#       $loopProgressArray = loopProgress($loopProgressArray, $totalLoops, $percent);
#
#   }
sub loopProgress {
    
    my %loopProgressArray = $_[0];
    my $totalLoops = $_[1];
    my $percent = $_[2];
    
    $loopProgressArray{"counterTo1Percent"}--;
    $loopProgressArray{"counterToLog"}--;
    $loopProgressArray{"progress"}++;
    if ($loopProgressArray{"counterToLog"} == 0 || $loopProgressArray{"counterTo1Percent"} <= 0) { # Display per $counterToLog or on the percent (useful if $counterToLog is big or the image is small).
        
        $loopProgressArray{"counterToLog"} = $loopProgressArray{"counterReset"};
        
        # If at a full percent enter time taken and a new line.
        if ($loopProgressArray{"counterTo1Percent"} <= 0) {
            
            $loopProgressArray{"counterTo1Percent"} = $percent + $loopProgressArray{"counterTo1Percent"}; # $counterTo1Percent might be minus because of $counterToLog, so if it is, add the negative values to $counterTo1Percent.
            
            $loopProgressArray{"percentProgressInteger"}++;
            my $percentProgressInteger = $loopProgressArray{"percentProgressInteger"};
            
            $loopProgressArray{"progressLastTime"} = $loopProgressArray{"progressThisTime"};
            $loopProgressArray{"progressThisTime"} = time;
            my @progressTimeDifference = timeDifference($progressLastTime, $progressThisTime);
            logger("$percentProgressInteger% +$progressTimeDifference[0]\ \bhours $progressTimeDifference[1]\ \bminutes $progressTimeDifference[2]\ \bseconds\n");
            
        } else {
            
            # Clear percentage progress.
            my $progressStringLength = $loopProgressArray{"progressStringLength"};
            print "\b" x $progressStringLenth if defined $progressStringLength; # TODO Better way of updating the output? …
            
        }
        
        my $percentProgressFloat = sprintf("%.3f", (($progress/$totalLoops) * 100));
        $loopProgressArray{"progressStringLength"} = logger("$percentProgressFloat%");
        
    }
    
    return $loopProgressArray;
    
}