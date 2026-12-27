-- oink.industries
-- lua source: addons/marnal_armes/lua/autorun/marnal_weapon_settings.lua
if SERVER then AddCSLuaFile() end
-- Equilibrage strict par type d'arme. Les valeurs ci-dessous sont absolues.
-- Modifier le profil puis redemarrer, ou MARNAL_WEAPONS.SetCategory cote serveur.
MARNAL_WEAPONS = MARNAL_WEAPONS or {}
local M=MARNAL_WEAPONS
M.Config={WeightPenaltyPerKg=.022,MinimumMoveMultiplier=.65,Profiles={
 assault={label="Fusils d'assaut",RPM=650,Damage=35,ClipSize=30,ReserveMags=3,Ammo="AR2",NumShots=1,Recoil=1,Spread=.025,IronAccuracy=.002,WeightKg=3.5,ADSMultiplier=.8,ReloadTime=3.9,ReloadEmptyTime=5.2,DeployTime=1.15,FirstDeployTime=5.2,HolsterTime=0.8,IronSightTime=.25,Range=8000,Velocity=830,PenetrationPower=2,Automatic=true},
 lmg={label="Fusils mitrailleurs",RPM=700,Damage=38,ClipSize=100,ReserveMags=3,Ammo="AR2",NumShots=1,Recoil=1.2,Spread=.035,IronAccuracy=.004,WeightKg=8,ADSMultiplier=.72,ReloadTime=8.6,ReloadEmptyTime=9.7,DeployTime=1.6,FirstDeployTime=2.8,HolsterTime=1,IronSightTime=.35,Range=8000,Velocity=830,PenetrationPower=2,Automatic=true},
 dmr={label="Fusils de precision semi-auto",RPM=240,Damage=60,ClipSize=20,ReserveMags=3,Ammo="SniperPenetratedRound",NumShots=1,Recoil=2,Spread=.018,IronAccuracy=.0005,WeightKg=5,ADSMultiplier=.75,ReloadTime=3.5,ReloadEmptyTime=4.7,DeployTime=1.25,FirstDeployTime=4.3,HolsterTime=0.75,IronSightTime=.3,Range=16000,Velocity=850,PenetrationPower=3,Automatic=false},
 sniper={label="Fusils de precision",RPM=45,Damage=100,ClipSize=5,ReserveMags=3,Ammo="SniperPenetratedRound",NumShots=1,Recoil=3,Spread=.008,IronAccuracy=.0001,WeightKg=7,ADSMultiplier=.68,ReloadTime=4.5,ReloadEmptyTime=5.3,DeployTime=0.8,FirstDeployTime=2.7,HolsterTime=0.75,IronSightTime=.4,Range=24000,Velocity=900,PenetrationPower=4,Automatic=false},
 pistol={label="Pistolets",RPM=360,Damage=25,ClipSize=15,ReserveMags=3,Ammo="Pistol",NumShots=1,Recoil=1.1,Spread=.025,IronAccuracy=.006,WeightKg=1,ADSMultiplier=.9,ReloadTime=3.8,ReloadEmptyTime=3.8,DeployTime=0.75,FirstDeployTime=2.3,HolsterTime=0.7,IronSightTime=.18,Range=2500,Velocity=350,PenetrationPower=1,Automatic=false},
 smg={label="Pistolets mitrailleurs",RPM=800,Damage=24,ClipSize=30,ReserveMags=3,Ammo="SMG1",NumShots=1,Recoil=.8,Spread=.03,IronAccuracy=.004,WeightKg=2.5,ADSMultiplier=.85,ReloadTime=2.9,ReloadEmptyTime=4.1,DeployTime=0.75,FirstDeployTime=3.1,HolsterTime=0.65,IronSightTime=.22,Range=4000,Velocity=400,PenetrationPower=1,Automatic=true},
 shotgun={label="Fusils a pompe",RPM=80,Damage=12,ClipSize=8,ReserveMags=3,Ammo="Buckshot",NumShots=8,Recoil=3,Spread=.08,IronAccuracy=.045,WeightKg=3.5,ADSMultiplier=.8,ReloadTime=7.7,ReloadEmptyTime=10,DeployTime=0.8,FirstDeployTime=2.1,HolsterTime=0.65,IronSightTime=.25,Range=1500,Velocity=350,PenetrationPower=.5,Automatic=false},
 launcher={label="Lance-roquettes",RPM=30,Damage=240,ClipSize=1,ReserveMags=3,Ammo="RPG_Round",NumShots=1,Recoil=2,Spread=.005,IronAccuracy=.005,WeightKg=7,ADSMultiplier=.65,ReloadTime=5,ReloadEmptyTime=5,DeployTime=1.75,FirstDeployTime=5,HolsterTime=1.1,IronSightTime=.4,Range=16000,Velocity=200,PenetrationPower=0,Automatic=false,Projectile="tfa_exp_contact",ProjectileVelocity=8000},
 grenade_launcher={label="Lance-grenades",RPM=120,Damage=100,ClipSize=6,ReserveMags=3,Ammo="SMG1_Grenade",NumShots=1,Recoil=2.5,Spread=.02,IronAccuracy=.01,WeightKg=6,ADSMultiplier=.7,ReloadTime=5.3,ReloadEmptyTime=5.3,DeployTime=1,FirstDeployTime=1.5,HolsterTime=0.8,IronSightTime=.35,Range=8000,Velocity=40,PenetrationPower=0,Automatic=false,Projectile="tfa_exp_contact",ProjectileVelocity=1600}
},Nations={{id="fr",label="Armes France"},{id="de",label="Armes allemandes"},{id="ru",label="Armes russes"},{id="shop",label="Armes boutique"},{id="unassigned",label="Autres origines"}},Assignments={}}
M.Registry=util.JSONToTable("{\"tfa_akm_advnd\": {\"kind\": \"assault\", \"nation\": \"ru\"}, \"tfa_ins2_ak103\": {\"kind\": \"assault\", \"nation\": \"ru\"}, \"tfa_ins2_ak12\": {\"kind\": \"assault\", \"nation\": \"ru\"}, \"tfa_ins2_akalfa\": {\"kind\": \"assault\", \"nation\": \"ru\"}, \"tfa_ins2_wpn_akms\": {\"kind\": \"assault\", \"nation\": \"ru\"}, \"tfa_ins2_akz\": {\"kind\": \"assault\", \"nation\": \"ru\"}, \"tfa_inss_asval\": {\"kind\": \"assault\", \"nation\": \"ru\"}, \"tfa_ins2_warface_cheytac_m200\": {\"kind\": \"sniper\", \"nation\": \"shop\"}, \"tfa_mw_pkm\": {\"kind\": \"lmg\", \"nation\": \"ru\"}, \"tfa_ins2_moe_akm\": {\"kind\": \"assault\", \"nation\": \"ru\"}, \"tfa_ins2_mosin_nagant\": {\"kind\": \"sniper\", \"nation\": \"ru\"}, \"tfa_ins2_warface_orsis_t5000\": {\"kind\": \"sniper\", \"nation\": \"ru\"}, \"tfa_ins2_sv98\": {\"kind\": \"sniper\", \"nation\": \"ru\"}, \"tfa_ins2_ots_33_pernach\": {\"kind\": \"pistol\", \"nation\": \"ru\"}, \"tfa_ins2_p320\": {\"kind\": \"pistol\", \"nation\": \"shop\"}, \"tfa_ins2_panzerfaust3\": {\"kind\": \"launcher\", \"nation\": \"de\"}, \"tfa_ins2_norinco_qbz97\": {\"kind\": \"assault\", \"nation\": \"unassigned\"}, \"tfa_ins2_remington_m870\": {\"kind\": \"shotgun\", \"nation\": \"shop\"}, \"tfa_ins2_rpg7_scoped\": {\"kind\": \"launcher\", \"nation\": \"ru\"}, \"tfa_ins2_rpk_74m\": {\"kind\": \"lmg\", \"nation\": \"ru\"}, \"tfa_ins2_scarl\": {\"kind\": \"assault\", \"nation\": \"unassigned\"}, \"tfa_ins2_sks\": {\"kind\": \"dmr\", \"nation\": \"ru\"}, \"tfa_ins2_sr25_eft\": {\"kind\": \"dmr\", \"nation\": \"shop\"}, \"tfa_ins2_ultimax100\": {\"kind\": \"lmg\", \"nation\": \"unassigned\"}, \"tfa_ins2_volk\": {\"kind\": \"assault\", \"nation\": \"ru\"}, \"tfa_ins2_barrett_m98_bravo\": {\"kind\": \"sniper\", \"nation\": \"shop\"}, \"tfa_custom_aug\": {\"kind\": \"assault\", \"nation\": \"unassigned\"}, \"tfa_ins2_cz805\": {\"kind\": \"assault\", \"nation\": \"unassigned\"}, \"tfa_ins2_ddm4v5\": {\"kind\": \"assault\", \"nation\": \"shop\"}, \"tfa_ins2_g28\": {\"kind\": \"dmr\", \"nation\": \"de\"}, \"tfa_ins2_g36a1\": {\"kind\": \"assault\", \"nation\": \"de\"}, \"tfa_inss_g36k\": {\"kind\": \"assault\", \"nation\": \"de\"}, \"tfa_ins2_glock17\": {\"kind\": \"pistol\", \"nation\": \"unassigned\"}, \"tfa_ins2_hk_mg36\": {\"kind\": \"lmg\", \"nation\": \"de\"}, \"tfa_inss2_hk_mp5a5\": {\"kind\": \"smg\", \"nation\": \"de\"}, \"tfa_ins2_hecateii\": {\"kind\": \"sniper\", \"nation\": \"fr\", \"duplicateOf\": \"tfa_tom_pgm_hecate_2\"}, \"tfa_ins2_hk416d\": {\"kind\": \"assault\", \"nation\": \"de\"}, \"tfa_inss_wpn_m110sass\": {\"kind\": \"dmr\", \"nation\": \"shop\"}, \"tfa_ins2_pm\": {\"kind\": \"pistol\", \"nation\": \"ru\"}, \"tfa_inss_wpn_mk17\": {\"kind\": \"assault\", \"nation\": \"unassigned\"}, \"tfa_ins2_mk12\": {\"kind\": \"dmr\", \"nation\": \"shop\"}, \"tfa_ins2_mr96\": {\"kind\": \"pistol\", \"nation\": \"fr\"}, \"423gl3\": {\"kind\": \"grenade_launcher\", \"nation\": \"unassigned\"}, \"tfa_tom_fn_maximi_mk1\": {\"kind\": \"lmg\", \"nation\": \"fr\"}, \"tfa_tom_fn_minimi_mk1\": {\"kind\": \"lmg\", \"nation\": \"fr\"}, \"tfa_tom_fn_minimi_mk3\": {\"kind\": \"lmg\", \"nation\": \"fr\"}, \"tfa_tom_fn_scarh_pr\": {\"kind\": \"dmr\", \"nation\": \"fr\"}, \"tfa_tom_giat_famas_f1\": {\"kind\": \"assault\", \"nation\": \"fr\"}, \"tfa_tom_giat_famas_felin\": {\"kind\": \"assault\", \"nation\": \"fr\"}, \"tfa_tom_giat_famas_inf\": {\"kind\": \"assault\", \"nation\": \"fr\"}, \"tfa_tom_giat_famas_valorise\": {\"kind\": \"assault\", \"nation\": \"fr\"}, \"tfa_tom_giat_frf2\": {\"kind\": \"sniper\", \"nation\": \"fr\"}, \"tfa_tom_giat_pamas_g1\": {\"kind\": \"pistol\", \"nation\": \"fr\", \"duplicateOf\": \"tfa_ins2_m9\"}, \"tfa_tom_glock17_gen5\": {\"kind\": \"pistol\", \"nation\": \"fr\"}, \"tfa_tom_hk416_fc\": {\"kind\": \"assault\", \"nation\": \"fr\"}, \"tfa_tom_hk416_fs\": {\"kind\": \"assault\", \"nation\": \"fr\"}, \"tfa_tom_hk417_dmr\": {\"kind\": \"dmr\", \"nation\": \"fr\"}, \"tfa_tom_pgm_hecate_2\": {\"kind\": \"sniper\", \"nation\": \"fr\"}, \"tfa_ins2_m9\": {\"kind\": \"pistol\", \"nation\": \"fr\"}, \"tfa_ins2_ump45\": {\"kind\": \"smg\", \"nation\": \"de\"}, \"tfa_ins2_deagle\": {\"kind\": \"pistol\", \"nation\": \"unassigned\"}, \"tfa_ins2_thanez_cobra\": {\"kind\": \"pistol\", \"nation\": \"shop\"}, \"tfa_eft_svd\": {\"kind\": \"dmr\", \"nation\": \"ru\"}}")
function M.GetProfile(wep)
 local cls=isstring(wep) and wep or wep:GetClass();local record=M.Registry[cls]
 return record and M.Config.Profiles[record.kind]
