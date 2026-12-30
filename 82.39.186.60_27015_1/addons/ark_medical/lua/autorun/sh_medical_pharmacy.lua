-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_pharmacy.lua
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

-- ============================================================================
--  ARK_MEDICAL — la pharmacie
--
--  Dix-huit références qui se prennent vraiment : un cachet contre la douleur,
--  une ampoule contre le poison, une perfusion qu'on pose au lit. Chacune est
--  un objet d'inventaire ordinaire — elle s'achète, se donne, se pose au sol,
--  et se consomme depuis le sac.
--
--  Le catalogue vit ICI, en partagé : le client en a besoin pour dessiner la
--  case et le menu, le serveur pour appliquer l'effet. Les effets eux-mêmes
--  sont dans sv_medical_pharmacy.lua — une table de données ne doit pas savoir
--  soigner.
-- ============================================================================

ARK_MEDICAL = ARK_MEDICAL or {}
ARK_MEDICAL.Pharmacie = ARK_MEDICAL.Pharmacie or {}

local ICONE = "slayn/arkaia/arkaia_pharmacie/"

-- Le prix d'achat de l'hôpital, la taille d'un carton et le quai de livraison
-- vivent dans sh_medical_config.lua (bloc `pharmacy`) : un seul endroit pour
-- les régler, sinon le bureau affiche un chiffre et la caisse en débite un
-- autre.

