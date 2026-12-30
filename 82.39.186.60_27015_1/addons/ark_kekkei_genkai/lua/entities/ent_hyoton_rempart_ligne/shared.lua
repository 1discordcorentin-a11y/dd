-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_hyoton_rempart_ligne/shared.lua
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

ENT.Type = "anim"; ENT.Base = "base_anim"; ENT.Spawnable = false

-- Rempart de glace : UNE entite reseau par LIGNE de piques, a la place d'une entite par
-- pique (63 baselines + 63 C_BaseEntity par client au rang max, cf. OPTIMISATION.md §7
-- "jamais de burst d'entites"). Les positions et le yaw de chaque pique sont calcules une
-- fois par le serveur et repliques dans des DTVars : identiques pour tous les clients, et
-- un joueur qui entre dans le PVS pendant les 4 s voit les piques encore en vie.
--
-- Le serveur et le client rejouent le meme echelonnement a partir de StartTime :
-- pique i apparait a StartTime + (i-1)*SpikeDelay et meurt SpikeLife plus tard. Les deux
-- cotes DOIVENT lire ces constantes ici, jamais une copie locale.
ENT.MaxSpikes  = 16    -- slots DT reserves (config actuelle : 9 max ; au-dela le handler decoupe)
ENT.SpikeDelay = 0.07  -- echelonnement entre deux piques d'une ligne (ancien timer.Simple par pique)
ENT.SpikeLife  = 4     -- duree de vie d'une pique (ancien SafeRemoveEntityDelayed 4 s)

-- Noms d'accesseurs precalcules : jamais de concatenation dans un Think.
ENT.SpikePosGet = {}; ENT.SpikePosSet = {}
ENT.SpikeYawGet = {}; ENT.SpikeYawSet = {}
for i = 1, ENT.MaxSpikes do
    ENT.SpikePosGet[i] = "GetSpikePos" .. i; ENT.SpikePosSet[i] = "SetSpikePos" .. i
    ENT.SpikeYawGet[i] = "GetSpikeYaw" .. i; ENT.SpikeYawSet[i] = "SetSpikeYaw" .. i
end

function ENT:SetupDataTables()
    self:NetworkVar("Int",   0, "SpikeCount")
    self:NetworkVar("Int",   1, "FxIndex")    -- pique (1..n) qui porte l'effet lourd, 0 = aucune
    self:NetworkVar("Float", 0, "StartTime")  -- CurTime() d'apparition de la 1re pique
    for i = 1, self.MaxSpikes do
        self:NetworkVar("Vector", i - 1, "SpikePos" .. i)
        self:NetworkVar("Float",  i,     "SpikeYaw" .. i)
    end
end

