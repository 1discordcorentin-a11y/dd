-- oink.industries
-- lua source: @militaryrp/gamemode/modules/gestures/cl_gestures_poses.lua

local Gestures = ParadoxMRP.Gestures
local A = Angle
local V = Vector

local BODY_BONE_NAMES = {
"Spine",
"Spine1",
"Spine2",
"Neck1",
"Head1",
"R_Clavicle",
"R_UpperArm",
"R_Forearm",
"R_Hand",
"L_Clavicle",
"L_UpperArm",
"L_Forearm",
"L_Hand",
}

local FINGER_BONE_NAMES = {
"R_Finger0", "R_Finger01", "R_Finger02",
"R_Finger1", "R_Finger11", "R_Finger12",
"R_Finger2", "R_Finger21", "R_Finger22",
"R_Finger3", "R_Finger31", "R_Finger32",
"R_Finger4", "R_Finger41", "R_Finger42",
"L_Finger0", "L_Finger01", "L_Finger02",
"L_Finger1", "L_Finger11", "L_Finger12",
"L_Finger2", "L_Finger21", "L_Finger22",
"L_Finger3", "L_Finger31", "L_Finger32",
"L_Finger4", "L_Finger41", "L_Finger42",
}

local ALL_BONE_NAMES = {}

for i = 1, #BODY_BONE_NAMES do
ALL_BONE_NAMES[#ALL_BONE_NAMES + 1] = BODY_BONE_NAMES[i]
end

for i = 1, #FINGER_BONE_NAMES do
ALL_BONE_NAMES[#ALL_BONE_NAMES + 1] = FINGER_BONE_NAMES[i]
end

local OPEN_HANDS = {
R_Finger0 = A(19.5, 3.7, -9.2),
R_Finger01 = A(-0.1, -14.9, 0),
R_Finger02 = A(-0.1, -17.4, 0),

R_Finger1 = A(-11.8, 13.9, 34.4),
R_Finger11 = A(-4.9, 16.9, -0.7),
R_Finger12 = A(-4.9, 16.9, -0.7),

R_Finger2 = A(-2.2, 18.3, 8.5),
R_Finger21 = A(-1.3, 17.6, -0.2),
R_Finger22 = A(-1.3, 17.6, -0.2),

R_Finger3 = A(-0.4, 18.5, -6.5),
R_Finger31 = A(1.4, 17.5, 0.2),
R_Finger32 = A(1.4, 17.6, 0.2),

R_Finger4 = A(9.1, 6.5, -36.1),
R_Finger41 = A(4.1, 17.1, 0.6),
R_Finger42 = A(4.1, 17.1, 0.6),

L_Finger0 = A(-19.4, 3.8, 9.3),
L_Finger01 = A(0, -14.9, 0),
L_Finger02 = A(0, -17.4, 0),

L_Finger1 = A(11.9, 13.8, -34.4),
L_Finger11 = A(5, 16.9, 0.7),
L_Finger12 = A(5, 16.9, 0.7),

L_Finger2 = A(2.4, 18.3, -8.4),
L_Finger21 = A(1.4, 17.5, 0.2),
L_Finger22 = A(1.4, 17.5, 0.2),

L_Finger3 = A(0.5, 18.5, 6.5),
L_Finger31 = A(-1.2, 17.6, -0.2),
L_Finger32 = A(-1.2, 17.6, -0.2),

L_Finger4 = A(-9, 6.5, 36.1),
L_Finger41 = A(-4, 17.2, -0.6),
L_Finger42 = A(-4, 17.2, -0.6),
}

local ATTENTION = {
Spine = A(0, -0.5, 0),
Spine1 = A(0, -1, 0),
Spine2 = A(0, -1.5, 0),

Neck1 = A(0, -3, 0),
Head1 = A(-0.7, -0.1, -3.1),

R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-1.6, -1.9, -3.8),
R_Forearm = A(0, 5.9, 18.1),
R_Hand = A(2.6, -0.6, 0),

L_Clavicle = A(3, -2, 0),
L_UpperArm = A(0.9, -5.1, -5.5),
L_Forearm = A(0, 5.9, -18.1),
L_Hand = A(-4.6, -1.4, 2.9),
}

for name, ang in pairs(OPEN_HANDS) do
ATTENTION[name] = ang
end

local AT_EASE = {
Spine = A(0, -0.5, 0),
Spine1 = A(0, -1, 0),
Spine2 = A(0, -1.5, 0),

Neck1 = A(0, -3, 0),
Head1 = A(-0.7, -0.1, -3.1),

R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-17.05, 27.51, -60.86),
R_Forearm = A(0.57, -20.57, -32.22),
R_Hand = A(23.65, 14.64, -3.96),

L_Clavicle = A(3, -2, 0),
L_UpperArm = A(15.08, 29.47, 39.72),
L_Forearm = A(-0.1, -45.65, 46.61),
L_Hand = A(-9.41, -3.53, 4.32),

R_Finger0 = A(-14.03, 8.36, 6.16),
R_Finger01 = A(-0.58, 78.55, 0.53),
R_Finger02 = A(-1.91, 1.01, 0),

R_Finger1 = A(18, -55, 19),
R_Finger11 = A(-3.2, -41, 3.76),
R_Finger12 = A(-4.48, -18, 2.05),

R_Finger2 = A(5, -55, 5),
R_Finger21 = A(-0.81, -39, 1),
R_Finger22 = A(-1.16, -18, 0.57),

R_Finger3 = A(-6, -62, 2),
R_Finger31 = A(0.83, -40, -1.11),
R_Finger32 = A(1.22, -18, -0.66),

R_Finger4 = A(-19, -69, -17),
R_Finger41 = A(2.35, -48, -3.41),
R_Finger42 = A(3.57, -22, -2.1),

L_Finger0 = A(89.52, -20.09, 27.68),
L_Finger01 = A(-3.52, -10.52, 1.87),
L_Finger02 = A(-1.94, 29.03, 0),

L_Finger1 = A(-7.97, -16, -31.3),
L_Finger11 = A(3.28, -38, -3.86),
L_Finger12 = A(4.61, -40, -2.11),

L_Finger2 = A(-2.75, -14, -6.76),
L_Finger21 = A(0.9, -34, -1.12),
L_Finger22 = A(1.29, -32, -0.63),

L_Finger3 = A(3.58, -17, 3.1),
L_Finger31 = A(-0.74, -34, 0.99),
L_Finger32 = A(-1.09, -30, 0.59),

L_Finger4 = A(13.35, -11, 29.09),
L_Finger41 = A(-2.28, -39, 3.3),
L_Finger42 = A(-3.46, -31, 2.03),
}

