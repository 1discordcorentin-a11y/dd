-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/cl_main.lua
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
local tenus = {}
E._Tenus = tenus

local function Retirer(ply)
    local t = tenus[ply]
    if t and IsValid(t.mdl) then t.mdl:SetNoDraw(true) end
    if t then t.fin = 0 end
end

net.Receive(E.NET_MAIN, function()
    local ply = net.ReadEntity()
    local modele = net.ReadString()
    local duree = net.ReadFloat()
    local pos = net.ReadVector()
    local ang = net.ReadAngle()
    if not IsValid(ply) then return end
    if modele == "" or duree <= 0 then Retirer(ply) return end
    local t = tenus[ply]
    if not t or not IsValid(t.mdl) or t.modele ~= modele then
        if t and IsValid(t.mdl) then t.mdl:Remove() end
        local m = ClientsideModel(modele, RENDERGROUP_OPAQUE)
        if not IsValid(m) then return end
        m:SetNoDraw(true)

        local K = E.KUNAI_HIRAI
        local ech = (K and modele == K.modele and K.echelle_main) or (string.find(modele, "arkaia_hirai/", 1, true) and 1) or (E.ECHELLE_CORPS or 1)
        m:SetModelScale(ech, 0)
        t = { mdl = m, modele = modele, pos = Vector(), ang = Angle() }
        tenus[ply] = t
    end
    t.fin = CurTime() + duree
    t.pos:Set(pos)
    t.ang:Set(ang)
end)

local function Poser(ply, t)
    local corps = E.CorpsVisible and E.CorpsVisible(ply) or ply
    local id = corps:LookupAttachment("anim_attachment_RH")
    local a = id and id > 0 and corps:GetAttachment(id)
    if not a then return false end
    local p, an = LocalToWorld(t.pos, t.ang, a.Pos, a.Ang)
    t.mdl:SetPos(p)
    t.mdl:SetAngles(an)
    return true
end

function E.TientKunaiTechnique(ply)
    local t = tenus[ply]
    local K = E.KUNAI_HIRAI
    return t ~= nil and K ~= nil and t.modele == K.modele and t.fin > CurTime()
end

hook.Add("PostDrawOpaqueRenderables", "ArkMin_Main", function(_, ciel, ciel3d)
    if ciel3d or (ciel and render.GetRenderTarget()) then return end
    local tc = CurTime()
    for ply, t in pairs(tenus) do
        if not IsValid(ply) then
            if IsValid(t.mdl) then t.mdl:Remove() end
            tenus[ply] = nil
        elseif t.fin > tc and IsValid(t.mdl) and ply:Alive() and not ply:GetNoDraw() and not ply:IsDormant()
            and (ply ~= LocalPlayer() or ply:ShouldDrawLocalPlayer()) then

            local K = E.KUNAI_HIRAI
            local double = K and t.modele == K.modele and E.KunaiTenu and E.KunaiTenu(ply)
            if not double and Poser(ply, t) then t.mdl:DrawModel() end
        end
    end
end)

hook.Add("EntityRemoved", "ArkMin_Main", function(ent)
    local t = tenus[ent]
    if t then
        if IsValid(t.mdl) then t.mdl:Remove() end
        tenus[ent] = nil
    end
end)

