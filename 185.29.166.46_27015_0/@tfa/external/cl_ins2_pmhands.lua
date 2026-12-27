-- oink.industries
-- lua source: @tfa/external/cl_ins2_pmhands.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
TFA.INS2 = TFA.INS2 or {}

local rigmdl = "models/marnal/armes/weapons/tfa_ins2/c_ins2_pmhands.mdl"
local resolvedRig = MarnalPackChemins.Model(rigmdl)

if file.Exists(resolvedRig, "GAME") then
util.PrecacheModel(resolvedRig)
end

local function EnsureBonemerge(ent)
if not ent:IsEffectActive(EF_BONEMERGE) then
ent:AddEffects(EF_BONEMERGE)
end
end

local function CleanINS2ProxyHands(hands, viewModel)
local handsEnt = TFA.INS2.HandsEnt

if IsValid(hands) and IsValid(viewModel) then
local parent = hands:GetParent()

if not IsValid(parent) or parent == handsEnt then
hands:SetParent(viewModel)
EnsureBonemerge(hands)
end
end

if IsValid(handsEnt) then
handsEnt:RemoveEffects(EF_BONEMERGE)
handsEnt:RemoveEffects(EF_BONEMERGE_FASTCULL)
handsEnt:SetParent(NULL)

handsEnt:Remove()
end

TFA.INS2.HandsEnt = nil
end

local function tryParentHands(hands, viewModel, _, weapon)
if not IsValid(viewModel) or not IsValid(weapon) or not weapon.IsTFAWeapon then
CleanINS2ProxyHands(hands, viewModel)

return
end

if not IsValid(hands) then return end

if viewModel:LookupBone("R ForeTwist") and not viewModel:LookupBone("ValveBiped.Bip01_R_Hand") then
local handsEnt = TFA.INS2.HandsEnt

if not IsValid(handsEnt) then
handsEnt = ClientsideModel(resolvedRig)

if not IsValid(handsEnt) then return end

handsEnt:SetNoDraw(true)
TFA.INS2.HandsEnt = handsEnt
end

handsEnt:SetParent(viewModel)
handsEnt:SetPos(viewModel:GetPos())
handsEnt:SetAngles(viewModel:GetAngles())

if not handsEnt:IsEffectActive(EF_BONEMERGE) then
handsEnt:AddEffects(EF_BONEMERGE)
handsEnt:AddEffects(EF_BONEMERGE_FASTCULL)
end

EnsureBonemerge(hands)
hands:SetParent(handsEnt)
else
CleanINS2ProxyHands(hands, viewModel)
end
end

hook.Add("PreDrawViewModel", "TFA_INS2_EnsureHandsParent", function(vm, ply, wep)
if not IsValid(vm) or not IsValid(ply) or not ply.GetHands then return end

local hands = ply:GetHands()

if not IsValid(hands) or IsValid(hands:GetParent()) then return end

if IsValid(wep) and wep.IsTFAWeapon and isfunction(wep.GetHidden) and wep:GetHidden() then
return
end

hands:SetParent(vm)
EnsureBonemerge(hands)
end)

hook.Add("PreDrawPlayerHands", "TFA_INS2_HandsWhatTheFuck", tryParentHands)

hook.Add("VManipVMEntity", "TFA_INS2_VManipCompat", function()
local handsEnt = TFA.INS2.HandsEnt

if IsValid(handsEnt) then
return handsEnt
end
end)

