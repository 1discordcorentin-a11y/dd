-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_ue.lua
-- ───────────────────────────────────────────────────────────────
-- Types d'Unreal utilisés tels quels par le code d'origine : Vector,
-- Rotator, Quat, Color. Distances en cm, repère d'Unreal (X avant, Y droite,
-- Z haut), angles en degrés. La conversion vers GMod ne se fait qu'à la
-- frontière (VersSource / DepuisSource).
-- Formules : celles du moteur (FRotationMatrix, FRotator::Quaternion,
-- FQuat::Rotator) ; RotateArroundAxis recopie l'extension d'origine.
-- ───────────────────────────────────────────────────────────────

ARK_NTC = ARK_NTC or {}
local C = ARK_NTC.Config
local UE = {}
ARK_NTC.UE = UE

local sin, cos, sqrt, abs, rad, deg = math.sin, math.cos, math.sqrt, math.abs, math.rad, math.deg
local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end
local function asin(x) return math.asin(math.max(-1, math.min(1, x))) end

local function Nombre(x)
    return string.format("%.3f", x or 0)
end

-- Vector ----------------------------------------------------------------------

local VM = {}
VM.__index = VM
VM.__nomType = "Vector"
UE.VM = VM

local function Vec(x, y, z)
    -- Vector(n) : les trois composantes valent n (comme le moteur)
    if x ~= nil and y == nil and z == nil then y, z = x, x end
    return setmetatable({X = x or 0, Y = y or 0, Z = z or 0}, VM)
end
UE.Vector = Vec

local function EstVec(v) return getmetatable(v) == VM end
UE.EstVector = EstVec

VM.__add = function(a, b)
    if type(a) == "number" then return Vec(a + b.X, a + b.Y, a + b.Z) end
    if type(b) == "number" then return Vec(a.X + b, a.Y + b, a.Z + b) end
    return Vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
VM.__sub = function(a, b)
    if type(a) == "number" then return Vec(a - b.X, a - b.Y, a - b.Z) end
    if type(b) == "number" then return Vec(a.X - b, a.Y - b, a.Z - b) end
    return Vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