local SALUTE_FR = {}

for name, ang in pairs(ATTENTION) do
SALUTE_FR[name] = ang
end

SALUTE_FR.R_Clavicle = A(2, 0, 0)
SALUTE_FR.R_UpperArm = A(67.8, 2.7, 71.1)
SALUTE_FR.R_Forearm = A(0, -128.3, -27.3)
SALUTE_FR.R_Hand = A(2.6, -0.6, -11.3)

local SALUTE_OVERRIDES = {
BERET = {
R_UpperArm = A(67.8, 2.7, 71.1),
R_Forearm = A(0, -128.3, -27.3),
R_Hand = A(2.6, -0.6, -11.3),
},
KEPI = {
R_UpperArm = A(67.8, 2.7, 73.7),
R_Forearm = A(0, -125.7, -25.7),
R_Hand = A(2.6, -0.6, -10.9),
},
HELMET = {
R_UpperArm = A(67.8, 2.7, 75.3),
R_Forearm = A(0, -124, -24.8),
R_Hand = A(2.6, -0.6, -10.7),
},
}

local SALUTE_RU = {}

for name, ang in pairs(ATTENTION) do
SALUTE_RU[name] = ang
end

SALUTE_RU.R_Clavicle = A(-10, 21, 0)
SALUTE_RU.R_UpperArm = A(32.06, -14.69, 35.92)
SALUTE_RU.R_Forearm = A(0, -131.67, 7.71)
SALUTE_RU.R_Hand = A(2.76, -2.44, 14.91)

local SALUTE_RU_OVERRIDES = {
RU_BASE = {
R_UpperArm = A(32.06, -14.69, 35.92),
R_Forearm = A(0, -131.67, 7.71),
R_Hand = A(2.76, -2.44, 14.91),
},
RU_CAP = {
R_UpperArm = A(32.06, -14.69, 34.35),
R_Forearm = A(0, -128.07, 2.75),
R_Hand = A(2.76, -2.44, 14.91),
},
RU_HELMET = {
R_UpperArm = A(32.06, -14.69, 33.85),
R_Forearm = A(0, -126.47, 0.75),
R_Hand = A(2.76, -2.44, 14.91),
},
RU_HEAVY = {
R_UpperArm = A(32.06, -14.69, 33.12),
R_Forearm = A(0, -123.1, -3.18),
R_Hand = A(2.76, -2.44, 14.91),
},
}

local RU_PROFILE_SET = {
RU_BASE = true,
RU_CAP = true,
RU_HELMET = true,
RU_HEAVY = true,
}

local SALUTE_PROFILES = {}

for profileKey, override in pairs(SALUTE_OVERRIDES) do
local merged = {}

for name, ang in pairs(SALUTE_FR) do
merged[name] = override[name] or ang
end

SALUTE_PROFILES[profileKey] = merged
end

for profileKey, override in pairs(SALUTE_RU_OVERRIDES) do
local merged = {}

