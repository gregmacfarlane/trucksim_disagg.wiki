

# Limitations 
Adopting a simulation framework provides many advantages in terms 
of writing clear and intuitive computer code, incorporating activity-based 
decision structures, and preparing outputs for advanced assignment 
methodologies. Nevertheless, This path required some design decisions that are 
based in judgement but not on data, and may need to be revisited in the future.

Flows less than a quarter of a truck load are discarded, and all other flows are
rounded up to a whole number. It would be equally justified to round all flows 
down to a whole number, or consolidate multiple small flows into a single truck 
configuration. We expect the consequences of this assumption are minimal, though
we have not performed exhaustive sensitivity tests.

Empty trucks travel between FAF regions based on the FAF traffic analysis 
methodology; more advanced methodologies such has matrix balancing are not used 
in an effort to be simple and transparent, though they may be more theoretically
justified.

Most travel demand models rely on the concept of an "average day", where
infrequent origin-destination flows may be represented by decimal values less
than one. For example, imagine a zone pair with 100 trucks traveling between
them each year. In an aggregate travel demand model, this would be represented
as $100 / 365.25  = 0.2737851$ trucks per day. In the simulation by
contrast, this is represented as a random probability where each of the 100
trucks would have a $1 / 365.25 = 0.0027379$ probability of running on a
given day; in some simulated days none of these trucks would be modeled, but in
some days one or more trucks could be. Figure \ref{fig_binom} shows the
frequency of different truck values at these probabilities in 10,000 repeated
simulations.

<div class="figure">
<img src="./images/rbinom-1.png" alt="Number of trucks in 10,000 simulated days at 100 trucks per year.\label{fig_binom}"  />
<p class="caption">Number of trucks in 10,000 simulated days at 100 trucks per year.\label{fig_binom}</p>
</div>

A consequence of this is the possibility of outlying simulations, and the need
to test outputs for sensitivity to random variation. In principal major highway
link volumes should be robust to such variation, but smaller projects could be
highly sensitive.
