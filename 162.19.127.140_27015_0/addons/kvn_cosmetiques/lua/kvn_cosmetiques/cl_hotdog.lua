-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_hotdog.lua

























local H = KvnCosm.Hotdog
local CL = KvnCosm.Client
local Pe = KvnCosm.Peau


local D = {

	origine = { 2.55, 1.25, -7.3 }, s = { -0.301, 0.133, -0.944 }, w = { -0.083, 0.983, 0.165 }, h = { 0.95, 0.128, -0.285 },
	attache = { 5.494, -0.046, 1.299 },
	forme = {
		{ -5.59, 0.094, 1.986 }, { 5.59, -0.113, 1.95 }, { 0.243, 1.305, 0.04 }, { -2.237, -1.457, 0.96 },
		{ 2.39, -1.332, 0.931 }, { 0.18, -0.16, 2.543 }, { -2.309, 1.232, 1.536 }, { 2.889, 0.547, 2.577 },
		{ 0.238, -1.508, 0.065 }, { 2.722, 0.57, 0.109 }, { -3.231, -0.187, 2.726 }, { -3.172, 0.159, 0.438 },
		{ 0.472, 1.27, 1.671 }, { -1.688, -0.513, 2.388 }, { 1.78, -0.486, 2.588 }, { 3.743, -0.129, 0.976 },
		{ 4.337, -0.159, 2.777 }, { -1.92, 1.109, 0.097 }, { 0.495, -1.28, 1.64 }, { -4.266, 0.724, 2.284 },
		{ 1.942, 1.119, 1.669 }, { 3.194, -0.707, 2.241 }, { -4.621, 0.143, 1.073 }, { -4.435, -0.603, 2.43 },
		{ -1.017, 0.575, 2.349 }, { -2.149, -0.25, 0.853 }, { 4.793, 0.296, 1.182 }, { 2.113, -0.249, 0.849 },
		{ 3.073, 0.715, 1.263 }, { -1.256, -1.388, 1.464 }, { -1.367, 1.539, 1.107 }, { 1.574, -0.923, 1.628 },
		{ -2.301, 0.341, 2.605 }, { -2.949, -0.867, 1.461 }, { 1.453, 0.598, 2.437 }, { -0.472, -0.739, 0 },
		{ 2.849, -0.529, 0.166 }, { 3.954, 0.74, 2.505 }, { -3.124, 0.711, 1.259 }, { -0.548, -0.722, 2.187 },
		{ -2.754, -0.663, 0.105 }, { 4.899, 0.784, 1.999 }, { -1.81, -1.163, 0.194 }, { -5.005, -0.753, 1.737 },
		{ 1.965, 1.058, 0.211 }, { 2.394, 1.332, 0.934 }, { 0.139, 0.761, 2.291 }, { -5.119, -0.022, 2.702 },
		{ 0.931, -0.726, 2.152 }, { 4.909, -0.526, 1.357 }, { 0.283, 1.625, 0.927 }, { 2.87, -0.872, 1.481 },
		{ 0.587, -1.543, 0.818 }, { 4.848, -0.685, 2.403 }, { -1.186, 0.905, 1.632 }, { -1.988, -0.949, 1.781 },
		{ -0.97, -0.124, 2.639 }, { 0.877, 0.149, 2.575 }, { -1.956, 0.871, 2.215 }, { 2.537, -0.1, 2.669 },
		{ -2.427, -0.539, 2.414 }, { -3.861, 0.186, 2.725 }, { -1.368, -1.515, 0.658 }, { 3.512, 0.2, 2.736 },
		{ 3.024, -1.002, 0.688 }, { -4.741, 0.803, 1.766 }, { -5.287, -0.266, 1.325 }, { 5.32, -0.036, 2.582 },
		{ 2.498, 0.957, 2.038 }, { -2.254, 1.395, 0.874 }, { -3.587, 0.699, 2.257 }, { -1.398, 1.336, 0.462 },
	},
	dessous = {
		{ -3.028, -0.581, 0.295 }, { 2.957, 0.363, 0.278 }, { 0.262, -1.508, 0.029 }, { 0.231, 1.431, 0.029 },
		{ -2.008, 1.43, 0.027 }, { -0.824, -0.202, 0.217 }, { 1.102, -0.061, 0.282 }, { -1.848, -1.4, 0.027 },
		{ 2.315, -0.902, 0.177 }, { 1.7, 1.166, 0.296 }, { -1.923, 0.062, 0.283 }, { -2.952, 0.537, 0.222 },
		{ -0.719, 0.95, 0.038 }, { -0.782, -1.2, 0.201 }, { 0.172, -0.529, 0.047 }, { 0.061, 0.499, 0.061 },
		{ 2.024, -0.066, 0.282 }, { 1.472, -0.965, 0.066 }, { 3.004, -0.479, 0.292 }, { -2.125, -0.626, 0.038 },
		{ 0.956, 1.217, 0.243 }, { 2.333, 0.659, 0.084 }, { 0.784, 0.571, 0.039 }, { 0.806, -0.76, 0.007 },
	},
}





