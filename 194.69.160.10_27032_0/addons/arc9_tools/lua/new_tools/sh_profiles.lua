-- oink.industries
-- lua source: addons/arc9_tools/lua/new_tools/sh_profiles.lua
local function grip(center, axis, back, width, depth, slant, style, thumb, control, rest)
    return {center = center, axis = axis, back = back, width = width, depth = depth,
        slant = slant, style = style or "power", thumb = thumb, control = control, rest = rest}
end

local up = Vector(0, 0, 1)
local forward = Vector(1, 0, 0)
local left = Vector(0, 1, 0)
local right = -left

-- Positions and axes describe the compiled meshes. Width and depth are the
-- semi-axes measured from the handle center towards and across the palm.
-- First-person fingers run from thumb to little finger. Each row contains
-- spread, curl-plane rotation, and the three joint bends in degrees.
return {
    drill = {
        right = grip(Vector(-0.10, 0, 1.12), Vector(0.24, 0, 1):GetNormalized(), right, 0.91, 1.34, 0.33,
            "power", Vector(0.61, -1.21, 2.40), Vector(1.78, -0.36, 3.24)),
        left = grip(Vector(1.71, 0, -3.03), -forward, Vector(0, 0.42, -0.91), 1.35, 2.12, -0.32,
            "support", Vector(2.38, 2.20, -3.06)),
        viewGrip = {
            right = {slant = 0.95, pressed = {[1] = {-6, -15, -7, 47, 31}}, fingers = {
                {-1, 0, 0, 56, 38},
                {-6, -14, -10, 40, 30},
                {-7, -8, 13, 70, 41},
                {-10, 1, 24, 72, 38},
                {-14, 10, 35, 64, 36},
            }},
            left = {slant = -0.8, fingers = {
                {-4, -31, -13, 53, 38},
                {4, -3, -5, 45, 23},
                {0, 1, 7, 31, 22},
                {2, 10, 13, 36, 24},
                {0, 12, 16, 35, 21},
            }},
        },
        tip = Vector(10.51, 0, 6.64), aimAxis = forward, range = 40, spin = 12,
        loop = true, loadLoop = true, freeAir = true, releaseRecoil = true,
        startTime = 0.18, stopTime = 0.18, carryWeight = 0.79,
        viewWorkAngle = Angle(-7, 14, 0),
        reach = 3.0, rate = 1.20, tremor = 0.11, thrust = 1.3, missPitch = 9, missRoll = -8, contact = "solid"
    },
    screwdriver = {
        right = grip(Vector(-0.42, 0, 0), forward, Vector(0, -0.88, 0.48), 0.70, 0.70, 1.12,
            "precision", Vector(1.23, -0.36, 0.73), Vector(1.72, 0.59, 0.12)),
        viewGrip = {
            -- Thumb follows the front of the handle and the fingers close underneath.
            right = {slant = 4.24, wristLimit = 34, pressed = {[0] = {1, -14, 31, 17, 18}},
                back = Vector(0, -0.5781, -0.8159), offset = Vector(1.02, 0.28, -0.66), fingers = {
                {1, -14, 29, 15, 17},
                {-19, -11, 18, 68, 46},
                {-23, -4, 37, 83, 46},
                {-23, -5, 61, 81, 37},
                {23, 40, 62, 73, 32},
            }},
        },
        tip = Vector(6.91, 0, 0), aimAxis = forward, range = 34, reach = 3.4, roll = 58, rate = 1.03,
        viewHeight = -8.2, viewIdleAngle = Angle(-20, 23, 8), viewFront = 21.0, idleYaw = 23, idlePitch = -12, idleRoll = 8,
        startTime = 0.23, stopTime = 0.22, carryWeight = 0.35,
        beats = {0.10, 0.69}, pressWindow = {0.06, 0.46, 0.63}, thrust = 1.0,
        missPitch = 8, missRoll = -10, contact = "axial"
    },
    gluegun = {
        right = grip(Vector(0.02, 0.06, 0.21), Vector(0.30, 0, 1):GetNormalized(), right, 0.82, 1.48, 0.45,
            "power", Vector(0.40, -1.07, 1.56), Vector(1.48, -0.31, 2.02)),
        viewGrip = {
            right = {slant = 0.9, pressed = {[1] = {2, -48, -9, 70, 51}}, fingers = {
                {-12, 1, -2, 57, 40},
                {2, -48, -12, 63, 50},
                {-13, -19, 14, 76, 40},
                {-18, -11, 30, 77, 38},
                {-23, -8, 37, 67, 37},
            }},
        },
        tip = Vector(8.19, -0.02, 3.82), aimAxis = forward, range = 33, reach = 2.9, reachGap = 1.05,
        startTime = 0.22, stopTime = 0.23, carryWeight = 0.54, viewWorkAngle = Angle(-9, 21, 0),
        sway = 0.23, rate = 1.23, thrust = 0.32, beats = {0.19, 0.68},
        pressWindow = {0.08, 0.27, 0.50},
        missPitch = 8, missRoll = -6, contact = "solid"
    },
    lubricant = {
        right = grip(Vector(0, 0, 1.32), up, Vector(0.94, -0.34, 0), 1.40, 1.40, 0.57, "spray",
            Vector(1.18, -1.07, 2.25), Vector(0.05, -0.11, 3.82)),
        viewGrip = {
            right = {slant = 0.57, fingers = {
                {5, 16, 9, 54, 36},
                {7, 28, 28, 59, 30},
                {1, -4, 28, 50, 34},
                {1, -1, 34, 50, 33},
                {-1, 1, 36, 55, 35},
            }, pressed = {[1] = {7, 26, 27, 62, 32}}},
        },
        tip = Vector(0, 1.39, 3.49), range = 54, reach = 2.2, freeAir = true,
        viewHeight = -6.2, viewFront = 19.0,
        sway = 0.38, rate = 0.96, holdAngle = Angle(0, -90, 0), loop = true, aimAxis = left,
        startTime = 0.115, stopTime = 0.17, carryWeight = 0.42,
        missPitch = 6, missRoll = -8, contact = "solid", spray = true
    },
    soldering_iron = {
        right = grip(Vector(-0.97, -0.42, 0.47), forward, Vector(0, -0.84, 0.54), 0.73, 0.78, 1.90,
            "pencil", Vector(0.77, -1.01, 0.94), Vector(2.74, -0.34, 0.96), Vector(1.10, 0.09, -0.26)),
        viewGrip = {
            -- Tilt the palm relative to the handle for the three-finger grip.
            right = {axis = Vector(0.6525, 0.7578, 0.0032), slant = 0, wristLimit = 27, wristCorrectionLimit = 52,
                back = Vector(-0.2992, 0.2537, 0.9198), offset = Vector(-0.431, -1.116, 0.444),
                pressed = {[0] = {12, -15, 11, 15, 12}, [1] = {12, 29, 25, 44, 20},
                    [2] = {17, 26, 46, 33, 19}}, fingers = {
                {13, -15, 8, 10, 10},
                {13, 30, 23, 41, 19},
                {18, 26, 45, 30, 17},
                {-3, 5, 46, 57, 28},
                {-4, 7, 52, 57, 29},
            }},
        },
        tip = Vector(10.59, -0.5, 1.39), aimAxis = Vector(1, 0, 0.09):GetNormalized(), range = 37,
        viewHeight = -6.9, viewFront = 22.4, viewIdleAngle = Angle(-15, 36, 56), viewSteadyRoll = 32,
        idleYaw = 23, idlePitch = -12, reach = 2.1, sway = 0.10, rate = 0.76,
        startTime = 0.28, stopTime = 0.29, carryWeight = 0.28,
        roll = 3.5, thrust = 0.25, missPitch = 4, missRoll = 3, contact = "solid"
    },
    power_screwdriver = {
        right = grip(Vector(0.49, 0, 0.97), Vector(0.24, 0, 1):GetNormalized(), right, 0.88, 1.29, 0.47,
            "power", Vector(0.98, -1.18, 2.24), Vector(2.07, -0.37, 3.15)),
        viewGrip = {
            right = {slant = 0.9, pressed = {[1] = {-5, -15, -8, 44, 36}}, fingers = {
                {-6, 3, -3, 57, 42},
                {-5, -14, -12, 35, 34},
                {-5, -8, 12, 67, 40},
                {-8, 3, 23, 70, 38},
                {-10, 10, 33, 63, 36},
            }},
        },
        tip = Vector(9.48, 0, 5.70), aimAxis = forward, range = 38, spin = 8.6,
        loop = true, loadLoop = true, freeAir = true, releaseRecoil = true,
        startTime = 0.145, stopTime = 0.145, carryWeight = 0.62,
        viewWorkAngle = Angle(-6, 16, 0),
        reach = 3.0, roll = 8, tremor = 0.08, thrust = 0.95, missPitch = 8, missRoll = -13, contact = "axial"
    },
    impact_wrench = {
        right = grip(Vector(0.56, 0, 1.04), Vector(0.24, 0, 1):GetNormalized(), right, 1.0, 1.39, 0.44,
            "power", Vector(1.11, -1.27, 2.39), Vector(2.23, -0.43, 3.39)),
        viewGrip = {
            right = {slant = 0.64, pressed = {[1] = {1, 2, -9, 45, 37}}, fingers = {
                {6, 0, 2, 58, 43},
                {1, 2, -12, 39, 34},
                {-1, 0, 18, 62, 38},
                {-1, 5, 24, 62, 37},
                {-1, 6, 29, 61, 36},
            }},
        },
        tip = Vector(8.15, 0, 6.06), aimAxis = forward, range = 37, spin = 7.1,
        loop = true, loadLoop = true, freeAir = true, releaseRecoil = true,
        startTime = 0.16, stopTime = 0.20, carryWeight = 0.83, kickFrequency = 12,
        viewWorkAngle = Angle(-6, 15, 0),
        reach = 2.8, tremor = 0.16, roll = 8, thrust = 1.2, missPitch = 11, missRoll = -18, missSide = 1.6, contact = "metalAxial",
        fallback = {model = "models/new_tools/work/impact_wrench.mdl"}
    },
    angle_grinder = {
        right = grip(Vector(-6.55, 0.04, 1.89), forward, Vector(0, -0.96, 0.28), 1.25, 1.12, 1.88,
            "power", Vector(-4.80, -0.84, 2.88), Vector(-5.49, -0.43, 0.66)),
        left = grip(Vector(-0.07, 7.54, 1.69), left, Vector(-0.57, 0, 0.82), 0.88, 0.86, -0.21,
            "power", Vector(-0.74, 5.63, 2.16)),
        viewGrip = {
            -- Thumb braces the back housing while the fingers wrap around its underside.
            right = {slant = 1.88, wristLimit = 34, pressed = {[1] = {-9, -26, 14, 71, 46}},
                back = Vector(0, -0.5824, -0.8129), offset = Vector(0.14, 0.01, -0.84), fingers = {
                {8, 8, 36, 11, 12},
                {-9, -26, 11, 66, 44},
                {-12, -17, 21, 83, 47},
                {-13, -13, 43, 83, 46},
                {-18, -11, 64, 78, 30},
            }},
            left = {slant = -0.43, fingers = {
                {-2, 57, 8, 58, 44},
                {0, -7, 28, 68, 38},
                {-3, -10, 32, 69, 38},
                {-6, -11, 35, 66, 36},
                {-8, -10, 36, 64, 36},
            }},
        },
        tip = Vector(3.98, -0.12, -3.11), wheelCenter = Vector(0.14, -0.10, -3.01), wheelRadius = 3.84,
        range = 40, spin = 16, spinAngle = Angle(0, 1, 0),
        loop = true, loadLoop = true, freeAir = true, releaseRecoil = true,
        startTime = 0.29, stopTime = 0.44, carryWeight = 1,
        viewHeight = -11.7, viewIdleAngle = Angle(-20, 17, -4), viewSteadyRoll = 17, viewFront = 22.0,
        reach = 1.35, steadyRoll = 7, roll = 5, sway = 0.36, rate = 0.94, tremor = 0.13, thrust = 0.65,
        missPitch = 13, missRoll = 15, missSide = -1.2, contact = "metal"
    },
    welder = {
        right = grip(Vector(-1.65, 0, 0.63), up, right, 0.91, 0.90, 0.44,
            "power", Vector(-1.07, -1.15, 1.73), Vector(-0.67, -0.25, 2.08)),
        viewGrip = {
            right = {slant = 0.44, pressed = {[0] = {36, -26, 21, 62, 42}}, fingers = {
                {36, -26, 18, 57, 42},
                {0, -16, -12, 75, 49},
                {-5, 3, 8, 56, 39},
                {-13, 21, 19, 61, 36},
                {1, 12, 40, 66, 36},
            }},
        },
        tip = Vector(6.80, 0, 3.08), aimAxis = forward, range = 45, reachGap = 5.4, loop = true,
        freeAir = true, reach = 0.8, sway = 0.26, rate = 0.89, thrust = 0.22,
        startTime = 0.245, stopTime = 0.21, carryWeight = 0.66, viewWorkAngle = Angle(-3, 16, 0),
        missPitch = 8, missRoll = -7, contact = "metal",
        fallback = {model = "models/props_silo/welding_torch.mdl", offset = Vector(-5.941, 0.044, -1.987),
            angle = Angle(2.459, -42.446, 170.172), tip = Vector(1.351, -0.294, 2.971)}
    },
    mop = {
        right = grip(Vector(0, 0, 49.25), up, Vector(0.42, -0.91, 0), 0.62, 0.62, 0.05,
            "shaft", Vector(0.48, -0.74, 51.92)),
        left = grip(Vector(0, 0, 38.0), -up, Vector(0.58, 0.81, 0), 0.64, 0.64, 0.35,
            "shaft", Vector(0.70, 0.54, 40.04)),
        viewGrip = {
            right = {slant = 0.05, fingers = {
                {18, -25, -18, 50, 39},
                {7, 26, 42, 83, 45},
                {3, 21, 45, 83, 46},
                {-2, 1, 44, 83, 45},
                {-4, -1, 38, 75, 43},
            }},
            left = {slant = 0.57, fingers = {
                {-67, 39, 42, 58, 44},
                {8, 31, 42, 78, 44},
                {3, 21, 35, 82, 46},
                {-2, 12, 27, 75, 46},
                {-4, 2, 3, 60, 41},
            }},
        },
        tip = Vector(0, 0, 0.28), shaftTop = 56.0, stroke = 9.1, sway = 2.1, rate = 0.91,
        startTime = 0.25, stopTime = 0.29, beats = {0.08, 0.57},
        missPitch = 9, missRoll = 6, contact = "floor",
        fallback = {model = "models/new_tools/mop.mdl"}
    }
}

