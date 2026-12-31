-- oink.industries
-- lua source: addons/lp_police/lua/autorun/lp_police_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_police (police nationale, RAID, permis de conduire)

    Contenu de la v1 :
      - grades, temps de service, spécialités, chefs de spécialité, direction
      - menottes, escorte, mise en véhicule, fouille et confiscation
      - PNJ « officier de garde », cellules, écrou, consigne rendue à la sortie
      - barème des infractions, PV, paiement sur place, impayé → cellule
      - permis à points, moniteur d'auto-école
      - tablette (tableau de bord, consultation, barème, effectifs)
    Plus tard : appels 17 (avec le téléphone maison), FPR, carte en direct.

    Dépendances :
      obligatoires : DarkRP, lp_core (base MySQL), lp_personnages (personnage actif)
      interface    : lp_hud (polices, couleurs, actions G, menu C)
      facultatives : lp_moderation (logs « police »), lp_tenues (tenues par spécialité)
    Le nom du dossier (lp_police) assure le chargement après lp_core, lp_hud,
    lp_moderation et lp_personnages (ordre alphabétique des fichiers autorun).
---------------------------------------------------------------------------]]
if not LPCore then
    ErrorNoHalt("[LP:police] lp_core est introuvable : installe l'addon lp_core.\n")
    return
end

LPPolice = LPPolice or {}
LPPolice.Version = "1.22.1"   -- 29/12 : 1.22.1 grade Sous-brigadier supprimé (12 grades PN) ; 1.22.0 refonte des grades (3 commissaires), promotions par les officiers, blacklist du métier, appels 17 à TN750 puis au plus haut gradé, CRS supprimée, Formateur ; 28/12 : 1.21.2 fouille : la drogue cochée est vraiment confisquée (hook pour tous les objets des autres addons) ; 26/12 : 1.21.1 taser de dotation = nc_taser_x26 (à la place de lp_taser, gardé en secours) ; 21/12 : 1.21.0 LBD 40 à l'armurerie (addon lp_lbd ; GPX et plus, commissaires) + hook LPPolice_PeutPrendreArme ; 19/12 : 1.20.2 heures de service visibles à partir de Capitaine ; barème, alcool au volant en deux tranches (0,5-0,8 contravention, 0,8+ délit) + stupéfiants au volant séparés ; 1.20.0, 19/12 : heures de service par agent (page de la tablette réservée à l'état-major) ; 1.19.0, 19/12 : contraventions de stationnement (G sur un véhicule garé, à payer pour le reprendre ; remplace la fourrière) ; 1.18.2, 17/12 : le staff peut supprimer un agent des effectifs (tablette, Effectifs) ; 1.18.1, 16/12 : page Enquêtes ouverte à toute la PJ (plus seulement le Chef PJ) ; 1.18.0, 16/12 : spécialité Police judiciaire (BC et plus, gérée par les officiers PN et le Chef PJ), écrou réservé à l'OPJ, page Enquêtes (dossiers, auditions, photos) ; 1.17.0, 09/12 : crocheter les menottes et forcer la portière d'un véhicule (mini-jeu, menu G, tout joueur libre) ; 1.16.0, 08/12 : contraventions / délits / crimes (cellule réservée aux délits graves et crimes, casier = délits et crimes) ; 1.15.2 : radio, distance « à côté » selon le mode de voix (lp_voix) ; 1.15.1, 08/12 : grade ADS renommé Policier adjoint (PA) ; 1.15.0, 08/12 : armes à feu FA:S 2.0 (dotation, armurerie, arsenal + FAMAS, SG 552, SG 550) ; 1.14.23, 21/11 : cellule et points de permis allégés (1.14.22, 18/11 : effet radio par le module serveur, entendu seulement par la radio (1.14.21 : grades du RAID)

local base = "lp_police/"
local partages = { "sh_config.lua", "sh_bareme.lua", "sh_base.lua", "sh_menottes.lua", "sh_serflex.lua", "sh_crochetage.lua", "sh_dotation.lua", "sh_grappin.lua", "sh_herse.lua", "sh_radar.lua", "sh_pj.lua", "sh_stationnement.lua" }
local clients  = { "cl_ui.lua", "cl_hud.lua", "cl_carriere.lua", "cl_permis.lua", "cl_menottes.lua", "cl_diag.lua", "cl_demandes.lua", "cl_fouille.lua", "cl_ecrou.lua", "cl_pv.lua", "cl_tablette.lua", "cl_fpr.lua", "cl_situation.lua", "cl_panique.lua", "cl_radio.lua", "cl_serflex.lua", "cl_crochetage.lua", "cl_apercu_arme.lua", "cl_armurerie.lua", "cl_radar.lua", "cl_vigipirate.lua", "cl_hierarchie.lua", "cl_pj.lua", "cl_stationnement.lua", "cl_heures.lua" }
local serveurs = { "sv_base.lua", "sv_agents.lua", "sv_blacklist.lua", "sv_permis.lua", "sv_amendes.lua", "sv_menottes.lua",
                   "sv_fouille.lua", "sv_prison.lua", "sv_tablette.lua", "sv_patrouilles.lua", "sv_fpr.lua", "sv_situation.lua", "sv_panique.lua", "sv_radio.lua", "sv_serflex.lua", "sv_crochetage.lua", "sv_dotation.lua", "sv_herse.lua", "sv_belier.lua", "sv_radar.lua", "sv_vigipirate.lua", "sv_remise_zero.lua", "sv_portes_auto.lua", "sv_radio_module.lua", "sv_pj.lua", "sv_stationnement.lua", "sv_heures.lua" }

for _, f in ipairs(partages) do AddCSLuaFile(base .. f) end
for _, f in ipairs(clients) do AddCSLuaFile(base .. f) end

for _, f in ipairs(partages) do include(base .. f) end

if SERVER then
    for _, f in ipairs(serveurs) do include(base .. f) end
else
    for _, f in ipairs(clients) do include(base .. f) end
end