local TABLE = {
	["models/atuvi/nypd_swat_06.mdl|0"] = { 0.868, 2.192, -7.693, -0.608, 0.081, -0.79, -0.083, 0.983, 0.165, 0.79, 0.166, -0.591, 5.911, 0.383, -0.904, 0.93, -0.368, 0.004, -0.081, -0.217, -0.973, 0.359, 0.904, -0.231 },
	["models/atuvi/nypd_swat_06.mdl|1"] = { 0.868, 2.192, -7.693, -0.608, 0.081, -0.79, -0.083, 0.983, 0.165, 0.79, 0.166, -0.591, 5.911, 0.383, -0.904, 0.93, -0.368, 0.004, -0.081, -0.217, -0.973, 0.359, 0.904, -0.231 },
	["models/atuvi/nypd_swat_06.mdl|2"] = { 0.868, 2.192, -7.693, -0.608, 0.081, -0.79, -0.083, 0.983, 0.165, 0.79, 0.166, -0.591, 5.911, 0.383, -0.904, 0.93, -0.368, 0.004, -0.081, -0.217, -0.973, 0.359, 0.904, -0.231 },
	["models/atuvi/nypd_swat_06.mdl|3024"] = { 2.372, 1.562, -6.218, -0.635, 0.075, -0.768, -0.083, 0.983, 0.165, 0.768, 0.169, -0.618, 4.046, 1.466, -0.476, 0.916, -0.399, 0.013, -0.081, -0.217, -0.973, 0.391, 0.891, -0.231 },
	["models/atuvi/nypd_swat_06.mdl|30240"] = { 2.304, 1.36, -6.563, -0.522, 0.098, -0.847, -0.083, 0.983, 0.165, 0.849, 0.156, -0.505, 4.385, 1.517, -0.259, 0.962, -0.271, -0.02, -0.081, -0.217, -0.973, 0.26, 0.938, -0.23 },
	["models/atuvi/nypd_swat_06.mdl|60480"] = { 2.47, 1.339, -6.353, -0.58, 0.087, -0.81, -0.083, 0.983, 0.165, 0.81, 0.163, -0.563, 4.136, 1.618, -0.261, 0.941, -0.336, -0.004, -0.081, -0.217, -0.973, 0.326, 0.917, -0.231 },
	["models/humans/mafia/male_02.mdl|0"] = { 2.344, 1.465, -7.166, -0.461, 0.109, -0.88, -0.083, 0.983, 0.165, 0.883, 0.149, -0.445, 4.966, 1.687, -0.381, 0.978, -0.205, -0.038, -0.083, -0.217, -0.973, 0.191, 0.954, -0.229 },
	["models/humans/mafia/male_04.mdl|0"] = { 2.344, 1.465, -7.166, -0.461, 0.109, -0.88, -0.083, 0.983, 0.165, 0.883, 0.149, -0.445, 4.966, 1.687, -0.381, 0.978, -0.205, -0.038, -0.083, -0.217, -0.973, 0.191, 0.954, -0.229 },
	["models/humans/mafia/male_06.mdl|0"] = { 2.344, 1.465, -7.166, -0.461, 0.109, -0.88, -0.083, 0.983, 0.165, 0.883, 0.149, -0.445, 4.966, 1.687, -0.381, 0.978, -0.205, -0.038, -0.083, -0.217, -0.973, 0.191, 0.954, -0.229 },
	["models/humans/mafia/male_07.mdl|0"] = { 2.344, 1.465, -7.166, -0.461, 0.109, -0.88, -0.083, 0.983, 0.165, 0.883, 0.149, -0.445, 4.966, 1.687, -0.381, 0.978, -0.205, -0.038, -0.083, -0.217, -0.973, 0.191, 0.954, -0.229 },
	["models/humans/mafia/male_08.mdl|0"] = { 2.344, 1.465, -7.166, -0.461, 0.109, -0.88, -0.083, 0.983, 0.165, 0.883, 0.149, -0.445, 4.966, 1.687, -0.381, 0.978, -0.205, -0.038, -0.083, -0.217, -0.973, 0.191, 0.954, -0.229 },
	["models/humans/mafia/male_09.mdl|0"] = { 2.344, 1.465, -7.166, -0.461, 0.109, -0.88, -0.083, 0.983, 0.165, 0.883, 0.149, -0.445, 4.966, 1.687, -0.381, 0.978, -0.205, -0.038, -0.083, -0.217, -0.973, 0.191, 0.954, -0.229 },
	["models/kaven/psig/psig.mdl|0"] = { 7.753, 2.002, -8.718, -0.399, 0.119, -0.909, -0.083, 0.983, 0.165, 0.913, 0.141, -0.382, 6.041, 3.292, 0.218, 0.998, 0.026, -0.045, -0.035, -0.302, -0.953, -0.038, 0.953, -0.301 },
	["models/kaven/psig/psig.mdl|1"] = { 7.753, 2.002, -8.718, -0.399, 0.119, -0.909, -0.083, 0.983, 0.165, 0.913, 0.141, -0.382, 6.041, 3.292, 0.218, 0.998, 0.026, -0.045, -0.035, -0.302, -0.953, -0.038, 0.953, -0.301 },
	["models/kaven/psig/psig.mdl|12"] = { 7.007, 1.004, -7.693, -0.551, 0.093, -0.829, -0.083, 0.983, 0.165, 0.83, 0.16, -0.534, 5.361, 2.342, 1.331, 0.99, -0.14, 0.008, -0.035, -0.302, -0.953, 0.136, 0.943, -0.304 },
	["models/kaven/psig/psig.mdl|2"] = { 7.753, 2.002, -8.718, -0.399, 0.119, -0.909, -0.083, 0.983, 0.165, 0.913, 0.141, -0.382, 6.041, 3.292, 0.218, 0.998, 0.026, -0.045, -0.035, -0.302, -0.953, -0.038, 0.953, -0.301 },
	["models/kaven/psig/psig.mdl|3"] = { 7.753, 2.002, -8.718, -0.399, 0.119, -0.909, -0.083, 0.983, 0.165, 0.913, 0.141, -0.382, 6.041, 3.292, 0.218, 0.998, 0.026, -0.045, -0.035, -0.302, -0.953, -0.038, 0.953, -0.301 },
	["models/kaven/psig/psig.mdl|4"] = { 7.753, 2.002, -8.718, -0.399, 0.119, -0.909, -0.083, 0.983, 0.165, 0.913, 0.141, -0.382, 6.041, 3.292, 0.218, 0.998, 0.026, -0.045, -0.035, -0.302, -0.953, -0.038, 0.953, -0.301 },
	["models/kaven/psig/psig.mdl|5"] = { 7.753, 2.002, -8.718, -0.399, 0.119, -0.909, -0.083, 0.983, 0.165, 0.913, 0.141, -0.382, 6.041, 3.292, 0.218, 0.998, 0.026, -0.045, -0.035, -0.302, -0.953, -0.038, 0.953, -0.301 },
	["models/kaven/psig/psig.mdl|6"] = { 7.021, 1.315, -9.54, -0.334, 0.128, -0.933, -0.083, 0.983, 0.165, 0.939, 0.133, -0.318, 7.04, 3.113, 1.025, 0.993, 0.093, -0.066, -0.035, -0.302, -0.953, -0.108, 0.949, -0.297 },
	["models/player/arctic.mdl|0"] = { 3.509, 1.52, -8.43, -0.661, 0.069, -0.746, -0.083, 0.983, 0.165, 0.745, 0.171, -0.644, 5.855, 3.174, -0.494, 0.902, -0.43, 0.021, -0.081, -0.217, -0.973, 0.423, 0.876, -0.23 },
	["models/player/barney.mdl|0"] = { 2.247, 1.583, -7.921, -0.635, 0.075, -0.768, -0.083, 0.983, 0.165, 0.768, 0.169, -0.618, 5.717, 1.82, -0.438, 0.916, -0.399, 0.013, -0.081, -0.217, -0.973, 0.391, 0.891, -0.231 },
	["models/player/breen.mdl|0"] = { 1.666, 1.147, -7.129, -0.461, 0.109, -0.88, -0.083, 0.983, 0.165, 0.883, 0.149, -0.445, 5.092, 1.084, 0.035, 0.978, -0.205, -0.036, -0.081, -0.217, -0.973, 0.192, 0.954, -0.229 },
	["models/player/combine_super_soldier.mdl|0"] = { 5.303, 2.378, -8.087, -0.399, 0.119, -0.909, -0.083, 0.983, 0.165, 0.913, 0.141, -0.382, 5.079, 4.714, -1.543, 0.989, -0.138, -0.052, -0.081, -0.217, -0.973, 0.123, 0.966, -0.225 },
	["models/player/gman_high.mdl|0"] = { 2.593, 1.506, -7.288, -0.43, 0.114, -0.895, -0.083, 0.983, 0.165, 0.899, 0.145, -0.414, 5.01, 1.981, -0.414, 0.984, -0.172, -0.044, -0.081, -0.217, -0.973, 0.158, 0.961, -0.227 },
	["models/player/group01/male_01.mdl|0"] = { 1.902, 1.187, -7.248, -0.461, 0.109, -0.88, -0.083, 0.983, 0.165, 0.883, 0.149, -0.445, 5.143, 1.34, -0.026, 0.978, -0.205, -0.036, -0.081, -0.217, -0.973, 0.192, 0.954, -0.229 },
	["models/player/group01/male_02.mdl|0"] = { 2.027, 1.158, -7.014, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.891, 1.37, -0.046, 0.97, -0.238, -0.03, -0.083, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group01/male_03.mdl|0"] = { 1.959, 1.395, -6.946, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.85, 1.29, -0.247, 0.97, -0.239, -0.028, -0.081, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group01/male_04.mdl|0"] = { 2.027, 1.158, -7.014, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.891, 1.37, -0.046, 0.97, -0.238, -0.03, -0.083, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group01/male_05.mdl|0"] = { 2.027, 1.158, -7.014, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.891, 1.37, -0.046, 0.97, -0.238, -0.03, -0.083, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group01/male_06.mdl|0"] = { 2.027, 1.158, -7.014, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.891, 1.37, -0.046, 0.97, -0.238, -0.03, -0.083, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group01/male_07.mdl|0"] = { 1.959, 1.395, -6.946, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.85, 1.29, -0.247, 0.97, -0.239, -0.028, -0.081, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group01/male_08.mdl|0"] = { 1.959, 1.395, -6.946, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.85, 1.29, -0.247, 0.97, -0.239, -0.028, -0.081, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group01/male_09.mdl|0"] = { 2.027, 1.158, -7.014, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.891, 1.37, -0.046, 0.97, -0.238, -0.03, -0.083, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group02/male_02.mdl|0"] = { 2.027, 1.158, -7.014, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.891, 1.37, -0.046, 0.97, -0.238, -0.03, -0.083, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group02/male_04.mdl|0"] = { 2.027, 1.158, -7.014, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.891, 1.37, -0.046, 0.97, -0.238, -0.03, -0.083, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group02/male_06.mdl|0"] = { 2.027, 1.158, -7.014, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.891, 1.37, -0.046, 0.97, -0.238, -0.03, -0.083, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group02/male_08.mdl|0"] = { 1.959, 1.395, -6.946, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.85, 1.29, -0.247, 0.97, -0.239, -0.028, -0.081, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/group03/male_01.mdl|0"] = { 2.595, 1.76, -7.282, -0.608, 0.081, -0.79, -0.083, 0.983, 0.165, 0.79, 0.166, -0.591, 5.018, 1.958, -0.667, 0.93, -0.368, 0.004, -0.081, -0.217, -0.973, 0.359, 0.904, -0.231 },
	["models/player/group03/male_02.mdl|0"] = { 2.595, 1.76, -7.282, -0.608, 0.081, -0.79, -0.083, 0.983, 0.165, 0.79, 0.166, -0.591, 5.018, 1.958, -0.667, 0.93, -0.368, 0.004, -0.081, -0.217, -0.973, 0.359, 0.904, -0.231 },
	["models/player/group03/male_03.mdl|0"] = { 2.595, 1.76, -7.282, -0.608, 0.081, -0.79, -0.083, 0.983, 0.165, 0.79, 0.166, -0.591, 5.018, 1.958, -0.667, 0.93, -0.368, 0.004, -0.081, -0.217, -0.973, 0.359, 0.904, -0.231 },
	["models/player/group03/male_04.mdl|0"] = { 2.595, 1.76, -7.282, -0.608, 0.081, -0.79, -0.083, 0.983, 0.165, 0.79, 0.166, -0.591, 5.018, 1.958, -0.667, 0.93, -0.368, 0.004, -0.081, -0.217, -0.973, 0.359, 0.904, -0.231 },
	["models/player/group03m/male_01.mdl|0"] = { 1.911, 1.701, -7.274, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 5.195, 1.307, -0.537, 0.887, -0.461, 0.029, -0.081, -0.217, -0.973, 0.454, 0.861, -0.23 },
	["models/player/group03m/male_02.mdl|0"] = { 1.911, 1.701, -7.274, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 5.195, 1.307, -0.537, 0.887, -0.461, 0.029, -0.081, -0.217, -0.973, 0.454, 0.861, -0.23 },
	["models/player/group03m/male_03.mdl|0"] = { 1.911, 1.701, -7.274, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 5.195, 1.307, -0.537, 0.887, -0.461, 0.029, -0.081, -0.217, -0.973, 0.454, 0.861, -0.23 },
	["models/player/group03m/male_04.mdl|0"] = { 1.911, 1.701, -7.274, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 5.195, 1.307, -0.537, 0.887, -0.461, 0.029, -0.081, -0.217, -0.973, 0.454, 0.861, -0.23 },
	["models/player/group03m/male_05.mdl|0"] = { 1.911, 1.701, -7.274, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 5.195, 1.307, -0.537, 0.887, -0.461, 0.029, -0.081, -0.217, -0.973, 0.454, 0.861, -0.23 },
	["models/player/group03m/male_06.mdl|0"] = { 1.911, 1.701, -7.274, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 5.195, 1.307, -0.537, 0.887, -0.461, 0.029, -0.081, -0.217, -0.973, 0.454, 0.861, -0.23 },
	["models/player/group03m/male_07.mdl|0"] = { 1.911, 1.701, -7.274, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 5.195, 1.307, -0.537, 0.887, -0.461, 0.029, -0.081, -0.217, -0.973, 0.454, 0.861, -0.23 },
	["models/player/group03m/male_08.mdl|0"] = { 1.911, 1.701, -7.274, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 5.195, 1.307, -0.537, 0.887, -0.461, 0.029, -0.081, -0.217, -0.973, 0.454, 0.861, -0.23 },
	["models/player/group03m/male_09.mdl|0"] = { 1.911, 1.701, -7.274, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 5.195, 1.307, -0.537, 0.887, -0.461, 0.029, -0.081, -0.217, -0.973, 0.454, 0.861, -0.23 },
	["models/player/guerilla.mdl|0"] = { 4.752, 1.91, -8.609, -0.268, 0.137, -0.953, -0.083, 0.983, 0.165, 0.96, 0.123, -0.252, 5.707, 4.376, -1.006, 0.996, -0.002, -0.082, -0.081, -0.217, -0.973, -0.015, 0.976, -0.216 },
	["models/player/hostage/hostage_02.mdl|0"] = { 2.027, 1.158, -7.014, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.891, 1.37, -0.046, 0.97, -0.238, -0.03, -0.083, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/hostage/hostage_03.mdl|0"] = { 2.027, 1.158, -7.014, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 4.891, 1.37, -0.046, 0.97, -0.238, -0.03, -0.083, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/kleiner.mdl|0"] = { 1.291, 1.869, -7.075, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 5.183, 0.644, -0.645, 0.97, -0.239, -0.028, -0.081, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/leet.mdl|0"] = { 2.989, 1.606, -7.685, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 5.288, 2.462, -0.545, 0.887, -0.461, 0.029, -0.081, -0.217, -0.973, 0.454, 0.861, -0.23 },
	["models/player/magnusson.mdl|0"] = { 0.601, 2.108, -7.328, -0.661, 0.069, -0.746, -0.083, 0.983, 0.165, 0.745, 0.171, -0.644, 5.629, 0.032, -0.803, 0.902, -0.43, 0.021, -0.081, -0.217, -0.973, 0.423, 0.876, -0.23 },
	["models/player/odessa.mdl|0"] = { 2.166, 1.173, -7.034, -0.58, 0.087, -0.81, -0.083, 0.983, 0.165, 0.81, 0.163, -0.563, 4.873, 1.507, -0.076, 0.942, -0.336, -0.006, -0.083, -0.217, -0.973, 0.326, 0.917, -0.232 },
	["models/player/p2_chell.mdl|0"] = { 0.724, 1.044, -6.924, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 6.206, 0.139, 0.2, 0.958, -0.285, -0.023, -0.086, -0.212, -0.974, 0.273, 0.935, -0.228 },
	["models/player/phoenix.mdl|0"] = { 3.461, 1.919, -7.795, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 5.281, 2.914, -0.902, 0.887, -0.461, 0.029, -0.081, -0.217, -0.973, 0.454, 0.861, -0.23 },
	["models/player/police.mdl|0"] = { 2.512, 0.839, -7.904, -0.58, 0.087, -0.81, -0.083, 0.983, 0.165, 0.81, 0.163, -0.563, 5.586, 2.138, 0.274, 0.941, -0.336, -0.004, -0.081, -0.217, -0.973, 0.326, 0.917, -0.231 },
	["models/player/riot.mdl|0"] = { 3.887, 1.828, -8.557, -0.492, 0.103, -0.864, -0.083, 0.983, 0.165, 0.867, 0.153, -0.475, 5.89, 3.543, -0.836, 0.97, -0.239, -0.028, -0.081, -0.217, -0.973, 0.226, 0.947, -0.23 },
	["models/player/soldier_stripped.mdl|0"] = { 1.906, 1.583, -8.094, -0.334, 0.128, -0.933, -0.083, 0.983, 0.165, 0.939, 0.133, -0.318, 6.165, 0.299, -0.397, 0.96, -0.271, -0.067, -0.123, -0.196, -0.973, 0.251, 0.943, -0.221 },
	["models/player/suits/group1/male_07_open_tie.mdl|0"] = { 2.136, 1.974, -7.273, -0.461, 0.109, -0.88, -0.083, 0.983, 0.165, 0.883, 0.149, -0.445, 5.154, 1.471, -0.863, 0.978, -0.205, -0.038, -0.083, -0.217, -0.973, 0.191, 0.954, -0.229 },
	["models/player/suits/group2/male_08_open.mdl|0"] = { 2.136, 1.974, -7.273, -0.461, 0.109, -0.88, -0.083, 0.983, 0.165, 0.883, 0.149, -0.445, 5.154, 1.471, -0.863, 0.978, -0.205, -0.038, -0.083, -0.217, -0.973, 0.191, 0.954, -0.229 },
	["models/player/swat.mdl|0"] = { 4.063, 1.404, -7.455, -0.43, 0.114, -0.895, -0.083, 0.983, 0.165, 0.899, 0.145, -0.414, 4.76, 3.443, -0.462, 0.984, -0.172, -0.044, -0.081, -0.217, -0.973, 0.158, 0.961, -0.227 },
	["models/player/urban.mdl|0"] = { 3.921, 1.472, -7.931, -0.43, 0.114, -0.895, -0.083, 0.983, 0.165, 0.899, 0.145, -0.414, 5.26, 3.433, -0.502, 0.984, -0.172, -0.044, -0.081, -0.217, -0.973, 0.158, 0.961, -0.227 },
	["models/smalls_civilians/pack2/female/hoodiepulloverjeans/female_03_hoodiepulloverjeans_pm.mdl|0"] = { 0.711, 1.502, -9.664, -0.268, 0.137, -0.953, -0.083, 0.983, 0.165, 0.96, 0.123, -0.252, 8.898, 0.718, -0.166, 0.995, -0.051, -0.077, -0.086, -0.212, -0.974, 0.033, 0.976, -0.216 },
	["models/smalls_civilians/pack2/female/hoodiezippedjeans/female_02_hoodiezippedjeans_pm.mdl|0"] = { 0.491, 1.596, -7.299, -0.687, 0.063, -0.724, -0.083, 0.983, 0.165, 0.722, 0.173, -0.67, 6.655, -0.053, -0.312, 0.863, -0.503, 0.033, -0.086, -0.212, -0.974, 0.497, 0.838, -0.227 },
	["models/smalls_civilians/pack2/male/flannel/male_02_flannel_pm.mdl|0"] = { 2.649, 1.52, -7.342, -0.58, 0.087, -0.81, -0.083, 0.983, 0.165, 0.81, 0.163, -0.563, 5.054, 2.022, -0.463, 0.942, -0.336, -0.006, -0.083, -0.217, -0.973, 0.326, 0.917, -0.232 },
}
local UTILES = {
	["models/atuvi/nypd_swat_06.mdl"] = { [1] = true, [7] = true, [9] = true },
	["models/kaven/psig/psig.mdl"] = { [0] = true, [2] = true },
}




local R = {
	jeu = 0.2,
	glisse = { -2, 3, 0.5 },
	travers = { -1, 1, 0.5 },
	pente = { -8, 24, 4 },

	monteeMax = 3,
	filetMin = 0.25, filetMax = 1,


	cycle = { 0.55, 1.1 },
	courseSauce = { 60, 280 },
	gravite = 600,
	tacheVie = 7,


	tacheTaille = 3,
	goutteTaille = 1.6,
	tachesMax = 60,
	distanceSauce = 900,




	tetePoints = 200,
	teteRayon = 1.5,
	pousseeMax = 3.5,



	inclinaisonMax = 25,
	distanceTete = 450,
}
H.Reglages = R
local VERSION = 5
local FICHIER = "kvn_cosm/hotdog_ajuste.json"
local CRREF = Pe.CRREF

local sqrt, sin, cos, rad, deg, asin, atan2, abs, max, min, floor, huge =
	math.sqrt, math.sin, math.cos, math.rad, math.deg, math.asin, math.atan2, math.abs, math.max, math.min, math.floor, math.huge
local Clamp = math.Clamp
local pause, grille, impact = Pe.Pause, Pe.Grille, Pe.Impact




local function poser(base, ds, dw, dp)
	local o, S, W, Hh = D.origine, D.s, D.w, D.h
	local c, sn = cos(rad(dp)), sin(rad(dp))

	local s1, s2, s3 = c * S[1] - sn * Hh[1], c * S[2] - sn * Hh[2], c * S[3] - sn * Hh[3]
	local h1, h2, h3 = sn * S[1] + c * Hh[1], sn * S[2] + c * Hh[2], sn * S[3] + c * Hh[3]
	local dx, dy, dz = base[1] - CRREF[1], base[2] - CRREF[2], base[3] - CRREF[3]
	return {
		o[1] + dx + ds * S[1] + dw * W[1], o[2] + dy + ds * S[2] + dw * W[2], o[3] + dz + ds * S[3] + dw * W[3],
		s1, s2, s3, W[1], W[2], W[3], h1, h2, h3,
	}
end

local function point(P, q)
	return P[1] + q[1] * P[4] + q[2] * P[7] + q[3] * P[10],
		P[2] + q[1] * P[5] + q[2] * P[8] + q[3] * P[11],
		P[3] + q[1] * P[6] + q[2] * P[9] + q[3] * P[12]
end


local BOUT_COU, BOUT_BRAS = { -3.9, 0, 0.2 }, { 3.9, 0, 0.2 }





local PROFIL = {
	{ -5.55, 0.05, 1.88, 0.05 }, { -5.5, 0.43, 1.88, 0.39 }, { -5.0, 0.69, 1.88, 0.69 }, { -4.5, 0.72, 1.7, 0.96 },
	{ -4.0, 1.0, 1.46, 1.24 }, { -3.5, 1.36, 1.43, 1.35 }, { -3.0, 1.48, 1.41, 1.37 }, { -2.5, 1.6, 1.39, 1.39 },
	{ 3.5, 1.6, 1.39, 1.39 }, { 4.0, 1.04, 1.49, 1.27 }, { 4.5, 0.75, 1.78, 1.02 }, { 5.0, 0.74, 1.96, 0.75 },
	{ 5.5, 0.44, 1.87, 0.66 }, { 5.7, 0.05, 1.87, 0.05 },
}
local NPROFIL = #PROFIL

local function section(cs, j)
	if cs <= PROFIL[1][1] - j or cs >= PROFIL[NPROFIL][1] + j then return nil end
	local i = 1
	while i < NPROFIL - 1 and PROFIL[i + 1][1] < cs do i = i + 1 end
	local A, B = PROFIL[i], PROFIL[i + 1]
	local t = Clamp((cs - A[1]) / (B[1] - A[1]), 0, 1)
	return A[2] + (B[2] - A[2]) * t + j, A[3] + (B[3] - A[3]) * t, A[4] + (B[4] - A[4]) * t + j
end
local function dedans(cs, cw, ch, j)
	local a, c, b = section(cs, j)
	if not a then return false end
	local u, v = cw / a, (ch - c) / b
	return u * u + v * v < 1
end


local function besoin(cs, cw, ch, j, plafond)
	if not dedans(cs, cw, ch, j) then return 0 end
	local g = 0.2
	while g < plafond and dedans(cs - g, cw, ch, j) do g = g + 0.2 end
	return min(g, plafond)
end



local function soulever(cs, cw, ch, j)
	local a, c, b = section(cs, j)
	if not a or ch > c then return huge end
	local u = cw / a
	return ch - (c - b * sqrt(max(0, 1 - u * u))) + 0.05
end



local function penetrationTete(Pk, P, leve)
	local Hv = Pk.Hv
	if not Hv then return 0 end
	local ox, oy, oz = P[1] + P[10] * leve, P[2] + P[11] * leve, P[3] + P[12] * leve
	local pire = 0
	for i = 1, #Hv, 3 do
		local rx, ry, rz = Hv[i] - ox, Hv[i + 1] - oy, Hv[i + 2] - oz
		local cs = rx * P[4] + ry * P[5] + rz * P[6]
		if cs > -5.8 and cs < 5.9 then
			local b = besoin(cs, rx * P[7] + ry * P[8] + rz * P[9], rx * P[10] + ry * P[11] + rz * P[12], R.jeu, 4)
			if b > pire then pire = b end
		end
	end
	return pire
end



local function evaluer(Pk, P, ds, dw, dp)
	local T, G = Pk.T, Pk.G
	local hx, hy, hz = P[10], P[11], P[12]
	local leve = -huge
	for i = 1, #D.forme do
		local x, y, z = point(P, D.forme[i])
		local t = impact(x + 6 * hx, y + 6 * hy, z + 6 * hz, -hx, -hy, -hz, T, G, 12)
		if t < 12 then
			local l = R.jeu - (t - 6)
			if l > leve then leve = l end
		end
	end
	pause()
	if leve == -huge then return huge end

	local somme, nb = 0, 0
	for i = 1, #D.dessous do
		local x, y, z = point(P, D.dessous[i])
		local t = impact(x + 6 * hx, y + 6 * hy, z + 6 * hz, -hx, -hy, -hz, T, G, 12)
		if t < 12 then
			somme, nb = somme + min(t - 6 + leve, 3), nb + 1
		end
	end
	if nb < 3 then return huge end





	local ox, oy, oz = P[1] + leve * hx, P[2] + leve * hy, P[3] + leve * hz
	local pire = 0
	for i = 1, #D.forme do
		local q = D.forme[i]
		if q[1] < -2 then
			local _, c = section(q[1], 0)
			c = c or 1.88
			local ax = ox + q[1] * P[4] + c * P[10]
			local ay = oy + q[1] * P[5] + c * P[11]
			local az = oz + q[1] * P[6] + c * P[12]
			local dx = ox + q[1] * P[4] + q[2] * P[7] + q[3] * P[10] - ax
			local dy = oy + q[1] * P[5] + q[2] * P[8] + q[3] * P[11] - ay
			local dz = oz + q[1] * P[6] + q[2] * P[9] + q[3] * P[12] - az
			local l = sqrt(dx * dx + dy * dy + dz * dz)
			if l > 0.05 then
				local lm = l + R.jeu
				local t = impact(ax, ay, az, dx / l, dy / l, dz / l, T, G, lm)
				if t < lm and lm - t > pire then pire = lm - t end
			end
		end
	end
	do
		local ax, ay, az = ox - 2 * P[4] + 1.6 * P[10], oy - 2 * P[5] + 1.6 * P[11], oz - 2 * P[6] + 1.6 * P[12]
		local lm = 3.55 + R.jeu
		local t = impact(ax, ay, az, -P[4], -P[5], -P[6], T, G, lm)
		if t < lm and lm - t > pire then pire = lm - t end
	end
	pause()
	local sc = somme / nb + 0.15 * abs(ds) + 0.25 * abs(dw) + 0.01 * abs(dp) + 0.3 * max(leve - 1.5, 0)
	if pire > 0 then sc = sc + 5 * pire + 1 end
	local pt = penetrationTete(Pk, P, leve)
	if pt > 0 then sc = sc + 5 * pt + 1 end
	return sc, leve
end



local function teteAutour(Ht, base)
	if #Ht == 0 then return nil end
	local P0 = poser(base, 0.5, 0, 4)
	local Hv, Hb = {}, {}
	for i = 1, #Ht, 4 do
		local x, y, z = Ht[i], Ht[i + 1], Ht[i + 2]
		local rx, ry, rz = x - P0[1], y - P0[2], z - P0[3]
		local cs = rx * P0[4] + ry * P0[5] + rz * P0[6]
		if cs > -14 and cs < 8 then
			local cw = rx * P0[7] + ry * P0[8] + rz * P0[9]
			local ch = rx * P0[10] + ry * P0[11] + rz * P0[12] - 1.4
			if cw * cw + ch * ch < 100 then
				Hv[#Hv + 1], Hv[#Hv + 2], Hv[#Hv + 3] = x, y, z
				Hb[#Hb + 1] = Ht[i + 3]
			end
		end
	end
	if #Hv > 0 then return Hv, Hb end
end










local function pointsTete(Hv, Hb, P, base, mdl, b4, tete)
	local function rot(axe, deg_)
		local c, sn = cos(rad(deg_)), sin(rad(deg_))
		if axe == "x" then return { 1, 0, 0, 0, c, -sn, 0, sn, c } end
		if axe == "y" then return { c, 0, sn, 0, 1, 0, -sn, 0, c } end
		return { c, -sn, 0, sn, c, 0, 0, 0, 1 }
	end
	local function mul(A, B)
		local C = {}
		for i = 0, 2 do
			for j = 0, 2 do
				C[i * 3 + j + 1] = A[i * 3 + 1] * B[j + 1] + A[i * 3 + 2] * B[j + 4] + A[i * 3 + 3] * B[j + 7]
			end
		end
		return C
	end

	local rtete = tete and Pe.Repere(mdl, b4, tete)
	local MV = {}
	if rtete then
		for _, ya in ipairs({ -60, -30, 0, 30, 60 }) do
			for _, pi in ipairs({ -50, -25, 0, 25, 50 }) do
				for _, ro in ipairs({ -40, 0, 40 }) do
					MV[#MV + 1] = { mul(rot("x", ya), mul(rot("z", pi), rot("y", ro))), rtete[1], rtete[2], rtete[3] }
				end
			end
		end
	end
	for _, pi in ipairs({ -30, -15, 15, 30 }) do
		for _, ro in ipairs({ -30, -15, 0, 15, 30 }) do
			MV[#MV + 1] = { mul(rot("z", pi), rot("y", ro)), base[1], base[2], base[3] }
		end
	end

	local HD = {}
	for _, a_ in ipairs({ -30, -15, 0, 15, 30 }) do
		for _, b_ in ipairs({ -30, -15, 0, 15, 30 }) do
			HD[#HD + 1] = { cos(rad(a_)), sin(rad(a_)), cos(rad(b_)), sin(rad(b_)) }
		end
	end
	local function dist(cs, cw, ch)
		if cs > 5.7 then return huge end
		ch = ch - 1.4
		local d = sqrt(cw * cw + ch * ch) - 1.4
		if cs < -5.5 then d = max(d, -5.5 - cs) end
		return d
	end
	local cand = {}
	for i = 1, #Hv, 3 do
		local X, Y, Z = Hv[i], Hv[i + 1], Hv[i + 2]
		local d = huge
		for q = 1, #MV do
			local m, ox, oy, oz = MV[q][1], MV[q][2], MV[q][3], MV[q][4]
			local x0, y0, z0 = X - ox, Y - oy, Z - oz
			local rx = m[1] * x0 + m[2] * y0 + m[3] * z0 + ox - P[1]
			local ry = m[4] * x0 + m[5] * y0 + m[6] * z0 + oy - P[2]
			local rz = m[7] * x0 + m[8] * y0 + m[9] * z0 + oz - P[3]
			local dq = dist(rx * P[4] + ry * P[5] + rz * P[6], rx * P[7] + ry * P[8] + rz * P[9], rx * P[10] + ry * P[11] + rz * P[12])
			if dq < d then d = dq end
		end
		local rx, ry, rz = X - P[1], Y - P[2], Z - P[3]
		local u0 = rx * P[4] + ry * P[5] + rz * P[6] - BOUT_COU[1]
		local v0 = rx * P[7] + ry * P[8] + rz * P[9] - BOUT_COU[2]
		local t0 = rx * P[10] + ry * P[11] + rz * P[12] - BOUT_COU[3]
		for q = 1, #HD do
			local c1, s1, c2, s2 = HD[q][1], HD[q][2], HD[q][3], HD[q][4]
			local u1, t1 = u0 * c1 - t0 * s1, u0 * s1 + t0 * c1
			local u2, v2 = u1 * c2 - v0 * s2, u1 * s2 + v0 * c2
			local dq = dist(u2 + BOUT_COU[1], v2 + BOUT_COU[2], t1 + BOUT_COU[3])
			if dq < d then d = dq end
		end
		if d < R.teteRayon then cand[#cand + 1] = { d, X, Y, Z, Hb[(i + 2) / 3] } end
		if i % 30 == 1 then pause() end
	end

	local pris, loin = {}, {}
	if #cand > 0 then
		table.sort(cand, function(a, b) return a[1] < b[1] end)
		for j = 1, #cand do loin[j] = huge end
		local k = 1
		for _ = 1, min(#cand, R.tetePoints) do
			local c = cand[k]
			pris[#pris + 1] = c
			loin[k] = -1
			local best, bk = -1, nil
			for j = 1, #cand do
				if loin[j] >= 0 then
					local o = cand[j]
					local dd = (o[2] - c[2]) ^ 2 + (o[3] - c[3]) ^ 2 + (o[4] - c[4]) ^ 2
					if dd < loin[j] then loin[j] = dd end
					if loin[j] > best then best, bk = loin[j], j end
				end
			end
			if not bk then break end
			k = bk
			pause()
		end


		for _, c in ipairs(pris) do c[6] = 0 end
		for j = 1, #cand do
			local o, dm, cm = cand[j], huge, nil
			for _, c in ipairs(pris) do
				local dd = (o[2] - c[2]) ^ 2 + (o[3] - c[3]) ^ 2 + (o[4] - c[4]) ^ 2
				if dd < dm then dm, cm = dd, c end
			end
			if cm and dm > cm[6] then cm[6] = dm end
			if j % 50 == 0 then pause() end
		end
		for _, c in ipairs(pris) do c[6] = sqrt(c[6]) end
	end
	local parOs = {}
	for _, c in ipairs(pris) do
		local l = parOs[c[5]]
		if not l then l = {} parOs[c[5]] = l end
		l[#l + 1] = c
	end
	local L = {}
	for bo, l in SortedPairs(parOs) do
		local rt = Pe.Repere(mdl, b4, bo)
		if rt then
			L[#L + 1], L[#L + 2] = bo, #l
			for _, c in ipairs(l) do
				local rx, ry, rz = c[2] - rt[1], c[3] - rt[2], c[4] - rt[3]
				L[#L + 1] = rx * rt[4] + ry * rt[5] + rz * rt[6]
				L[#L + 1] = rx * rt[7] + ry * rt[8] + rz * rt[9]
				L[#L + 1] = rx * rt[10] + ry * rt[11] + rz * rt[12]
				L[#L + 1] = floor(c[6] * 100 + 0.5) / 100
			end
		end
	end
	if #L == 0 then return nil end
	local m = 0
	for _, c in ipairs(pris) do m = max(m, c[6]) end
	return L, m
end



local function mesurer(mdl, corps, b4, tete, cou, clav, bras, avbras)
	local T, n, base, Ht = Pe.Lire(mdl, corps, b4, tete, cou, true, bras, avbras)
	if not T or n == 0 then return nil end

	local zb = -7.7
	local rb = bras and Pe.Repere(mdl, b4, bras)
	if rb then zb = rb[3] end
	local T2, n2 = {}, 0
	for i = 1, n, 9 do
		local cz = T[i + 2] + (T[i + 5] + T[i + 8]) / 3
		if cz > zb - 1 then
			for k = 0, 8 do T2[n2 + k + 1] = T[i + k] end
			n2 = n2 + 9
		end
		if i % 900 == 1 then pause() end
	end
	if n2 == 0 then return nil end
	local Pk = { T = T2, G = grille(T2, n2) }
	if Ht then Pk.Hv, Pk.Hb = teteAutour(Ht, base) end
	pause()
	local best, bds, bdw, bdp, bl = huge, 0, 0, 0, 0
	local function essai(ds, dw, dp)
		local P = poser(base, ds, dw, dp)
		local sc, l = evaluer(Pk, P, ds, dw, dp)
		if sc < best then best, bds, bdw, bdp, bl = sc, ds, dw, dp, l end
	end
	for ds = R.glisse[1], R.glisse[2] + 1e-6, R.glisse[3] do
		for dw = R.travers[1], R.travers[2] + 1e-6, R.travers[3] do
			for dp = R.pente[1], R.pente[2] + 1e-6, R.pente[3] do essai(ds, dw, dp) end
		end
	end
	local a, b, c = bds, bdw, bdp
	for x = -0.25, 0.25, 0.25 do
		for y = -0.25, 0.25, 0.25 do
			for z = -2, 2, 2 do essai(a + x, b + y, c + z) end
		end
	end
	if best == huge then return nil end
	local P = poser(base, bds, bdw, bdp)
	local l = min(bl, R.monteeMax)
	P[1], P[2], P[3] = P[1] + l * P[10], P[2] + l * P[11], P[3] + l * P[12]
	local r = { pose = P, ds = bds, dw = bdw, dp = bdp, leve = l }
	if Pk.Hv then r.tete, r.teteMarge = pointsTete(Pk.Hv, Pk.Hb, P, base, mdl, b4, tete) end

	local rc = clav and Pe.Repere(mdl, b4, clav)
	if rc then
		local function loc(x, y, z) return x * rc[4] + y * rc[5] + z * rc[6], x * rc[7] + y * rc[8] + z * rc[9], x * rc[10] + y * rc[11] + z * rc[12] end
		local cx, cy, cz = loc(P[1] - rc[1], P[2] - rc[2], P[3] - rc[3])
		local s1, s2, s3 = loc(P[4], P[5], P[6])
		local w1, w2, w3 = loc(P[7], P[8], P[9])
		local h1, h2, h3 = loc(P[10], P[11], P[12])
		r.clav = { cx, cy, cz, s1, s2, s3, w1, w2, w3, h1, h2, h3 }
	end
	return r
end
H.Mesurer = mesurer



local function mesurerTete(mdl, corps, b4, tete, cou, P)
	local T, n, base, Ht = Pe.Lire(mdl, corps, b4, tete, cou, true)
	if not T or not Ht then return {} end
	local Hv, Hb = teteAutour(Ht, base)
	if not Hv then return {} end
	local L, m = pointsTete(Hv, Hb, P, base, mdl, b4, tete)
	return { tete = L, teteMarge = m }
end




local ATTENTE = "attente"
local ajustes = {}
H.Ajustes = ajustes

do
	local t = file.Exists(FICHIER, "DATA") and util.JSONToTable(file.Read(FICHIER, "DATA") or "")
	if t and t.version == VERSION and type(t.liste) == "table" then
		for cle, a in pairs(t.liste) do ajustes[cle] = a end
	end
end

local function sauver()
	local liste = {}
	for cle, a in pairs(ajustes) do
		if type(a) == "table" then liste[cle] = a end
	end
	file.CreateDir("kvn_cosm")
	file.Write(FICHIER, util.TableToJSON({ version = VERSION, liste = liste }))
end


local function parDefaut()
	return { pose = poser(CRREF, 0, 0, 0), ds = 0, dw = 0, dp = 0, leve = 0 }
end



local tailles = {}
local function cle(ent, e)
	local mdl = ent:GetModel()
	local t = RealTime()
	if e.mdl == mdl and t < (e.tcle or 0) then return e.cle end
	e.mdl, e.tcle = mdl, t + 2
	local b4 = mdl and ent:LookupBone("ValveBiped.Bip01_Spine4")
	if not b4 then e.cle = false return false end
	local bas = mdl:lower()
	local utiles = UTILES[bas]
	if utiles == nil and TABLE[bas .. "|0"] then utiles = false end
	local cr, cu = Pe.Corps(ent, utiles or (utiles == false and {}) or nil)
	if utiles == nil then
		local taille = tailles[mdl]
		if not taille then
			taille = file.Size(mdl, "GAME") or 0
			tailles[mdl] = taille
		end
		e.cle = bas .. "|" .. cr .. "|" .. taille
	else
		e.cle = bas .. "|" .. cu
	end
	e.b4, e.corps, e.corpsUtile = b4, cr, cu
	e.tete = ent:LookupBone("ValveBiped.Bip01_Head1")
	e.cou = ent:LookupBone("ValveBiped.Bip01_Neck1")
	e.clav = ent:LookupBone("ValveBiped.Bip01_R_Clavicle")
	e.bras = ent:LookupBone("ValveBiped.Bip01_R_UpperArm")
	e.avbras = ent:LookupBone("ValveBiped.Bip01_R_Forearm")
	return e.cle
end


local function deTable(t)
	local P, Cl = {}, {}
	for i = 1, 12 do P[i], Cl[i] = t[i], t[12 + i] end
	return { pose = P, clav = t[13] and Cl or nil }
end

local function ajustement(ent, e)
	local a = ajustes[e.cle]
	if a ~= nil then return a end
	local t = TABLE[e.mdl:lower() .. "|" .. e.corpsUtile]
	if t then
		a = deTable(t)
		ajustes[e.cle] = a

		local c, mdl, cr, b4, tete, cou = e.cle, e.mdl, e.corps, e.b4, e.tete, e.cou
		Pe.Executer(function() return mesurerTete(mdl, cr, b4, tete, cou, a.pose) end, function(res)
			if res and res.tete then
				a.tete, a.teteMarge = res.tete, res.teteMarge
				sauver()
			end
		end, "hot-dog tête " .. c)
		return a
	end
	ajustes[e.cle] = ATTENTE
	local c, mdl, cr, b4, tete, cou, clav, bras, avbras = e.cle, e.mdl, e.corps, e.b4, e.tete, e.cou, e.clav, e.bras, e.avbras
	Pe.Executer(function() return mesurer(mdl, cr, b4, tete, cou, clav, bras, avbras) end, function(res)
		if res then
			ajustes[c] = res
			sauver()
		else
			ajustes[c] = parDefaut()
		end
	end, "hot-dog " .. c)
	return ATTENTE
end




if H.ModelesCS then
	for _, e in pairs(H.ModelesCS) do if IsValid(e) then e:Remove() end end
	H.ModelesCS = nil
end
local M_
local function modeles()
	if M_ and IsValid(M_.hd) and IsValid(M_.filet) and IsValid(M_.goutte) and IsValid(M_.tache) then return M_ end
	if H.absent and RealTime() < H.absent then return nil end
	for _, m in ipairs({ H.Modele, H.ModeleFilet, H.ModeleGoutte, H.ModeleTache }) do
		if not file.Exists(m, "GAME") then H.absent = RealTime() + 30 return nil end
	end
	if M_ then
		for _, e in pairs(M_) do if IsValid(e) then e:Remove() end end
	end
	M_ = { hd = ClientsideModel(H.Modele, RENDERGROUP_OPAQUE), filet = ClientsideModel(H.ModeleFilet, RENDERGROUP_OPAQUE),
		goutte = ClientsideModel(H.ModeleGoutte, RENDERGROUP_OPAQUE), tache = ClientsideModel(H.ModeleTache, RENDERGROUP_OPAQUE) }
	for _, e in pairs(M_) do
		if not IsValid(e) then return nil end
		e:SetNoDraw(true)
	end
	M_.goutte:SetModelScale(R.goutteTaille, 0)
	M_.mf, M_.mt = Matrix(), Matrix()
	H.ModelesCS = M_
	return M_
end



local POS, ANG, ETIRE = Vector(), Angle(), Vector()


local function angleDe(fx, fy, fz, ux, uy, uz)
	local d = ux * fx + uy * fy + uz * fz
	ux, uy, uz = ux - d * fx, uy - d * fy, uz - d * fz
	local l = sqrt(ux * ux + uy * uy + uz * uz)
	if l < 0.05 then
		ux, uy, uz = 1 - fx * fx, -fx * fy, -fx * fz
		l = sqrt(ux * ux + uy * uy + uz * uz)
		if l < 0.05 then ux, uy, uz, l = -fy * fx, 1 - fy * fy, -fy * fz, 1 end
	end
	ux, uy, uz = ux / l, uy / l, uz / l
	if fz > 0.9999 or fz < -0.9999 then
		ANG:Set(Vector(fx, fy, fz):AngleEx(Vector(ux, uy, uz)))
	else
		ANG:SetUnpacked(-deg(asin(fz)), deg(atan2(fy, fx)), deg(atan2(-(fx * uy - fy * ux), uz)))
	end
end

local function axes(m)
	local m11, m12, m13, ox, m21, m22, m23, oy, m31, m32, m33, oz = m:Unpack()
	local s = sqrt(m11 * m11 + m21 * m21 + m31 * m31)
	local l = 1 / s
	local xx, xy, xz = m11 * l, m21 * l, m31 * l
	l = 1 / sqrt(m12 * m12 + m22 * m22 + m32 * m32)
	local yx, yy, yz = m12 * l, m22 * l, m32 * l
	l = 1 / sqrt(m13 * m13 + m23 * m23 + m33 * m33)
	return ox, oy, oz, xx, xy, xz, yx, yy, yz, m13 * l, m23 * l, m33 * l, s
end





local cycleSauce
local gouttes, taches = {}, {}
local mondeActif = false
hook.Remove("PostDrawTranslucentRenderables", "KvnCosm_HotdogMonde")
local GOUTTE_TRACE = { mask = MASK_SOLID, output = {} }
local function mondeDessin(_, ciel)
	if ciel then return end
	local M = M_
	if not M or not IsValid(M.goutte) then return end
	local t, dt = RealTime(), FrameTime()
	local g = R.gravite
	for i = #gouttes, 1, -1 do
		local d = gouttes[i]
		local nx, ny, nz = d.x + d.vx * dt, d.y + d.vy * dt, d.z + d.vz * dt - 0.5 * g * dt * dt
		d.vz = d.vz - g * dt
		GOUTTE_TRACE.start = Vector(d.x, d.y, d.z)
		GOUTTE_TRACE.endpos = Vector(nx, ny, nz)
		GOUTTE_TRACE.filter = d.filtre
		local tr = util.TraceLine(GOUTTE_TRACE)
		if tr.Hit or t - d.t0 > 3 then
			table.remove(gouttes, i)
			if tr.Hit and not tr.HitSky then
				if #taches >= R.tachesMax then table.remove(taches, 1) end
				local n = tr.HitNormal
				taches[#taches + 1] = { p = tr.HitPos + n * 0.05, n = n, t0 = t, r = math.Rand(0, 360), k = math.Rand(0.8, 1.25) }
			end
		else
			d.x, d.y, d.z = nx, ny, nz

			local v = sqrt(d.vx * d.vx + d.vy * d.vy + d.vz * d.vz) + 1e-6
			POS:SetUnpacked(nx, ny, nz)
			angleDe(-d.vx / v, -d.vy / v, -d.vz / v, 0, 0, 1)
			M.goutte:SetPos(POS)
			M.goutte:SetAngles(ANG)

			local ech = d.gros and R.goutteTaille * 1.9 or R.goutteTaille
			if M.goutte.kvnEch ~= ech then M.goutte:SetModelScale(ech, 0) M.goutte.kvnEch = ech end
			M.goutte:SetupBones()
			M.goutte:DrawModel()
		end
	end
	for i = #taches, 1, -1 do
		local d = taches[i]
		local age = t - d.t0
		if age > R.tacheVie then
			table.remove(taches, i)
		else

			local k = d.k * R.tacheTaille * min(age / 0.15, 1) * Clamp(R.tacheVie - age, 0, 1)
			local n = d.n
			local a = n:Angle()
			a:RotateAroundAxis(n, d.r)
			M.tache:SetPos(d.p)
			M.tache:SetAngles(a)
			M.mt:Identity()
			M.mt:Scale(Vector(1, max(k, 0.01), max(k, 0.01)))
			M.tache:EnableMatrix("RenderMultiply", M.mt)
			M.tache:SetupBones()
			M.tache:DrawModel()
		end
	end
	if #gouttes == 0 and #taches == 0 then
		hook.Remove("PostDrawTranslucentRenderables", "KvnCosm_HotdogMonde")
		mondeActif = false
	end
end

local function lancerMonde()
	if not mondeActif then
		hook.Add("PostDrawTranslucentRenderables", "KvnCosm_HotdogMonde", mondeDessin)
		mondeActif = true
	end
end



local function poseMonde(m, P)
	local ox, oy, oz, xx, xy, xz, yx, yy, yz, zx, zy, zz, k = axes(m)
	local a, b, c = P[1], P[2], P[3]
	local px, py, pz = ox + (xx * a + yx * b + zx * c) * k, oy + (xy * a + yy * b + zy * c) * k, oz + (xz * a + yz * b + zz * c) * k
	a, b, c = P[4], P[5], P[6]
	local sx, sy, sz = xx * a + yx * b + zx * c, xy * a + yy * b + zy * c, xz * a + yz * b + zz * c
	a, b, c = P[7], P[8], P[9]
	local wx, wy, wz = xx * a + yx * b + zx * c, xy * a + yy * b + zy * c, xz * a + yz * b + zz * c
	a, b, c = P[10], P[11], P[12]
	return px, py, pz, sx, sy, sz, wx, wy, wz, xx * a + yx * b + zx * c, xy * a + yy * b + zy * c, xz * a + yz * b + zz * c, k
end


cycleSauce = function(v, plusLong)
	local c1, c2 = R.courseSauce[1], R.courseSauce[2]
	local k = v > c1 and Clamp(1 - 0.8 * (v - c1) / (c2 - c1), 0.2, 1) or 1
	return (plusLong and R.cycle[2] or math.Rand(R.cycle[1], R.cycle[2])) * k
end

local function dessinerHotdog(ent, e)
	if not D.forme then return end
	local c = cle(ent, e)
	if not c then return end
	local a = ajustement(ent, e)
	if type(a) ~= "table" then return end
	local M = modeles()
	if not M then return end



	local cible = 1
	if ent:IsPlayer() then
		local w = ent:GetActiveWeapon()
		if IsValid(w) and w:GetHoldType() == "rpg" then cible = 0 end
	end
	local ke = e.kEpaule or 1
	if ke ~= cible and e.fk ~= FrameNumber() then
		e.fk = FrameNumber()
		ke = math.Approach(ke, cible, FrameTime() * 8)
		e.kEpaule = ke
	end
	if ke <= 0.01 then return end




	local mA = ent:GetBoneMatrix(e.b4)
	if not mA then return end
	local P = a.pose
	local px, py, pz, sx, sy, sz, wx, wy, wz, hx, hy, hz, s = poseMonde(mA, P)
	local C = a.clav
	local mC = C and e.clav and ent:GetBoneMatrix(e.clav)
	if mC then
		local I, O = BOUT_COU, BOUT_BRAS
		local ix = px + (sx * I[1] + wx * I[2] + hx * I[3]) * s
		local iy = py + (sy * I[1] + wy * I[2] + hy * I[3]) * s
		local iz = pz + (sz * I[1] + wz * I[2] + hz * I[3]) * s
		local cx, cy, cz, csx, csy, csz, cwx, cwy, cwz, chx, chy, chz = poseMonde(mC, C)
		local dx = cx + (csx * O[1] + cwx * O[2] + chx * O[3]) * s - ix
		local dy = cy + (csy * O[1] + cwy * O[2] + chy * O[3]) * s - iy
		local dz = cz + (csz * O[1] + cwz * O[2] + chz * O[3]) * s - iz
		local l = sqrt(dx * dx + dy * dy + dz * dz)
		if l > 1e-3 then
			dx, dy, dz = dx / l, dy / l, dz / l

			local d = hx * dx + hy * dy + hz * dz
			local ux, uy, uz = hx - d * dx, hy - d * dy, hz - d * dz
			l = sqrt(ux * ux + uy * uy + uz * uz)
			if l > 0.2 then
				ux, uy, uz = ux / l, uy / l, uz / l
				sx, sy, sz, hx, hy, hz = dx, dy, dz, ux, uy, uz
				wx, wy, wz = hy * sz - hz * sy, hz * sx - hx * sz, hx * sy - hy * sx
				px = ix - (sx * I[1] + wx * I[2] + hx * I[3]) * s
				py = iy - (sy * I[1] + wy * I[2] + hy * I[3]) * s
				pz = iz - (sz * I[1] + wz * I[2] + hz * I[3]) * s
			end
		end
	end



	local oeil = EyePos()
	local d2 = (oeil.x - px) ^ 2 + (oeil.y - py) ^ 2 + (oeil.z - pz) ^ 2


	local Te, amax = a.tete, rad(R.inclinaisonMax)
	local proche = Te and d2 < R.distanceTete ^ 2
	if not e.par then e.par = ent:EntIndex() % 2 end
	local glisse, incl = proche and e.cg or 0, proche and e.ci or 0
	if proche and (FrameNumber() + e.par) % 2 == 0 then
		glisse, incl = 0, 0

		local inv, pm, i = 1 / s, R.pousseeMax, 1
		local jm = R.jeu + (a.teteMarge or 0)
		local wl, hb, hh = 1.6 + jm, -jm, 2.8 + jm
		while i < #Te do
			local mH, nbp = ent:GetBoneMatrix(Te[i]), Te[i + 1]
			if mH then


				local ox, oy, oz, xx, xy, xz, yx, yy, yz, zx, zy, zz, k = axes(mH)
				local f = k * inv
				local qx, qy, qz = (px - ox) / k, (py - oy) / k, (pz - oz) / k
				local lpx, lpy, lpz = qx * xx + qy * xy + qz * xz, qx * yx + qy * yy + qz * yz, qx * zx + qy * zy + qz * zz
				local lsx, lsy, lsz = (sx * xx + sy * xy + sz * xz) * f, (sx * yx + sy * yy + sz * yz) * f, (sx * zx + sy * zy + sz * zz) * f
				local lwx, lwy, lwz = (wx * xx + wy * xy + wz * xz) * f, (wx * yx + wy * yy + wz * yz) * f, (wx * zx + wy * zy + wz * zz) * f
				local lhx, lhy, lhz = (hx * xx + hy * xy + hz * xz) * f, (hx * yx + hy * yy + hz * yz) * f, (hx * zx + hy * zy + hz * zz) * f
				for q = i + 2, i + 1 + nbp * 4, 4 do
					local dx, dy, dz = Te[q] - lpx, Te[q + 1] - lpy, Te[q + 2] - lpz
					local cs = dx * lsx + dy * lsy + dz * lsz
					if cs > -5.6 - jm and cs < 5.7 + jm then
						local cw = dx * lwx + dy * lwy + dz * lwz
						local ch = dx * lhx + dy * lhy + dz * lhz

						if cw > -wl and cw < wl and ch > hb and ch < hh then
							local j = R.jeu + Te[q + 3]
							local g = besoin(cs, cw, ch, j, pm)
							if g > 0 then


								local l = soulever(cs, cw, ch, j)
								local bras = BOUT_BRAS[1] - cs
								local an = (l < huge and bras > 1) and asin(min(1, l / bras)) or huge
								if l * 1.3 < g and an <= amax then
									if an > incl then incl = an end
								elseif g > glisse then
									glisse = g
								end
							end
						end
					end
				end
			end
			i = i + 2 + nbp * 4
		end
		e.cg, e.ci = glisse, incl
	end


	if e.fp ~= FrameNumber() then
		e.fp = FrameNumber()
		local dt = FrameTime()
		local po, an = e.pousse or 0, e.incline or 0
		if po ~= glisse then po = glisse > po and min(glisse, po + 25 * dt) or max(glisse, po - 6 * dt) e.pousse = po end
		if an ~= incl then an = incl > an and min(incl, an + 4 * dt) or max(incl, an - 1 * dt) e.incline = an end
	end
	local po, an = e.pousse or 0, e.incline or 0
	if an > 0 then

		local O = BOUT_BRAS
		local ax_ = px + (sx * O[1] + wx * O[2] + hx * O[3]) * s
		local ay_ = py + (sy * O[1] + wy * O[2] + hy * O[3]) * s
		local az_ = pz + (sz * O[1] + wz * O[2] + hz * O[3]) * s
		local c, sn = cos(an), sin(an)
		sx, sy, sz, hx, hy, hz = sx * c - hx * sn, sy * c - hy * sn, sz * c - hz * sn, sx * sn + hx * c, sy * sn + hy * c, sz * sn + hz * c
		px = ax_ - (sx * O[1] + wx * O[2] + hx * O[3]) * s
		py = ay_ - (sy * O[1] + wy * O[2] + hy * O[3]) * s
		pz = az_ - (sz * O[1] + wz * O[2] + hz * O[3]) * s
	end
	if po > 0 then
		px, py, pz = px + sx * po * s, py + sy * po * s, pz + sz * po * s
	end
	local hd = M.hd
	local sh = s * ke
	if hd.kvnEchelle ~= sh then hd:SetModelScale(sh, 0) hd.kvnEchelle = sh end
	POS:SetUnpacked(px, py, pz)
	angleDe(sx, sy, sz, hx, hy, hz)
	hd:SetPos(POS)
	hd:SetAngles(ANG)
	hd:SetupBones()
	hd:DrawModel()

	if ke < 1 or d2 > R.distanceSauce ^ 2 then return end
	local q = D.attache
	local ax = px + (sx * q[1] + wx * q[2] + hx * q[3]) * s
	local ay = py + (sy * q[1] + wy * q[2] + hy * q[3]) * s
	local az = pz + (sz * q[1] + wz * q[2] + hz * q[3]) * s
	local t = RealTime()
	if e.f ~= FrameNumber() then
		e.f = FrameNumber()
		local dt = t - (e.t or t)
		e.t = t

		if not e.ax or dt <= 0 or dt > 0.2 then
			e.ax, e.ay, e.az, e.vx, e.vy, e.vz = ax, ay, az, 0, 0, 0
			e.dx, e.dy, e.dz = 0, 0, -1
			e.cyc, e.debut = cycleSauce(0), t
		else
			local vx, vy, vz = (ax - e.ax) / dt, (ay - e.ay) / dt, (az - e.az) / dt
			local aax, aay, aaz = (vx - e.vx) / dt, (vy - e.vy) / dt, (vz - e.vz) / dt
			e.ax, e.ay, e.az, e.vx, e.vy, e.vz = ax, ay, az, vx, vy, vz
			local n = sqrt(aax * aax + aay * aay + aaz * aaz)
			if n > 2000 then aax, aay, aaz = aax * 2000 / n, aay * 2000 / n, aaz * 2000 / n end
			local gx, gy, gz = -aax * 0.5, -aay * 0.5, -R.gravite - aaz * 0.5
			local l = sqrt(gx * gx + gy * gy + gz * gz)
			local k = min(dt * 8, 1)
			e.dx, e.dy, e.dz = e.dx + (gx / l - e.dx) * k, e.dy + (gy / l - e.dy) * k, e.dz + (gz / l - e.dz) * k
			local ll = sqrt(e.dx * e.dx + e.dy * e.dy + e.dz * e.dz)
			e.dx, e.dy, e.dz = e.dx / ll, e.dy / ll, e.dz / ll
		end

		local v = sqrt((e.vx or 0) ^ 2 + (e.vy or 0) ^ 2)
		if t - e.debut > e.cyc then
			local longueur = 1.5 * R.filetMax * s
			local nb = v > 150 and math.random(2, 3) or 1
			for k = 1, nb do
				local ec = k > 1 and 18 or 0
				gouttes[#gouttes + 1] = { x = ax + e.dx * longueur, y = ay + e.dy * longueur, z = az + e.dz * longueur,
					vx = (e.vx or 0) + math.Rand(-ec, ec), vy = (e.vy or 0) + math.Rand(-ec, ec),
					vz = (e.vz or 0) - 20 + math.Rand(0, ec), t0 = t, filtre = ent }
			end
			lancerMonde()
			e.cyc, e.debut = cycleSauce(v), t
		elseif v > R.courseSauce[1] and t - e.debut > cycleSauce(v, true) then
			e.cyc = t - e.debut
		end


		if KvnCosm.EstPorteur(ent) then
			local pv = ent:Health() + ent:Armor()
			if e.pv and pv < e.pv and ent:Alive() then
				local dessus = e.dessus
				if not dessus then
					dessus = {}
					for _, f in ipairs(D.forme) do if f[3] > 1.4 then dessus[#dessus + 1] = f end end
					e.dessus = dessus
				end


				for _ = 1, math.random(22, 30) do
					local f = dessus[math.random(#dessus)]
					local gx = px + (sx * f[1] + wx * f[2] + hx * f[3]) * s
					local gy = py + (sy * f[1] + wy * f[2] + hy * f[3]) * s
					local gz = pz + (sz * f[1] + wz * f[2] + hz * f[3]) * s
					local dx_, dy_, dz_ = hx + math.Rand(-1, 1), hy + math.Rand(-1, 1), hz + math.Rand(-0.1, 0.8)
					local l_ = sqrt(dx_ * dx_ + dy_ * dy_ + dz_ * dz_) + 1e-6
					local sp = math.Rand(45, 115)
					gouttes[#gouttes + 1] = { gros = true, x = gx, y = gy, z = gz, vx = (e.vx or 0) + dx_ / l_ * sp,
						vy = (e.vy or 0) + dy_ / l_ * sp, vz = (e.vz or 0) + dz_ / l_ * sp + 30, t0 = t, filtre = ent }
				end
				lancerMonde()
				ent:EmitSound("physics/flesh/flesh_squishy_impact_hard" .. math.random(1, 4) .. ".wav", 65, math.random(120, 140), 0.55)
			end
			e.pv = pv
		end
	end

	local f = Clamp((t - (e.debut or t)) / (e.cyc or 2), 0, 1)
	local long = R.filetMin + (R.filetMax - R.filetMin) * (1 - (1 - f) ^ 2)
	local fi = M.filet
	local mf = M.mf
	mf:Identity()
	ETIRE:SetUnpacked(long, 1, 1)
	mf:Scale(ETIRE)
	fi:EnableMatrix("RenderMultiply", mf)
	if fi.kvnEchelle ~= s then fi:SetModelScale(s, 0) fi.kvnEchelle = s end
	POS:SetUnpacked(ax, ay, az)

	angleDe(-e.dx, -e.dy, -e.dz, wx, wy, wz)
	fi:SetPos(POS)
	fi:SetAngles(ANG)
	fi:SetupBones()
	fi:DrawModel()
end

CL.hotdog = {
	distance = 1500,
	dessiner = function(ply, e) dessinerHotdog(ply, e) end,
	ragdoll = function(rag, _, e) dessinerHotdog(rag, e) end,
}