for name, ang in pairs(SALUTE_RU) do
merged[name] = override[name] or ang
end

SALUTE_PROFILES[profileKey] = merged
end

local AT_EASE_CLEARANCE = {
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(4.5, 15, -35),
R_Forearm = A(0, -7, -2),
R_Hand = A(5, -1, -2),

L_Clavicle = A(3, -2, 0),
L_UpperArm = A(-5, 14, 30),
L_Forearm = A(0, -5, 2),
L_Hand = A(-12, -6, 7),
}

local AT_EASE_SWAY_NAMES = {
"R_Clavicle",
"R_UpperArm",
"R_Forearm",
"R_Hand",
"L_Clavicle",
"L_UpperArm",
"L_Forearm",
"L_Hand",
}

local AT_EASE_ARM_SWAY = {
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-17.05, 27.51, -60.86),
R_Forearm = A(0.57, -20.57, -32.22),
R_Hand = A(23.65, 14.64, -3.96),
L_Clavicle = A(3, -2, 0),
L_UpperArm = A(15.08, 29.47, 39.72),
L_Forearm = A(-0.1, -45.65, 46.61),
L_Hand = A(-9.41, -3.53, 4.32),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-16.94, 27.84, -61.31),
R_Forearm = A(0.57, -20.41, -32.21),
R_Hand = A(23.69, 14.62, -3.95),
L_Clavicle = A(3.23, -2.06, -0.02),
L_UpperArm = A(15.21, 29.64, 39.67),
L_Forearm = A(-0.1, -45.53, 46.61),
L_Hand = A(-9.41, -3.39, 4.35),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-16.57, 28.14, -62.24),
R_Forearm = A(0.58, -20.13, -32.21),
R_Hand = A(23.71, 14.6, -3.95),
L_Clavicle = A(3.54, -2.17, -0.05),
L_UpperArm = A(15.5, 29.61, 39.17),
L_Forearm = A(-0.09, -45.16, 46.62),
L_Hand = A(-9.45, -3.22, 4.39),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-16.25, 28.29, -63.2),
R_Forearm = A(0.58, -19.76, -32.2),
R_Hand = A(23.72, 14.6, -3.94),
L_Clavicle = A(3.43, -2.26, -0.07),
L_UpperArm = A(16.01, 29.62, 38.31),
L_Forearm = A(-0.09, -44.78, 46.62),
L_Hand = A(-9.45, -3.3, 4.41),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-16.21, 28.2, -63.77),
R_Forearm = A(0.58, -19.36, -32.2),
R_Hand = A(23.72, 14.6, -3.95),
L_Clavicle = A(3.41, -2.29, -0.1),
L_UpperArm = A(16.13, 29.58, 37.82),
L_Forearm = A(-0.08, -44.58, 46.63),
L_Hand = A(-9.33, -3.93, 4.34),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-16.63, 27.97, -63.98),
R_Forearm = A(0.58, -18.95, -32.19),
R_Hand = A(23.71, 14.6, -3.95),
L_Clavicle = A(3.66, -2.21, -0.13),
L_UpperArm = A(15.66, 29.6, 37.84),
L_Forearm = A(-0.08, -44.48, 46.63),
L_Hand = A(-9.24, -3.62, 4.09),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-17.34, 28.02, -63.98),
R_Forearm = A(0.58, -18.81, -32.19),
R_Hand = A(23.69, 14.62, -3.96),
L_Clavicle = A(3.42, -2.02, -0.13),
L_UpperArm = A(15.3, 29.9, 37.82),
L_Forearm = A(-0.08, -44.42, 46.63),
L_Hand = A(-9.14, -3.14, 3.82),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-17.51, 28.77, -63.49),
R_Forearm = A(0.58, -19.17, -32.2),
R_Hand = A(23.65, 14.64, -3.97),
L_Clavicle = A(3.03, -1.92, -0.14),
L_UpperArm = A(15.45, 30.1, 38.2),
L_Forearm = A(-0.09, -44.39, 46.62),
L_Hand = A(-9.07, -3.01, 3.67),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-17.42, 29.57, -63.07),
R_Forearm = A(0.57, -19.73, -32.21),
R_Hand = A(23.63, 14.66, -3.97),
L_Clavicle = A(3.39, -1.95, -0.16),
L_UpperArm = A(15.23, 30.02, 38.87),
L_Forearm = A(-0.09, -44.38, 46.62),
L_Hand = A(-9.1, -3.21, 3.68),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-17.08, 29.78, -63.06),
R_Forearm = A(0.57, -20.1, -32.22),
R_Hand = A(23.64, 14.65, -3.96),
L_Clavicle = A(3.73, -1.81, -0.18),
L_UpperArm = A(15.36, 29.77, 39.04),
L_Forearm = A(-0.1, -44.39, 46.61),
L_Hand = A(-9.21, -3.77, 3.8),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-16.52, 29.36, -63.71),
R_Forearm = A(0.56, -20.21, -32.23),
R_Hand = A(23.64, 14.64, -3.96),
L_Clavicle = A(3.9, -1.75, -0.17),
L_UpperArm = A(15.68, 29.45, 38.19),
L_Forearm = A(-0.11, -44.45, 46.6),
L_Hand = A(-9.36, -4.21, 3.9),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-15.57, 28.54, -64.75),
R_Forearm = A(0.56, -20.09, -32.24),
R_Hand = A(23.62, 14.67, -3.97),
L_Clavicle = A(3.99, -2.23, -0.13),
L_UpperArm = A(15.93, 28.97, 36.5),
L_Forearm = A(-0.12, -44.54, 46.6),
L_Hand = A(-9.57, -4.24, 3.98),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-14.56, 27.89, -65.44),
R_Forearm = A(0.56, -19.75, -32.25),
R_Hand = A(23.59, 14.7, -3.97),
L_Clavicle = A(3.51, -2.27, 0.15),
L_UpperArm = A(17.01, 28.43, 35.08),
L_Forearm = A(-0.12, -44.67, 46.6),
L_Hand = A(-9.75, -4.11, 4.05),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-13.92, 27.5, -65.77),
R_Forearm = A(0.56, -19.29, -32.24),
R_Hand = A(23.63, 14.67, -3.97),
L_Clavicle = A(3.02, -2.02, 0.26),
L_UpperArm = A(18.1, 28.15, 34.5),
L_Forearm = A(-0.11, -44.72, 46.6),
L_Hand = A(-9.82, -4.01, 4.09),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-14.05, 27.92, -65.75),
R_Forearm = A(0.56, -19.15, -32.24),
R_Hand = A(23.63, 14.66, -3.97),
L_Clavicle = A(2.86, -1.86, 0.12),
L_UpperArm = A(18.46, 28.4, 35.05),
L_Forearm = A(-0.12, -44.14, 46.6),
L_Hand = A(-9.96, -4.04, 4.12),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-15.24, 29.44, -65.68),
R_Forearm = A(0.54, -19.56, -32.28),
R_Hand = A(23.5, 14.72, -3.99),
L_Clavicle = A(2.9, -1.73, -0.06),
L_UpperArm = A(18.05, 29.14, 36.34),
L_Forearm = A(-0.15, -42.55, 46.57),
L_Hand = A(-10.34, -4.26, 4.13),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-16.91, 30.89, -65.44),
R_Forearm = A(0.53, -20.26, -32.32),
R_Hand = A(23.4, 14.75, -4.02),
L_Clavicle = A(3.06, -1.64, -0.25),
L_UpperArm = A(16.99, 29.83, 37.67),
L_Forearm = A(-0.18, -40.85, 46.53),
L_Hand = A(-10.68, -4.49, 4.1),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-18.18, 30.66, -64.59),
R_Forearm = A(0.52, -20.74, -32.32),
R_Hand = A(23.42, 14.68, -4.02),
L_Clavicle = A(3.25, -1.56, -0.12),
L_UpperArm = A(15.51, 29.24, 38.18),
L_Forearm = A(-0.2, -39.98, 46.51),
L_Hand = A(-10.77, -4.58, 3.95),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-18.7, 29.53, -63.59),
R_Forearm = A(0.52, -20.99, -32.32),
R_Hand = A(23.45, 14.64, -4.01),
L_Clavicle = A(3.38, -1.51, 0.14),
L_UpperArm = A(14.36, 28.18, 38.1),
L_Forearm = A(-0.2, -40.05, 46.51),
L_Hand = A(-10.76, -4.64, 3.97),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-18.83, 29.05, -63.26),
R_Forearm = A(0.53, -21.03, -32.32),
R_Hand = A(23.48, 14.66, -4),
L_Clavicle = A(3.42, -1.5, 0.29),
L_UpperArm = A(14, 27.98, 37.96),
L_Forearm = A(-0.19, -40.42, 46.52),
L_Hand = A(-10.65, -4.68, 4.1),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-18.69, 28.54, -63.02),
R_Forearm = A(0.53, -20.72, -32.31),
R_Hand = A(23.53, 14.66, -3.98),
L_Clavicle = A(3.45, -1.54, 0.37),
L_UpperArm = A(13.9, 28.04, 37.89),
L_Forearm = A(-0.18, -40.96, 46.53),
L_Hand = A(-10.43, -4.65, 4.22),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-18.44, 27.72, -62.46),
R_Forearm = A(0.53, -20.18, -32.31),
R_Hand = A(23.53, 14.65, -3.98),
L_Clavicle = A(3.48, -1.61, 0.38),
L_UpperArm = A(13.67, 27.9, 38.03),
L_Forearm = A(-0.17, -41.48, 46.54),
L_Hand = A(-10.15, -4.64, 4.32),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-18.27, 26.96, -61.58),
R_Forearm = A(0.53, -20.02, -32.31),
R_Hand = A(23.46, 14.65, -4),
L_Clavicle = A(3.5, -1.66, 0.35),
L_UpperArm = A(13.33, 27.47, 38.45),
L_Forearm = A(-0.18, -41.85, 46.53),
L_Hand = A(-9.88, -4.67, 4.41),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-18.2, 26.62, -60.72),
R_Forearm = A(0.52, -20.4, -32.32),
R_Hand = A(23.34, 14.65, -4.04),
L_Clavicle = A(3.52, -1.64, 0.29),
L_UpperArm = A(13.08, 26.99, 38.99),
L_Forearm = A(-0.19, -42.2, 46.53),
L_Hand = A(-9.68, -4.67, 4.45),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-18.14, 26.4, -60.12),
R_Forearm = A(0.52, -20.8, -32.32),
R_Hand = A(23.23, 14.66, -4.07),
L_Clavicle = A(3.53, -1.65, 0.22),
L_UpperArm = A(12.94, 26.78, 39.42),
L_Forearm = A(-0.19, -42.64, 46.53),
L_Hand = A(-9.65, -4.57, 4.4),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-17.94, 26.5, -59.97),
R_Forearm = A(0.54, -20.94, -32.3),
R_Hand = A(23.26, 14.63, -4.06),
L_Clavicle = A(3.5, -1.81, 0.13),
L_UpperArm = A(13.16, 27.27, 39.71),
L_Forearm = A(-0.17, -43.51, 46.55),
L_Hand = A(-9.65, -4.28, 4.25),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-17.57, 27.25, -60.29),
R_Forearm = A(0.55, -20.93, -32.27),
R_Hand = A(23.39, 14.71, -4.03),
L_Clavicle = A(3.33, -1.94, 0.06),
L_UpperArm = A(14.06, 28.4, 39.98),
L_Forearm = A(-0.14, -44.49, 46.58),
L_Hand = A(-9.61, -3.97, 4.25),
},
{
R_Clavicle = A(-3, -2, 0),
R_UpperArm = A(-17.21, 27.48, -60.67),
R_Forearm = A(0.56, -20.82, -32.23),
R_Hand = A(23.56, 14.69, -3.99),
L_Clavicle = A(3.11, -1.99, 0.01),
L_UpperArm = A(14.78, 29.12, 39.84),
L_Forearm = A(-0.11, -45.31, 46.6),
L_Hand = A(-9.5, -3.68, 4.31),
},
}

