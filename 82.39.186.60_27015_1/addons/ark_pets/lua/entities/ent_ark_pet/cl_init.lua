-- oink.industries
-- lua source: addons/ark_pets/lua/entities/ent_ark_pet/cl_init.lua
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

-- Eclairage propre (meme traitement que le boss ours, ark_boss_bear) : un pet est
-- un ents.Create pose APRES le compile de la map, il echantillonne donc la lightmap
-- a son origine. Comme c'est un quadrupede bas sur pattes, cette origine est au ras
-- du sol : sous les arbres, dans un coin sombre ou dans une zone sans lightmap, tout
-- le modele devient une silhouette noire alors que le joueur a cote reste eclaire.
--
-- Deplacer le point d'echantillonnage ne suffit pas : on depend toujours de la
-- lightmap. On coupe donc l'eclairage moteur et on eclaire le modele nous-memes,
-- uniformement : lisible partout, de jour comme de nuit.
-- L'ombre projetee est retiree cote serveur (init.lua) : elle jurait avec un modele
-- qui n'obeit plus a la lumiere du decor.
local AMB_TOP  = { 0.95, 0.93, 0.90 }
local AMB_SIDE = { 0.72, 0.70, 0.68 }
local AMB_BOT  = { 0.42, 0.41, 0.40 }

-- MODE ULTRA « EXTREME » (09/12/2026, Slayn : « il faut carrement desactiver tout ce qui est catalyseur, aura,
-- accessoires, animaux »). Meme reglage que les animaux (ark_animals, cl_ark_animals.lua) : en ULTRA, ce client ne
-- dessine plus les familiers des autres ; chacun garde le sien (16/12/2026). Draw sort avant le moindre os.
-- SAUF CHEZ UN INUZUKA : son chien est un acteur de ses techniques (Garuga, Griffes de la bete, Loup a deux tetes
-- deplacent et font mordre ce familier) ; le cacher masquerait une attaque. Clan relu une fois par seconde.
local cvSansCompagnons = CreateClientConVar("ark_ultra_sans_compagnons", "0", true, false,
    "1 = mode ULTRA : aucun animal ni familier de compagnie dessine, sauf les siens")
local bSansCompagnons = cvSansCompagnons:GetBool()
cvars.AddChangeCallback("ark_ultra_sans_compagnons", function(_, _, sNew)
    bSansCompagnons = (tonumber(sNew) or 0) ~= 0
end, "ark_pets_ultra")

local function FamilierDeCombat(self)
    local t = CurTime()
    if (self._ArkUltraRelu or 0) > t then return self._ArkUltraCombat end
    self._ArkUltraRelu = t + 1
    local maitre = self:GetOwner()
    self._ArkUltraCombat = IsValid(maitre) and maitre:GetNWString("Ark_Clan", "") == "Inuzuka"
    return self._ArkUltraCombat
end

function ENT:Draw()
    if not FamilierDeCombat(self) then
        if bSansCompagnons and self:GetOwner() ~= LocalPlayer() then return end
        -- un familier ne trahit pas un maitre que personne ne voit (16/12/2026) ; le chien d'un Inuzuka, qui mord, reste
        if ARK_CorpsCache and ARK_CorpsCache(self:GetOwner()) then return end
    end
    if self.GetPetSkin and self:GetSkin() ~= self:GetPetSkin() then
        self:SetSkin(self:GetPetSkin())
    end

    render.SuppressEngineLighting(true)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)

    render.SetModelLighting(BOX_TOP,    AMB_TOP[1],  AMB_TOP[2],  AMB_TOP[3])
    render.SetModelLighting(BOX_BOTTOM, AMB_BOT[1],  AMB_BOT[2],  AMB_BOT[3])
    render.SetModelLighting(BOX_FRONT,  AMB_SIDE[1], AMB_SIDE[2], AMB_SIDE[3])
    render.SetModelLighting(BOX_BACK,   AMB_SIDE[1], AMB_SIDE[2], AMB_SIDE[3])
    render.SetModelLighting(BOX_LEFT,   AMB_SIDE[1], AMB_SIDE[2], AMB_SIDE[3])
    render.SetModelLighting(BOX_RIGHT,  AMB_SIDE[1], AMB_SIDE[2], AMB_SIDE[3])

    self:DrawModel()

    render.SuppressEngineLighting(false)
end

