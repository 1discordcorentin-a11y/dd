-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_radio.lua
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

--
--  LA RADIOGRAPHIE, CE QUE LE SERVEUR ET L'ÉCRAN PARTAGENT
--
--  Le geste se joue dans cl_medical_radio.lua : les clichés des régions dont
--  le patient se plaint (champ centré, format de cassette, dose de chakra),
--  puis la lecture au négatoscope, puis le compte rendu. Le film montre CE
--  QUE LE PATIENT A : le serveur passe ses lésions non soignées dans la
--  configuration du geste (Preparer), l'écran les dessine chacune à sa façon.
--
--  Ici vivent les régions et leurs constantes, la façon dont chaque blessure
--  se lit sur un film et se plaint au guichet, et le temps d'un examen
--  parfait : le serveur en tire son plancher, lésion par lésion.
--

ARK_MED_RADIO = ARK_MED_RADIO or {}
local R = ARK_MED_RADIO

R.Tempo = {
    transition   = 0.7,   -- s : bandeau d'un temps
    charge       = 1.4,   -- s : la jauge de chakra, de vide a pleine
    developpe    = 1.2,   -- s : le film sort du revelateur
    menu         = 0.25,  -- s : le choix du diagnostic se deplie
    glisse       = 0.6,   -- s : le cliche suivant glisse sur le negatoscope
    compte_rendu = 1.5,   -- s : le compte rendu s'ecrit
    couverture   = 0.85,  -- part de la region que le champ doit couvrir
    trop_large   = 3.0,   -- champ plus grand que ca fois la region : dose inutile
    max_lesions  = 10,
}

-- Les regions qu'on radiographie. `expo` : la dose juste (part de la jauge),
-- du membre fin au thorax epais. `format` : la cassette qui lui convient.
R.REGIONS = {
    tete    = { nom = "CRÂNE",        court = "Crâne",        expo = { 0.60, 0.80 }, format = 1 },
    thorax  = { nom = "THORAX",       court = "Thorax",       expo = { 0.68, 0.88 }, format = 2 },
    bras_d  = { nom = "BRAS DROIT",   court = "Bras droit",   expo = { 0.28, 0.48 }, format = 3 },
    bras_g  = { nom = "BRAS GAUCHE",  court = "Bras gauche",  expo = { 0.28, 0.48 }, format = 3 },
    jambe_d = { nom = "JAMBE DROITE", court = "Jambe droite", expo = { 0.43, 0.63 }, format = 3 },
    jambe_g = { nom = "JAMBE GAUCHE", court = "Jambe gauche", expo = { 0.43, 0.63 }, format = 3 },
}
R.ORDRE = { "tete", "thorax", "bras_d", "bras_g", "jambe_d", "jambe_g" }