local PELVIS_IDLE_YAW_RAD = math.rad(4.52)

local LEG_BONE_KEYS = {
"L_Thigh",
"L_Calf",
"L_Foot",
"R_Thigh",
"R_Calf",
"R_Foot",
}

local ATTENTION_LEGS = {
FR = {
L_Thigh = {pos = V(0.53, 4.22, 39.04), ang = A(86.917, -120.188, 139.853)},
L_Calf = {pos = V(0.047, 3.39, 21.217), ang = A(83.566, -148.601, 111.522)},
L_Foot = {pos = V(-1.533, 2.426, 4.796), ang = A(31.64, 20, -89.184)},
R_Thigh = {pos = V(0.53, -5, 39.002), ang = A(85.372, 108.123, 28.046)},
R_Calf = {pos = V(0.082, -3.631, 21.212), ang = A(82.597, 136.667, 56.446)},
R_Foot = {pos = V(-1.467, -2.17, 4.824), ang = A(31.551, -20, -91.089)},
},
RU = {
L_Thigh = {pos = V(0.53, 4.22, 39.111), ang = A(86.698, -118.128, 141.918)},
L_Calf = {pos = V(0.045, 3.313, 21.292), ang = A(84.486, -176.91, 88.37)},
L_Foot = {pos = V(-1.537, 2.278, 4.875), ang = A(35.691, 20, -88.381)},
R_Thigh = {pos = V(0.53, -5, 38.968), ang = A(85.101, 107.015, 26.931)},
R_Calf = {pos = V(0.084, -3.542, 21.185), ang = A(84.225, 159.032, 73.655)},
R_Foot = {pos = V(-1.463, -2, 4.805), ang = A(35.72, -20, -91.146)},
},
FR_FEMALE_LOD1 = {
L_Thigh = {pos = V(0.53, 4.22, 38.935), ang = A(87.308, -124.779, 135.253)},
L_Calf = {pos = V(0.052, 3.531, 21.106), ang = A(84.333, 165.239, 65.517)},
L_Foot = {pos = V(-1.525, 2.697, 4.678), ang = A(31.659, 20, -89.284)},
R_Thigh = {pos = V(0.53, -5, 38.886), ang = A(85.811, 110.308, 30.241)},
R_Calf = {pos = V(0.077, -3.777, 21.086), ang = A(84.584, 177.173, 96.801)},
R_Foot = {pos = V(-1.475, -2.45, 4.687), ang = A(31.66, -20, -90.111)},
},
}


