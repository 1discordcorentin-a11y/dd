-- oink.industries
-- lua source: @militaryrp/gamemode/modules/weapons/sh_sniper_headshot.lua


local HS = ParadoxMRP.SniperHeadshot or {}
ParadoxMRP.SniperHeadshot = HS

HS.HeadBone = "ValveBiped.Bip01_Head1"

HS.Config = {

IncludeDMR = false,

AutoDetect = true,

LethalMargin = 1000,


DecalCount = 5,
DecalReach = 220,
DecalSpread = 0.16,
ChunkCount = 10,
HeadlessSeconds = 3,


SilenceSeconds = 1.05,
FadeSeconds = 1.5,
MuteSeconds = 1.6,
}


HS.Classes = {
tfa_tom_giat_frf2 = true,
tfa_tom_pgm_hecate_2 = true,
tfa_ins2_hecateii = true,
tfa_ins2_warface_cheytac_m200 = true,
tfa_ins2_barrett_m98_bravo = true,
tfa_ins2_warface_orsis_t5000 = true,
tfa_ins2_sv98 = true,
tfa_ins2_mosin_nagant = true,
}


HS.DMRClasses = {
tfa_eft_svd = true,
tfa_ins2_sks = true,
tfa_tom_hk417_dmr = true,
tfa_tom_fn_scarh_pr = true,
tfa_ins2_g28 = true,
tfa_inss_wpn_m110sass = true,
tfa_ins2_sr25_eft = true,
tfa_ins2_mk12 = true,
}

local C = HS.Config

local function registryKind(class)
local registry = MARNAL_WEAPONS and MARNAL_WEAPONS.Registry
local entry = istable(registry) and registry[class]

return istable(entry) and entry.kind or nil
end

local function isBoltAction(weapon)
local kind = isstring(weapon.Type) and string.lower(weapon.Type) or ""

return string.find(kind, "bolt", 1, true) ~= nil
end

local function autoDetect(weapon, class)
if not weapon.IsTFAWeapon then return false end

local kind = registryKind(class)
if kind then return kind == "sniper" or (C.IncludeDMR and kind == "dmr") end

local primary = weapon.Primary
if not istable(primary) or primary.Ammo ~= "SniperPenetratedRound" then return false end

return C.IncludeDMR or isBoltAction(weapon)
end

function HS.IsSniper(weapon)
if not IsValid(weapon) or not weapon:IsWeapon() then return false end

local class = weapon:GetClass()
if HS.Classes[class] then return true end
if HS.DMRClasses[class] then return C.IncludeDMR end

return C.AutoDetect and autoDetect(weapon, class) or false
end

