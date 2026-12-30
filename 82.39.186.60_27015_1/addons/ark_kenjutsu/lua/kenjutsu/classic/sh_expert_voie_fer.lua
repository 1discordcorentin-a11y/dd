-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_expert_voie_fer.lua
-- ═══════════════════════════════════════════════════════════════
--  VOIE DU FER — ce que le serveur et le client partagent
-- ═══════════════════════════════════════════════════════════════
--
-- La vitesse ne se joue PLUS dans le pas de mouvement : elle passe par les
-- couches de vitesse du serveur (sv_expert_voie_fer.lua), qui reglent la
-- vitesse de course repliquee. Le client la predit sans rien recevoir de plus.
-- Le multiplicateur d'ici ne relevait qu'un plafond, et en jeu on n'allait pas
-- plus vite (4 octobre 2026).
--
-- Charge APRES sh_expert.lua.

local K = ARK_KEN_CLASSIC
if not K or not K.Expert then return end
local X = K.Expert

X.VoieFer = X.VoieFer or {}
local V = X.VoieFer

-- joueur -> multiplicateur de vitesse, tant que la voie est allumee. Garde
-- pour l'affichage et les messages ; il ne pilote plus le mouvement.
V.Vitesse = V.Vitesse or {}

-- Le serveur redit l'etat chaque seconde a ceux qui voient le porteur ; un
-- client qui n'entend plus rien pendant TTL secondes oublie l'aura seul
-- (porteur sorti du champ, message perdu, arret manque).
V.Renouvellement = 1
V.TTL = 2.5

-- Rechargement a chaud : l'ancien multiplicateur ne doit pas rester branche.
hook.Remove("SetupMove", "ArkaiaKenExpertVoieFerVitesse")

