-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_sabaku_sandstorm/cl_init.lua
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

function ENT:Initialize()
    local particle = self:GetNWString("ParticleName", "arkaia_havan_sandtage")
    ParticleEffectAttach(particle, PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

function ENT:Draw()
end

-- Test "suis-je dans une tempete" evalue a 10Hz (FindByClass + Distance
-- par frame sinon, tempete active ou pas). Le blur lui-meme reste par frame.
local _inStorm, _stormScan = false, 0

-- 21/11 (FPS du convoi) : registre des tempetes au lieu de FindByClass 10 fois par seconde, qui parcourait les
-- ~4 000 entites du client chez tous les joueurs, tempete ou pas (0,18 ms par image). Meme test, memes tempetes.
local _tempetes = {}
hook.Add("OnEntityCreated", "Ark_SabakuSandstorm_Registre", function(ent)
    if IsValid(ent) and ent:GetClass() == "jutsu_sabaku_sandstorm" then _tempetes[ent] = true end
end)
hook.Add("EntityRemoved", "Ark_SabakuSandstorm_Registre", function(ent) _tempetes[ent] = nil end)
for _, ent in ipairs(ents.FindByClass("jutsu_sabaku_sandstorm")) do _tempetes[ent] = true end

hook.Add("RenderScreenspaceEffects", "Ark_SabakuSandstorm_Blur", function()
    if not next(_tempetes) then _inStorm = false return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    if CurTime() >= _stormScan then
        _stormScan = CurTime() + 0.1
        _inStorm = false
        for ent in pairs(_tempetes) do
            if IsValid(ent) and ent:GetOwner() ~= lp then
                local radius = ent:GetNWFloat("Radius", 1000)
                if lp:GetPos():DistToSqr(ent:GetPos()) <= radius * radius then
                    _inStorm = true
                    break
                end
            end
        end
    end

    if _inStorm then
        DrawMotionBlur(0.1, 0.8, 0.05)
        DrawSharpen(1.2, 1.2)
    end
end)

