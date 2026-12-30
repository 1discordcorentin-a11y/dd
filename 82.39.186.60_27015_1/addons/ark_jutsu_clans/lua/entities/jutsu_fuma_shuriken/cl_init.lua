-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_fuma_shuriken/cl_init.lua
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

include("shared.lua")

local cvGarde = GetConVar("ark_fuma_shuriken_modele_garde")

function ENT:Initialize()
    local vm = self:GetNWString("ArkFumaVisMdl", "")
    if vm == "" then vm = self.VisualModel or ENT.VisualModel end
    if isstring(vm) and vm ~= "" then util.PrecacheModel(vm) end

    self.WindFx = CreateParticleSystem(self, "arkaia_shuriken_wind_2", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
end

function ENT:Draw()
    local mdl = self:GetModel()
    if not mdl or mdl == "" or mdl == "models/error.mdl" then return end

    local pos = self:GetPos()
    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Forward(), CurTime() * 720 % 360)

    -- 09/12 (FPS) : render.Model sans entite cree un modele client, le dessine puis le supprime, a chaque appel (au banc :
    -- 645 creations en 561 images pour un lancer, chacune avec tous les crochets OnEntityCreated et EntityRemoved). Un
    -- seul modele par shuriken, garde jusqu'a sa disparition et passe a render.Model, qui lui fait les memes appels
    -- (SetModel, SetNoDraw, SetPos, SetAngles, DrawModel). Creation ratee : nil, render.Model fait comme avant.
    local vis
    if cvGarde and cvGarde:GetBool() then
        vis = self.Ark_VisCS
        if not IsValid(vis) then
            vis = ClientsideModel(mdl, RENDERGROUP_OTHER)
            if IsValid(vis) then vis:SetNoDraw(true) else vis = nil end
            self.Ark_VisCS = vis
        end
    end
    render.Model({
        model = mdl,
        pos = pos,
        angle = ang,
    }, vis)
end

function ENT:OnRemove()
    if self.WindFx and self.WindFx:IsValid() then self.WindFx:StopEmission() end
    if IsValid(self.Ark_VisCS) then self.Ark_VisCS:Remove() end
    self.Ark_VisCS = nil
end