--  effet     : ce que ça fait (traité par sv_medical_pharmacy)
--  puissance : PV, chakra, ou pourcentage selon l'effet
--  duree     : secondes, pour ce qui s'étale dans le temps
--  ordonnance: ne se vend pas librement au comptoir
ARK_MEDICAL.Pharmacie.Catalogue = {
    { id = "ark_med_pansement",    nom = "Pansement adhesif",       icone = "arkaia_med_15",
      prix = 150,  effet = "desinfection", puissance = 100,
      desc = "Pour une coupure d'entrainement ou une eraflure. Nettoie et referme, rien de plus." },

    { id = "ark_med_gaze",         nom = "Rouleau de gaze",         icone = "arkaia_med_05",
      prix = 250,  effet = "regen_pv",     puissance = 18,  duree = 20,
      desc = "Bande de coton serree autour de la plaie. Comprime le saignement et rend un peu de sante." },

    { id = "ark_med_antiseptique", nom = "Alcool antiseptique",     icone = "arkaia_med_18",
      prix = 350,  effet = "desinfection", puissance = 100,
      desc = "Flacon du comptoir. Nettoie plaies et instruments, evite l'infection." },

    { id = "ark_med_cachet",       nom = "Cachets antalgiques",     icone = "arkaia_med_20",
      prix = 400,  effet = "anti_douleur", puissance = 100, duree = 120,
      desc = "Deux gelules contre la douleur. Fait oublier une jambe abimee un moment." },

    { id = "ark_med_baume",        nom = "Baume de brulure",        icone = "arkaia_med_24",
      prix = 600,  effet = "anti_douleur", puissance = 100, duree = 45,
      desc = "Pommade epaisse a etaler sur une plaie a vif. Endort la douleur." },

    { id = "ark_med_pastilles",    nom = "Pastilles gastriques",    icone = "arkaia_med_10",
      prix = 700,  effet = "antidote",     puissance = 50,
      desc = "Contre les poisons avales et les nausees. Calme un empoisonnement leger." },

    { id = "ark_med_pilule_sang",  nom = "Pilule de sang",          icone = "arkaia_med_03",
      prix = 900,  effet = "soin_pv",      puissance = 25,
      desc = "Comprime rouge pris apres une perte de sang. Remet le shinobi debout." },

    { id = "ark_med_antibio",      nom = "Blister d'antibiotique",  icone = "arkaia_med_23",
      prix = 950,  effet = "regen_pv",     puissance = 45,  duree = 60,
      desc = "Remis a la sortie de consultation. Referme lentement une blessure mal soignee." },

    { id = "ark_med_sirop",        nom = "Sirop d'herbes",          icone = "arkaia_med_37",
      prix = 1200, effet = "regen_pv",     puissance = 60,  duree = 30,
      desc = "Potion verte de l'arriere-boutique. Se boit d'un trait et referme les plaies." },

    { id = "ark_med_fortifiant",   nom = "Capsules fortifiantes",   icone = "arkaia_med_09",
      prix = 1300, effet = "stimulant",    puissance = 15,  duree = 90,
      desc = "Pour les longues gardes. Coupe la fatigue et relance un peu de chakra." },

    { id = "ark_med_ampoule",      nom = "Ampoules anti-poison",    icone = "arkaia_med_06",
      prix = 1600, effet = "antidote",     puissance = 100,
      desc = "Verre ambre a casser puis aspirer. Neutralise une toxine, meme tenace." },

    { id = "ark_med_injecteur",    nom = "Auto-injecteur d'urgence", icone = "arkaia_med_45",
      prix = 2200, effet = "soin_pv",      puissance = 60,
      desc = "Dose unique utilisable a une main, en pleine mission." },

    { id = "ark_med_traitement_maladie", nom = "Traitement antifievre", icone = "arkaia_med_33",
      prix = 3500, effet = "antidote_maladie", puissance = 100, ordonnance = true,
      desc = "Cure complete contre la fievre du gaz. Sans effet sur un patient sain : il garde sa dose." },

    { id = "ark_med_serum_chakra", nom = "Serum de chakra",         icone = "arkaia_med_07",
      prix = 2500, effet = "regen_chakra", puissance = 80,  ordonnance = true,
      desc = "Seringue de serum vert. Relance les reserves d'un ninja vide." },

    { id = "ark_med_anesthesiant", nom = "Anesthesiant lent",       icone = "arkaia_med_32",
      prix = 2600, effet = "sommeil",      puissance = 100, duree = 240, ordonnance = true,
      desc = "Pousse lentement avant une operation : le corps ne encaisse plus l'echec." },

    { id = "ark_med_cure",         nom = "Cure de convalescence",   icone = "arkaia_med_04",
      prix = 3000, effet = "convalescence", puissance = 35, ordonnance = true,
      desc = "Prescrite apres une operation ratee. Ecourte le repos force." },

    { id = "ark_med_fioles_bleues", nom = "Fioles de serum bleu",   icone = "arkaia_med_42",
      prix = 3200, effet = "regen_chakra", puissance = 140, duree = 30, ordonnance = true,
      desc = "Preparation du laboratoire. Restitue le chakra par paliers." },

    { id = "ark_med_perfusion",    nom = "Poche de perfusion",      icone = "arkaia_med_48",
      prix = 4000, effet = "regen_pv",     puissance = 120, duree = 60, ordonnance = true,
      desc = "Se pose au lit sur un blesse grave. Rehydrate et soigne longtemps." },

    { id = "ark_med_fiole_double", nom = "Remede a deux composants", icone = "arkaia_med_49",
      prix = 4200, effet = "soin_pv",      puissance = 120, ordonnance = true,
      desc = "Deux compartiments a melanger juste avant l'injection. Le soin le plus lourd." },
    -- LE BOCAL D'YEUX SAINS. Ce n'est pas un remede : il ne se prend pas et ne
    -- se remet pas au patient, il se GREFFE, au bloc, dans une orbite vide
    -- (sv_medical_oeil). Il passe par la pharmacie parce que c'est elle qui
    -- fournit l'hopital : commande au bureau, carton au quai, boite au sac.
    { id = "ark_med_bocal_yeux",   nom = "Bocal d'yeux sains",      icone = "arkaia_med_21",
      prix = 2400, effet = "greffe",       puissance = 0,   ordonnance = true, greffe = true,
      desc = "Un oeil ordinaire conserve pour la greffe. Rend la vue a une orbite vide, au bloc." },

    -- LA DECOUVERTE DE RINKO SUIKO (projet de recherche mene a 100/100, mis en
    -- jeu le 22/11/2026). Un liquide qui fige le chakra quelques minutes, et
    -- son remede. Les effets vivent dans sv_medical_inhibiteur.lua.
    --
    --  chef_seul : seul le chef de l'hopital le commande — c'est l'autorisation
    --              des autorites medicales que demandait le projet.
    --  action    : se fait boire a la personne en face, si elle est maitrisee
    --              (menottes, garde a vue, a terre, portee, endormie, alitee).
    --  modele    : la vraie fiole (article 9) — au sol, et en main pendant la
    --              gorgee ou le geste (cl_medical_fiole.lua).
    { id = "ark_med_inhibiteur",   nom = "Inhibiteur de chakra",    icone = "arkaia_med_51",
      prix = 5200, effet = "inhibiteur",   puissance = 100, ordonnance = true, chef_seul = true,
      modele = "models/slayn/arkaia/arkaia_fiole_inhibiteur/arkaia_fiole_inhibiteur.mdl",
      action = { libelle = "Faire boire a la personne en face", message = "ARK_MED_Inhib_Donner" },
      desc = "Liquide violet a boire. Bloque le chakra et les techniques plusieurs minutes. "
          .. "Formule de l'equipe de Rinko Suiko." },

    { id = "ark_med_neutralisant", nom = "Neutralisant de chakra",  icone = "arkaia_med_52",
      prix = 2800, effet = "neutralisant", puissance = 100, ordonnance = true,
      modele = "models/slayn/arkaia/arkaia_fiole_neutralisant/arkaia_fiole_neutralisant.mdl",
      action = { libelle = "Faire boire a la personne en face", message = "ARK_MED_Inhib_Donner" },
      desc = "Remede de l'inhibiteur. Leve le blocage : le chakra revient en quelques secondes. "
          .. "Sans effet sur un ninja sain, qui garde sa dose." },
}

