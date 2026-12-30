-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_ntc_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- NATURES V2 : HIDEN RAITON, CAGE DE FOUDRE (kit de Toshi du 10/12, 12/12/2026).
--
-- Le moteur du kit (ancien lua/autorun/ark_nt_init.lua) charge la cage d'origine (Raiton_11) dans un runtime qui emule
-- son moteur. Charge par le socle (N.KITS.Raiton, modes 1 et 2), jamais par autorun. Changements d'integration :
--   · globale ARK_NT -> ARK_NTC et dossier lua/ark_nt/ -> lua/ark_ntc/ : ark_minato et ark_toshi lisent ARK_NT s'il
--     existe (camera, sons) et auraient change de comportement ; les chemins de sons « ark_nt/... » ne changent pas ;
--   · ni arme de test, ni commandes, ni demande de lancement par un client : la barre de combat est la seule porte
--     (ark_nv2/raccords/sv_raiton_cage.lua : chakra, recharge, cibles, degats, controles, signes V2) ;
--   · signes du kit (sh_ark_nt_mudras.lua) non charges : ceux de la V2 (ARK_MUDRAS_NV2, Raiton HIDEN, 7 signes) ;
--   · crochets du moteur poses seulement pendant une cage (sh_ark_ntc_veille.lua).

ARK_NTC = ARK_NTC or {}

local function Partage(f)
    if SERVER then AddCSLuaFile(f) end
    include(f)
end
local function Serveur(f)
    if SERVER then include(f) end
end
local function Client(f)
    if SERVER then AddCSLuaFile(f) else include(f) end
end
-- Sources d'origine que le moteur transpile, cote client aussi. Un client de serveur DEDIE ne relit pas par file.Read
-- un fichier recu par AddCSLuaFile (prod 12/12 17:40 : « fichier introuvable : ark_ntc/nanos/sh_skill.lua ») : il
-- recoit des modules generes (ark_ntc/sources/, « return [=[ source ]=] », noms en minuscules), lus par include des
-- deux cotes (ARK_NTC.LireSource). Generateur et controle : natures_lab/outils/generer_sources_ntc.py, jamais a la main.
ARK_NTC.SOURCES = {
    ["ark_ntc/nanos/sh_skill.lua"]  = "ark_ntc/sources/nanos_sh_skill.lua",
    ["ark_ntc/nanos/skill.lua"]     = "ark_ntc/sources/nanos_skill.lua",
    ["ark_ntc/nanos/baseskill.lua"] = "ark_ntc/sources/nanos_baseskill.lua",
    ["ark_ntc/natures/Raiton.lua"]  = "ark_ntc/sources/natures_raiton.lua",
}
if SERVER then
    for _, m in pairs(ARK_NTC.SOURCES) do AddCSLuaFile(m) end
end

Partage("ark_ntc/sh_ark_nt_config.lua")
Partage("ark_ntc/sh_ark_nt_extrait.lua")    -- liste blanche : cage de foudre seule
Partage("ark_ntc/sh_ark_nt_ue.lua")
Partage("ark_ntc/sh_ark_nt_classe.lua")
Partage("ark_ntc/sh_ark_nt_reseau.lua")
Partage("ark_ntc/sh_ark_nt_env.lua")
Partage("ark_ntc/sh_ark_nt_assets.lua")
Partage("ark_ntc/sh_ark_nt_resolution.lua")
Partage("ark_ntc/sh_ark_nt_acteur.lua")
Partage("ark_ntc/sh_ark_nt_perso.lua")
Partage("ark_ntc/sh_ark_nt_geo.lua")
Partage("ark_ntc/sh_ark_nt_mouvement.lua")
Partage("ark_ntc/sh_ark_nt_blueprints.lua")
Serveur("ark_ntc/sv_ark_nt_effets.lua")
Serveur("ark_ntc/sv_ark_nt_hitbox.lua")
Serveur("ark_ntc/sv_ark_nt_acteurs.lua")
Client("ark_ntc/cl_ark_nt_client.lua")
Client("ark_ntc/cl_ark_nt_blueprints.lua")
Client("ark_ntc/cl_ark_nt_hud.lua")
Client("ark_ntc/cl_ark_nt_prechargement_tbl.lua")   -- ressources par jutsu (genere)
Client("ark_ntc/cl_ark_nt_prechargement.lua")       -- prechargement du kit (anti-gel du 1er lancer)
Partage("ark_ntc/sh_ark_nt_chargement.lua")
Serveur("ark_ntc/sv_ark_nt_lancer.lua")

-- anims des natures (comme le kit) : modele d'anims ajoute EN DERNIER aux modeles des auto-attaques et durees des sequences
-- inconnues. Au chargement du socle (« ! » en tete), ARK_AA (ark_minato) n'est pas encore la : sans effet, comme a l'essai du kit.
if ARK_AA and ARK_AA.Config and ARK_AA.Config.MODELES_ANIM then
    local l, m = ARK_AA.Config.MODELES_ANIM, ARK_NTC.Config.MODELE_ANIMS
    local present = false
    for _, x in ipairs(l) do if x == m then present = true end end
    if not present then table.insert(l, m) end
end
if ARK_AA and ARK_NTC.Assets and ARK_NTC.Assets.DUREES then
    ARK_AA.DureeSeq = ARK_AA.DureeSeq or {}
    for seq, d in pairs(ARK_NTC.Assets.DUREES) do
        if ARK_AA.DureeSeq[seq] == nil then ARK_AA.DureeSeq[seq] = d end
    end
end

-- en dernier : les crochets du moteur sont gardes puis retires, poses de nouveau pendant une cage
Partage("ark_ntc/sh_ark_ntc_veille.lua")
ARK_NTC.Veille.Capturer()