local function angleToQuat(pDeg, yDeg, rDeg)
local hp = math.rad(pDeg) * 0.5
local hy = math.rad(yDeg) * 0.5
local hr = math.rad(rDeg) * 0.5
local cp, sp = math.cos(hp), math.sin(hp)
local cy, sy = math.cos(hy), math.sin(hy)
local cr, sr = math.cos(hr), math.sin(hr)

local qx = cy * cp * sr - sy * sp * cr
local qy = cy * sp * cr + sy * cp * sr
local qz = sy * cp * cr - cy * sp * sr
local qw = cy * cp * cr + sy * sp * sr

return qx, qy, qz, qw
end

local LEG_PRECOMPUTED = {}

for profileKey, profile in pairs(ATTENTION_LEGS) do
local compiled = {}

for i = 1, #LEG_BONE_KEYS do
local boneKey = LEG_BONE_KEYS[i]
local spec = profile[boneKey]
local pos = spec.pos
local ang = spec.ang
local qx, qy, qz, qw = angleToQuat(ang.p, ang.y, ang.r)

compiled[boneKey] = {
px = pos.x,
py = pos.y,
pz = pos.z,
qx = qx,
qy = qy,
qz = qz,
qw = qw,
}
end

LEG_PRECOMPUTED[profileKey] = compiled
end

