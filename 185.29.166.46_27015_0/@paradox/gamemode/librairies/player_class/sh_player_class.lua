-- oink.industries
-- lua source: @paradox/gamemode/librairies/player_class/sh_player_class.lua
AddCSLuaFile()
DEFINE_BASECLASS( "player_default" )

local PLAYER = {}

PLAYER.AvoidPlayers = false
PLAYER.TeammateNoCollide = false
PLAYER.DropWeaponOnDie = false



function PLAYER:Loadout()
local job = Paradox.JobsByTeam[self.Player:Team()]
if not job then return end
for _, weapon in ipairs(job:GetWeapons()) do self.Player:Give(weapon) end
end

function PLAYER:SetModel()
local ply = self.Player
local character = ply:GetChar()
local job = Paradox.JobsByTeam[ply:Team()]
local model = character:GetModel()
if not table.HasValue(job:GetModels(), model) then model = job:GetModels()[1] end
ply:SetModel(model)
local bodygroups = character:GetBodygroup()
for _, group in ipairs(ply:GetBodyGroups()) do
ply:SetBodygroup(group.id, bodygroups[group.id] or bodygroups[tostring(group.id)] or 0)
end
local plyclr = self.Player:GetInfo( "cl_playercolor" )
self.Player:SetPlayerColor( Vector( plyclr ) )

local wepclr = Vector( self.Player:GetInfo( "cl_weaponcolor" ) )
if ( wepclr:Length() < 0.001 ) then
wepclr = Vector( 0.001, 0.001, 0.001 )
end
self.Player:SetWeaponColor( wepclr )

end

function PLAYER:Spawn()
local ply = self.Player

BaseClass.Spawn( self )
hook.Run( "PlayerSetModel", ply )


ply:Freeze(false)
ply:GodDisable()
ply:SetCollisionGroup(COLLISION_GROUP_PLAYER)
ply:SetColor(color_white)
ply:SetRenderMode(RENDERMODE_NORMAL)
ply:AddEFlags(EFL_NO_DAMAGE_FORCES)
ply:SetMoveType(MOVETYPE_WALK)
ply:SetNoDraw(false)
ply:SetModelScale(1, 0.0001)
ply:UnSpectate()
ply:SetAllowWeaponsInVehicle(true)

local job = Paradox.JobsByTeam[ply:Team()]
ply:SetMaxHealth(job:GetHealth())
ply:SetHealth(ply:GetMaxHealth())
ply:SetMaxArmor(job:GetArmor())
ply:SetArmor(ply:GetMaxArmor())


for i = 0, ply:GetBoneCount() - 1 do
ply:ManipulateBonePosition(i, Vector())
ply:ManipulateBoneScale(i, Vector(1, 1, 1))
ply:ManipulateBoneAngles(i, Angle())
end


ply:SetViewOffset(Vector(0, 0, 64))
ply:SetViewOffsetDucked(Vector(0, 0, 28))

ply:RemoveAllAmmo()
ply:StripWeapons()
hook.Run("PlayerLoadout", ply)
end

function PLAYER:ShouldDrawLocal()

end

player_manager.RegisterClass( "player_paradox", PLAYER, "player_default" )