end
function M.GetWeight(w) local p=M.GetProfile(w);return p and p.WeightKg end
local function moveMultiplier(weight)
 local penalty = math.max(weight - 1, 0) * M.Config.WeightPenaltyPerKg

 return math.Clamp(1 - penalty, M.Config.MinimumMoveMultiplier, 1)
end

function M.GetMoveMultiplier(w)
 local weight = M.GetWeight(w)

 return weight and moveMultiplier(weight)
end

M.StatFields={
 ["Primary.RPM"]="RPM",["Primary.RPM_Semi"]="RPM",["Primary.RPM_Burst"]="RPM",["Primary.Damage"]="Damage",
 ["Primary.ClipSize"]="ClipSize",["Primary.NumShots"]="NumShots",["Primary.Ammo"]="Ammo",
 ["Primary.Recoil"]="Recoil",["Primary.Spread"]="Spread",["Primary.Accuracy"]="Spread",["Primary.IronAccuracy"]="IronAccuracy",
 ["Primary.Range"]="Range",["Primary.Velocity"]="Velocity",["Primary.PenetrationPower"]="PenetrationPower",
 ["ProceduralHolsterTime"]="HolsterTime",["IronSightTime"]="IronSightTime",["Primary.Projectile"]="Projectile",["Primary.ProjectileVelocity"]="ProjectileVelocity"
}
local aliases={MoveSpeed="RegularMoveSpeedMultiplier",IronSightsMoveSpeed="AimingDownSightsSpeedMultiplier",ProjectileEntity="Primary.Projectile",ProjectileVelocity="Primary.ProjectileVelocity",ProjectileModel="Primary.ProjectileModel",DisableChambering="Primary.DisableChambering"}
local aliasesLoaded=false
local fixed={
 ["Primary.DisableChambering"]=true,["Primary.AmmoConsumption"]=1,["Primary.SpreadMultiplierMax"]=2,
 ["Primary.SpreadIncrement"]=.2,["Primary.SpreadRecovery"]=4,["Primary.SpreadRecoveryDelay"]=.15,
 ["Primary.SpreadBiasPitch"]=1,["Primary.SpreadBiasYaw"]=1,["Primary.StaticRecoilFactor"]=.5,
 ["Primary.IronRecoilMultiplier"]=.5,["Primary.PenetrationMultiplier"]=1,["Primary.RangeFalloff"]=.5,
 CrouchRecoilMultiplier=.65,JumpRecoilMultiplier=1.3,WallRecoilMultiplier=1.1,ChangeStateRecoilMultiplier=1.3,
 CrouchAccuracyMultiplier=.5,ChangeStateAccuracyMultiplier=1.5,JumpAccuracyMultiplier=2,WalkAccuracyMultiplier=1.35,
 BoltAction=false,PumpAction=false,LoopedReload=false,BurstFireCount=1,IsProceduralReloadBased=false
}
-- Keep animation speed near the authored motion. Combat delays remain common.
M.AnimationRateMin=.8
M.AnimationRateMax=1.15
local function sequenceTarget(p,name,w)
 name=name:lower()
 if name:find("reload",1,true) then
  local empty=name:find("empty",1,true) or (w and w:Clip1()==0)
  return empty and p.ReloadEmptyTime or p.ReloadTime
 end
 if name:find("ready",1,true) or name:find("draw_first",1,true) then return p.FirstDeployTime end
 if name:find("draw",1,true) or name=="deploy" then return p.DeployTime end
 if name:find("holster",1,true) then return p.HolsterTime end