local SCRATCH_MAT = Matrix()
SCRATCH_MAT:SetField(4, 1, 0)
SCRATCH_MAT:SetField(4, 2, 0)
SCRATCH_MAT:SetField(4, 3, 0)
SCRATCH_MAT:SetField(4, 4, 1)

local function quatMul(ax, ay, az, aw, bx, by, bz, bw)
return aw * bx + ax * bw + ay * bz - az * by,
aw * by - ax * bz + ay * bw + az * bx,
aw * bz + ax * by - ay * bx + az * bw,
aw * bw - ax * bx - ay * by - az * bz
end

local function composeYawQuat(sinH, cosH, qx, qy, qz, qw)
return cosH * qx - sinH * qy,
cosH * qy + sinH * qx,
cosH * qz + sinH * qw,
cosH * qw - sinH * qz
end

local function quatRotateVec(qx, qy, qz, qw, vx, vy, vz)
local tx = 2 * (qy * vz - qz * vy)
local ty = 2 * (qz * vx - qx * vz)
local tz = 2 * (qx * vy - qy * vx)

return vx + qw * tx + (qy * tz - qz * ty),
vy + qw * ty + (qz * tx - qx * tz),
vz + qw * tz + (qx * ty - qy * tx)
end

local function matToQuat(mat)
local m11, m12, m13 = mat:GetField(1, 1), mat:GetField(1, 2), mat:GetField(1, 3)
local m21, m22, m23 = mat:GetField(2, 1), mat:GetField(2, 2), mat:GetField(2, 3)
local m31, m32, m33 = mat:GetField(3, 1), mat:GetField(3, 2), mat:GetField(3, 3)
local trace = m11 + m22 + m33
local qx, qy, qz, qw

if trace > 0 then
local s = math.sqrt(trace + 1) * 2
qw = 0.25 * s
qx = (m32 - m23) / s
qy = (m13 - m31) / s
qz = (m21 - m12) / s
elseif m11 > m22 and m11 > m33 then
local s = math.sqrt(1 + m11 - m22 - m33) * 2
qw = (m32 - m23) / s
qx = 0.25 * s
qy = (m12 + m21) / s
qz = (m13 + m31) / s
elseif m22 > m33 then
local s = math.sqrt(1 + m22 - m11 - m33) * 2
qw = (m13 - m31) / s
qx = (m12 + m21) / s
qy = 0.25 * s
qz = (m23 + m32) / s
else
local s = math.sqrt(1 + m33 - m11 - m22) * 2
qw = (m21 - m12) / s
qx = (m13 + m31) / s
qy = (m23 + m32) / s
qz = 0.25 * s
end

local len = math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw)

if len > 0 then
local inv = 1 / len
qx, qy, qz, qw = qx * inv, qy * inv, qz * inv, qw * inv
end

return qx, qy, qz, qw
end

local function nlerpQuat(ax, ay, az, aw, bx, by, bz, bw, t)
if ax * bx + ay * by + az * bz + aw * bw < 0 then
bx, by, bz, bw = -bx, -by, -bz, -bw
end