-- Comment chaque blessure s'appelle au compte rendu, se voit (`k`) et ce que
-- le patient en dit.
R.LECTURE = {
    entorse              = { nom = "Entorse", k = "entorse",     plainte = "cheville gonflée, ne peut plus appuyer" },
    fracture_jambe       = { nom = "Fracture de la jambe", k = "fracture",    plainte = "douleur vive, jambe déformée" },
    jambe_broyee         = { nom = "Jambe broyée", k = "comminutive", plainte = "jambe écrasée, ça craque" },
    jambe_mutilee        = { nom = "Jambe mutilée", k = "cal_vicieux", plainte = "jambe tordue, il boite" },
    plaie_profonde       = { nom = "Plaie profonde", k = "plaie_profonde", plainte = "une plaie qui saigne" },
    fracture_bras        = { nom = "Fracture du bras", k = "fracture",    plainte = "douleur vive, ne tient plus son arme" },
    bras_ecrase          = { nom = "Bras écrasé", k = "comminutive", plainte = "bras écrasé, déformé" },
    amputation_bras      = { nom = "Bras amputé", k = "amputation",  plainte = "le moignon le lance" },
    commotion            = { nom = "Commotion", k = "commotion",   plainte = "maux de tête, nausées" },
    trauma_cranien       = { nom = "Traumatisme crânien", k = "crane",       plainte = "choc violent à la tête, somnolent" },
    lesion_oculaire      = { nom = "Lésion oculaire", k = "oculaire",    plainte = "œil douloureux, ne voit plus" },
    oeil_creve           = { nom = "Œil crevé", k = "oeil_creve",  plainte = "une orbite vide" },
    ecorchures           = { nom = "Écorchures", k = "ecorchures",  plainte = "des écorchures" },
    cicatrices_profondes = { nom = "Cicatrices profondes", k = "cicatrices",  plainte = "vieilles cicatrices qui tiraillent" },
    reseau_chakra_abime  = { nom = "Réseau de chakra abîmé", k = "chakra",      plainte = "son chakra se disperse, mudras lents" },
    coupure              = { nom = "Coupure", k = "coupure",     plainte = "une coupure" },
    entaille_kunai       = { nom = "Entaille de kunai", k = "entaille",    plainte = "une entaille nette" },
    lacerations          = { nom = "Lacérations", k = "lacerations", plainte = "des déchirures" },
    plaie_beante         = { nom = "Plaie béante", k = "beante",      plainte = "une plaie ouverte" },
    eclats_metal         = { nom = "Éclats métalliques", k = "eclats",      plainte = "des plaies criblées de métal" },
    hemorragie           = { nom = "Hémorragie interne", k = "hematome",    plainte = "pâle, le membre tendu et froid" },
    empoisonnement       = { nom = "Empoisonnement", k = "poison",      plainte = "fièvre, sueurs, malaise" },
    arret_cardiaque      = { nom = "Arrêt cardiaque", k = "arret",       plainte = "cœur fragile, malaises" },
}

-- Une blessure qui ne se lit pas dans sa zone : le coeur est dans le thorax,
-- les orbites dans le crane.
R.SPECIAL = { arret_cardiaque = "thorax" }

local function EstTable(v) return type(v) == "table" end
local function EstChaine(v) return type(v) == "string" end

function R.RegionDe(id, zone)
    if R.SPECIAL[id] then return R.SPECIAL[id] end
    if zone == "oeil_g" or zone == "oeil_d" then return "tete" end
    if R.REGIONS[zone] then return zone end
    return "thorax"
end

--- Serveur : les lesions que le film montrera (non soignees, connues).
function R.Preparer(injuries)
    local out = {}
    if not EstTable(injuries) then return out end
    local defs = ARK_MEDICAL and ARK_MEDICAL.Injuries or {}
    for _, inj in ipairs(injuries) do
        if EstTable(inj) and not inj.t and EstChaine(inj.id) and defs[inj.id] then
            out[#out + 1] = { id = inj.id, z = EstChaine(inj.z) and inj.z or "" }
            if #out >= R.Tempo.max_lesions then break end
        end
    end
    return out
end

--- Les lesions valables d'une configuration (le client les relit pareil).
function R.Lesions(cfg)
    local out = {}
    local les = EstTable(cfg) and EstTable(cfg.les) and cfg.les or {}
    for _, l in ipairs(les) do
        if EstTable(l) and EstChaine(l.id) then
            out[#out + 1] = { id = l.id, z = EstChaine(l.z) and l.z or "" }
            if #out >= R.Tempo.max_lesions then break end
        end
    end
    return out
end

--- Les regions a radiographier : celles des lesions, dans l'ordre du corps.
--- Sans aucune plainte, un cliche de controle du thorax.
function R.Requises(les)
    local vu = {}
    for _, l in ipairs(les) do vu[R.RegionDe(l.id, l.z)] = true end
    local out = {}
    for _, r in ipairs(R.ORDRE) do if vu[r] then out[#out + 1] = r end end
    if #out == 0 then out[1] = "thorax" end
    return out
end

--- Le temps d'un examen parfait : les bandeaux, la dose la plus courte de
--- chaque cliche requis, le dernier film qui sort, un choix par lesion, un
--- glissement par film, le compte rendu.
function R.DureeMini(cfg)
    local T = R.Tempo
    local les = R.Lesions(cfg)
    local req = R.Requises(les)
    local d = 3 * T.transition + T.developpe + T.compte_rendu + (#req - 1) * T.glisse + #les * T.menu
    for _, r in ipairs(req) do d = d + R.REGIONS[r].expo[1] * T.charge end
    return d
end

