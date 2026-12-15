local mod = get_mod("the_last_stronghold")
local Navigation = {}
local visited
local BREACH_LINKS = "lotr_culvert_climbs"
local SETTLED_RUBBLE = "levels/the_last_stronghold/units/deeping_wall_settled_collision"
local bounds = {
    wall = {13.0175, -23.7744, -5.65, 4.72, 2.34, 2.20},
    missing_deck = {13.0175, -23.7744, 0, 4.72, 2.45, 1.10},
    gate = {-63.60, -9.322, 9.976, 2.52, 0.38, 2.85},
    hall_doors = {-63.60, -62.116, 20.62, 1.44, 0.24, 1.92},
    west_stairs = {-4.88,-26.30,-6.45,3.07,1.10,.68},
    east_stairs = {30.52,-26.38,-6.46,3.34,1.12,.69},
    west_foundation_1 = {-6.12,-22.87,-6.05,3.38,1.87,1.95},
    west_foundation_2 = {0,-23.48,-6.05,2.85,1.87,1.95},
    west_foundation_3 = {6.77,-23.82,-6.05,4.08,1.87,1.95},
    east_foundation_1 = {19.24,-23.82,-6.05,3.79,1.87,1.95},
    east_foundation_2 = {25.75,-23.50,-6.05,2.87,1.87,1.95},
    east_foundation_3 = {32.04,-22.89,-6.05,3.60,1.87,1.95},
}
-- World-space bounds of the seven individual rocks in deeping_wall_settled_collision.
local rubble = {
    {6.825,-17.025,-5.00,1.15,1.00,1.75}, {21.045,-15.465,-5.25,.83,.97,1.65},
    {6.29,-31.125,-5.57,.86,.76,1.60}, {20.02,-32.39,-5.70,.89,1.02,1.55},
    {5.315,-13.68,-5.20,.84,1.15,1.60}, {22.385,-28.755,-5.63,1.01,1.00,1.60},
    {8.775,-34.39,-6.00,.83,.81,1.60},
}

