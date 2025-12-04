<!-- 2015-12-23-01-12-21 -->

# Dymaxion elevation and shoreline map (DESM)

A script to convert global elevation data to the Dymaxion map projection with added shoreline data.

***NOTE:** I'm going to be honest, this work was done in 2015 and I am now making it public in 2025, I don't remember exactly how the scripts are organised, especially considering they were written before I used version control.*

## About the images

The images in this article are PNGs, but also exist as TIFFs. The PNGs are at least 5K resolution (5120x2880px), but the TIFFs are 43200x21600px. Below is a scale to show how big the originals really are.

*This image is 5K resolution versus GEBCO resolution. If the GEBCO image was printed at 300dpi it would be about the size of an average human at 1.83 metres tall:*

![Size comparison between GEBCO data and a 5K image.](images/size-comparison.png "Size comparison")

The images were created using GEBCO elevation data with VMap0 shoreline data overlayed using QGIS and Photoshop, and then Dymaxified using a modified Perl script.

## About the script

The Dymaxify script is a modified version of a script by Schuyler D. Erle, and was originally downloaded from <http://iconocla.st/hacks/dymax/dymaxify.pl>, however that site is no longer available.

This script uses a Perl module called Geo::Dymaxion, again by Schuyler D. Erle, and can be found at The Comprehensive Perl Archive Network (CPAN). It plots latitude/longitude on a Fuller Dymaxion map, and the script gave an easy way to do this.

As much as the script was easy to start running, the interpolation method is very crude and could be improved.

*The original elevation data:*

![Preview of the original GEBCO elevation data](images/original-elevation.png "Original GEBCO elevation data")

*Dymaxified elevation data with no background:*

![](images/elevation-small.png "")

*Elevation data with the oceans converted to alpha:*

![](images/original-elevation-alpha-small.png "")

*Dymaxified elevation data with the oceans and background converted to alpha:*

![](images/elevation-alpha-small.png "")

*Dymaxified elevation data with the oceans (green) and background (red):*

![](images/all-small.png "")

## Extra

This is what happens when the elevation data is put through the Dymaxify script twice at 5K resolution.

*Dymaxified elevation data run through the Dymaxify script again, converting everything but the landmasses to alpha:*

![](images/landmass-alpha-dymaxified-small.png "")

*Dymaxified elevation data run through the Dymaxify script again, this time retaining the oceans (green) and background (red and blue) data:*

![](images\all-dymaxified-small.png "")

## Purpose and reasoning

The maps produced by the scripts are intended to be used in animation.

### Digital Elevation Maps (DEMs)

The two main ways of creating realistic terrain data for digital manipulation are to either to simulate it using [geomorphological models](https://www.youtube.com/watch?v=kkuZtm7ENOA), or use terrain data that already exists as a [DEM](https://en.wikipedia.org/wiki/Digital_elevation_model), which is elevation data converted to greyscale bitmaps.

A DEM was chosen because, as of writing, simulating terrain formation is complicated, software currently built that does this is not easily accessible, and the results are not guaranteed to be entirely realistic. Whereas DEMs provide realistic data and is easy to acquire. The trade-off is that DEMs may not be near the detail of simulated data, and the parameters for its creation are completely fixed.

### Map projection

[Map projections](https://en.wikipedia.org/wiki/Map_projection) seeks to convert 2D data in 3D space, the surface of the Earth for example, to just 2D data.

DEMs are usually presented in the [equirectangular map projection](https://en.wikipedia.org/wiki/Equirectangular_projection), which possess large amounts of unwanted distortion, particularly at the poles. There are many projects that aim to minimise distortion, such as the [Dymaxion map projection](https://en.wikipedia.org/wiki/Dymaxion_map), or the Waterman butterfly [projection](https://en.wikipedia.org/wiki/Waterman_butterfly_projection). Both these projections essentially transform the [spheroid](https://en.wikipedia.org/wiki/Spheroid) Earth to a 3D shape with flat sides, such as a [polyhedron](https://en.wikipedia.org/wiki/Polyhedron), which is then unfolded while attempting to avoid splitting the shape on edges that intersect land.

The Dymaxion Projection was chosen over the Waterman Butterfly Projection because the overall shape is more consistent, and fewer landmasses are intersected, namely Greenland.

## About the data

The DESM was created using 'GEBCO' elevation data found at [NASA's Visible Earth](http://visibleearth.nasa.gov/view.php?id=73934), and 'VMap0' shoreline data found at [GIS Lab](http://gis-lab.info/qa/vmap0-eng.html).

There is better data than the 'GEBCO' DEM data, namely 'ASTER GDEM' found at [Joint Space Systems](http://gdem.ersdac.jspacesystems.or.jp/search.jsp) and the [United States Geological Survey (USGS)](http://gdex.cr.usgs.gov/gdex/), however this is considerably higher resolution, and would have taken a considerably longer period of time to process (read weeks), and would be better done with a unified script.

There is also better coastline data, namely 'Global Shoreline Data' found at [the National Geospatial-Intelligence Agency [NGA](http://msi.nga.mil/NGAPortal/DNC.portal?_nfpb=true&_pageLabel=dnc_portal_page_72)), however this would take quite some time to put together.

Many useful links were found in [an article on OceanTeacher.org](http://library.oceanteacher.org/OTMediawiki/index.php/Coastlines_and_Land_Masks#World_Vector_Shoreline_.28WVS.29).
