-- oink.industries
-- lua source: @tfa/modules/cl_tfa_projtex.lua
if MarnalSetAside.LasersAndLights then return end

local ply = LocalPlayer()
local LocalPlayer = LocalPlayer
local IsValid = IsValid



local ENTITY = FindMetaTable("Entity")
local PLAYER = FindMetaTable("Player")
local GetTable = ENTITY.GetTable
local GetActiveWeapon = PLAYER.GetActiveWeapon

local function CleanupProjectedTextures(plyv)
local wep = GetActiveWeapon(plyv)

if not IsValid(wep) or not GetTable(wep).IsTFAWeapon then
local plyTable = GetTable(plyv)

if IsValid(plyTable.TFAFlashlightGun) then
plyTable.TFAFlashlightGun:Remove()
end

if IsValid(plyTable.TFALaserDot) then
plyTable.TFALaserDot:Remove()
end
end
end

hook.Add("PreRender", "TFACleanupProjectedTextures", function()
if not IsValid(ply) then
ply = LocalPlayer()
if not IsValid(ply) then return end
end

CleanupProjectedTextures(ply)
end)

hook.Add("PrePlayerDraw", "TFACleanupProjectedTextures", CleanupProjectedTextures)

