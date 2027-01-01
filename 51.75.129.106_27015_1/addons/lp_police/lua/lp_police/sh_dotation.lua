-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_dotation.lua
--[[-------------------------------------------------------------------------
    lp_police : dotation — partie partagée (v1.6)
    NW2String « LPPol_ArmesService » sur l'agent : classes des armes de service qu'il porte
    (« tfa_ins2_m9_police,tfa_ins2_ump45_police »), posée par le serveur (sv_dotation.lua).
    Une arme de service est traitée comme une arme du métier par l'inventaire (hook LPInv_ArmeDeMetier) :
    pas de rangement dans le sac, pas de sac de mort, pas de braquage (lp_reddition passe par l'inventaire).
---------------------------------------------------------------------------]]
local D = LPPolice.Dotation or {}
LPPolice.Dotation = D

local cache = setmetatable({}, { __mode = "k" })

function D.EstService(ply, classe)
    if not IsValid(ply) or not ply:IsPlayer() or not isstring(classe) then return false end
    local s = ply:GetNW2String("LPPol_ArmesService", "")
    if s == "" then return false end
    local c = cache[ply]
    if not c or c.s ~= s then
        c = { s = s, t = {} }
        for x in string.gmatch(s, "[^,]+") do c.t[x] = true end
        cache[ply] = c
    end
    return c.t[classe] == true
end

hook.Add("LPInv_ArmeDeMetier", "LPPolice.Dotation", function(ply, classe)
    if D.EstService(ply, classe) then return true end
end)

