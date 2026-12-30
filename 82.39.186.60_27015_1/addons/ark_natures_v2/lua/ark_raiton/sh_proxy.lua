-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_raiton/sh_proxy.lua
-- Raiton (Arkaia) : donnees partagees du proxy d'animation et des greffes.
--
-- Les sequences arkaia_storm_<tech>_* ne sont dans aucun modele joueur : chacune vit
-- dans le modele d'anims de sa technique (models/slayn/arkaia/arkaia_raiton/anims/
-- arkaia_storm_<tech>.mdl, squelette ValveBiped des extensions wOS, 57 os,
-- $bonemerge sur tous les os), declare par lua/ark_raiton/anims/<tech>.lua
-- (E.AjouterAnims) et joue chez les clients par proxy (cl_proxy_anim.lua).
--
-- Greffes : modeles poses en EF_BONEMERGE sur le joueur (ou sur son corps proxy
-- quand il est affiche), ex. Fukasaku et Shima sur les epaules a l'eveil de Jiraiya.

local E = ARK_RAITON

E.NET_ETAT    = "ArkRaiton_Etat"       -- etat complet d'un joueur (anim proxy + greffes)
E.NET_REPRISE = "ArkRaiton_Reprise"    -- client -> serveur : redemande l'etat d'un joueur (PVS, arrivee)

E.PROXY_FONDU_ENTREE = 0.15
E.PROXY_FONDU_SORTIE = 0.25
-- 26/10 (avis user : « les animations doivent s'enchainer de facon fluide, pas de saut de pose ») : sequences one-shot dont
-- la POSE FINALE est TENUE puis fondue vers la pose reelle du joueur APRES la fin (duree en s), au lieu d'un fondu pris sur
-- les dernieres images (qui coupait la fin de l'anim : « Yugito repasse debout d'un coup »). Optionnel, par sequence :
-- E.PROXY_TENIR_FIN[seq] = 0.45 (les techniques s'inscrivent ; sans entree : comportement d'avant, A et B inchanges).
E.PROXY_TENIR_FIN = E.PROXY_TENIR_FIN or {}
E.GREFFES_MAX = 4

if SERVER then
    util.AddNetworkString(E.NET_ETAT)
    util.AddNetworkString(E.NET_REPRISE)
end

