-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/weapons/csgo_butterfly_bright_water.lua
if not file.Exists( "weapons/csgo_baseknife.lua", "LUA" ) then
  SWEP.Spawnable = false
  print( "csgo_butterfly_bright_water failed to initialize: csgo_baseknife.lua not found. Did you install the main part?" )
  return
end

local TTT = ( GAMEMODE_NAME == "terrortown" or cvars.Bool("csgo_knives_force_ttt", false) )

DEFINE_BASECLASS( "csgo_baseknife" )

if ( SERVER ) then
  SWEP.Weight         = 5
  SWEP.AutoSwitchTo   = false
  SWEP.AutoSwitchFrom = false

  if TTT then
    SWEP.EquipMenuData = nil
  end
end

if ( CLIENT ) then
  SWEP.Slot         = TTT and 6 or 2
  SWEP.SlotPos      = 0
end

SWEP.PrintName      = "Butterfly Knife" .. " | " .. "Bright Water"
SWEP.Category       = "CS:GO Knives"

SWEP.Spawnable      = true
SWEP.AdminSpawnable = true

SWEP.ViewModel      = "models/weapons/v_csgo_butterfly.mdl"
SWEP.WorldModel     = "models/weapons/w_csgo_butterfly.mdl"

SWEP.SkinIndex      = 16
SWEP.PaintMaterial  = nil
SWEP.AreDaggers     = false

util.PrecacheModel( SWEP.ViewModel )
util.PrecacheModel( SWEP.WorldModel )






SWEP.Kind = WEAPON_EQUIP



SWEP.AutoSpawnable = false






SWEP.CanBuy = nil



SWEP.InLoadoutFor = nil


SWEP.LimitedStock = false


SWEP.AllowDrop = true


SWEP.IsSilent = true


SWEP.NoSights = true



SWEP.Icon = "vgui/entities/csgo_butterfly_bright_water.vmt"