local qx = ax + (bx - ax) * t
local qy = ay + (by - ay) * t
local qz = az + (bz - az) * t
local qw = aw + (bw - aw) * t
local len = math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw)

if len > 0 then
local inv = 1 / len
qx, qy, qz, qw = qx * inv, qy * inv, qz * inv, qw * inv
end

return qx, qy, qz, qw
end

local function writeQuatPosToScratch(qx, qy, qz, qw, px, py, pz)
local xx, yy, zz = qx * qx, qy * qy, qz * qz
local xy, xz, yz = qx * qy, qx * qz, qy * qz
local wx, wy, wz = qw * qx, qw * qy, qw * qz

SCRATCH_MAT:SetField(1, 1, 1 - 2 * (yy + zz))
SCRATCH_MAT:SetField(1, 2, 2 * (xy - wz))
SCRATCH_MAT:SetField(1, 3, 2 * (xz + wy))
SCRATCH_MAT:SetField(1, 4, px)

SCRATCH_MAT:SetField(2, 1, 2 * (xy + wz))
SCRATCH_MAT:SetField(2, 2, 1 - 2 * (xx + zz))
SCRATCH_MAT:SetField(2, 3, 2 * (yz - wx))
SCRATCH_MAT:SetField(2, 4, py)

SCRATCH_MAT:SetField(3, 1, 2 * (xz - wy))
SCRATCH_MAT:SetField(3, 2, 2 * (yz + wx))
SCRATCH_MAT:SetField(3, 3, 1 - 2 * (xx + yy))
SCRATCH_MAT:SetField(3, 4, pz)
end

local function extractRelativeTransform(parentMat, childMat)
local px = parentMat:GetField(1, 4)
local py = parentMat:GetField(2, 4)
local pz = parentMat:GetField(3, 4)
local pqx, pqy, pqz, pqw = matToQuat(parentMat)

local cx = childMat:GetField(1, 4)
local cy = childMat:GetField(2, 4)
local cz = childMat:GetField(3, 4)
local cqx, cqy, cqz, cqw = matToQuat(childMat)

local rpx, rpy, rpz = quatRotateVec(-pqx, -pqy, -pqz, pqw, cx - px, cy - py, cz - pz)
local rqx, rqy, rqz, rqw = quatMul(-pqx, -pqy, -pqz, pqw, cqx, cqy, cqz, cqw)

return rpx, rpy, rpz, rqx, rqy, rqz, rqw
end

local function applyLegBone(ply, boneID, oldMat, spec, ex, ey, ez, cosY, sinY, cosH, sinH, weight)
local wx = ex + cosY * spec.px - sinY * spec.py
local wy = ey + sinY * spec.px + cosY * spec.py
local wz = ez + spec.pz
local wqx, wqy, wqz, wqw = composeYawQuat(sinH, cosH, spec.qx, spec.qy, spec.qz, spec.qw)

if weight >= 0.999 then
writeQuatPosToScratch(wqx, wqy, wqz, wqw, wx, wy, wz)
ply:SetBoneMatrix(boneID, SCRATCH_MAT)

return wx, wy, wz, wqx, wqy, wqz, wqw
end

local ox = oldMat:GetField(1, 4)
local oy = oldMat:GetField(2, 4)
local oz = oldMat:GetField(3, 4)
local oqx, oqy, oqz, oqw = matToQuat(oldMat)

local nx = ox + (wx - ox) * weight
local ny = oy + (wy - oy) * weight
local nz = oz + (wz - oz) * weight
local nqx, nqy, nqz, nqw = nlerpQuat(oqx, oqy, oqz, oqw, wqx, wqy, wqz, wqw, weight)

writeQuatPosToScratch(nqx, nqy, nqz, nqw, nx, ny, nz)
ply:SetBoneMatrix(boneID, SCRATCH_MAT)

return nx, ny, nz, nqx, nqy, nqz, nqw
end

local function applyPropagatedToe(ply, toeID, fpx, fpy, fpz, fqx, fqy, fqz, fqw, rpx, rpy, rpz, rqx, rqy, rqz, rqw)
local ox, oy, oz = quatRotateVec(fqx, fqy, fqz, fqw, rpx, rpy, rpz)
local tqx, tqy, tqz, tqw = quatMul(fqx, fqy, fqz, fqw, rqx, rqy, rqz, rqw)

writeQuatPosToScratch(tqx, tqy, tqz, tqw, fpx + ox, fpy + oy, fpz + oz)
ply:SetBoneMatrix(toeID, SCRATCH_MAT)
end

local function applyAttentionLegs(ply, legBones, profileKey, weight)
local pelvisMat = ply:GetBoneMatrix(legBones.pelvis)

if not pelvisMat then return end

local fx = pelvisMat:GetField(1, 3)
local fy = pelvisMat:GetField(2, 3)

if fx * fx + fy * fy < 0.25 then return end

