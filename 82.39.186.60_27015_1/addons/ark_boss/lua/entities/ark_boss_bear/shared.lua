-- oink.industries
-- lua source: addons/ark_boss/lua/entities/ark_boss_bear/shared.lua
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

AddCSLuaFile()

-- VRAI NPC, comme npc_antlionguardian — et comme npc_ark_healer dans ce repo.
--
-- C'est ce qui règle d'un coup ce que trois approches successives n'ont pas su
-- faire proprement :
--   • IsNPC() est NATIF et vrai. En base_anim il fallait l'usurper, et
--     l'override ne prenait pas (ark_boss_hittest affichait « IsNPC: false ») :
--     le boss était trouvé partout puis rejeté au dernier filtre, d'où zéro
--     dégât côté dôme de feu et compagnie.
--   • la collision joueur↔NPC est gérée par le MOTEUR, qui sait pousser un
--     joueur hors d'un NPC. C'est exactement pour ça qu'on ne reste jamais
--     coincé dans un antlion guardian.
--   • les traces de tir touchent les HITBOX du modèle, pas une boîte inventée.
--
-- On ne se sert PAS de son IA : pas de navmesh sur la map. Capacités vidées,
-- état NPC_STATE_SCRIPT, et c'est notre Think qui le pilote.
ENT.Type      = "ai"
ENT.Base      = "base_ai"
ENT.PrintName = "Ours — Boss"
ENT.Category  = "Arkaïa | Boss"
ENT.Spawnable = false
ENT.AdminOnly = true

-- Surtout PAS AutomaticFrameAdvance : un NPC fait avancer ses animations
-- lui-même. Le cumul faisait tourner les séquences à double vitesse.

-- Nom affiche par l'ecran de mort (« Tue par l'Ours » plutot que « un NPC »).
ENT.ArkBossDisplayName = "l'Ours"

ENT.STATE_SLEEP  = 0
ENT.STATE_WAKE   = 1
ENT.STATE_COMBAT = 2
ENT.STATE_POISE  = 3   -- aplomb rompu : fenêtre de punition
ENT.STATE_DEAD   = 4
ENT.STATE_RETURN = 5

function ENT:SetupDataTables()
    -- DTVars et pas NWVars : gratuit, et filtré par le PVS. La barre de vie du
    -- client lit directement là-dedans.
    self:NetworkVar("Int",    0, "BossState")
    self:NetworkVar("Int",    1, "BossHealth")
    self:NetworkVar("Int",    2, "BossMaxHealth")
    self:NetworkVar("Bool",   0, "Enraged")
    self:NetworkVar("Entity", 0, "BossTarget")
end

-- Fait passer le boss pour un NPC auprès du reste du projet. Sans ça, les
-- dizaines d'entités de jutsu qui filtrent sur `IsPlayer() or IsNPC()` le
-- traverseraient sans lui faire le moindre dégât. Même choix que ark_invocation_enma.
-- Contrat « cible de jutsu » : les acquisitions appellent Alive() sur leurs
-- candidats, et les effets appliquent des CC. Vivant = attaquable ; les CC
-- sont des no-op — il est ciblable comme un joueur, mais insensible à tout
-- contrôle, comme demandé. Les dégâts, eux, passent par ArkDamageableSummon.
-- Un NPC a déjà Alive(), mais il se base sur ses PV moteur. On l'aligne sur
-- l'état du boss pour que les acquisitions de cible cessent pendant sa mort et
-- son retour.
function ENT:Alive()
    local st = self:GetBossState()
    return st ~= self.STATE_DEAD and st ~= self.STATE_RETURN and self:GetBossHealth() > 0
end

function ENT:Ark_Stun() end
function ENT:Freeze() end
function ENT:SetWalkSpeed() end
function ENT:SetRunSpeed() end
function ENT:GetWalkSpeed() return 0 end
function ENT:GetRunSpeed() return 0 end
function ENT:ChatPrint() end

function ENT:IsAwake()
    local s = self:GetBossState()
    return s == self.STATE_COMBAT or s == self.STATE_WAKE or s == self.STATE_POISE
end

