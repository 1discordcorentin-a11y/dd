-- oink.industries
-- lua source: addons/lp_incendies/lua/autorun/lp_incendies_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_incendies — sapeurs-pompiers et incendies (27/10/2026)

    2.0 (31/12/2026) : LE FEU EST FAIT MAISON. Un foyer a une chaleur, grossit, se propage selon
    la matière du sol, s'épuise seul, et s'éteint avec le matériel du dev (addon bspp_lance :
    lances, mousse, extincteurs) comme avec les anciens outils. Voir sh_feu.lua, sv_moteur.lua,
    sv_eau.lua, cl_feu.lua.

    « DarkRP Fire System » 2.7.5 + « Weapons DLC » 1.4.8 (Crap-Head, GModStore) restent installés
    pour leurs armes (Molotov, grenades, extincteur, hache) ; leurs fichiers ne sont PAS modifiés.
    Leur entité « fire » est remplacée par la nôtre, sous le même nom de classe.
      - performances : aucun Think par foyer, un seul minuteur pour tous, foyers envoyés seulement
        aux joueurs qui peuvent les voir, effets à budget partagé chez le joueur, plafonds ;
      - départs de feu (sv_departs) : seulement s'il y a des pompiers en service ; aucun appel
        automatique, ce sont les joueurs qui préviennent le 18 (lp_telephone) ;
      - pompiers = catégorie DarkRP « Sapeurs-pompiers » ; métier Pyromane (incendies volontaires) ;
      - véhicules lp_glide qui explosent : chance de prendre feu ;
      - prime d'intervention à la banque ; journal ; commandes du staff (allumer / éteindre).

    2.1 (31/12/2026) : si « vFire - Dynamic Fire » (Workshop 1525218777) est installé sur le serveur, les
    flammes sont les siennes et lp_incendies l'encadre sans toucher à ses fichiers (sv_vfire.lua, cl_vfire.lua) :
    mêmes incendies, mêmes plafonds, mêmes règles d'extinction. Sans vFire, rien ne change : feu maison de la 2.0.

    2.2 (01/01/2027) : l'ancienne lance « fire_hose » n'est plus distribuée (sv_compat.lua) ; allumer et éteindre un
    feu sont ouverts à tout le staff, avec des tailles toutes faites (!feu grand, !feu enorme : sv_staff.lua) ; plus de
    plafond de nombre avec vFire (« pas de limite de propagation »), reste un garde-fou contre le plantage du serveur
    (LPInc.Sature, sv_departs.lua) et un frein de secours (lp_feu_plafond) ; le feu maison, sans vFire, garde les
    plafonds de la 2.1 (Config.Feux.Maison) ; feux de véhicules pour tous les véhicules Glide, flammes sur l'épave
    avec vFire.

    Dépendances : DarkRP, DarkRP Fire System (+ Weapons DLC conseillé), lp_core.
    Facultatives : lp_economie (banque), lp_telephone (appels 18), lp_glide v176 (feux de véhicules).
---------------------------------------------------------------------------]]
LPInc = LPInc or {}
LPInc.Version = "2.2.0"   -- 01/01 : ancienne lance retirée, feux du staff (tailles), plus de plafond de propagation, feux de véhicules Glide

local base = "lp_incendies/"
AddCSLuaFile(base .. "sh_interventions.lua")
AddCSLuaFile(base .. "cl_interventions.lua")
for _, f in ipairs({ "sh_config.lua", "sh_base.lua", "sh_feu.lua", "sh_lance.lua", "sh_darkrp.lua", "sh_traduction.lua", "cl_feu.lua", "cl_vfire.lua" }) do
    AddCSLuaFile(base .. f)
end
include(base .. "sh_config.lua")
include(base .. "sh_base.lua")
include(base .. "sh_feu.lua")
include(base .. "sh_lance.lua")
include(base .. "sh_darkrp.lua")
include(base .. "sh_traduction.lua")
include(base .. "sh_interventions.lua")

if SERVER then
    local function chargerServeur(dernier)
        if LPInc.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            if dernier then
                ErrorNoHalt("[lp_incendies] lp_core est introuvable : incendies désactivés.\n")
                -- Sans notre couche, vFire met le feu à chaque Ignite et à chaque explosion, sans plafond ni durée.
                -- Dans ce cas plus aucun feu de vFire ne naît (en mémoire seulement : rien n'est écrit chez lui).
                if vFireInstalled == true and isfunction(CreateVFire) and not LPInc.VFireCoupe then
                    LPInc.VFireCoupe = true
                    CreateVFire = function() return nil end
                    ErrorNoHalt("[lp_incendies] vFire est installé mais ne peut pas être encadré : ses feux sont coupés jusqu'au retour de lp_core.\n")
                end
            end
            return
        end
        LPInc.ServeurCharge = true
        include(base .. "sv_compat.lua")
        include(base .. "sv_moteur.lua")
        include(base .. "sv_eau.lua")
        include(base .. "sv_departs.lua")
        include(base .. "sv_vfire.lua")
        include(base .. "sv_lieux.lua")
        include(base .. "sv_staff.lua")
        include(base .. "sv_interventions.lua")
        LPInc.EnregistrerFeu()
    end
    -- lp_core déjà là : tout de suite ; sinon au démarrage du mode de jeu, et de toute façon par minuteur
    -- (un hook de démarrage peut ne jamais être appelé si un autre addon coupe la chaîne : incident du 30/12)
    chargerServeur()
    hook.Add("Initialize", "LPInc.Serveur", function() chargerServeur() end)
    for i, delai in ipairs({ 0, 1, 5, 15 }) do
        timer.Simple(delai, function() chargerServeur(i == 4) end)
    end
else
    include(base .. "cl_feu.lua")
    include(base .. "cl_vfire.lua")
    include(base .. "cl_interventions.lua")
end

-- Notre foyer prend la classe « fire » (sh_feu.lua). Celle de l'addon acheté, chargée après lua/autorun, est
-- refusée par le hook PreRegisterSENT ; par précaution l'inscription est refaite au démarrage du mode de jeu
-- et par minuteur (puis toutes les 30 s par le moteur). Elle ne fait rien quand la nôtre est déjà en place.
-- Aucun de ces hooks ne rend de valeur.
LPInc.EnregistrerFeu()
hook.Add("Initialize", "LPInc.Feu", function() LPInc.EnregistrerFeu() end)
hook.Add("InitPostEntity", "LPInc.Feu", function() LPInc.EnregistrerFeu() end)
for _, delai in ipairs({ 0, 1, 5, 15, 60 }) do
    timer.Simple(delai, function() LPInc.EnregistrerFeu() end)
end

