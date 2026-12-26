-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/shared/30_pieces.lua
--[[----------------------------------------------------------------------------
    LBDH : pièces au choix des véhicules (mode « Équipement » du parc automobile, 29/10).

    Seules les pièces de LOOK sont listées : les « pièces » Gredwitch servent à la destruction
    (tourelle, canon qui disparaissent), les phares sont un état, l'armement des avions ne tirerait
    pas ; tout ça reste hors liste. Relevé des modèles : scratchpad conc/bodygroups.py.

    Par modèle : liste de pièces { bg = nom du bodygroup OU idx = son index (noms en double chez
    Gredwitch), nom, ico (lbdh/parc/<ico>.png), choix = { { v = valeur, nom = texte }, ... } }.
    Le premier choix de la liste est celui proposé d'abord ; sans choix du joueur, rien ne change
    (réglages du parc puis du modèle). Choix gardés par joueur et par classe (PData, sv_parc_pieces).
------------------------------------------------------------------------------]]

RCD.Pieces = {
    -- Vehicule LBDH
    ["models/beeman/rpdm/vehicles/dodge_wc_51.mdl"] = {
        { bg = "Tarp", nom = "Bâche", ico = "bache", choix = { { v = 0, nom = "Sans" }, { v = 1, nom = "Repliée" }, { v = 2, nom = "Montée" } } },
        { bg = "MgMount", nom = "Support de MG", ico = "viseur", choix = { { v = 0, nom = "Sans" }, { v = 1, nom = "Monté" } } },
        { bg = "Winch", nom = "Treuil", ico = "outil", choix = { { v = 0, nom = "Sans" }, { v = 1, nom = "Avec" } } },
        { bg = "SpareWheel", nom = "Roue de secours", ico = "roue", choix = { { v = 0, nom = "Sans" }, { v = 1, nom = "Avec" } } },
        { bg = "Can", nom = "Jerrycan", ico = "bidon", choix = { { v = 0, nom = "Sans" }, { v = 1, nom = "Avec" } } },
    },
    ["models/comradebear/veh/ww2/usa/cckw6x6.mdl"] = {
        { bg = "tarp", nom = "Bâche", ico = "bache", choix = { { v = 0, nom = "Montée" }, { v = 1, nom = "Sans" } } },
        { bg = "chargement", nom = "Chargement", ico = "caisse", choix = { { v = 0, nom = "Vide" }, { v = 1, nom = "Chargé" } } },
        { bg = "outils", nom = "Outils", ico = "outil", choix = { { v = 0, nom = "Sans" }, { v = 1, nom = "Avec" } } },
    },
    ["models/lbdh/vehicules/willys_cod_base.mdl"] = {
        { bg = "bache", nom = "Bâche", ico = "bache", choix = { { v = 0, nom = "Sans" }, { v = 2, nom = "Repliée" }, { v = 1, nom = "Montée" } } },
        { bg = "pare_brise", nom = "Pare-brise", ico = "vitre", choix = { { v = 0, nom = "Relevé" }, { v = 1, nom = "Rabattu" } } },
    },
    ["models/lbdh/vehicules/willys_cod_m1919.mdl"] = {
        { bg = "pare_brise", nom = "Pare-brise", ico = "vitre", choix = { { v = 0, nom = "Relevé" }, { v = 1, nom = "Rabattu" }, { v = 2, nom = "Sans" } } },
    },
    ["models/willys_cod.mdl"] = {
        { bg = "windshield", nom = "Pare-brise", ico = "vitre", choix = { { v = 0, nom = "Relevé" }, { v = 1, nom = "Rabattu" }, { v = 2, nom = "Sans" } } },
    },
    ["models/codww2blitz.mdl"] = {
        { bg = "canopy", nom = "Bâche", ico = "bache", choix = { { v = 0, nom = "Montée" }, { v = 1, nom = "Sans" } } },
        { bg = "Insignia", nom = "Insigne", ico = "drapeau", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
        { bg = "License Plates", nom = "Plaques", ico = "lettre", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    },
    ["models/codww2blitz_civ.mdl"] = {
        { bg = "Insignia", nom = "Insigne", ico = "drapeau", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    },
    ["models/codww2blitz_civ_fb.mdl"] = {
        { bg = "Insignia", nom = "Insigne", ico = "drapeau", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    },
    ["models/codww2kubelwagen.mdl"] = {
        { bg = "Canopy", nom = "Capote", ico = "bache", choix = { { v = 0, nom = "Repliée" }, { v = 1, nom = "Montée" } } },
    },
    ["models/codww2fiat_orpo.mdl"] = {
        { bg = "Canopy", nom = "Capote", ico = "bache", choix = { { v = 0, nom = "Montée" }, { v = 1, nom = "Sans" } } },
        { bg = "Doors", nom = "Portes", ico = "porte", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
        { bg = "Windows", nom = "Vitres", ico = "vitre", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
        { bg = "Decal", nom = "Marquage", ico = "drapeau", choix = { { v = 0, nom = "Premier" }, { v = 1, nom = "Second" }, { v = 2, nom = "Sans" } } },
    },
    ["models/codww2peugeottruck.mdl"] = {
        { bg = "Roof", nom = "Toit", ico = "bache", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
        { bg = "Roof Supports", nom = "Arceaux", ico = "outil", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    },
    ["models/citroenu23_v2.mdl"] = {
        { bg = "canopy", nom = "Bâche", ico = "bache", choix = { { v = 0, nom = "Montée" }, { v = 1, nom = "Sans" } } },
    },
    ["models/w150.mdl"] = {
        { bg = "flags", nom = "Fanions", ico = "drapeau", choix = { { v = 0, nom = "Sans" }, { v = 1, nom = "Avec" } } },
    },
    -- LBDH TANK PACK
    ["models/ps_sdkfz_251_armed.mdl"] = {
        { bg = "numbers", nom = "Numéros", ico = "lettre", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    },
    ["models/vehicles_shelby/tanks/pzkpfwivh/pz_kpfw_iv_h.mdl"] = {
        { bg = "Antenna", nom = "Antenne", ico = "antenne", choix = { { v = 0, nom = "Sans" }, { v = 1, nom = "Avec" } } },
    },
    ["models/gredwitch/tigere/tigere.mdl"] = {
        { idx = 3, nom = "Trappe du chef", ico = "trappe", choix = { { v = 0, nom = "Fermée" }, { v = 2, nom = "Ouverte" } } },
    },
    ["models/gredwitch/m3stuart/m3stuart.mdl"] = {
        { idx = 6, nom = "Trappe du chef", ico = "trappe", choix = { { v = 0, nom = "Fermée" }, { v = 2, nom = "Ouverte" } } },
    },
}

-- Véhicules panpito (portage GoH) : pièces séparées à la conversion (serie_goh2.py), mêmes noms de
-- bodygroup partout ; valeur 0 = la pièce posée, comme le modèle d'avant, 1 = retirée
-- (vehicules-goh/serie_goh2.py, cle_piece : shield_cover = bâche du plateau des camions ou capote montée des
-- voitures, canvas_close = capote repliée, content = chargement bâché, tarp = bâche roulée, roof = toit en toile)
local PANPITO = {
    bache = { nom = "Bâche", ico = "bache", choix = { { v = 0, nom = "Montée" }, { v = 1, nom = "Sans" } } },
    capote = { nom = "Capote", ico = "bache", choix = { { v = 0, nom = "Montée" }, { v = 1, nom = "Sans" } } },
    capote_repliee = { nom = "Capote", ico = "bache", choix = { { v = 0, nom = "Repliée" }, { v = 1, nom = "Sans" } } },
    bache_roulee = { nom = "Bâche roulée", ico = "bache", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    chargement = { nom = "Chargement", ico = "caisse", choix = { { v = 0, nom = "Bâché" }, { v = 1, nom = "Vide" } } },
    pare_brise = { nom = "Pare-brise", ico = "vitre", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    -- Dodge WC51 / WC52 (04/11) : pare-brise rabattu sur le capot, plus retiré
    pare_brise_rabat = { nom = "Pare-brise", ico = "vitre", choix = { { v = 0, nom = "Relevé" }, { v = 1, nom = "Rabattu" } } },
    roue_secours = { nom = "Roue de secours", ico = "roue", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    sacs = { nom = "Sacs de sable", ico = "caisse", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    caisses = { nom = "Caisses", ico = "caisse", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    outils = { nom = "Outils", ico = "outil", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    filet = { nom = "Filet de camouflage", ico = "bache", choix = { { v = 0, nom = "Avec" }, { v = 1, nom = "Sans" } } },
    -- Jeep Willys sanitaire (sanitaires/jeep/build_jeep_sanitaire.py) : un seul bodygroup, jamais vide
    brancards = { nom = "Brancards", ico = "equipage", choix = { { v = 0, nom = "Sur le capot" }, { v = 1, nom = "Portique arrière" } } },
}
RCD.PiecesPanpito = PANPITO

-- Pièces d'un modèle : la liste ci-dessus, ou les bodygroups panpito connus trouvés sur le modèle
-- (un modèle panpito sans pièce n'a pas de bodygroup : rien à proposer). ent : modèle chargé (client
-- ou serveur), seulement pour les panpito.
function RCD.PiecesDe(modele, ent)
    modele = string.lower(modele or "")
    local l = RCD.Pieces[modele]
    if l then return l end
    if not string.find(modele, "models/panpito/", 1, true) or not IsValid(ent) then return nil end
    RCD.PiecesCache = RCD.PiecesCache or {}
    if RCD.PiecesCache[modele] ~= nil then return RCD.PiecesCache[modele] or nil end
    local trouve = {}
    for _, b in ipairs(ent:GetBodyGroups() or {}) do
        local p = PANPITO[b.name]
        if p and (b.num or 0) > 1 then
            trouve[#trouve + 1] = { bg = b.name, nom = p.nom, ico = p.ico, choix = p.choix }
        end
    end
    RCD.PiecesCache[modele] = #trouve > 0 and trouve or false
    return #trouve > 0 and trouve or nil
end

-- Peinture de saison des véhicules panpito (04/11 soir, retour du test : « il manque les skins hiver en option
-- d'apparence ») : familles de skins Gates of Hell, nommées par le Lua de chaque véhicule (LBDH_SAISONS, écrit par
-- serie_goh2.py). Clé « @peinture » des choix gardés, valeur = numéro de skin.
-- 24/12 (sa demande : « pas les peintures » dans Équipement, « les peintures sont dans l'onglet Peinture ») : ce
-- n'est plus une pièce de l'Équipement. Les véhicules du !camo ont déjà ces saisons dans leur onglet Peinture
-- (peintures d'usine) ; les autres, donc les avions, y trouvent les choix de RCD.PeintureDe.
RCD.CLE_PEINTURE = "@peinture"
local NOMS_SAISON = { desert = "Désert", winter = "Hiver" }

-- Peinture des avions (18/12, sa demande : « pouvoir changer la peinture des avions dans le concessionnaire »).
-- Par CLASSE : un même modèle sert à plusieurs avions (Ju 87 B-2 et R-2, D-3/D-5/G-1). v = numéro de skin du
-- modèle, relevé dans les .mdl (planche : Claude code/avions-peintures). Seulement les peintures allemandes pour
-- la Luftwaffe et américaines pour l'US Army : pas de suisse, de RAF, de Vietnam ni de compagnie civile.
-- Ju 87/88 Gredwitch : skins par paires (pair = propre, impair = abîmé), on ne propose que les pairs ; l'avion
-- passe tout seul au skin abîmé de la même paire sous 350 PV. defaut : skin posé sans choix du joueur.
-- B-25 (1 skin) et Ju 52 (2 skins identiques) : rien à choisir.
local JU87_PEINTURES = { { v = 0, nom = "Gris-vert" }, { v = 2, nom = "Tropical" } }
RCD.PeinturesAvions = {
    gred_lfs_ju87b2 = { choix = JU87_PEINTURES },
    gred_lfs_ju87r2 = { choix = JU87_PEINTURES, defaut = 2 },
    gred_lfs_ju87d3 = { choix = { { v = 0, nom = "Gris-vert" }, { v = 2, nom = "Hiver" } } },
    gred_lfs_ju87d5 = { choix = { { v = 0, nom = "Gris-vert" }, { v = 6, nom = "Hiver" } } },
    gred_lfs_ju87g1 = { choix = { { v = 0, nom = "Gris-vert" }, { v = 10, nom = "Hiver" } } },
    gred_lfs_ju88a1 = { choix = { { v = 0, nom = "Vert" }, { v = 2, nom = "Vert, bande jaune" }, { v = 4, nom = "Bariolé" } } },
    lfs_bf109_early = { choix = { { v = 0, nom = "D'origine" }, { v = 2, nom = "Priller (JG 26)" }, { v = 1, nom = "Bleu et rouge" },
        { v = 3, nom = "Gris sombre" }, { v = 4, nom = "Gris, n° 5" } } },
    lfs_bf109_high = { choix = { { v = 0, nom = "D'origine" }, { v = 8, nom = "Hartmann" }, { v = 1, nom = "Vert, n° 12" },
        { v = 2, nom = "Blaue" }, { v = 3, nom = "Gris" }, { v = 4, nom = "Nez jaune" }, { v = 7, nom = "Hiver" } } },
    lfs_bf109_late = { choix = { { v = 0, nom = "D'origine" }, { v = 7, nom = "Vert-brun" }, { v = 6, nom = "1945" },
        { v = 3, nom = "Clair" }, { v = 4, nom = "Tacheté" }, { v = 8, nom = "Sombre" }, { v = 1, nom = "Hiver" } } },
    swine_skytrain = { choix = { { v = 2, nom = "Olive, code J8" }, { v = 0, nom = "Olive" }, { v = 3, nom = "Alu" } }, defaut = 2 },
}
for _, c in ipairs({ "lfs_p51_h15_na", "lfs_p51_h15_na_bombs", "lfs_p51_h15_na_bazooka", "lfs_p51_h15_na_hvar" }) do
    RCD.PeinturesAvions[c] = { choix = { { v = 0, nom = "D'origine" }, { v = 2, nom = "Bandes du Débarquement" } } }
end

-- classe : celle de la ligne du parc (les avions) ; modele : un véhicule panpito (saisons Gates of Hell) absent du
-- !camo. nil pour un véhicule du !camo : sa peinture se choisit au garage de lbdh_blindes.
function RCD.PeintureDe(modele, classe)
    if LBDH_Blindes and LBDH_Blindes.ParModele and LBDH_Blindes.ParModele[string.lower(modele or "")] then return nil end
    local a = classe and RCD.PeinturesAvions[classe]
    if a then return { peinture = true, cle = RCD.CLE_PEINTURE, nom = "Peinture", ico = "pinceau", choix = a.choix, defaut = a.defaut or 0 } end
    local s = LBDH_SAISONS and LBDH_SAISONS[string.lower(modele or "")]
    if not istable(s) or #s == 0 then return nil end
    local choix = { { v = 0, nom = "Été" } }
    for i, n in ipairs(s) do choix[#choix + 1] = { v = i, nom = NOMS_SAISON[n] or n } end
    return { peinture = true, cle = RCD.CLE_PEINTURE, nom = "Peinture", ico = "pinceau", choix = choix }
end

-- index du bodygroup d'une pièce sur l'entité (nil s'il n'existe pas)
function RCD.IndexPiece(ent, piece)
    if piece.idx then return piece.idx < ent:GetNumBodyGroups() and piece.idx or nil end
    local i = ent:FindBodygroupByName(piece.bg)
    return i and i >= 0 and i or nil
end

function RCD.ClePiece(piece) return piece.cle or piece.bg or ("#" .. piece.idx) end

--[[----------------------------------------------------------------------------
    Armement des avions (29/10, sa demande : « choisir son loadout avant de sortir son avion »), mode
    « Armement » du parc. Une pièce de plus, propre à la CLASSE (clé « @armement »), gardée comme les
    autres (PData lbdh_pieces_<classe>) :
      loadout : avions Gredwitch (Ju 87, Ju 88), NetworkVar Loadout posée à la sortie (avant : au hasard) ;
      classe  : P-51, chaque chargement est une autre classe (même modèle), sortie à la place de la ligne.
    Noms relevés dans le code des avions (commentaires des Ju 87, bombes posées par AddBombs du Ju 88).
------------------------------------------------------------------------------]]
RCD.CLE_ARMEMENT = "@armement"

local JU87 = {
    { v = 0, nom = "1 × SC 250" }, { v = 1, nom = "1 × SC 250 + 4 × SC 100" }, { v = 2, nom = "3 × SC 250" },
    { v = 3, nom = "1 × SC 500" }, { v = 4, nom = "5 × SC 100 + 1 × SC 500" }, { v = 5, nom = "2 × SC 250 + 1 × SC 500" },
}
local function Ju87(...)
    local l = {}
    for _, c in ipairs(JU87) do l[#l + 1] = c end
    for _, c in ipairs({ ... }) do l[#l + 1] = c end
    return { type = "loadout", choix = l }
end

local P51 = { type = "classe",
    classes = { "lfs_p51_h15_na", "lfs_p51_h15_na_bombs", "lfs_p51_h15_na_bazooka" },
    choix = { { v = 0, nom = "Mitrailleuses seules" }, { v = 1, nom = "Bombes" }, { v = 2, nom = "Bazookas M10" } } }

RCD.Armements = {
    gred_lfs_ju87d3 = Ju87({ v = 6, nom = "3 × SC 500" }, { v = 7, nom = "1 × SC 1000" },
        { v = 8, nom = "1 × SC 1000 + 4 × SC 100" }, { v = 9, nom = "1 × SC 1000 + 2 × SC 250" }),
    gred_lfs_ju87d5 = Ju87({ v = 6, nom = "12 × MG 81" }, { v = 7, nom = "4 × MG 151" }),
    gred_lfs_ju88a1 = { type = "loadout", choix = {
        { v = 3, nom = "4 × SC 250" }, { v = 4, nom = "2 × SC 500" }, { v = 2, nom = "2 × SC 250 + 28 × SC 100" },
        { v = 1, nom = "28 × SC 100" }, { v = 0, nom = "10 × SC 100" } } },
}
for _, c in ipairs(P51.classes) do RCD.Armements[c] = P51 end
-- Roquettes HVAR retirées du choix (23/12, sa demande). La classe reste rattachée au P-51 : une ligne du
-- catalogue posée dessus sort avec les mitrailleuses seules (server/30_pieces, ClasseSortie).
RCD.Armements["lfs_p51_h15_na_hvar"] = P51

-- la « pièce » d'armement d'une classe (nil si l'avion n'a pas de choix)
function RCD.ArmementDe(classe)
    local a = RCD.Armements[classe or ""]
    if not a then return nil end
    return { arme = a.type, cle = RCD.CLE_ARMEMENT, nom = "Chargement", ico = "viseur", choix = a.choix, classes = a.classes }
end

-- valeur par défaut (sans choix du joueur) : P-51 = la version de la ligne du catalogue, sinon le 1er choix
function RCD.ArmementDefaut(classe)
    local a = RCD.Armements[classe or ""]
    if not a then return nil end
    if a.type == "classe" then
        for i, c in ipairs(a.classes) do if c == classe then return i - 1 end end
    end
    return a.choix[1].v
end

