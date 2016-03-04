


# Selection 
The heart of the disaggregation framework is a method by which 
trucks "select" their origins or destinations based on a size term. The (python)
[code](https://github.com/gregmacfarlane/trucksim_disagg/blob/master/py/disaggregate_trucks.py) for a truck to select its origin or destination county is:


```python
def pick_county(dict_table, sctg, zone): 
  """ 
  :param sctg: the commodity code for the truck's cargo
  :param dict_table: the appropriate lookup table 
  :return: the O or D county FIPS code 
  """ 
  try: 
    a = dict_table[zone][sctg] 
  except KeyError: 
    print "Key not found for zone ", zone, " and commodity ", sctg 
    sys.exit() 
  else: 
    county = np.random.choice( 
      dict_table[zone][sctg].keys(),  
      p=dict_table[zone][sctg].values()
    ) 
    return county
```

The `dict_table` is a dictionary object that returns the selection probability 
of each county in a `zone` based on the commodity the truck is carrying. The 
`random.choice` function from the [numpy](http://www.numpy.org) package selects 
a random county based on the probabilities in the table. 

The rest of this section provides the provenance of all the size terms used by 
the framework.

## Production-side 
The production-side size term is intended to represent the 
probability of a truck carrying a commodity selecting an origin county from
within the given origin FAF region based on the workers in each county producing
that commodity. This probability a function of two ratios:

  1. the production of a commodity made by each industry to the total production
  of the in all industries (this is known as the _make_ coefficient), and 
  2. the proportion of the producing industries' employment located in a county 
  relative to all employees of the relevant industries in the given FAF region.

The primary assumption used in this calculation is that employees in an industry
with multiple products are equally efficient at producing a dollar unit of each 
of product. This assumption is directly related to an efficient markets 
hypothesis,^[If employees were more efficient at producing one good, the firm 
would maximize profits by producing only that good, or the price of the other 
goods would rise to match labor costs with demand.] but will not likely hold in 
all real-world situations.

The commodity flow survey Public Use Micro data Sample (PUMS) file contains 
cleaned and anonymized responses to the 2012 CFS. The data include the 
industry^[Given in either 2- or 4- digit NAICS codes depending on the industry.]
of the firm making the shipment, the commodity shipped, and the shipment's 
monetary value. From this, an analyst can calculate the inferred probability of 
workers in a particular industry shipping a dollar's value of a commodity, or 
the first ratio in the size term. The values of these make coefficients by 
industry are represented in Figure \ref{fig:maketable}.

The second ratio in the size term comes from the 2012 county business patterns 
file. This data contains the count of employees in each industry in each county.
These calculations are straightforward, with the understanding that missing 
values are given the median of the stated range. For instance, if the CBP data 
is missing a count in a county for an industry and the missing code indicates 
between zero and 19 employees exist, the program treats this as if there were 
ten employees.

<div class="figure">
<img src="./images/maketable-1.png" alt="Proportion of commodity  (SCTG) made by industry.\label{fig:maketable}"  />
<p class="caption">Proportion of commodity  (SCTG) made by industry.\label{fig:maketable}</p>
</div>

## Attraction-side 
The CFS is a survey of shippers, and contains no data on the 
shipments received. Calculating the size term on the attraction side is 
therefore slightly more difficult. But as before, the size term is a function of
two ratios:

  1. The proportion of a commodity used by a specific industry relative to all 
  industries using that commodity, and
  2. The proportion of industry employment in a specific county relative to the
  total industry employment in the FAF region.


The bureau of economic analysis produces input-output tables for 
industry-to-industry exchanges at a national level. The program reads one of 
these files, "Use of Commodities by Industries, Before Redefinitions (Producers'
Prices)".^[The code reads the relevant table for 2012 directly from the BEA 
API.] This table contains the total dollar value of all goods and services that 
industry $B$ buys from industry $A$. We assume that industry $B$ buys 
commodities from industry $A$ in proportion to industry $A$'s production of each
commodity, a ratio we can calculate from the make coefficients above.^[This 
assumption has less theoretical support than the efficient production hypothesis
above.] The resulting ratios are known as _use_ coefficients, and are shown 
graphically in Figure \ref{fig:usetable}.

