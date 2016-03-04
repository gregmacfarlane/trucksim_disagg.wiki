# Discretization
The documentation for FAF version 3 included a
[methodology](http://faf.ornl.gov/fafweb/Data/Freight_Traffic_Analysis/chap3.htm)
to convert freight flows to a number of trucks.^[FAF3 Freight Traffic Analysis,
[http://faf.ornl.gov/fafweb/Data/Freight_Traffic_Analysis/faf_fta.pdf](http://faf.ornl.gov/fafweb/Data/Freight_Traffic_Analysis/faf_fta.pdf)]
There are three types of factors included with this methodology:

  1. Allocation factors that determine the truck configuration (single-unit,
 combination-semi, etc.) based on the distance traveled (Table 3.3).
  2. Empty truck factors that determine the percent of empty
 trucks traveling between two FAF regions based on the configuration and the
 whether the shipment is domestic or a land-border shipment (Table 3.5).^[NAFTA
 allows trucks to carry goods across borders, but not necessarily return full;
 hence, international shipments have a greater percentage of empty trucks.]
  3. Payload equivalency factors that determine how much of each commodity a
 truck of a given configuration and vehicle type can carry (Appendix A).

This method is based on 2007 commodity flow survey data processed by Oak Ridge
National Laboratory; when an updated methodology based on the 2012 commodity
flow survey becomes available the framework will be updated.

Applying these factors to the FAF data results in a decimal number of trucks of
each configuration -- empty and full -- traveling between FAF regions in a
calendar year. The simulation framework used in the selection step requires
a discrete number of trucks; as a consequence, we filter out flows less than one
quarter of a truck load and round up to the nearest whole number.