local mLT = ply:GetBoneMatrix(legBones.lThigh)
local mLC = ply:GetBoneMatrix(legBones.lCalf)
local mLF = ply:GetBoneMatrix(legBones.lFoot)
local mRT = ply:GetBoneMatrix(legBones.rThigh)
local mRC = ply:GetBoneMatrix(legBones.rCalf)
local mRF = ply:GetBoneMatrix(legBones.rFoot)

if not (mLT and mLC and mLF and mRT and mRC and mRF) then return end


local hasLToe = false
local ltRpx, ltRpy, ltRpz, ltRqx, ltRqy, ltRqz, ltRqw

if legBones.lToe >= 0 then
local oldLToe = ply:GetBoneMatrix(legBones.lToe)

if oldLToe then
hasLToe = true
ltRpx, ltRpy, ltRpz, ltRqx, ltRqy, ltRqz, ltRqw = extractRelativeTransform(mLF, oldLToe)
end
end

local hasRToe = false
local rtRpx, rtRpy, rtRpz, rtRqx, rtRqy, rtRqz, rtRqw

if legBones.rToe >= 0 then
local oldRToe = ply:GetBoneMatrix(legBones.rToe)

if oldRToe then
hasRToe = true
rtRpx, rtRpy, rtRpz, rtRqx, rtRqy, rtRqz, rtRqw = extractRelativeTransform(mRF, oldRToe)
end
end

local profile = LEG_PRECOMPUTED[profileKey] or LEG_PRECOMPUTED.FR
local bodyYawRad = math.atan2(fy, fx) - PELVIS_IDLE_YAW_RAD
local cosY, sinY = math.cos(bodyYawRad), math.sin(bodyYawRad)
local cosH, sinH = math.cos(bodyYawRad * 0.5), math.sin(bodyYawRad * 0.5)
local entPos = ply:GetPos()
local ex, ey, ez = entPos.x, entPos.y, entPos.z

applyLegBone(ply, legBones.lThigh, mLT, profile.L_Thigh, ex, ey, ez, cosY, sinY, cosH, sinH, weight)
applyLegBone(ply, legBones.lCalf, mLC, profile.L_Calf, ex, ey, ez, cosY, sinY, cosH, sinH, weight)

local lfx, lfy, lfz, lfqx, lfqy, lfqz, lfqw = applyLegBone(
ply, legBones.lFoot, mLF, profile.L_Foot, ex, ey, ez, cosY, sinY, cosH, sinH, weight
)

applyLegBone(ply, legBones.rThigh, mRT, profile.R_Thigh, ex, ey, ez, cosY, sinY, cosH, sinH, weight)
applyLegBone(ply, legBones.rCalf, mRC, profile.R_Calf, ex, ey, ez, cosY, sinY, cosH, sinH, weight)

local rfx, rfy, rfz, rfqx, rfqy, rfqz, rfqw = applyLegBone(
ply, legBones.rFoot, mRF, profile.R_Foot, ex, ey, ez, cosY, sinY, cosH, sinH, weight
)

if hasLToe then
applyPropagatedToe(
ply, legBones.lToe, lfx, lfy, lfz, lfqx, lfqy, lfqz, lfqw,
ltRpx, ltRpy, ltRpz, ltRqx, ltRqy, ltRqz, ltRqw
)
end

if hasRToe then
applyPropagatedToe(
ply, legBones.rToe, rfx, rfy, rfz, rfqx, rfqy, rfqz, rfqw,
rtRpx, rtRpy, rtRpz, rtRqx, rtRqy, rtRqz, rtRqw
)
end
end

Gestures.Poses = {
ATTENTION = ATTENTION,
ATTENTION_LEGS = ATTENTION_LEGS,
AT_EASE = AT_EASE,
SALUTE_FR = SALUTE_FR,
SALUTE_OVERRIDES = SALUTE_OVERRIDES,
SALUTE_RU = SALUTE_RU,
SALUTE_RU_OVERRIDES = SALUTE_RU_OVERRIDES,
AT_EASE_CLEARANCE = AT_EASE_CLEARANCE,
}

Gestures._posesData = {
bodyBoneNames = BODY_BONE_NAMES,
fingerBoneNames = FINGER_BONE_NAMES,
allBoneNames = ALL_BONE_NAMES,
attention = ATTENTION,
atEase = AT_EASE,
salute = SALUTE_FR,
saluteRU = SALUTE_RU,
saluteProfiles = SALUTE_PROFILES,
ruProfileSet = RU_PROFILE_SET,
atEaseClearance = AT_EASE_CLEARANCE,
atEaseArmSway = AT_EASE_ARM_SWAY,
atEaseSwayNames = AT_EASE_SWAY_NAMES,
applyAttentionLegs = applyAttentionLegs,
neutral = {},
}