<div class="figure">
<img src="./images/usetable-1.png" alt="Proportion of commodity (SCTG) used by industries.\label{fig:usetable}"  />
<p class="caption">Proportion of commodity (SCTG) used by industries.\label{fig:usetable}</p>
</div>

The second part of the size term is the proportion of use industry employment in
each county of a FAF region, calculated as in the production size terms. The one
alteration required is the addition of consumers to the model. Goods shipped 
directly to consumers use the ratio of all employment in all industries in a 
county to total FAF region employment. Employment is likely a better proxy for 
total purchasing power than raw population, and is available directly in the CBP
dataset, reducing the need for an additional data set.

## Disaggregation to TAZ 
For implementations 
where the code disaggregates to a set of traffic analysis zones instead of 
counties, the truck first picks a county, and then selects among the zones with 
centroids in that county. If a zone covers more than one county --- as in 
external zones in a statewide model --- then trucks bound for those counties 
simply select the same zone.

For implementations where the county-to-county flows
are further disaggregated to zone-to-zone flows, there are two additional sets
of coefficients that relate zone-level employment by category (industrial,
retail, etc.) to the likelihood that a truck carrying a good will be produced in
or attracted to a particular zone. These coefficients are shown in Figure
\ref{fig:local}; the size term for a zone $a$ in county $A$ is the proportional
regression quantity


$$\frac{\beta X_a}{\sum_{b \in A} {\beta X_b}}$$


where $\beta$ are the coefficients on the make or use end of the trip and $X_a$ 
are the zone's socioeconomic variables. The coefficients are taken from the
North Carolina statewide model.

<div class="figure">
<img src="./images/coef_local-1.png" alt="Local make and use coefficients.\label{fig:local}"  />
<p class="caption">Local make and use coefficients.\label{fig:local}</p>
</div>

The regression coefficients are reasonable, with most trucks originating in 
zones with industrial employment and destined for zones with retail or 
industrial employment.

## Imports and Exports 
The framework is only constructed to handle freight truck
flows; intermodal, rail, sea, and air shipments are all filtered out. However 
imports that arrive in the United States by any mode may be shipped to their 
final destination by truck; the inverse pattern is allowed for exports. For this
reason, the framework includes size tables for air, water, and highway imports 
and exports.

The location of airports, seaports, and highway border crossings is available in
the [National Transport Atlas 
Database](http://www.rita.dot.gov/bts/sites/rita.dot.gov.bts/files/publications/national_transportation_atlas_database/2012/index.html)
assembled by the Bureau of Transportation Statistics. This database is compiled
from information provided to BTS by the Federal Aviation Administration, the
U.S. Army Corps of Engineers, and the Customs and Border Patrol, respectively.

The airports database has the location of every airport in United States and its
territories. Not all of these airports handle freight, or indeed are equipped to
do so. The size term for airports is based on the 2006-2010 International Air
Passenger and Freight Statistics Report published by the U.S. Department of
Transportation.^[https://www.transportation.gov/sites/dot.dev/files/docs/2006-2010%20Departures.txt]

The seaports database includes the total volume (weight) of imports and exports 
handled in 2012. Because these numbers are comparable for the vast majority of 
seaports, we do not create separate tables for imports and exports. The size 
term is the sum of import and export volume handled by a seaport divided among 
all the ports in a FAF region.

The highway border crossings database includes the number of trucks using each 
crossing in 2012. The data does not discriminate between inbound and outbound 
trucks, so we do not create separate import and export tables. The size term is 
the number of trucks using a border crossing divided among all the crossings in 
a FAF region.

### Trucks to and from Alaska 
The Alaskan highway network is not included in 
most disaggregation models. Trucks traveling from Alaska to the lower 48 states 
by highway through Canada enter via one of two crossings: trucks bound for 
Arizona, California, Idaho, Oregon, Nevada, Utah, and Washington enter via I-5 
in Washington; trucks bound for the rest of the country enter via I-15 in 
Montana. The inverse corresponding relationship holds for trucks traveling from 
the lower 48 to Alaska.
