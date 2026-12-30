-- oink.industries
-- lua source: addons/ark_mannequins/lua/entities/ark_mannequin_fixe/shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Mannequin d'entrainement fixe. Le coureur (ark_mannequin_coureur) en derive.
-- Fichier d'entite : un redemarrage du serveur est necessaire a chaque
-- modification.

-- UN VRAI PNJ (`ai`), comme le boss ours et le guerisseur. Plus de la moitie
-- des techniques du serveur choisissent leurs cibles par `IsPlayer() or
-- IsNPC()`. Une entite `base_anim` ne peut pas y repondre : le metatable
-- Entity est consulte AVANT la table de l'entite (garrysmod/lua/includes/
-- extensions/entity.lua, meta:__index), si bien qu'un `ENT:IsNPC()` n'est
-- jamais appele — c'est ce qu'a vecu le boss (« IsNPC: false »). En `ai`,
-- IsNPC() est NATIF et vrai, et les methodes reservees aux PNJ que ces
-- techniques appellent existent. Son IA n'est pas utilisee : capacites
-- videes, etat SCRIPT, c'est notre Think qui le pilote.
ENT.Type           = "ai"
ENT.Base           = "base_ai"
ENT.PrintName      = "Mannequin immobile"
ENT.Author         = "Arkaia"
ENT.Spawnable      = true
ENT.Category       = "Arkaïa - Entraînement"
ENT.AdminOnly      = false   -- la regle du serveur (staff) et la permission entity_spawner decident

-- PAS d'AutomaticFrameAdvance : un PNJ fait avancer ses animations lui-meme
-- (le cumul les jouait a double vitesse, lecon du boss). On pose la sequence
-- (ResetSequence, SetCycle, SetPlaybackRate), le moteur fait le reste.

-- Marque lue par le core (brulure, controles, ralentissements) et par les
-- moteurs de techniques partages : « cible d'entrainement, a traiter comme une
-- victime ». Posee dans la classe : vraie des la creation.
ENT.ArkMannequinCible = true

-- ── CONTRAT « CIBLE DE JUTSU » ──────────────────────────────────────────────
-- Les jutsu vises parcourent `ARK_JutsuTargetPool()` et appellent `Alive()` sur
-- chaque candidat. Le mannequin n'a pas de points de vie : toujours vivant.
function ENT:Alive()
    return true
end

-- LES CONTROLES VALENT SUR LUI. Le core (ARK_CC, ARK_ApplySlow) tient son etat
-- comme celui d'un joueur ; ces methodes sont celles que le core et les
-- techniques appellent sur une cible joueur. Elles ne neutralisent plus rien :
--  - Ark_Stun : le chemin d'etourdissement du joueur, ramene a ARK_CC (memes
--    durees, memes vetos, meme fin) ;
--  - Freeze : un gel tenu par la technique, jusqu'a ce qu'elle le leve ;
--  - Set/GetWalkSpeed, Set/GetRunSpeed : la vitesse que le core calcule a
--    partir des couches de ralentissement (ARK_RecalculateFinalSpeed) ; le
--    coureur court a la vitesse que le core lui donne.
function ENT:Ark_Stun(duree, auteur)
    if SERVER and ARK_CC and ARK_CC.Add then ARK_CC.Add(self, "stun", "ark_stun", duree, auteur) end
end
function ENT:Freeze(oui) self.ArkGele = oui and true or nil end
function ENT:SetWalkSpeed(v) self.ArkVitesseMarche = tonumber(v) end
function ENT:SetRunSpeed(v) self.ArkVitesseCourse = tonumber(v) end
function ENT:GetWalkSpeed() return self.ArkVitesseMarche or 200 end
function ENT:GetRunSpeed() return self.ArkVitesseCourse or 400 end
function ENT:ChatPrint() end
function ENT:Nick() return "Mannequin" end

-- L'ETAT REPLIQUE : la serie de coups en cours, en trois nombres. Ce sont des
-- variables d'ENTITE : elles partent dans l'instantane normal, seulement vers
-- les clients qui ont le mannequin dans leur PVS, seulement quand un coup les
-- change (deux nombres par coup). Pas de message, pas de diffusion, rien par
-- tick : la remise a 0 apres 5 s, le client la deduit seul de l'horloge.
function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Total")
    self:NetworkVar("Float", 1, "SerieDebut")
    self:NetworkVar("Float", 2, "DernierCoup")
end

--- La serie a l'instant `now` : son total et ses degats par seconde, ou 0, 0
--- si elle est retombee (plus de 5 s sans coup). Le meme calcul des deux
--- cotes : le serveur s'en sert pour savoir s'il ouvre une serie, le client
--- pour l'afficher.
function ENT:Serie(now)
    local M = ARK_MANNEQUINS
    local total = self:GetTotal()
    local dernier = self:GetDernierCoup()
    -- `dernier > now` : une serie restauree d'une autre session (PermaProps remet les
    -- variables d'entite au restore, horloge d'avant le redemarrage) : retombee.
    if total <= 0 or now - dernier > M.SERIE_PAUSE or dernier > now then return 0, 0 end
    local duree = math.max(M.DPS_DUREE_MIN, dernier - self:GetSerieDebut())
    return total, total / duree
end

