#!/usr/bin/perl

#----------
# Written by: Kalcifer Kandari
# Date: 23 June 2015 16:22:56
#----------

#---------- == Section
#========== == Function

#----------
# TIFF to XYZ
#----------
# Converts a greyscale TIFF with an alpha channel to an '.xyz' file that does not include points for pixels with a positive alpha channel.
#
# Prototype:
# perl tiffToXyz.pl … TODO
#
# TODO Function and commandline argument validation …

#----------
# Includes.
#----------
use Imager;
use Imager::File::TIFF; # Install using "$ env "ARCHFLAGS=-arch x86_64" cpan -i Image::File::TIFF" on OSX Yosemite ( https://rt.cpan.org/Public/Bug/Display.html?id=88039 ).
use POSIX;
use Math::Round;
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
logBegin("convert", "Converting TIFF file to XYZ file.");

#----------
# Open original image.
#---------- start

logBegin("open", "Opening image.");

# Open image.
my $image = Imager->new;
$image->open( file => "$commandLineFileInput" )
	or die $image->errstr;

logDone("open");

#----------
# Open original image.
#---------- end

# Get the width and height of the original image.
my ($width, $height) = ($image->getwidth, $image->getheight);

#----------
# Create the XYZ file.
#---------- start

logBegin("create", "Creating XYZ file.");

my $xyzFile = $commandLineFileOutput;

$time = getLongTime;
unless(open FILE, '>'.$xyzFile) {
    
    die "$time Unable to create $commandLineFileOutput\n";
    
}

logDone("create");

#----------
# Create the XYZ file.
#---------- end

#----------
# The loop.
#---------- start

logBegin("loop", "Converting.");

# Variables for progress counter.
my $imageArea = $width * $height;
my $imagePercent = $imageArea / 100; # How many pixels make up one percent of the image.
my $percentCount = $imagePercent; # Number of pixels of percentage decrimented on each pixels complete.
my $percentProgress = 0; # Percent done.
my $imageProgress = 0; # Number of pixels done.
my $percentTotal = 0; # Percentage progress.
my $progressString; # Progress output string.
my $pixelCounterReset = 1000; # Set this to $imagePercent for per percent updates (integer percent updates)
my $pixelCounter = $pixelCounterReset; # Pixel count down, used for progress output which is done every time $pixelCounter reaches 0 or less.
my $progressLastTime;
my $progressThisTime = time;
my @progressTimeDifference;

my $r; # Red.
my $g; # Green.
my $b; # Blue.
my $a; # Alpha.

print FILE "x y z\n";

# For every row starting from the bottom until it reaches the height of the original image.
for (my $y = 0; $y < $height; $y++) {
    
    # For every x coordinate starting at the left until it reaches the width of the original image.
    for (my $x = 0; $x < $width; $x++) {
        
        #----------
        # Conversion.
        #---------- start
        
        # Get the pixel from the original image.
        #
        # TODO Will this work for 16 bits per channel? …
        my $colour = $image->getpixel( x => $x, y => $y );
        ($r, $g, $b, $a) = $colour->rgba;
        # The greyscale channel is actually $r, and the alpha channel is actually $g. $b and $a are unused.
        my $greyscale = $r;
        my $alpha = $g;
        
        # If there is no alpha.
        if ($alpha == 255) {
            
            my $z = $greyscale;
            
            # TODO Write to xyz file once per certain amount of pixels, or continuously (every pixels)? … Continuously slower? …
            print FILE "$x $y $z\n";
            
        }
        
        #----------
        # Conversion.
        #---------- end
        
        #----------
        # Progress logging.
        #---------- start
        # Display time and progress percentage.
        
        $imageProgress++;
        $percentCount--;
        $pixelCounter--;
        if ($pixelCounter == 0 || $percentCount <= 0) { # Display per $pixelCounter or on the percent (useful if $pixelCounter is big or the image is small).
            
            $pixelCounter = $pixelCounterReset;
            
            # If at a full percent enter time taken and a new line.
            if ($percentCount <= 0) {
                
                $percentCount = $imagePercent + $percentCount; # $percentCount might be minus because of $pixelCounter, so if it is, add the negative values to $percentCount.
                
                $progressLastTime = $progressThisTime;
                $progressThisTime = time;
                @progressTimeDifference = timeDifference($progressLastTime, $progressThisTime);
                print " Done. +$progressTimeDifference[0]\ \bhours $progressTimeDifference[1]\ \bminutes $progressTimeDifference[2]\ \bseconds\n";
                
            } else {
                
                # Clear percentage progress.
                print "\b" x length($progressString) if defined $progressString; # TODO Better way of updating the output? …
                
            }
            
            $percentTotal = ($imageProgress/$imageArea) * 100;
            $percentTotal = sprintf("%.3f", $percentTotal);
            $time = getLongTime;
            $progressString = "$time $percentTotal%";
            print "$progressString";
            
        }
        
        #----------
        # Progress logging.
        #---------- end
    }
}

$progressLastTime = $progressThisTime;
$progressThisTime = time;
@progressTimeDifference = timeDifference($progressLastTime, $progressThisTime);
print " Done. +$progressTimeDifference[0]\ \bhours $progressTimeDifference[1]\ \bminutes $progressTimeDifference[2]\ \bseconds\n";

close FILE;

logDone("loop");

#----------
# The loop.
#---------- end

logDone("convert");