end
M.GetSequenceTarget=sequenceTarget
local compositeReloads={tfa_ins2_mosin_nagant=true,tfa_tom_giat_frf2=true,tfa_tom_pgm_hecate_2=true,tfa_ins2_remington_m870=true}
local function compositeParts(w)
 local vm=w:VMIVNPC();if not IsValid(vm) then return end
 local cls=w:GetClass();local empty=w:Clip1()==0;local prefix=cls=="tfa_ins2_mosin_nagant" and "" or "base_"
 local count=math.min(w:GetPrimaryClipSize(true)-math.max(w:Clip1(),0),w:GetOwner():GetAmmoCount(w:GetPrimaryAmmoType()))
 local first,insert,last=prefix.."reload_start",prefix.."reload_insert",prefix.."reload_end"
 if cls=="tfa_ins2_remington_m870" then
  local grip=w:IsAttached("ins2_fg_grip")
  prefix=grip and "foregrip_" or "base_"
  first=prefix..(empty and (grip and "reload_empty" or "reload_start_empty") or "reload_start")
  insert=prefix..(grip and "reload" or "reload_insert")
  last=prefix..(empty and "reload_end_empty" or "reload_end")
  if empty then count=math.max(0,count-1) end
 end
 local names={first};for i=1,count do names[#names+1]=insert end;names[#names+1]=last
 local total=0;local parts={}
 for _,name in ipairs(names) do
  local id=vm:LookupSequence(name);if id<0 then return end
  local duration=vm:SequenceDuration(id);total=total+duration
  parts[#parts+1]={id=id,duration=duration,name=name}
 end
 return parts,total
end

local profileStats, revision, classCache
local timingOverrideStats = {}
local timingCount = 0
local MAX_TIMING_KEYS = 2048

local function falloff(range)
 return {
  units = "hammer",
  lut = {
   {range = 0, damage = 1},
   {range = range, damage = 0.7},
   {range = range * 2, damage = 0.4}
  }
 }
end

local function rebuildStats()
 profileStats, revision, classCache = {}, {}, {}

 for kind, p in pairs(M.Config.Profiles) do
  local stats = table.Copy(fixed)

  for key, field in pairs(M.StatFields) do
   stats[key] = p[field]
  end

  stats["Primary.DefaultClip"] = p.ClipSize * (p.ReserveMags + 1)
  stats["Primary.KickUp"] = p.Recoil
  stats["Primary.KickDown"] = p.Recoil * 0.5
  stats["Primary.KickHorizontal"] = p.Recoil * 0.4
  local speed = moveMultiplier(p.WeightKg)
  stats.RegularMoveSpeedMultiplier = speed
  stats.AimingDownSightsSpeedMultiplier = speed * p.ADSMultiplier
  profileStats[kind] = stats
 end
end

rebuildStats()

local function loadAliases()
 for _, mapping in pairs(TFA.DataVersionMapping) do
  for _, entry in ipairs(mapping) do
   aliases[entry.old_path] = entry.new_path
  end
 end

 aliasesLoaded = true
end

local function isTimingOverride(stat)
 local timing = timingOverrideStats[stat]

 if timing ~= nil then return timing end

 if timingCount >= MAX_TIMING_KEYS then
  timingOverrideStats = {}
  timingCount = 0
 end

 timing = stat:match("^Sequence%w+Override%.") ~= nil or stat:match("^StatusLengthOverride%.") ~= nil
 timingOverrideStats[stat] = timing
 timingCount = timingCount + 1

 return timing
end

function M.GetCategoryStat(w, stat)
 local data

 if isstring(w) then
  if not M.Registry[w] then return end

  data = classCache[w] or {}
  classCache[w] = data
 else
  data = istable(w) and w or w:GetTable()
 end

 if data._mrpRevision ~= revision then
  local record = M.Registry[isstring(w) and w or w:GetClass()]
  data._mrpRevision = revision
  data._mrpStatTable = record and profileStats[record.kind]
  data._mrpFalloff = nil
 end

 local stats = data._mrpStatTable

 if not stats or (w.GLDeployed and w:GLDeployed()) then return end
 if not aliasesLoaded and TFA.DataVersionMapping then loadAliases() end

 stat = aliases[stat] or stat

 if stat == "PumpAction" and w.MarnalReadingPump then return end

 local value = stats[stat]

 if value ~= nil or M.StatFields[stat] then return value end

 -- BuildFalloffTable sorts its input in place. Never share it between weapons.
 if stat == "Primary.RangeFalloffLUT" then
  if not data._mrpFalloff then data._mrpFalloff = falloff(stats["Primary.Range"]) end

  return data._mrpFalloff
 end

 if isTimingOverride(stat) then return false end
end

hook.Add("TFA_GetStat", "MarnalWeaponBalance", M.GetCategoryStat)

-- Where the right hand holds each weapon, seen by the other players (forward, right, up from the hand bone):
-- palm against the grip, trigger under the index. One table, so that the weapon files stay untouched.
local gripPositions = {
    ["423gl3"] = {2.328, 1.043, -0.282},
    tfa_akm_advnd = {4.738, 1.04, -0.938},
    tfa_custom_aug = {-7.764, 0.65, 4.54},
    tfa_eft_svd = {11.926, 0.298, -4.43},
    tfa_ins2_ak103 = {4.358, 1.072, -0.952},
    tfa_ins2_ak12 = {5.379, 1.286, -1.091},
    tfa_ins2_akalfa = {4.266, 0.606, -0.887},
    tfa_ins2_akz = {4.718, 1.113, -0.855},
    tfa_ins2_barrett_m98_bravo = {5.322, 1.008, -0.928},
    tfa_ins2_cz805 = {5.165, 0.779, -0.859},
    tfa_ins2_ddm4v5 = {4.5, 0.788, -0.805},
    tfa_ins2_deagle = {5.197, 1.23, -1.537},
    tfa_ins2_g28 = {4.731, 1.192, -0.797},
    tfa_ins2_g36a1 = {4.315, 0.915, -0.985},
    tfa_ins2_glock17 = {4.304, 1.221, -1.866},
    tfa_ins2_hecateii = {0.931, 1.237, 0.997},
    tfa_ins2_hk416d = {4.309, 0.999, -0.643},
    tfa_ins2_hk_mg36 = {4.53, 0.987, -2.145},
    tfa_ins2_m9 = {4.991, 1.234, -1.779},
    tfa_ins2_mk12 = {4.392, 1.013, -1.237},
    tfa_ins2_moe_akm = {4.947, 1.024, -0.903},
    tfa_ins2_mosin_nagant = {4.665, 0.764, -1.851},
    tfa_ins2_mr96 = {4.432, 1.334, -1.698},
    tfa_ins2_norinco_qbz97 = {-1.442, 0.899, -0.052},
    tfa_ins2_ots_33_pernach = {1.899, 1.262, -1.854},
    tfa_ins2_p320 = {4.554, 1.219, -2.004},
    tfa_ins2_panzerfaust3 = {5.875, 1.551, -8.648},
    tfa_ins2_pm = {4.513, 1.259, -1.295},
    tfa_ins2_remington_m870 = {3.771, 0.334, -2.653},
    tfa_ins2_rpg7_scoped = {0.107, 1.085, -2.146},
    tfa_ins2_rpk_74m = {4.426, 0.981, -1.062},
    tfa_ins2_scarl = {4.39, 0.979, -1.157},
    tfa_ins2_sks = {4.357, 0.995, -0.943},
    tfa_ins2_sr25_eft = {4.699, 1.034, -0.696},
    tfa_ins2_sv98 = {2.503, 0.966, -0.689},
    tfa_ins2_thanez_cobra = {4.59, 1.343, -1.635},
    tfa_ins2_ultimax100 = {2.952, 1.35, -0.878},
    tfa_ins2_ump45 = {4.569, 1.49, -0.989},
    tfa_ins2_volk = {5.049, 1.026, -1.005},
    tfa_ins2_warface_cheytac_m200 = {0.554, 1.666, 0.668},
    tfa_ins2_warface_orsis_t5000 = {0.75, 1.089, 0.393},
    tfa_ins2_wpn_akms = {4.636, 0.952, -0.991},
    tfa_inss2_hk_mp5a5 = {4.53, 1.445, -1.036},
    tfa_inss_asval = {9.543, 1.085, -1.745},
    tfa_inss_g36k = {4.543, 1.018, -0.577},
    tfa_inss_mk14ebr = {4.647, 0.722, -0.705},
    tfa_inss_wpn_m110sass = {4.483, 0.979, -0.857},
    tfa_tom_fn_maximi_mk1 = {4.159, 1.008, -0.952},
    tfa_tom_fn_minimi_mk1 = {4.203, 0.934, -0.879},
    tfa_tom_fn_minimi_mk3 = {4.116, 1.036, -0.959},
    tfa_tom_fn_scarh_pr = {4.309, 1.033, -0.958},
    tfa_tom_giat_famas_f1 = {4.988, 1.157, -0.975},
    tfa_tom_giat_famas_felin = {5.145, 1.123, -0.903},
    tfa_tom_giat_famas_inf = {5.064, 1.133, -0.999},
    tfa_tom_giat_famas_valorise = {5.084, 1.173, -0.932},
    tfa_tom_giat_frf2 = {4.992, 1.163, -2.026},
    tfa_tom_giat_pamas_g1 = {4.815, 1.18, -1.648},
    tfa_tom_glock17_gen5 = {4.786, 1.163, -1.538},
    tfa_tom_hk416_fc = {4.332, 1.005, -0.366},
    tfa_tom_hk416_fs = {4.36, 0.859, -0.513},
    tfa_tom_hk417_dmr = {4.107, 1.029, -0.54},
    tfa_tom_pgm_hecate_2 = {3.625, 1.126, -1.599},
}
function M.ApplyCategoryDefinition(swep,cls)
 if M.Registry[cls] and M.Registry[cls].kind=="pistol" then
    swep.HoldType="revolver"
    swep.IronSightHoldTypeOverride="revolver"
    swep.CrouchHoldTypeOverride="revolver"
 end
 local xyz = gripPositions[cls]
 if xyz then
    for _,field in ipairs({"Offset","WorldModelOffset"}) do
        local old = swep[field]
        if istable(old) and istable(old.Pos) then
            local copy = table.Copy(old)
            copy.Pos.Forward, copy.Pos.Right, copy.Pos.Up = unpack(xyz)
            swep[field] = copy
        end
    end
 end
 local p=M.GetProfile(cls);if not p then return end
 swep.Primary=table.Copy(swep.Primary or {})
 for stat,key in pairs(M.StatFields) do local leaf=stat:match("^Primary%.(.+)$");if leaf and p[key]~=nil then swep.Primary[leaf]=p[key] end end
 for stat,value in pairs(fixed) do local leaf=stat:match("^Primary%.(.+)$");if leaf then swep.Primary[leaf]=value elseif stat~="PumpAction" then swep[stat]=value end end
 swep.DefaultFireMode=1;swep.Primary.DefaultClip=p.ClipSize*(p.ReserveMags+1);swep.Primary.Automatic=p.Automatic;swep.Primary.RecoilLUT=nil
 swep.Primary.KickUp=p.Recoil;swep.Primary.KickDown=p.Recoil*.5;swep.Primary.KickHorizontal=p.Recoil*.4
 swep.Primary.RangeFalloffLUT = falloff(p.Range)
 swep.ProceduralHolsterTime=p.HolsterTime;swep.IronSightTime=p.IronSightTime;swep.DisableChambering=true;swep.BoltAction=false;swep.LoopedReload=false
 swep.FireModes=p.Automatic and {"Automatic","Semi-Automatic","Safe"} or {"Semi-Automatic","Safe"}
 if p.Projectile then swep.ProjectileEntity=p.Projectile;swep.ProjectileVelocity=p.ProjectileVelocity end
 if not rawget(swep,"MarnalBalanceTimingOriginals") then
  swep.MarnalBalanceTimingOriginals={GetActivityLength=rawget(swep,"GetActivityLength"),GetAnimationRate=rawget(swep,"GetAnimationRate"),SendViewModelAnim=rawget(swep,"SendViewModelAnim"),SendViewModelSeq=rawget(swep,"SendViewModelSeq"),ChooseReloadAnim=rawget(swep,"ChooseReloadAnim")}
 end
 -- SendViewModelSeq reads these tables directly, bypassing GetStat. Leaving
 -- donor multipliers here would multiply the normalized rate a second time.
 swep.SequenceRateOverride={};swep.SequenceTimeOverride={}
 swep.SequenceLengthOverride={};swep.StatusLengthOverride={}
 local originals=swep.MarnalBalanceTimingOriginals
 local function base(name) return originals[name] or weapons.GetStored("tfa_gun_base")[name] end
 local function sequence(w,ani,kind)
  local vm=w:VMIVNPC();if not IsValid(vm) then return end
  local seq=ani
  if seq==nil then seq=w:GetLastSequence();kind=TFA.Enum.ANIMATION_SEQ end
  if not isnumber(seq) or seq<0 then return end
  if kind~=TFA.Enum.ANIMATION_SEQ then seq=vm:SelectWeightedSequenceSeeded(seq,w:GetSeedIrradical()) end
  if seq<0 then return end
  return vm,seq,vm:GetSequenceName(seq)
 end
 function swep:GetActivityLength(ani,status,kind)
  local profile=M.GetProfile(self)
  if profile and not (self.GLDeployed and self:GLDeployed()) then
   local vm,seq,name=sequence(self,ani,kind)
   local target=name and sequenceTarget(profile,name,self)
   if target then return target end
  end
  return base("GetActivityLength")(self,ani,status,kind)
 end
 function swep:GetAnimationRate(ani,kind)
  local profile=M.GetProfile(self)
  if profile and not (self.GLDeployed and self:GLDeployed()) then
   local vm,seq,name=sequence(self,ani,kind)
   if name and name:find("reload",1,true) then
    if self.MarnalReloadMotion and CurTime()<=self.MarnalReloadMotion.ends then return self.MarnalReloadMotion.rate end
    if CurTime()<=self:GetNW2Float("MarnalReloadMotionEnd",0) then return self:GetNW2Float("MarnalReloadMotionRate",1) end
   end
   local target=name and sequenceTarget(profile,name,self)
   if target then return math.Clamp(math.max(vm:SequenceDuration(seq),.001)/target,M.AnimationRateMin,M.AnimationRateMax) end
  end
  local rate=base("GetAnimationRate")(self,ani,kind)
  if profile and not (self.GLDeployed and self:GLDeployed()) then return math.Clamp(rate,M.AnimationRateMin,M.AnimationRateMax) end
  return rate
 end
 if compositeReloads[cls] then
  function swep:ChooseReloadAnim()
   local parts,total=compositeParts(self)
   if not parts then return base("ChooseReloadAnim")(self) end
   local profile=M.GetProfile(self)
   local target=self:Clip1()==0 and profile.ReloadEmptyTime or profile.ReloadTime
   local rate=math.Clamp(total/target,M.AnimationRateMin,M.AnimationRateMax)
   local motion={rate=rate,ends=CurTime()+target,parts=parts}
   self.MarnalReloadMotion=motion
   if SERVER then self:SetNW2Float("MarnalReloadMotionRate",rate);self:SetNW2Float("MarnalReloadMotionEnd",motion.ends) end
   local function play(part) return self:PlayAnimation({type=TFA.Enum.ANIMATION_SEQ,value=part.id}) end
   local ok,ani,kind=play(parts[1])
   if IsFirstTimePredicted() then
    local elapsed=0
    for i=2,#parts do
     elapsed=elapsed+parts[i-1].duration/rate
     local part=parts[i]
     timer.Simple(elapsed,function()
      if not IsValid(self) or self.MarnalReloadMotion~=motion or not IsValid(self:GetOwner()) or self:GetOwner():GetActiveWeapon()~=self then return end
      if not TFA.Enum.ReloadStatus[self:GetStatus()] then return end
      play(part)
     end)
    end
   end
   return ok,ani,kind
  end
 end
 -- TFA also accepts explicit animation multipliers. Normalize those once,
 -- except the intentionally frozen HK416 foregrip idle and secondary GL.
 for _,method in ipairs({"SendViewModelAnim","SendViewModelSeq"}) do
  swep[method]=function(self,ani,rate,target,blend)
   if not (self.GLDeployed and self:GLDeployed()) and not (rate and not target and rate<=.0001) then rate=nil;target=nil end
   return base(method)(self,ani,rate,target,blend)
  end
 end
end
hook.Add("PreRegisterSWEP","MarnalEqualWeapons",M.ApplyCategoryDefinition)
hook.Add("TFA_Initialize","MarnalWeaponBalance",function(w)
 if not M.GetProfile(w) then return end
 w.Primary.RecoilLUT=nil;if w.Primary_TFA then w.Primary_TFA.RecoilLUT=nil end
 w.MarnalOriginalStats=nil
end)
-- Keep the authored bolt/pump motion as a visual action inside the common
-- firing interval, rather than adding a second weapon-specific cooldown.
hook.Add("TFA_PostPrimaryAttack","MarnalCosmeticPump",function(w)
 local p=M.GetProfile(w)
 if not p or p.Automatic or not IsFirstTimePredicted() then return end
 w.MarnalReadingPump=true
 local data
 local ok = ProtectedCall(function()
  data = w:GetStatL("PumpAction")
 end)
 w.MarnalReadingPump = nil

 if not ok or not istable(data) or not data.type or not data.value then return end
 data=table.Copy(data)
 timer.Simple(.1,function()
  if not IsValid(w) or not IsValid(w:GetOwner()) or w:GetOwner():GetActiveWeapon()~=w then return end
  if TFA.Enum.ReloadStatus[w:GetStatus()] or w:IsSafety() then return end
  w:PlayAnimation(data)
 end)
end)
function M.RefreshAll()
 rebuildStats()

 for cls in pairs(M.Registry) do local s=weapons.GetStored(cls);if s then M.ApplyCategoryDefinition(s,cls) end end
 for _, w in ents.Iterator() do
  if w.IsTFAWeapon and M.GetProfile(w) then
   w.C_CanChamber=nil;w.Primary.RangeFalloffLUTBuilt=nil;if w.Primary_TFA then w.Primary_TFA.RecoilLUT=nil;w.Primary_TFA.RangeFalloffLUTBuilt=nil end
   local p=M.GetProfile(w);local oldMode=w.FireModes and w.FireModes[w:GetFireMode()]
   w.FireModes=p.Automatic and {"Automatic","Semi-Automatic","Safe"} or {"Semi-Automatic","Safe"}
   local mode=1;for index,name in ipairs(w.FireModes) do if name==oldMode then mode=index end end
   w:SetFireMode(mode);w.Primary.Automatic=w:IsFireModeAutomatic();if w.Primary_TFA then w.Primary_TFA.Automatic=w.Primary.Automatic end
   w:ClearStatCache()
   local extra=math.max(w:Clip1()-p.ClipSize,0)
   if SERVER and extra>0 and IsValid(w:GetOwner()) then w:GetOwner():GiveAmmo(extra,w:GetPrimaryAmmoType(),true) end
   w:SetClip1(math.min(w:Clip1(),p.ClipSize))
  end
 end
 hook.Run("MarnalWeaponsRefreshed")
end
hook.Add("InitPostEntity","MarnalEqualWeapons",M.RefreshAll)
if SERVER then util.AddNetworkString("MarnalWeaponProfiles") end
function M.SetCategory(kind,values)
 if not SERVER or not M.Config.Profiles[kind] or not istable(values) then return false end
 for key,value in pairs(values) do
  if M.Config.Profiles[kind][key]==nil then return false end
  if isnumber(value) and (value - value ~= 0 or value < 0) then return false end
  if TypeID(value) ~= TypeID(M.Config.Profiles[kind][key]) then return false end
  if (key=="ClipSize" or key=="NumShots" or key=="ReserveMags") and value~=math.floor(value) then return false end
  if key=="Ammo" and game.GetAmmoID(value)<0 then return false end
  if (key=="RPM" or key=="ClipSize" or key=="ReloadTime" or key=="DeployTime" or key=="ReloadEmptyTime" or key=="FirstDeployTime" or key=="HolsterTime") and value<=0 then return false end
 end
 table.Merge(M.Config.Profiles[kind],values);M.RefreshAll()
 net.Start("MarnalWeaponProfiles");net.WriteTable(M.Config.Profiles);net.Broadcast();return true
end
if SERVER then
 hook.Add("PlayerInitialSpawn","MarnalWeaponProfiles",function(p) timer.Simple(1,function() if IsValid(p) then net.Start("MarnalWeaponProfiles");net.WriteTable(M.Config.Profiles);net.Send(p) end end) end)
else
 net.Receive("MarnalWeaponProfiles",function() M.Config.Profiles=net.ReadTable();M.RefreshAll() end)
end
-- Native SubCategory renders a heading inside the category page, not a tree node.
-- Remove the previous custom tree when Lua is refreshed in an existing session.
if CLIENT then hook.Remove("PopulateWeapons", "MarnalWeaponFolders") end
function M.ApplyMenuMetadata(swep, cls)
    local record=M.Registry[cls]
    if not record then return end
    local nation=M.Config.Assignments[cls] or record.nation
    for _,entry in ipairs(M.Config.Nations) do
        if entry.id==nation then swep.Category=entry.label break end
    end
    swep.SubCategory=M.Config.Profiles[record.kind].label
    if record.duplicateOf then swep.Spawnable=false swep.AdminSpawnable=false end
end
hook.Add("PreRegisterSWEP", "MarnalWeaponMenu", M.ApplyMenuMetadata)
local function refreshMenuMetadata()
    for cls in pairs(M.Registry) do
        local stored=weapons.GetStored(cls)
        if stored then
            M.ApplyMenuMetadata(stored,cls)
            local item=list.GetForEdit("Weapon")[cls]
            if item then M.ApplyMenuMetadata(item,cls) end
        end
    end
end
hook.Add("InitPostEntity", "MarnalWeaponMenu", refreshMenuMetadata)
hook.Add("OnReloaded", "MarnalWeaponMenu", function() timer.Simple(0,refreshMenuMetadata) end)