VM.__mul = function(a, b)
    if type(a) == "number" then return Vec(b.X * a, b.Y * a, b.Z * a) end
    if type(b) == "number" then return Vec(a.X * b, a.Y * b, a.Z * b) end
    return Vec(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
VM.__div = function(a, b)
    if type(b) == "number" then return Vec(a.X / b, a.Y / b, a.Z / b) end
    if type(a) == "number" then return Vec(a / b.X, a / b.Y, a / b.Z) end
    return Vec(a.X / b.X, a.Y / b.Y, a.Z / b.Z)
end
VM.__unm = function(a) return Vec(-a.X, -a.Y, -a.Z) end
VM.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
VM.__tostring = function(v) return "Vector(X = " .. Nombre(v.X) .. ", Y = " .. Nombre(v.Y) .. ", Z = " .. Nombre(v.Z) .. ")" end

function VM:Size() return sqrt(self.X * self.X + self.Y * self.Y + self.Z * self.Z) end
function VM:SizeSquared() return self.X * self.X + self.Y * self.Y + self.Z * self.Z end
function VM:Size2D() return sqrt(self.X * self.X + self.Y * self.Y) end
function VM:Distance(o) return (self - o):Size() end
function VM:DistanceSquared(o) return (self - o):SizeSquared() end
function VM:Dot(o) return self.X * o.X + self.Y * o.Y + self.Z * o.Z end
function VM:Cross(o)
    return Vec(self.Y * o.Z - self.Z * o.Y, self.Z * o.X - self.X * o.Z, self.X * o.Y - self.Y * o.X)
end
function VM:IsZero() return self.X == 0 and self.Y == 0 and self.Z == 0 end
function VM:IsNearlyZero(tol)
    tol = tol or 1e-4
    return abs(self.X) <= tol and abs(self.Y) <= tol and abs(self.Z) <= tol
end
function VM:Equals(o, tol)
    tol = tol or 1e-4
    return abs(self.X - o.X) <= tol and abs(self.Y - o.Y) <= tol and abs(self.Z - o.Z) <= tol
end
function VM:GetSafeNormal(tol)
    local s = self:SizeSquared()
    if s < (tol or 1e-8) then return Vec(0, 0, 0) end
    local l = sqrt(s)
    return Vec(self.X / l, self.Y / l, self.Z / l)
end
VM.GetNormal = VM.GetSafeNormal
function VM:GetUnsafeNormal()
    local l = self:Size()
    return Vec(self.X / l, self.Y / l, self.Z / l)
end
-- normalise sur place (FVector::Normalize) : false si trop petit
function VM:Normalize(tol)
    local s = self:SizeSquared()
    if s <= (tol or 1e-8) then return false end
    local l = sqrt(s)
    self.X, self.Y, self.Z = self.X / l, self.Y / l, self.Z / l
    return true
end
function VM:GetAbs() return Vec(abs(self.X), abs(self.Y), abs(self.Z)) end
function VM:GetMax() return math.max(self.X, self.Y, self.Z) end
function VM:GetMin() return math.min(self.X, self.Y, self.Z) end
function VM:Clone() return Vec(self.X, self.Y, self.Z) end
function VM:Set(x, y, z) self.X, self.Y, self.Z = x, y, z end
-- FVector::ToOrientationRotator (roulis nul)
function VM:ToOrientationRotator()
    return UE.Rotator(deg(atan2(self.Z, sqrt(self.X * self.X + self.Y * self.Y))), deg(atan2(self.Y, self.X)), 0)
end
VM.Rotation = VM.ToOrientationRotator
function VM:ToOrientationQuat() return self:ToOrientationRotator():Quaternion() end
function VM:GetLookAt(p) return (p - self):ToOrientationRotator() end
-- FVector::RotateAngleAxis (degrés, axe normalisé)
function VM:RotateAngleAxis(angle, axe)
    local s, c = sin(rad(angle)), cos(rad(angle))
    local x, y, z = axe.X, axe.Y, axe.Z
    local xx, yy, zz, xy, yz, zx = x * x, y * y, z * z, x * y, y * z, z * x
    local xs, ys, zs, omc = x * s, y * s, z * s, 1 - c
    return Vec(
        (omc * xx + c) * self.X + (omc * xy - zs) * self.Y + (omc * zx + ys) * self.Z,
        (omc * xy + zs) * self.X + (omc * yy + c) * self.Y + (omc * yz - xs) * self.Z,
        (omc * zx - ys) * self.X + (omc * yz + xs) * self.Y + (omc * zz + c) * self.Z)
end

-- Rotator ---------------------------------------------------------------------

local RM = {}
RM.__index = RM
RM.__nomType = "Rotator"
UE.RM = RM

local function Rot(p, y, r)
    if p ~= nil and y == nil and r == nil then y, r = p, p end
    return setmetatable({Pitch = p or 0, Yaw = y or 0, Roll = r or 0}, RM)
end
UE.Rotator = Rot

local function EstRot(r) return getmetatable(r) == RM end
UE.EstRotator = EstRot

RM.__add = function(a, b) return Rot(a.Pitch + b.Pitch, a.Yaw + b.Yaw, a.Roll + b.Roll) end
RM.__sub = function(a, b) return Rot(a.Pitch - b.Pitch, a.Yaw - b.Yaw, a.Roll - b.Roll) end
RM.__mul = function(a, b)
    if type(a) == "number" then a, b = b, a end
    return Rot(a.Pitch * b, a.Yaw * b, a.Roll * b)
end
RM.__unm = function(a) return Rot(-a.Pitch, -a.Yaw, -a.Roll) end
RM.__eq = function(a, b) return a.Pitch == b.Pitch and a.Yaw == b.Yaw and a.Roll == b.Roll end
RM.__tostring = function(r) return "Rotator(Pitch = " .. Nombre(r.Pitch) .. ", Yaw = " .. Nombre(r.Yaw) .. ", Roll = " .. Nombre(r.Roll) .. ")" end

-- axes de FRotationMatrix
local function Axes(r)
    local p, y, ro = rad(r.Pitch), rad(r.Yaw), rad(r.Roll)
    local SP, CP, SY, CY, SR, CR = sin(p), cos(p), sin(y), cos(y), sin(ro), cos(ro)
    return Vec(CP * CY, CP * SY, SP),
        Vec(SR * SP * CY - CR * SY, SR * SP * SY + CR * CY, -SR * CP),
        Vec(-(CR * SP * CY + SR * SY), CY * SR - CR * SP * SY, CR * CP)
end
UE.Axes = Axes

function RM:GetForwardVector() local f = Axes(self) return f end
function RM:GetRightVector() local _, r = Axes(self) return r end
function RM:GetUpVector() local _, _, u = Axes(self) return u end
function RM:RotateVector(v)
    local f, r, u = Axes(self)
    return f * v.X + r * v.Y + u * v.Z
end
function RM:UnrotateVector(v)
    local f, r, u = Axes(self)
    return Vec(v:Dot(f), v:Dot(r), v:Dot(u))
end
-- extension d'origine (nebulib) : direction locale (X avant, Y droite, Z haut)
function RM:MultiplyDirection(d)
    return (self:GetForwardVector() * d.X) + (self:GetRightVector() * d.Y) + (self:GetUpVector() * d.Z)
end

local function NormaliseAxe(a)
    a = a % 360
    if a > 180 then a = a - 360 end
    return a
end
UE.NormaliseAxe = NormaliseAxe

function RM:Normalize()
    self.Pitch, self.Yaw, self.Roll = NormaliseAxe(self.Pitch), NormaliseAxe(self.Yaw), NormaliseAxe(self.Roll)
end
function RM:GetNormalized()
    return Rot(NormaliseAxe(self.Pitch), NormaliseAxe(self.Yaw), NormaliseAxe(self.Roll))
end
function RM:Equals(o, tol)
    tol = tol or 1e-4
    return abs(NormaliseAxe(self.Pitch - o.Pitch)) <= tol and abs(NormaliseAxe(self.Yaw - o.Yaw)) <= tol
        and abs(NormaliseAxe(self.Roll - o.Roll)) <= tol
end
function RM:IsNearlyZero(tol)
    tol = tol or 1e-4
    return abs(NormaliseAxe(self.Pitch)) <= tol and abs(NormaliseAxe(self.Yaw)) <= tol and abs(NormaliseAxe(self.Roll)) <= tol
end
function RM:Clone() return Rot(self.Pitch, self.Yaw, self.Roll) end

-- FRotator::Quaternion
function RM:Quaternion()
    local d2, fmod = math.pi / 360, math.fmod
    local SP, CP = sin(fmod(self.Pitch, 360) * d2), cos(fmod(self.Pitch, 360) * d2)
    local SY, CY = sin(fmod(self.Yaw, 360) * d2), cos(fmod(self.Yaw, 360) * d2)
    local SR, CR = sin(fmod(self.Roll, 360) * d2), cos(fmod(self.Roll, 360) * d2)
    return UE.Quat(CR * SP * SY - SR * CP * CY, -CR * SP * CY - SR * CP * SY, CR * CP * SY - SR * SP * CY, CR * CP * CY + SR * SP * SY)
end

function RM:Inverse()
    return self:Quaternion():Inverse():Rotator()
end

-- extension d'origine (nebulib/rotator.lua), recopiée à l'identique : le
-- quaternion d'axe est construit avec l'angle/2 (et non son sinus) puis normalisé
function RM:RotateArroundAxis(vec, ang)
    local degreeToRad = ang * (math.pi / 180)
    local factor = degreeToRad / 2
    local w = cos(degreeToRad / 2)
    local rotateArroundAxis = UE.Quat(vec.X * factor, vec.Y * factor, vec.Z * factor, w)
    rotateArroundAxis:Normalize()
    local r = (self:Quaternion() * rotateArroundAxis):Rotator()
    self.Pitch = r.Pitch
    self.Yaw = r.Yaw
    self.Roll = r.Roll
end

-- Quat --------------------------------------------------------------------------

local QM = {}
QM.__index = QM
QM.__nomType = "Quat"
UE.QM = QM

function UE.Quat(x, y, z, w)
    return setmetatable({X = x or 0, Y = y or 0, Z = z or 0, W = w or 1}, QM)
end

-- produit de Hamilton (FQuat operator*)
QM.__mul = function(a, b)
    return UE.Quat(
        a.W * b.X + a.X * b.W + a.Y * b.Z - a.Z * b.Y,
        a.W * b.Y - a.X * b.Z + a.Y * b.W + a.Z * b.X,
        a.W * b.Z + a.X * b.Y - a.Y * b.X + a.Z * b.W,
        a.W * b.W - a.X * b.X - a.Y * b.Y - a.Z * b.Z)
end
QM.__tostring = function(q) return string.format("Quat(%.4f, %.4f, %.4f, %.4f)", q.X, q.Y, q.Z, q.W) end

function QM:Normalize()
    local n = sqrt(self.X * self.X + self.Y * self.Y + self.Z * self.Z + self.W * self.W)
    if n > 1e-8 then
        self.X, self.Y, self.Z, self.W = self.X / n, self.Y / n, self.Z / n, self.W / n
    else
        self.X, self.Y, self.Z, self.W = 0, 0, 0, 1
    end
end
function QM:Inverse() return UE.Quat(-self.X, -self.Y, -self.Z, self.W) end
function QM:RotateVector(v)
    local q = Vec(self.X, self.Y, self.Z)
    local t = q:Cross(v) * 2
    return v + t * self.W + q:Cross(t)
end
-- FQuat::Rotator
function QM:Rotator()
    local X, Y, Z, W = self.X, self.Y, self.Z, self.W
    local test = Z * X - W * Y
    local yawY = 2 * (W * Z + X * Y)
    local yawX = 1 - 2 * (Y * Y + Z * Z)
    local SEUIL = 0.4999995
    if test < -SEUIL then
        local yaw = deg(atan2(yawY, yawX))
        return Rot(-90, yaw, NormaliseAxe(-yaw - 2 * deg(atan2(X, W))))
    elseif test > SEUIL then
        local yaw = deg(atan2(yawY, yawX))
        return Rot(90, yaw, NormaliseAxe(yaw - 2 * deg(atan2(X, W))))
    end
    return Rot(deg(asin(2 * test)), deg(atan2(yawY, yawX)), deg(atan2(-2 * (W * X + Y * Z), 1 - 2 * (X * X + Y * Y))))
end

-- Color (composantes 0-1 comme le moteur) ------------------------------------

local CM = {}
CM.__index = CM
CM.__nomType = "Color"
UE.CM = CM
function UE.Color(r, g, b, a)
    return setmetatable({R = r or 0, G = g or 0, B = b or 0, A = a or 1}, CM)
end
CM.__tostring = function(c) return string.format("Color(%.3f, %.3f, %.3f, %.3f)", c.R, c.G, c.B, c.A) end
CM.__mul = function(a, b)
    if type(a) == "number" then a, b = b, a end
    return UE.Color(a.R * b, a.G * b, a.B * b, a.A)
end

-- constantes (Color.WHITE…, Vector.Zero, Rotator.Zero) : posées sur des tables
-- d'appel pour que le code d'origine écrive Color(…) et Color.WHITE
local function Appelable(fn, champs)
    return setmetatable(champs, {__call = function(_, ...) return fn(...) end})
end
UE.VectorGlobal = Appelable(Vec, {Zero = Vec(0, 0, 0)})
UE.RotatorGlobal = Appelable(Rot, {Zero = Rot(0, 0, 0)})
UE.QuatGlobal = Appelable(UE.Quat, {})
UE.ColorGlobal = Appelable(UE.Color, {
    WHITE = UE.Color(1, 1, 1, 1), BLACK = UE.Color(0, 0, 0, 1), RED = UE.Color(1, 0, 0, 1), GREEN = UE.Color(0, 1, 0, 1),
    BLUE = UE.Color(0, 0, 1, 1), YELLOW = UE.Color(1, 1, 0, 1), TRANSPARENT = UE.Color(0, 0, 0, 0),
    CYAN = UE.Color(0, 1, 1, 1), MAGENTA = UE.Color(1, 0, 1, 1), ORANGE = UE.Color(1, 0.5, 0, 1),
})

-- Interpolations -------------------------------------------------------------

-- FMath::InterpEaseInOut (Exp = 0 : linéaire)
function UE.Doux(a, exp)
    a = math.max(0, math.min(1, a))
    if not exp or exp <= 0 then return a end
    if a < 0.5 then return 0.5 * (2 * a) ^ exp end
    return 1 - 0.5 * (2 * (1 - a)) ^ exp
end

function UE.LerpVec(a, b, t) return Vec(a.X + (b.X - a.X) * t, a.Y + (b.Y - a.Y) * t, a.Z + (b.Z - a.Z) * t) end
function UE.LerpRot(a, b, t)
    return Rot(a.Pitch + NormaliseAxe(b.Pitch - a.Pitch) * t, a.Yaw + NormaliseAxe(b.Yaw - a.Yaw) * t,
        a.Roll + NormaliseAxe(b.Roll - a.Roll) * t)
end

-- composition d'un repère parent et d'une rotation relative (enfant attaché)
function UE.Composer(parent, relatif)
    return (parent:Quaternion() * relatif:Quaternion()):Rotator()
end

-- Frontière GMod ---------------------------------------------------------------
-- (x, y, z) d'Unreal en cm -> (x, -y, z) × ECHELLE en unités Source ; rotateur
-- (P, Y, R) -> Angle(-P, -Y, R) (miroir sur Y, voir ark_auto_attaques)

function UE.VersSource(v)
    local E = C.ECHELLE
    return Vector(v.X * E, -v.Y * E, v.Z * E)
end
function UE.DepuisSource(v)
    local E = C.ECHELLE
    return Vec(v.x / E, -v.y / E, v.z / E)
end
-- direction (sans échelle)
function UE.DirVersSource(v) return Vector(v.X, -v.Y, v.Z) end
function UE.DirDepuisSource(v) return Vec(v.x, -v.y, v.z) end
function UE.AngleVersSource(r) return Angle(-r.Pitch, -r.Yaw, r.Roll) end
function UE.RotDepuisSource(a) return Rot(-a.p, -a.y, a.r) end
-- longueur (cm <-> u)
function UE.U(cm) return cm * C.ECHELLE end
function UE.Cm(u) return u / C.ECHELLE end