-- Climbing onto stairs and ramps (the user, 2026-11-22: "let enemies climb/vault up the side of the stairs this goes
-- for all stairs and slopes very easy to cheese them", and of a ramp by the gate "make sure enimies can climb up these
-- ramps"). The level was converted without the game's ledge generator, so apart from the ladders and the culvert
-- rubble an enemy could only reach a stair by its foot. work/map-siege-polish/survey/gen_climbs.py found every place
-- inside the courtyard and the keep where the walkable mesh ends at an edge with walkable floor 0.7 to 7.6 m below
-- it just outside, and validate_climbs.py kept those with no railing or wall across the edge, a clear drop, a side
-- wall to climb and head room (172 of 453; since the crate corner's re-bake of 2026-11-23, 179 of 461 on the new
-- mesh: 163 as before, 16 new by the cliff stair and up the rock beside it, 9 gone where the mesh's edge moved). The
-- last four (the user, 2026-11-23: "standing hear this is above the front gates they dont attack just snat and look at
-- you on both sides") go from the gate's walk up onto the three slabs over the doors and onto the east nest's inner
-- wall, where a defender stood out of reach (work/map-navmesh-rebake/rock_climbs.py on the gate's top).
-- Each is the game's own ledge: climbed with the breed's climb animation,
-- and jumped down too where it is no taller than the game's 5.1 m limit for two-way ledges. None is made on the
-- field, the causeway, the Deeping Wall's outer face or in the gate passage, so the opening's ladders and the ramp
-- routing are unchanged. {lower x, y, z, upper x, y, z, edge x, y, z}, on the walking mesh.
local CLIMBS = {
    {17.697,-89.183,22.926,17.319,-91.452,30.104,17.385,-91.058,29.768},
    {12.010,-88.179,25.991,12.447,-89.926,29.088,12.350,-89.537,28.724},
    {15.974,-88.716,23.449,14.347,-90.343,29.531,14.630,-90.060,29.194},
    {7.087,-85.961,6.623,9.318,-85.403,11.387,8.930,-85.500,11.381},
    {14.725,-85.547,2.012,12.425,-85.547,9.855,12.825,-85.547,9.559},
    {31.604,-85.916,2.712,30.850,-84.282,8.412,31.017,-84.645,8.397},
    {-28.620,-84.028,18.274,-30.420,-84.028,19.372,-30.020,-84.028,19.290},
    {-26.712,-84.211,15.868,-28.085,-84.486,17.952,-27.692,-84.407,17.716},
    {-7.668,-81.868,2.335,-8.046,-84.137,3.510,-7.980,-83.743,3.185},
    {19.836,-84.548,-5.109,22.101,-84.148,-3.969,21.708,-84.218,-4.099},
    {-24.320,-83.457,13.259,-26.620,-83.457,15.211,-26.220,-83.457,14.918},
    {32.489,-82.026,1.950,31.025,-83.072,8.308,31.350,-82.840,8.245},
    {-26.695,-82.222,15.355,-28.995,-82.222,18.376,-28.595,-82.222,18.233},
    {8.341,-81.415,8.841,8.434,-82.812,11.036,8.407,-82.412,10.964},
    {8.883,-79.445,1.426,8.883,-81.245,8.802,8.883,-80.845,8.805},
    {11.190,-80.061,1.119,10.544,-81.741,8.537,10.688,-81.368,8.453},
    {32.004,-80.565,1.627,29.947,-81.594,8.168,30.305,-81.415,8.137},
    {-28.165,-80.227,16.680,-29.565,-80.227,18.396,-29.165,-80.227,18.155},
    {-31.873,-77.945,21.032,-31.873,-79.345,21.939,-31.873,-78.945,21.939},
    {-20.626,-79.510,8.502,-22.683,-78.481,12.011,-22.325,-78.660,11.750},
    {32.355,-78.722,-3.072,30.391,-77.526,-2.041,30.732,-77.734,-2.192},
    {-22.275,-76.427,10.263,-23.675,-76.427,11.792,-23.275,-76.427,11.437},
    {33.760,-76.278,-3.242,31.763,-75.137,-2.201,32.110,-75.335,-2.378},
    {-18.870,-73.957,3.933,-19.970,-73.957,5.489,-19.570,-73.957,5.161},
    {34.276,-74.415,-3.205,32.713,-73.522,-2.283,33.060,-73.720,-2.476},
    {38.156,-74.251,-6.548,36.242,-72.976,-3.635,36.575,-73.198,-3.860},
    {-27.455,-72.105,16.040,-29.755,-72.105,18.056,-29.355,-72.105,17.755},
    {35.055,-72.811,-3.086,33.467,-71.964,-2.174,33.820,-72.153,-2.352},
    {38.319,-73.211,2.519,39.945,-71.585,7.365,39.663,-71.868,7.335},
    {37.423,-72.348,1.163,38.524,-70.329,6.953,38.332,-70.680,6.824},
    {40.619,-70.056,-6.203,38.656,-68.856,-3.799,38.998,-69.065,-4.037},
    {35.753,-67.185,1.040,37.725,-68.368,6.606,37.383,-68.162,6.538},
    {-23.750,-66.500,10.982,-26.050,-66.500,13.208,-25.650,-66.500,12.848},
    {36.964,-65.754,1.318,39.196,-66.312,4.446,38.807,-66.215,4.501},
    {-16.788,-60.955,1.455,-15.540,-62.252,5.560,-15.817,-61.964,5.526},
    {-18.313,-60.799,1.734,-20.525,-60.168,5.916,-20.140,-60.278,5.555},
    {-13.748,-57.915,0.818,-12.500,-59.212,2.607,-12.777,-58.924,2.569},
    {-12.093,-56.239,0.155,-10.897,-57.584,1.037,-11.162,-57.285,0.986},
    {-20.950,-52.964,4.204,-22.535,-53.817,6.063,-22.183,-53.627,5.785},
    {-16.248,-49.654,-0.676,-18.429,-50.381,1.831,-18.050,-50.255,1.492},
    {-16.127,-47.939,-1.400,-18.426,-47.868,1.385,-18.026,-47.880,1.066},
    {37.279,-46.818,-4.374,38.084,-48.428,-3.765,37.905,-48.070,-3.514},
    {-20.504,-47.552,2.892,-22.235,-47.058,4.648,-21.850,-47.168,4.665},
    {44.105,-47.263,14.910,45.905,-47.263,20.102,45.505,-47.263,19.727},
    {-31.453,-44.810,15.473,-32.572,-45.650,17.863,-32.252,-45.410,17.645},
    {-16.209,-44.963,-2.350,-18.495,-45.217,0.403,-18.098,-45.172,0.191},
    {-31.860,-41.800,12.592,-30.760,-41.800,14.929,-31.160,-41.800,14.929},
    {-32.200,-39.169,12.592,-30.811,-38.995,14.929,-31.207,-39.045,14.929},
    {-17.765,-39.377,-3.103,-20.065,-39.377,-0.412,-19.665,-39.377,-0.728},
    {-24.510,-38.428,3.423,-26.810,-38.428,6.074,-26.410,-38.428,5.899},
    {44.764,-38.040,-3.396,46.511,-38.477,1.612,46.123,-38.380,1.262},
    {-32.941,-37.458,12.919,-31.678,-36.854,14.929,-32.039,-37.026,14.929},
    {-23.988,-35.530,-0.335,-23.988,-37.830,2.465,-23.988,-37.430,2.215},
    {-21.266,-35.991,-1.696,-22.893,-37.618,1.435,-22.610,-37.335,1.094},
    {-21.090,-36.030,-1.738,-21.090,-37.830,-0.366,-21.090,-37.430,-0.605},
    {-21.305,-35.862,-1.804,-23.105,-35.862,-0.371,-22.705,-35.862,-0.542},
    {-22.375,-32.697,-4.041,-24.557,-33.424,-1.461,-24.178,-33.297,-1.626},
    {-24.957,-30.320,-3.521,-26.398,-31.400,-1.308,-26.078,-31.160,-1.583},
    {-30.542,-26.600,0.469,-30.542,-28.900,2.085,-30.542,-28.500,2.176},
    {-24.105,-26.726,-4.981,-25.603,-27.724,-3.010,-25.270,-27.502,-3.330},
    {-2.439,-28.920,-5.869,-2.265,-27.128,-3.730,-2.304,-27.526,-3.707},
    {-0.928,-28.664,-5.858,-0.793,-27.271,-4.808,-0.831,-27.669,-4.791},
    {26.311,-28.736,-5.929,26.184,-27.342,-4.830,26.220,-27.740,-4.819},
    {28.490,-28.944,-5.969,28.320,-27.152,-3.254,28.358,-27.550,-3.250},
    {-8.579,-27.740,-5.562,-8.472,-26.344,0.394,-8.502,-26.742,0.388},
    {-5.522,-28.141,-5.813,-5.372,-26.749,-1.454,-5.415,-27.146,-1.424},
    {31.172,-28.188,-5.828,31.022,-26.796,-1.256,31.065,-27.194,-1.228},
    {33.803,-28.735,-5.996,33.076,-26.553,0.241,33.203,-26.933,0.298},
    {35.474,-27.665,-6.159,35.320,-26.274,0.395,35.364,-26.671,0.395},
    {-25.446,-24.781,-5.158,-27.073,-26.408,-2.245,-26.790,-26.125,-2.306},
    {-10.770,-25.508,-5.350,-9.670,-25.508,0.400,-10.070,-25.508,0.400},
    {3.754,-26.278,-5.660,3.789,-25.179,0.400,3.776,-25.579,0.400},
    {6.784,-26.673,-6.073,6.829,-25.274,0.400,6.816,-25.674,0.400},
    {9.880,-26.445,-5.815,9.880,-25.345,0.400,9.880,-25.745,0.400},
    {15.960,-26.445,-6.414,15.960,-25.345,0.400,15.960,-25.745,0.400},
    {19.022,-26.421,-6.127,18.988,-25.321,0.400,19.000,-25.721,0.400},
    {22.048,-26.531,-5.895,22.003,-25.131,0.400,22.016,-25.531,0.400},
    {-84.004,-110.440,19.196,-84.004,-109.040,23.971,-84.004,-109.440,23.971},
    {-81.457,-110.315,19.196,-81.797,-108.957,23.971,-81.700,-109.345,23.971},
    {-77.093,-110.250,28.011,-77.093,-108.850,29.629,-77.093,-109.250,29.579},
    {-75.335,-110.250,27.690,-75.335,-108.850,29.392,-75.335,-109.250,29.353},
    {-81.545,-107.065,23.971,-80.445,-107.065,28.636,-80.845,-107.065,28.316},
    {-72.700,-107.065,23.971,-73.550,-107.065,28.577,-73.150,-107.065,28.387},
    {-84.078,-102.220,19.196,-83.974,-103.616,23.971,-84.004,-103.218,23.971},
    {-81.259,-102.298,19.196,-81.810,-103.585,23.971,-81.653,-103.218,23.971},
    {-77.472,-102.265,28.035,-77.472,-103.665,29.659,-77.472,-103.265,29.633},
    {-75.335,-102.265,28.035,-75.335,-103.665,29.329,-75.335,-103.265,29.245},
    {-70.699,-102.125,19.196,-70.606,-103.522,23.971,-70.632,-103.123,23.971},
    {-79.183,-100.275,28.035,-79.183,-98.875,29.125,-79.183,-99.275,29.097},
    {-77.093,-100.275,28.035,-77.093,-98.875,29.631,-77.093,-99.275,29.582},
    {-75.335,-100.275,28.035,-75.335,-98.875,29.408,-75.335,-99.275,29.357},
    {-70.255,-96.852,28.035,-68.855,-96.852,29.618,-69.255,-96.852,29.323},
    {-56.950,-96.710,28.035,-58.350,-96.710,29.649,-57.950,-96.710,29.389},
    {-70.255,-94.810,28.035,-68.855,-94.810,29.706,-69.255,-94.810,29.419},
    {-56.950,-94.430,28.035,-58.350,-94.430,29.775,-57.950,-94.430,29.480},
    {-79.183,-92.290,28.035,-79.183,-93.690,29.103,-79.183,-93.290,29.062},
    {-77.425,-92.290,28.035,-77.425,-93.690,29.661,-77.425,-93.290,29.632},
    {-75.335,-92.290,28.035,-75.335,-93.690,29.330,-75.335,-93.290,29.245},
    {-58.662,-91.485,28.111,-58.662,-89.185,29.211,-58.662,-89.585,28.861},
    {-79.183,-90.395,28.035,-79.183,-88.995,29.185,-79.183,-89.395,29.105},
    {-77.093,-90.395,28.035,-77.093,-88.995,29.651,-77.093,-89.395,29.594},
    {-75.335,-90.395,28.035,-75.335,-88.995,29.428,-75.335,-89.395,29.367},
    {-70.255,-87.970,28.035,-68.855,-87.970,29.804,-69.255,-87.970,29.462},
    {-56.950,-88.017,28.035,-58.350,-88.017,29.782,-57.950,-88.017,29.470},
    {-56.950,-85.880,28.035,-58.350,-85.880,29.653,-57.950,-85.880,29.444},
    {-70.255,-85.405,28.035,-68.855,-85.405,29.340,-69.255,-85.405,29.092},
    {-31.255,-84.455,19.427,-33.555,-84.455,22.439,-33.155,-84.455,22.323},
    {-68.543,-82.700,28.090,-68.543,-81.300,29.297,-68.543,-81.700,28.960},
    {-56.950,-80.513,28.035,-58.350,-80.513,29.208,-57.950,-80.513,28.959},
    {-73.385,-79.895,27.739,-74.785,-79.895,28.930,-74.385,-79.895,28.540},
    {-70.255,-79.847,28.035,-68.855,-79.847,29.729,-69.255,-79.847,29.404},
    {-56.855,-78.850,28.035,-58.255,-78.850,29.844,-57.855,-78.850,29.473},
    {-73.458,-77.203,27.641,-74.623,-77.979,28.774,-74.290,-77.757,28.559},
    {-70.255,-77.852,28.035,-68.855,-77.852,29.737,-69.255,-77.852,29.390},
    {-56.950,-77.045,28.035,-58.350,-77.045,29.508,-57.950,-77.045,29.275},
    {-75.240,-75.380,27.515,-75.240,-76.780,29.072,-75.240,-76.380,29.030},
    {-38.760,-75.763,21.954,-36.460,-75.763,25.677,-36.860,-75.763,25.290},
    {-58.662,-74.575,28.111,-58.662,-72.275,29.114,-58.662,-72.675,28.811},
    {-70.255,-70.823,28.035,-68.855,-70.823,29.808,-69.255,-70.823,29.474},
    {-56.950,-70.823,28.035,-58.350,-70.823,29.806,-57.950,-70.823,29.486},
    {-56.950,-68.638,28.035,-58.350,-68.638,29.759,-57.950,-68.638,29.449},
    {-39.290,-60.665,21.939,-40.563,-61.938,25.689,-40.280,-61.655,25.618},
    {-40.040,-59.660,21.939,-41.440,-59.660,25.627,-41.040,-59.660,25.489},
    {-34.295,-43.555,15.094,-34.295,-44.955,18.084,-34.295,-44.555,17.782},
    {-97.660,-42.585,29.068,-97.660,-44.385,29.894,-97.660,-43.985,29.944},
    {-40.710,-43.130,21.939,-39.310,-43.130,22.668,-39.710,-43.130,22.884},
    {-34.921,-41.830,12.592,-34.116,-43.440,15.063,-34.295,-43.082,14.825},
    {-67.725,-40.809,14.929,-67.540,-42.196,19.755,-67.593,-41.800,19.755},
    {-59.480,-40.809,14.914,-59.665,-42.196,19.755,-59.612,-41.800,19.755},
    {-35.569,-37.687,12.592,-34.317,-37.061,13.318,-34.675,-37.240,13.352},
    {-43.864,-36.669,19.094,-42.859,-35.695,20.384,-43.146,-35.973,20.496},
    {-36.299,-36.060,12.592,-35.023,-35.484,13.831,-35.388,-35.649,13.875},
    {-93.290,-33.772,21.245,-91.910,-35.613,23.074,-92.150,-35.293,22.780},
    {-45.827,-34.642,19.094,-44.822,-33.668,20.375,-45.109,-33.947,20.491},
    {-34.069,-34.867,13.755,-32.789,-34.299,14.929,-33.155,-34.461,14.929},
    {-37.666,-33.139,12.539,-36.338,-32.696,14.741,-36.718,-32.823,14.803},
    {-74.034,-32.460,14.929,-75.057,-31.505,18.949,-74.765,-31.778,18.936},
    {-51.648,-33.033,13.442,-50.629,-32.073,19.653,-50.920,-32.347,19.653},
    {-96.185,-30.510,22.540,-98.430,-31.009,27.172,-98.040,-30.922,27.110},
    {-73.071,-31.776,14.929,-73.514,-30.448,18.436,-73.387,-30.828,18.434},
    {-53.147,-31.487,13.737,-52.157,-30.497,19.284,-52.440,-30.780,19.270},
    {-39.063,-31.606,11.964,-38.073,-30.616,14.929,-38.356,-30.899,14.928},
    {-70.214,-30.625,14.929,-70.700,-29.312,18.434,-70.561,-29.688,18.434},
    {-54.393,-30.943,13.996,-54.053,-29.584,18.435,-54.150,-29.972,18.436},
    {-76.215,-28.547,18.434,-78.015,-28.547,20.776,-77.615,-28.547,20.675},
    {-67.896,-29.872,14.929,-68.070,-28.483,18.434,-68.020,-28.880,18.434},
    {-66.271,-29.557,14.929,-65.661,-28.642,19.312,-65.882,-28.975,19.044},
    {-60.420,-29.785,14.929,-60.420,-28.385,18.717,-60.420,-28.785,18.717},
    {-57.244,-30.307,14.616,-56.936,-28.941,18.434,-57.024,-29.331,18.434},
    {-40.906,-29.834,11.424,-39.896,-28.864,14.929,-40.185,-29.141,14.929},
    {-43.034,-27.678,10.785,-41.971,-26.767,14.929,-42.275,-27.027,14.929},
    {-60.942,-26.920,19.054,-60.942,-25.820,20.768,-60.942,-26.220,20.768},
    {-45.086,-25.606,10.169,-44.076,-24.637,14.929,-44.365,-24.914,14.929},
    {-33.673,-23.858,1.402,-35.009,-23.441,4.057,-34.627,-23.560,4.057},
    {-46.908,-23.880,9.639,-45.941,-22.867,14.929,-46.218,-23.156,14.929},
    {-29.640,-23.405,-2.393,-29.640,-22.305,2.055,-29.640,-22.705,2.055},
    {-96.830,-21.898,-3.281,-98.630,-21.898,-2.036,-98.230,-21.898,-2.269},
    {-48.529,-22.466,9.306,-48.086,-21.138,14.929,-48.212,-21.517,14.929},
    {-51.365,-21.271,8.909,-50.808,-19.987,14.929,-50.968,-20.354,14.929},
    {-54.245,-20.038,8.346,-53.779,-18.718,14.929,-53.912,-19.095,14.929},
    {-70.206,-19.182,7.343,-70.404,-17.797,14.929,-70.347,-18.192,14.929},
    {-60.373,-18.670,7.941,-60.373,-17.270,14.929,-60.373,-17.670,14.929},
    {-57.354,-19.131,8.227,-57.124,-17.750,14.929,-57.190,-18.145,14.929},
    {-16.677,-66.655,1.959,-17.923,-65.356,8.253,-17.646,-65.645,8.281},
    {-18.226,-68.984,4.013,-19.853,-67.357,10.158,-19.570,-67.640,10.178},
    {-15.489,-65.515,1.504,-16.736,-64.216,7.127,-16.459,-64.505,7.157},
    {-20.523,-69.890,6.620,-21.191,-68.219,11.142,-21.043,-68.590,11.218},
    {-20.889,-80.330,8.445,-23.145,-80.781,12.414,-22.752,-80.703,12.178},
    {-25.750,-80.597,13.756,-27.515,-80.244,17.338,-27.123,-80.322,17.511},
    {-15.390,-83.910,10.330,-15.390,-85.710,13.708,-15.390,-85.310,13.315},
    {-22.420,-75.050,9.368,-24.720,-75.050,12.391,-24.320,-75.050,12.010},
    {-12.449,-62.475,1.238,-13.696,-61.176,4.182,-13.419,-61.465,4.216},
    {-18.265,-70.537,3.690,-20.065,-70.537,6.035,-19.665,-70.537,5.646},
    {-25.256,-77.059,12.969,-26.883,-75.432,15.066,-26.600,-75.715,14.782},
    {-27.117,-75.518,15.410,-28.254,-74.122,17.428,-28.001,-74.433,17.462},
    {-16.680,-66.745,1.987,-17.953,-68.018,3.958,-17.670,-67.735,3.571},
    {-20.196,-72.457,5.603,-21.448,-71.831,7.504,-21.090,-72.010,7.130},
    {-17.145,-74.100,2.315,-18.545,-74.100,3.688,-18.145,-74.100,3.391},
    {-24.354,-78.789,12.924,-25.980,-80.415,13.949,-25.697,-80.132,13.626},
    {-65.693,-9.435,14.929,-65.693,-8.435,16.682,-65.693,-8.835,16.902},
    {-63.423,-9.476,14.929,-63.564,-8.487,16.791,-63.508,-8.883,16.889},
    {-61.987,-9.435,14.929,-61.987,-8.435,16.746,-61.987,-8.835,16.884},
    {-61.075,-11.590,14.929,-59.925,-11.590,17.469,-60.325,-11.590,17.469},
}
local CLIMB_BASE = 20000
-- The courtyard well (the user, 2026-11-23: "make sure enemies and bosses can get in here though please confirm (its the
-- wll behind the wall of the seig)"). Its floor (-3.96) is an island of the walkable mesh inside a six-sided wall whose
-- rim stands at -1.83, so no enemy could ever reach a player down there. Three two-way climbs over the wall's three
-- northern faces, the game's own fence climb (up to the rim, over it, down the other side), which every infantry breed
-- and the Rat Ogre, Chaos Troll, Chaos Spawn, the Balrog's Minotaur and Sauron's champion may use. The game's own path
-- search takes them in and out from the courtyard's west, east and north (work/map-magnus-horn/well_links.py).
-- {outside x, y, z, inside x, y, z, ledge x, y, z}
local WELL_CLIMBS = {
    {12.990,-43.790,-4.729, 12.990,-45.840,-3.963, 12.990,-44.780,-1.830},
    {15.545,-45.265,-4.712, 13.769,-46.290,-3.963, 14.687,-45.760,-1.830},
    {10.435,-45.265,-4.593, 12.254,-46.315,-3.963, 11.293,-45.760,-1.830},
}
local WELL_BASE = 23000
-- The windows of the upper room (the user, 2026-11-22: "these windows should have enemies climbing over them ...
-- make them push a ladder to the window and we press E to throw the ladder down"). Each is a one-way climb over the
-- sill, from the ground below the window up the ladder and down into the room; map_props.lua draws the ladders and
-- runs the push, and switches a ladder's climb off while it lies on the ground. {window x}; the sill is at 28.75,
-- the wall's outer face at y -49.75, the ground outside at 18.80 (mesh 19.20), the room's floor at 27.84 (mesh 28.24).
local function window_ladder(x)
    return { group = "window", foot = {x, -48.30, 18.797}, toward = {0, -1}, lean = math.atan2(1.45, 9.85),
        aim = {x, -49.6, 29.2}, zone = {27.3, 29.8}, low = {x, -48.9, 19.2}, high = {x, -52.4, 28.24},
        ledge = {x, -49.86, 28.75} }
end
-- The two sniper nests over the gate (the user, 2026-11-22: "hav enimies start putting latters up to sniper nests
-- where caos warriors climb up too and players can knock the latters down but they come back up"; the nests are "the
-- took places playerers go to above th4e  front doors and shoot down"). Each nest stands on one splayed wall of the
-- gate's recess (it faces 45 degrees off the causeway); its ladder stands on the causeway 1.4 m out from that wall
-- and rests on the nest's parapet at y -8.8. The climb runs from under the ladder (mesh 7.72) over the parapet
-- (16.62) into the nest (mesh 16.28 and 16.30). map_props.lua keeps them up while the gate's assault runs.
-- work/map-gate-waves/solve_fixes.py measured every point.
-- foot: where the ladder stands; toward: from the foot to its wall; lean: radians from upright; aim: where a player
-- looks to throw it, from a floor between zone[1] and zone[2]; low, high, ledge: the climb.
local LADDERS = {
    window_ladder(-68.9), window_ladder(-63.6), window_ladder(-58.4),
    { group = "nest", foot = {-66.000, -7.410, 7.315}, toward = {-0.7071, -0.7071}, lean = 0.1478,
      aim = {-66.99, -8.40, 17.22}, zone = {15.3, 17.9},
      low = {-66.212, -7.622, 7.714}, high = {-68.500, -9.200, 16.278}, ledge = {-67.047, -8.457, 16.770} },
    { group = "nest", foot = {-61.210, -7.410, 7.315}, toward = {0.7071, -0.7071}, lean = 0.1478,
      aim = {-60.22, -8.40, 17.22}, zone = {15.3, 17.9},
      low = {-61.104, -7.516, 7.715}, high = {-59.200, -9.200, 16.297}, ledge = {-60.163, -8.457, 16.767} },
}
local LADDER_BASE = 21000
local ladder_wanted = {}

-- Follow the retail Flow obstacle lifecycle at the actual world-space centre of the closed structure.
local function block(nav_world, shape)
    local position = Vector3(shape[1], shape[2], shape[3])
    local half_extents = Vector3(shape[4], shape[5], shape[6])
    local obstacle = GwNavBoxObstacle.create_exclusive(nav_world, position, Vector3.zero(), half_extents)
    GwNavBoxObstacle.add_to_world(obstacle)
    GwNavBoxObstacle.set_transform(obstacle, Matrix4x4.from_translation(position))
    GwNavBoxObstacle.set_does_trigger_tagvolume(obstacle, true)
    return obstacle
end

-- Remove an exclusive obstruction while its owning native navigation database is alive.
local function release(visit, key)
    local obstacle = visit[key]
    if obstacle then
        GwNavBoxObstacle.remove_from_world(obstacle)
        GwNavBoxObstacle.destroy(obstacle)
        visit[key] = nil
    end
end

-- Keep the two portals independent, including an already-broken gate on the first siege tick.
local function sync(visit, key, open)
    if open then
        release(visit, key)
    elseif not visit[key] then
        visit[key] = block(visit.world, bounds[key])
    end
end

-- Retire this visit's ledges before the native navigation database or its query tables are destroyed.
local function release_climbs(visit)
    visit.pending_climbs = nil
    local climbs = visit.climbs
    if not climbs then return end
    for _, handle in ipairs(climbs.navgraphs) do GwNavGraph.destroy(handle) end
    for _, row in ipairs(climbs.routes) do
        local id = row.smart_object_index
        climbs.system.smart_object_types[id] = nil
        climbs.system.smart_object_data[id] = nil
    end
    if climbs.system.initialized_unit_nav_graphs then
        climbs.system.initialized_unit_nav_graphs[climbs.rubble] = nil
    end
    visit.climbs = nil
end

-- Attach ordinary one-way ledges to the settled rubble after all seven flying pieces land.
local function sync_climbs(visit, open)
    if not open then
        release_climbs(visit)
        return
    end
    if visit.climbs or visit.pending_climbs then return end
    local entity = Managers.state.entity
    local system = entity and entity:system("nav_graph_system")
    if not system or system.nav_world ~= visit.world then return end
    local routes = system.smart_objects[BREACH_LINKS]
    if not routes then return end
    local rubble = World.units_by_resource(system.world, SETTLED_RUBBLE)[1]
    if not rubble then return end
    local climbs = {system = system, rubble = rubble, routes = routes, navgraphs = {}}
    visit.pending_climbs = climbs
    entity:system("ai_navigation_system"):add_safe_navigation_callback(function()
        if visited ~= visit or visit.pending_climbs ~= climbs then return end
        visit.pending_climbs = nil
        if not Unit.alive(rubble) then return end
        system:init_nav_graphs(rubble, BREACH_LINKS, climbs)
        visit.climbs = climbs
    end)
end

-- Add one ledge to the live navigation graph exactly as NavGraphSystem.init_nav_graphs does for a level ledge.
local function add_ledge(system, index, kind, low, high, data, two_way, out)
    data.is_bidirectional = two_way
    system.smart_object_types[index] = kind
    system.smart_object_data[index] = data
    local points = {Vector3(low[1], low[2], low[3]), Vector3(high[1], high[2], high[3])}
    local graph = GwNavGraph.create(system.nav_world, two_way, points, Colors.get("orange"), LAYER_ID_MAPPING[kind], index)
    if not script_data.disable_crowd_dispersion then
        GwNavWorld.register_all_navgraphedges_for_crowd_dispersion(system.nav_world, graph, 1, 100)
    end
    GwNavGraph.add_to_database(graph)
    out[#out + 1] = {graph = graph, index = index}
end

local function remove_ledges(system, list)
    for _, entry in ipairs(list) do
        GwNavGraph.destroy(entry.graph)
        system.smart_object_types[entry.index] = nil
        system.smart_object_data[entry.index] = nil
    end
end

local function graph_system(visit)
    local entity = Managers.state.entity
    local system = entity and entity:system("nav_graph_system")
    if system and system.nav_world == visit.world and LAYER_ID_MAPPING then return entity, system end
end

-- The stair and ramp climbs, added once per visit inside the game's own safe navigation callback.
local function sync_stair_climbs(visit)
    if visit.stair_climbs or visit.pending_stair_climbs then return end
    local entity, system = graph_system(visit)
    if not system or not LAYER_ID_MAPPING.ledges then return end
    visit.pending_stair_climbs = true
    entity:system("ai_navigation_system"):add_safe_navigation_callback(function()
        if visited ~= visit or not visit.pending_stair_climbs then return end
        visit.pending_stair_climbs = nil
        local list = {}
        for i, row in ipairs(CLIMBS) do
            local low, high, edge = {row[1], row[2], row[3]}, {row[4], row[5], row[6]}, {row[7], row[8], row[9]}
            add_ledge(system, CLIMB_BASE + i, "ledges", low, high,
                {is_on_edge = true, is_on_small_fence = false, ledge_position = edge, lotr_stair_climb = i},
                high[3] - low[3] <= SmartObjectSettings.jump_up_max_height, list)
        end
        for i, row in ipairs(WELL_CLIMBS) do
            add_ledge(system, WELL_BASE + i, "ledges_with_fence", {row[1], row[2], row[3]}, {row[4], row[5], row[6]},
                {is_on_edge = false, is_on_small_fence = false, ledge_position = {row[7], row[8], row[9]}, lotr_well_climb = i},
                true, list)
        end
        visit.stair_climbs = list
        if mod.info then mod:info("HD_CLIMBS added=%d well=%d", #list, #WELL_CLIMBS) end
    end)
end

-- A window ladder's climb exists only while map_props.lua reports the ladder standing against the wall.
local function sync_window_ladders(visit)
    if visit.ladder_pending then return end
    local entity, system = graph_system(visit)
    if not system or not LAYER_ID_MAPPING.ledges_with_fence then return end
    visit.ladders = visit.ladders or {}
    for i, spec in ipairs(LADDERS) do
        local want = ladder_wanted[i] and true or false
        if want ~= (visit.ladders[i] ~= nil) then
            visit.ladder_pending = true
            entity:system("ai_navigation_system"):add_safe_navigation_callback(function()
                visit.ladder_pending = nil
                if visited ~= visit then return end
                if want and not visit.ladders[i] then
                    local list = {}
                    add_ledge(system, LADDER_BASE + i, "ledges_with_fence", spec.low, spec.high,
                        {is_on_edge = false, is_on_small_fence = false, ledge_position = spec.ledge,
                         lotr_window_ladder = i}, false, list)
                    visit.ladders[i] = list
                elseif not want and visit.ladders[i] then
                    remove_ledges(system, visit.ladders[i])
                    visit.ladders[i] = nil
                end
            end)
            return
        end
    end
end

local function release_added(visit)
    visit.pending_stair_climbs, visit.ladder_pending = nil, nil
    local _, system = graph_system(visit)
    if not system then return end
    if visit.stair_climbs then remove_ledges(system, visit.stair_climbs) end
    for _, list in pairs(visit.ladders or {}) do remove_ledges(system, list) end
    visit.stair_climbs, visit.ladders = nil, nil
end

-- map_props.lua (on the host) reports whether each ladder stands against its wall.
function mod.helms_window_ladder_link(index, standing)
    ladder_wanted[index] = standing and true or nil
end

-- Whether a ladder stands and its climb is in the navigation world now (siege_army.lua sends fighters up it).
function mod.helms_window_ladder_ready(index)
    return ladder_wanted[index] == true and visited ~= nil and visited.ladders ~= nil and visited.ladders[index] ~= nil
end
mod.helms_window_ladders = LADDERS
mod.helms_well_climbs = WELL_CLIMBS

-- Give the siege controller the exact entrances and exits registered in its live navigation world.
function mod.helms_breach_climbs()
    return visited and visited.climbs and visited.climbs.routes
end

-- Maintain host navigation only when AISystem has installed this visit's real navmesh.
function Navigation.update(wall_open, gate_open, hall_open)
    if not (Managers.player and Managers.player.is_server) then return end
    local conflict = Managers.state.conflict
    local world = conflict and conflict.nav_world
    if not world then return end
    if not visited or visited.world ~= world then
        visited = {world = world}
        -- Cover the buried floor below the intact sidewalls and stairs while keeping every battlement above open.
        for key,shape in pairs(bounds) do
            if key ~= "wall" and key ~= "gate" and key ~= "missing_deck" and key ~= "hall_doors" then
                visited[key] = block(world,shape)
            end
        end
    end
    sync(visited, "wall", wall_open)
    sync(visited, "missing_deck", not wall_open)
    sync(visited, "gate", gate_open)
    sync(visited, "hall_doors", hall_open)
    if wall_open and not visited[1] then
        for i, shape in ipairs(rubble) do visited[i] = block(world, shape) end
    elseif not wall_open and visited[1] then
        for i = 1, #rubble do release(visited, i) end
    end
    sync_climbs(visited, wall_open)
    sync_stair_climbs(visited)
    sync_window_ladders(visited)
end

local function release_all(visit)
    release_climbs(visit)
    release_added(visit)
    for key in pairs(bounds) do release(visit, key) end
    for i=1,#rubble do release(visit, i) end
end

-- Release handles during an ordinary active visit and discard any references left from an old world.
function Navigation.reset()
    local conflict = Managers.state and Managers.state.conflict
    if visited and conflict and conflict.nav_world == visited.world then
        release_all(visited)
    end
    visited = nil
    ladder_wanted = {}
end

-- Release before the game's AISystem removes the loaded NavData and destroys its GwNavWorld.
local shared_hook = mod.helms_hook or function(...) return mod:hook(...) end
shared_hook("AISystem", "destroy", function(original, self, ...)
    if mod.helms_siege_release_approach then
        mod.helms_siege_release_approach(self._nav_world)
    end
    if visited and self._nav_world == visited.world then
        release_all(visited)
        visited = nil
    end
    return original(self, ...)
end)

return Navigation
