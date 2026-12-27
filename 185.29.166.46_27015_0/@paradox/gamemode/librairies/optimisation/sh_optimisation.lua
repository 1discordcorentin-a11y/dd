-- oink.industries
-- lua source: @paradox/gamemode/librairies/optimisation/sh_optimisation.lua
hook.Add("PreGamemodeLoaded", "Optimisation", function()
function widgets.PlayerTick() end
hook.Remove( "PlayerTick", "TickWidgets" )
hook.Remove('PostDrawEffects', 'RenderWidgets')
hook.Remove('PlayerTick', 'TickWidgets')
end)



timer.Remove('HostnameThink')

local meta = FindMetaTable('Player')
local entity = FindMetaTable('Entity')
local getTable = entity.GetTable

function meta:__index(key)
return meta[key] or entity[key] or getTable(self)[key]
end

local getOwner = entity.GetOwner
local val, t
function entity:__index(key)
val = entity[key]

if val then return entity[key] end
if key == 'Owner' then return getOwner(self) end
t = getTable(self)
return t and t[key]
end

local IsOnGround = entity.IsOnGround
local InVehicle = meta.InVehicle
local GetMoveType = entity.GetMoveType

function GM:CalcMainActivity( ply, velocity )
ply.CalcIdeal = ACT_MP_STAND_IDLE
ply.CalcSeqOverride = -1

self:HandlePlayerLanding( ply, velocity, ply.m_bWasOnGround )

if not ( self:HandlePlayerNoClipping( ply, velocity ) ||
self:HandlePlayerDriving( ply ) or
self:HandlePlayerVaulting( ply, velocity ) ||
self:HandlePlayerJumping( ply, velocity ) or
self:HandlePlayerSwimming( ply, velocity ) or
self:HandlePlayerDucking( ply, velocity ) ) then

local len2d = velocity:Length2DSqr()
if ( len2d > 22500 ) then ply.CalcIdeal = ACT_MP_RUN elseif ( len2d > 0.25 ) then ply.CalcIdeal = ACT_MP_WALK end
end

ply.m_bWasOnGround = IsOnGround(ply)
ply.m_bWasNoclipping = ( GetMoveType(ply) == MOVETYPE_NOCLIP and not InVehicle(ply) )

return ply.CalcIdeal, ply.CalcSeqOverride
end

local nothing = function() end
for k, v in pairs(drive) do
if isfunction(v) then
drive[k] = nothing
end
end

hook.Add('InitPostEntity', 'weapon_base_opti', function()
local weapon_base = weapons.GetStored('weapon_base')
function weapon_base:TranslateActivity(act)
return self.ActivityTranslate[act] or -1
end
end)

