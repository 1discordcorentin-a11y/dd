-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ent_yamanaka_pantin/shared.lua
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

-- Geole de Paille — le pantin pose.
--
-- Deux etats, un seul modele :
--   DORMANT  pose dans le monde, le sceau luit sur son front. Solide,
--            destructible, visible de tous.
--   HABITE   le Yamanaka est dedans. Le sceau s'eteint. L'entite devient
--            NON SOLIDE : c'est le corps du lanceur, invisible et place
--            exactement la, qui porte les coups.
-- ───────────────────────────────────────────────────────────────

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Pantin de Paille"
ENT.Author    = "Arkaia"
ENT.Spawnable = false
ENT.AdminOnly = false

-- ───────────────────────────────────────────────────────────────
-- Contrat « cible de jutsu »
-- ───────────────────────────────────────────────────────────────
-- Le pantin doit tomber sous N'IMPORTE QUEL degat. Deux familles d'attaques
-- existent dans le projet, et elles ne se ressemblent pas :
--
--   les coups MOTEUR (balles, melee, explosions) arrivent tout seuls dans
--   ENT:OnTakeDamage des que l'entite est solide ;
--
--   les jutsu VISES, eux, parcourent une liste de candidats et appellent
--   `Alive()` dessus avant de frapper. Sans ces methodes, le pantin n'est
--   meme pas un candidat : ils le traversent sans lui faire une egratignure.
--
-- Meme contrat que le boss et l'invocation Enma : vivant = attaquable, les CC
-- sont des no-op (on ne stun pas une poupee), et seuls les degats portent.
function ENT:Alive()
    return not self.EnDestruction and (self.PV or 0) > 0
end

function ENT:Ark_Stun() end
function ENT:Freeze() end
function ENT:SetWalkSpeed() end
function ENT:SetRunSpeed() end
function ENT:GetWalkSpeed() return 0 end
function ENT:GetRunSpeed() return 0 end
function ENT:ChatPrint() end

function ENT:SetupDataTables()
    -- Repliquer l'ETAT, jamais la fiche complete : le client en deduit tout le
    -- reste (sceau allume ou non, teinte, halo).
    self:NetworkVar("Bool",   0, "Habite")
    self:NetworkVar("Float",  0, "FinVie")
    self:NetworkVar("Entity", 0, "Yamanaka")
end

