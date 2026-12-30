-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_epee_brume.lua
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

SWEP.Base = "ark_swep_base_kenjutsu"
SWEP.PrintName = "Pipe"
-- Le modele en main etait reste sur celui de l'Epee de la Flamme (copier-coller
-- du SWEP voisin) : le joueur ne voyait donc jamais sa pipe. On pointe le
-- modele de l'objet lui-meme (item pipe_a_brume, meme .mdl que le modele porte
-- dans le dos).
SWEP.WorldModel = "models/slayn/arkaia/arkaia_smoke_pipe/arkaia_smoke_pipe.mdl"
SWEP.Spawnable = true
SWEP.Damage = 45