-- ── Les fioles tenues en main ───────────────────────────────────────────────
--
--  Le calage sur l'os ValveBiped.Bip01_R_Hand est CALCULE sur le squelette
--  d'un personnage (pose de reference) : les doigts suivent +X, la ligne des
--  phalanges va de l'auriculaire (+Z) a l'index (-Z), la paume regarde -Y. La
--  fiole se tient droite dans le poing (son haut vers l'index, -Z), etiquette
--  vers l'exterieur, centre devant la paume a la distance de son rayon. Six
--  corrections au panel (med_fiole_*) l'ajustent en jeu sans redemarrer.
--
--  L'index de la liste voyage sur le reseau (4 bits) : on ajoute en fin.
ARK_MEDICAL.Pharmacie.Fioles = {
    { modele = "models/slayn/arkaia/arkaia_fiole_inhibiteur/arkaia_fiole_inhibiteur.mdl",
      pos = Vector(3.0, -2.7, 0), ang = Angle(0, -90, 180) },
    { modele = "models/slayn/arkaia/arkaia_fiole_neutralisant/arkaia_fiole_neutralisant.mdl",
      pos = Vector(3.0, -2.3, 0), ang = Angle(0, -90, 180) },
}
ARK_MEDICAL.Pharmacie.FioleIndex = {}
for i, f in ipairs(ARK_MEDICAL.Pharmacie.Fioles) do
    ARK_MEDICAL.Pharmacie.FioleIndex[f.modele] = i
end

--- Index par identifiant, pour retrouver la fiche d'un médicament en O(1).
ARK_MEDICAL.Pharmacie.Par = {}
for _, m in ipairs(ARK_MEDICAL.Pharmacie.Catalogue) do
    ARK_MEDICAL.Pharmacie.Par[m.id] = m
end

-- ── Prix : le panel d'équilibrage a le dernier mot ──────────────────────────
--
--  Le `prix` ci-dessus est la valeur d'usine. Le panel (categorie « Pharmacie »)
--  peut la remplacer à chaud, et son override est diffusé aux clients : les deux
--  côtés lisent donc le même chiffre par ce seul chemin. Ne jamais lire `m.prix`
--  directement ailleurs — le bureau afficherait un tarif que la caisse ne
--  débiterait pas.

--- Prix catalogue d'un médicament, override du panel compris.
function ARK_MEDICAL.Pharmacie.Prix(m)
    if not m then return 0 end
    local v = ARK_E and ARK_E("med_" .. tostring(m.id) .. "_prix")
    v = tonumber(v) or tonumber(m.prix) or 0
    return math.max(0, math.Round(v))
end

--- Réglages de livraison : panel d'abord, config ensuite.
function ARK_MEDICAL.Pharmacie.Reglage(cle, defaut)
    local v = ARK_E and ARK_E("pharma_" .. cle)
    if v == nil then
        local ph = ARK_MEDICAL.Config and ARK_MEDICAL.Config.pharmacy
        v = ph and ph[cle]
    end
    return tonumber(v) or defaut
end

-- ── Inscription au catalogue d'objets ───────────────────────────────────────
--
--  Ces objets sont FIXES (contrairement aux ordonnances, qui naissent en jeu) :
--  on les déclare au chargement, des deux côtés, comme n'importe quel objet du
--  serveur. `OnUse` n'est lu que par le serveur — c'est lui qui soigne.

local function Inscrire()
    ArkItemConfig = ArkItemConfig or {}

    for _, m in ipairs(ARK_MEDICAL.Pharmacie.Catalogue) do
        ArkItemConfig[m.id] = {
            name        = m.nom,
            description = m.desc,
            weight      = 0.2,
            rarity      = m.ordonnance and "rare" or "commun",
            stackable   = true,
            -- un bocal d'yeux ne s'avale pas : il attend le bloc
            consommable = not m.greffe,
            price       = ARK_MEDICAL.Pharmacie.Prix(m),
            icon        = ICONE .. m.icone,
            -- lu par la pharmacie et par le bureau : ce qui exige une
            -- ordonnance ne se vend pas au premier venu
            medicament  = m.effet,
            ordonnance  = m.ordonnance or nil,
            -- lu par la chirurgie oculaire : ce bocal se greffe
            greffe_oeil = m.greffe or nil,
            -- clic droit du sac : un geste sur quelqu'un d'autre (l'inhibiteur
            -- et son remede se font boire)
            action      = m.action or nil,
            -- une vraie fiole : posee au sol, on voit le flacon, pas l'icone
            -- (ark_img_cl lit modeleAuSol)
            model       = m.modele or nil,
            modeleAuSol = m.modele and true or nil,
            groundScale = m.modele and 1.6 or nil,
            OnUse = (SERVER and not m.greffe) and function(ply)
                -- Un `false` rendu ici refuse la prise : l'objet reste dans le sac.
                if ARK_MEDICAL_PHARMA and ARK_MEDICAL_PHARMA.Prendre then
                    return ARK_MEDICAL_PHARMA.Prendre(ply, m)
                end
            end or nil,
        }
    end
end

Inscrire()

-- Le catalogue d'objets est reconstruit par d'autres addons au chargement
-- (skins, boutique) : on repasse une fois tout le monde en place, sinon nos
-- dix-huit références disparaissent selon l'ordre des fichiers.
hook.Add("InitPostEntity", "ARK_Med_Pharmacie", function()
    timer.Simple(5, Inscrire)
end)

-- Le `price` du catalogue d'objets est une COPIE du prix : l'hotel des ventes
-- et la boutique le lisent tel quel. Un tarif change au panel d'equilibrage
-- doit donc les rattraper, des deux cotes du reseau.
hook.Add("ARK_BalanceReloaded", "ARK_Med_Pharmacie_Prix", Inscrire)
hook.Add("ARK_EQ_ValuesSynced", "ARK_Med_Pharmacie_Prix", Inscrire)

