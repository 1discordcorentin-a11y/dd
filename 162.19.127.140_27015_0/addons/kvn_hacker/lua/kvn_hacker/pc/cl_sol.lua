-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/pc/cl_sol.lua







KvnHacker = KvnHacker or {}
KvnHacker.PC = KvnHacker.PC or {}
local PC = KvnHacker.PC
local Modele = PC.Modele



local POSE = Matrix()
POSE:SetTranslation(Vector(-0.42, 0, -0.29 + PC.Cotes.T / 25.4))

local LOIN = 1500 * 1500
local function dessinerFerme(self)
    if self:GetPos():DistToSqr(EyePos()) > LOIN then return end
    local m = self:GetWorldTransformMatrix() * POSE
    Modele.Dessiner(m, { leger = true, ouverture = 0, voyant = 0.45 + 0.35 * math.sin(RealTime() * 1.6 + self:EntIndex()) })
end


local function guetter(ent, essais)
    if not IsValid(ent) or essais <= 0 then return end
    local classe = ent.GetWeaponClass and ent:GetWeaponClass()
    if classe == PC.ARME then
        ent.RenderOverride = dessinerFerme
        return
    end
    if classe and classe ~= "" then return end
    timer.Simple(0.1, function() guetter(ent, essais - 1) end)
end

hook.Add("OnEntityCreated", "KvnHackerPC_Sol", function(ent)
    if ent:GetClass() ~= "spawned_weapon" then return end
    timer.Simple(0, function() guetter(ent, 30) end)
end)

