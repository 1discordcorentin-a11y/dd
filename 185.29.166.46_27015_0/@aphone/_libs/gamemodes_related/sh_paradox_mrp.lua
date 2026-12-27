-- oink.industries
-- lua source: @aphone/_libs/gamemodes_related/sh_paradox_mrp.lua

local function registerParadoxMRP()
if not ParadoxMRP then return end

aphone.Gamemode = {}

function aphone.Gamemode.Afford(ply, amt)
if not IsValid(ply) or not isnumber(amt) or amt < 0 or amt % 1 ~= 0 then return false end

if SERVER and ParadoxMRP.Compat and ParadoxMRP.Compat.walletCharacter then
local char = ParadoxMRP.Compat.walletCharacter(ply)

if not char then return false end

if ParadoxMRP.Logistics and ParadoxMRP.Logistics._sv and ParadoxMRP.Logistics._sv.walletBusy(char.id) then
return false
end

return char:GetMoney() >= amt
end

local char = ply.GetChar and ply:GetChar()

return char ~= nil and char:GetMoney() >= amt
end

function aphone.Gamemode.AddMoney(ply, amt)
if not IsValid(ply) or not isnumber(amt) or amt % 1 ~= 0 then return false end

if SERVER and ParadoxMRP.Logistics and ParadoxMRP.Logistics._sv
and ParadoxMRP.Logistics._sv.walletImmediate then
local ok = ParadoxMRP.Logistics._sv.walletImmediate(ply, amt)

return ok == true
end

local char = ply.GetChar and ply:GetChar()

if not char then return false end

local nextMoney = char:GetMoney() + amt

if nextMoney < 0 then return false end

char:SetMoney(nextMoney)

return true
end

function aphone.Gamemode.GetMoney(ply)
local target = CLIENT and (IsValid(ply) and ply or LocalPlayer()) or ply

if not IsValid(target) or not target.GetChar then return 0 end

local char = target:GetChar()

return char and char:GetMoney() or 0
end

function aphone.Gamemode.Format(amt, ply)
if ParadoxMRP.FormatMoney then
return ParadoxMRP.FormatMoney(amt, ply)
end

return tostring(math.floor(tonumber(amt) or 0)) .. " €"
end
end

hook.Add("PostGamemodeLoaded", "APhone_GR_ParadoxMRP", registerParadoxMRP)
registerParadoxMRP()

