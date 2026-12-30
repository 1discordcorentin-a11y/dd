-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/_refonte_fx.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

local E = ARK_MINATO
local PCF = "particles/arkaia_minato_refonte_fx.pcf"
local S_RAYON, S_RAYON_F = "arkaia_minato_etoile_rayon", "arkaia_minato_etoile_rayon_final"
local S_POING, S_ONDE = "arkaia_minato_poing_chakra", "arkaia_minato_onde_choc"
local NET = "ArkMin_RFB"
E.RFB_SYS = { rayon = S_RAYON, rayon_final = S_RAYON_F, poing = S_POING, onde = S_ONDE }
game.AddParticles(PCF)
for _, s in ipairs({ S_RAYON, S_RAYON_F, S_POING, S_ONDE }) do ARK_AA.PrecacheSysteme(s) end

if SERVER then
    util.AddNetworkString(NET)
    function E.RFB_Rayon(a, b, final)
        net.Start(NET)
            net.WriteUInt(1, 2)
            net.WriteVector(a)
            net.WriteVector(b)
            net.WriteBool(final and true or false)
        local rf = RecipientFilter()
        rf:AddPVS(a)
        rf:AddPVS(b)
        net.Send(rf)
    end
    function E.RFB_Poing(ply, duree)
        if not IsValid(ply) then return end
        net.Start(NET)
            net.WriteUInt(2, 2)
            net.WriteEntity(ply)
            net.WriteFloat(duree or 0.4)
        local rf = RecipientFilter()
        rf:AddPVS(ply:WorldSpaceCenter())
        net.Send(rf)
    end
    function E.RFB_Onde(pos, echelle, lacet)
        if E.FxLibre then E.FxLibre(S_ONDE, pos + Vector(0, 0, 6), Angle(0, lacet or 0, 0), 2.0, echelle or 1) end
    end
    return
end

local rayons = {}
local MAX_RAYONS = 30
local poings = {}

local function MainPos(ply)
    local pos = E.KunaiMainPose and E.KunaiMainPose(ply)
    if pos then return pos end
    local corps = (E.CorpsVisible and E.CorpsVisible(ply)) or (ply.ArkAA_Proxy and IsValid(ply.ArkAA_Proxy.corps) and ply.ArkAA_Proxy.corps) or ply
    local b = corps:LookupBone("ValveBiped.Bip01_R_Hand")
    local m = b and corps:GetBoneMatrix(b)
    if m then return m:GetTranslation() end
    return ply:WorldSpaceCenter() + ply:GetForward() * 18
end

net.Receive(NET, function()
    local op = net.ReadUInt(2)
    if op == 1 then
        local a, b, final = net.ReadVector(), net.ReadVector(), net.ReadBool()
        for i = #rayons, 1, -1 do if not rayons[i]:IsValid() then table.remove(rayons, i) end end
        if #rayons >= MAX_RAYONS then return end
        local ok, p = pcall(CreateParticleSystemNoEntity, final and S_RAYON_F or S_RAYON, a)
        if not ok or not IsValid(p) then return end
        p:SetControlPoint(0, a)
        p:SetControlPoint(1, b)
        rayons[#rayons + 1] = p
    elseif op == 2 then
        local ply, duree = net.ReadEntity(), net.ReadFloat()
        if not IsValid(ply) then return end
        local v = poings[ply]
        if v and IsValid(v.p) then v.p:StopEmission() end
        local pos = MainPos(ply)
        local ok, p = pcall(CreateParticleSystemNoEntity, S_POING, pos)
        if not ok or not IsValid(p) then return end
        p:SetControlPoint(0, pos)
        poings[ply] = { p = p, fin = CurTime() + duree }
    end
end)

hook.Add("Think", "ArkMin_RFBPoing", function()
    if next(poings) == nil then return end
    local t = CurTime()
    for ply, v in pairs(poings) do
        if not IsValid(ply) or not IsValid(v.p) or t >= v.fin then
            if IsValid(v.p) then v.p:StopEmission() end
            poings[ply] = nil
        else
            v.p:SetControlPoint(0, MainPos(ply))
        end
    end
end)

