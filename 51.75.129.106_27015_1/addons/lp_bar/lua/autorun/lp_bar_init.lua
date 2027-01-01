-- oink.industries
-- lua source: addons/lp_bar/lua/autorun/lp_bar_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_bar 1.1.0 (18/12/2026) — métier Barman
    1.1.0 : modèles du pack Workshop « Liberty Paris - Bar » (caisse, éthylotest, 8 verres) avec repli HL2 ;
            verre tenu dans les mains en 1re personne (gorgée animée) et visible par tous en 3e personne
            (bras levés, verre porté à la bouche) ; éthylotest tenu en main, bras tendu pendant le contrôle.

    Le barman achète son comptoir au F4 (catégorie « Bar ») et l'installe où il veut (Bar-Tabac loué, terrasse…).
    - Clients (joueurs) : E sur le comptoir → la carte et les prix (lecture seule) ; ils demandent au barman en RP.
    - Barman (1.2.0) : E sur son comptoir → il choisit la boisson et le client (ou « au comptoir »), prépare
      (il reste au comptoir), réassort, prix, ouverture.
    - Le verre préparé est posé sur le comptoir au nom du client ; le client le prend (E) et paie à ce moment-là
      (l'argent va du client au barman). Il boit gorgée par gorgée (clic gauche ; clic droit : poser le verre).
    - Alcool : taux en g/L qui baisse avec le temps ; effets légers à partir de 0,8 g/L. Police : éthylotest
      (lp_ethylotest, ajouté à la dotation police + commissaires de lp_police) → taux affiché à l'agent et au conducteur.
    Aucun PNJ : l'argent ne fait que passer des clients au barman ; le réassort (stock) en retire.

    Dépendances : DarkRP. Facultatives : lp_hud (interface), lp_police (éthylotest dans la dotation), lp_core (journal).
    Commandes : lp_bar_etat (console serveur / superadmin).
---------------------------------------------------------------------------]]
LPBar = LPBar or {}
LPBar.Version = "2.3.6"   -- 29/12 : 2.3.6 soif 100 → 0 en 50 min (40 avant) ; 2.3.5 sans barman en ville, la soif remonte à la vitesse où elle baissait (Config.Soif.Remontee) ; 28/12 : 2.3.4 caisse et station déplaçables au physgun par leur barman (propriétaire, sans collision pendant le portage, figées au lâcher) ; 2.3.3 l'écran de la caisse ne se rouvre plus tout seul chez un client quand le barman s'en sert ; 21/12 : 2.3.2 la soif baisse même sans cuisinier connecté (elle ne passe plus par la règle de la faim) ; 2.3.1 verres servis au milieu du bord côté clients (opposé au barman) ; 2.3.0 : 2.3.0 verre lâché au sol (clic droit), rangé dans le sac (R), pris en appuyant E sur la station, verres toujours droits ; 2.2.0 soif (baisse seulement avec un barman en poste, 100 → 0 en 40 min, dégâts à 0, toutes les boissons désaltèrent) ; 2.1.2 éthylotest visible en 1re personne (porté par la main comme le verre) ; 2.1.1 éthylotest : indique à l'agent la ligne du barème (contravention 0,5-0,8 / délit 0,8+) ; 2.1.0 ivresse nettement visible dès ~3 verres (vision double, tangage, marche de travers, trébuche) ; 2.0.5 icônes F4 « ERROR » en cache reconstruites une fois ; 2.0.4 plateau toujours dessiné à 44 × 68 (même avec l ancien pack), plus de scintillement, objets jamais coupés ; 2.0.3 station agrandie (44 × 68) et objets espacés ; 2.0.2 verre 1re personne porté par la main (calibrage sur l os) ; 2.0.1 prix tapés au pavé de la caisse (écran Gestion) ; 2.0.0 station de préparation à part + caisse tactile (tickets, espèces / carte) + verre en main 1re personne recalé ; 1.3.0 préparation animée ; 1.2.0 le barman prépare tout ; 1.1.1 fichiers client chargés après lp_hud

local base = "lp_bar/"
for _, f in ipairs({ "sh_config.lua", "sh_bar.lua", "sh_profils.lua", "sh_recettes.lua", "sh_sac.lua", "cl_bar.lua", "cl_ivresse.lua", "cl_preparation.lua" }) do AddCSLuaFile(base .. f) end
include(base .. "sh_config.lua")
include(base .. "sh_bar.lua")
include(base .. "sh_profils.lua")     -- 1.3.0 : profils des verres (généré)
include(base .. "sh_recettes.lua")    -- 1.3.0 : recettes de la préparation animée
include(base .. "sh_sac.lua")         -- 2.3.0 : boissons dans le sac à dos
if SERVER then
    include(base .. "sv_bar.lua")
    include(base .. "sv_soif.lua")    -- 2.2.0 : soif (seulement quand un barman est en poste)
else
    -- 1.1.1 : lp_bar_init se charge AVANT lp_hud_init (ordre alphabétique) : LPHud n'existe pas encore ici.
    -- cl_bar.lua s'arrêtait alors tout de suite (sans recevoir LPBar.Menu) → E sur la caisse ne faisait rien.
    -- On charge les fichiers client une fois tous les addons lus.
    LPBar.ClientCharge = nil
    local function client()
        if LPBar.ClientCharge then return end
        LPBar.ClientCharge = true
        include(base .. "cl_bar.lua")
        include(base .. "cl_ivresse.lua")
        include(base .. "cl_preparation.lua")
    end
    if LPHud then client() end   -- rechargement à chaud : lp_hud déjà là
    hook.Add("Initialize", "LPBar.Client", function() timer.Simple(0, client) end)
end

