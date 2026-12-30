-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_palourde/cl_init.lua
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

-- Brume d'ambiance : 25 souffles disperses sur 3000 x 3000 u autour de la
-- palourde, poses 1 a 2 par 1,5 s. Elle vivait sur le SERVEUR sous forme de
-- 25 info_particle_system parentees a la palourde : 25 edicts de plus a
-- transmettre a chaque client, 25 slots pris sur le plafond de
-- sv_particle_cap (70 en guerre) et, quand ce plafond etait atteint, les
-- souffles evinces etaient recrees par le timer toutes les 1,5 s.
--
-- La palourde est elle-meme repliquee au PVS : chaque client qui la recoit
-- (arrivee tardive comprise) passe par cet Initialize. On y pose donc la brume
-- en local, au meme rythme et avec les memes valeurs : zero entite reseau,
-- rendu identique. Les positions sont tirees ici plutot que sur le serveur ;
-- pour une brume, que deux clients ne voient pas les memes tirages ne change
-- rien. La dormance (sortie de PVS) est geree par le moteur pour les
-- particules d'une entite ; OnRemove les eteint quand la palourde disparait.
local AMBIENT_FX        = "arkaia_pinksmoke_zone_player"
local AMBIENT_INTERVAL  = 1.5   -- s entre deux salves
local AMBIENT_CAP       = 25    -- souffles au total par palourde
local AMBIENT_SPREAD_XY = 1500  -- u autour de la palourde
local AMBIENT_SPREAD_Z  = 150   -- u au-dessus du sol de la palourde

local function AmbientTimerName(ent)
    return "ARK_Palourde_AmbientCL_" .. ent:EntIndex()
end

-- Un souffle tire dans un mur, sous le sol ou dans le vide ne s'affichait
-- pas non plus avant (la sous-entite y etait, invisible) : on ne cree pas le
-- systeme mais on le COMPTE, pour garder exactement le meme nombre de
-- souffles visibles qu'avant et ne jamais depasser le budget GPU d'origine.
-- util.IsInWorld n'existe que serveur ; PointContents fait le meme test ici.
local function SpawnAmbientPuff(self)
    local pos = self:GetPos()
    local offset = Vector(
        math.random(-AMBIENT_SPREAD_XY, AMBIENT_SPREAD_XY),
        math.random(-AMBIENT_SPREAD_XY, AMBIENT_SPREAD_XY),
        math.random(0, AMBIENT_SPREAD_Z)
    )

    if bit.band(util.PointContents(pos + offset), CONTENTS_SOLID) ~= 0 then
        return
    end

    -- ABSORIGIN_FOLLOW + offset : la forme prouvee dans le depot pour un
    -- systeme decale d'une entite (hamecon, prison). La palourde ne bouge
    -- jamais, le suivi ne coute rien et le rendu est celui d'un point fixe.
    local fx = CreateParticleSystem(self, AMBIENT_FX, PATTACH_ABSORIGIN_FOLLOW, 0, offset)
    if fx then
        self.AmbientFX[#self.AmbientFX + 1] = fx
    end
end

function ENT:Initialize()
    self.AmbientFX    = {}
    self.AmbientCount = 0

    timer.Create(AmbientTimerName(self), AMBIENT_INTERVAL, 0, function()
        if not IsValid(self) then return end

        if self.AmbientCount >= AMBIENT_CAP then
            timer.Remove(AmbientTimerName(self))
            return
        end

        -- Hors PVS l'entite est dormante : un systeme cree a ce moment-la
        -- s'afficherait quand meme. On attend le retour dans le PVS, le
        -- compteur ne bouge pas.
        if self:IsDormant() then return end

        for _ = 1, math.random(1, 2) do
            if self.AmbientCount >= AMBIENT_CAP then break end
            self.AmbientCount = self.AmbientCount + 1
            SpawnAmbientPuff(self)
        end
    end)
end

function ENT:Draw()
    self:DrawModel()
end

function ENT:OnRemove()
    timer.Remove(AmbientTimerName(self))

    -- StopEmission sans destruction immediate : les sprites deja nes
    -- s'eteignent d'eux-memes, comme le faisait le Fire("Stop") serveur.
    if self.AmbientFX then
        for _, fx in ipairs(self.AmbientFX) do
            if fx and fx:IsValid() then
                fx:StopEmission()
            end
        end
        self.AmbientFX = nil
    end
end

