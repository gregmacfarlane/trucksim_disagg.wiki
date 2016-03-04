# Introduction
This document outlines a disaggregation methodology for
converting  regional commodity flows into counts of trucks traveling between
arbitrary points. The results of this methodology may be used in a
simulation-based transport model or aggregated for use in a more traditional
travel demand model.

## Purpose and Need
Freight flows are an important consideration in statewide
and large urban travel demand models, though data to create them can be
difficult to obtain. The primary dataset for freight flows in the United States
is the Freight Analysis Framework (FAF) developed by Oak Ridge National
Laboratory on behalf of the Federal Highway Administration. The FAF is derived
from the Commodity Flow Survey and contains modeled freight flows in dollars and
tons for 43 commodities between approximately 130 regions. The principal
challenge in using the FAF for transportation planning at any meaningful scale
is that these regions are too large to adequately assign flows to highway links
and thereby study policy or infrastructure alternatives.

Practitioners and academics have developed many different methods for
disaggregating these region-to-region flows into county-to-county or
region-to-region flows. All methods have strengths and weaknesses; this new
method is designed with a few specific goals in mind:

  - _Simulation-ready_:  Outputs of the framework are discrete, individual plans
  that can be simulated with a transport engine such as MATSim.
  - _Uniform_: A single methodology that can be applied with minimal
  modification to study freight flows in any state or multi-state region.
  - _Simplicity_: Design the framework around a few basic steps. If a
  recommended improvement to the framework adds substantial complexity or
  requires substantial effort but produces only marginal benefit, it should be
  avoided.
  - _Transparency_: The disaggregation code is written clearly in free software
  (R and Python), and is available in a public
  [GitHub](https://github.com/gregmacfarlane/trucksim_disagg) repository.
  Datasets that the simulation uses are clearly referenced or linked to, and are
  free to the general public. Constructive comment and contributions are sought
  and welcome from all.^[Ideally, with a pull request on GitHub.]

The design paradigm for this new disaggregation methodology involves first
_discretizing_ the regional dollar and ton commodity flows into an integer
number of trucks carrying the goods, and then _selecting_ an origin and
destination for them to travel between. The remainder of this document discusses
these steps in turn.
