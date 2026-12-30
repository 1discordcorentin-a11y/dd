-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_multiclonage_clone/cl_init.lua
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

function ENT:DrawTranslucent()
    local pPlayer = self:GetPlayer()
    if not IsValid(pPlayer) then return end

    -- Le faux corps se PERIME quand la source change d'apparence.
    --
    -- ARK_IsFakePlayerValid ne verifie que l'existence du corps : construit une
    -- fois, il gardait ses modeles a vie. Un clone pose avant un vol
    -- d'apparence gardait donc le vrai visage du lanceur, et un clone pose
    -- pendant gardait le visage vole apres la fin du deguisement. Tous les
    -- autres consommateurs de faux corps du projet comparent deja le modele
    -- courant ; celui-ci etait le seul a ne pas le faire.
    --
    -- On compare AUSSI la tete : un deguisement peut garder le meme corps et ne
    -- changer que le visage, cas qu'une comparaison de corps seule laisserait
    -- passer.
    local cached   = _G.ArkPlayerModels and _G.ArkPlayerModels[pPlayer:EntIndex()]
    local wantHead = cached and cached.head or nil

    if not ARK_IsFakePlayerValid(self.FP)
        or self.FP.modelName ~= pPlayer:GetModel()
        or self.FP.headName ~= wantHead then

        ARK_RemoveFakePlayer(self.FP)
        self.FP = ARK_CreateFakePlayer(pPlayer)
        if not self.FP then return end
        self.FP.headName = wantHead
    end

    ARK_DrawFakePlayer(self.FP, self:GetPos(), self:GetAngles(), "idle_all_02")
end

function ENT:OnRemove()
    ARK_RemoveFakePlayer(self.FP)
    self.FP = nil
end

