-- oink.industries
-- lua source: addons/lbdh_medailles/lua/lbdh_medailles/sh_catalog.lua
--[[
    LBDH - Medailles : CATALOGUE PARTAGE
    ------------------------------------------------------------------
    C'est LE seul fichier a editer pour ajouter une medaille.

    Pour ajouter une medaille :
      1. Depose le PNG dans :  materials/lbdh_medailles/<fichier>.png
         (fond transparent, detoure, dimensions en PUISSANCE DE 2, 128 px de
         haut max ; n'importe quel ratio : il est respecte a l'affichage).
         Passe-le d'abord dans tools/normaliser_medailles.py (depot) : il retire
         le vide autour, le cale dans un cadre en puissance de 2 et nettoie les
         bords. Sinon GMod le redimensionne (flou) et une grande marge
         transparente le fait paraitre tout petit.
         Les sous-dossiers sont acceptes : "us_medals/purple_heart.png".
      2. Ajoute une ligne dans LBDH_Medailles.Catalog ci-dessous :
            { id = "croix_de_fer", label = "Croix de Fer", png = "croix_de_fer.png" },

    Regles pour les DOSSIERS et NOMS DE FICHIERS (contrainte gmad/workshop) :
      - tout en MINUSCULES, sans espace, sans accent : gmad n'accepte que
        [a-z0-9_-/.] et met tout en minuscules dans le GMA.
      - un dossier "US Medals" ne partira PAS dans le content pack : renomme-le
        "us_medals" AVANT de publier, sinon la medaille est invisible en jeu.

    Regles pour "id" :
      - uniquement lettres/chiffres/underscore  (a-z 0-9 _), pas d'espace, pas d'accent
      - unique dans le catalogue
      - il sert d'identifiant emoji echat (:med_<id>:) et de cle de stockage
]]

LBDH_Medailles = LBDH_Medailles or {}
LBDH_Medailles.Config = LBDH_Medailles.Config or {}

-- Dossier des materiaux (sans "materials/" et sans le .png : Material() prend le chemin relatif)
LBDH_Medailles.Config.MatFolder = "lbdh_medailles"

-- Prefixe emoji echat : la medaille "croix_de_fer" devient l'emoji ":med_croix_de_fer:"
LBDH_Medailles.Config.EmojiPrefix = "med_"

-- Taille (px) de la medaille dessinee dans le tab, a cote du pseudo
LBDH_Medailles.Config.ScoreboardIconSize = 30

-- Facteur d'agrandissement de la medaille dans le chat (echat), par rapport a la
-- hauteur de la police. 1.0 = taille du texte ; 1.7 = 70% plus grand.
-- La medaille reste centree verticalement sur la ligne (deborde symetriquement).
LBDH_Medailles.Config.ChatIconScale = 1.7

-- Largeur MAX d'une medaille dans le chat et le tab, en multiples de sa hauteur.
-- Une medaille plus large (barrette de ruban 3.66:1, brassard AFRIKA 6.8:1) n'est
-- plus ecrasee pour tenir : elle est dessinee MOINS HAUTE, ratio conserve.
-- 3 = meme encombrement maximal qu'avant (le tab ne deborde pas plus) ;
-- 2.2 = barrettes plus discretes.
LBDH_Medailles.Config.MaxAspect = 3

-- Groupes autorises a ouvrir le menu d'attribution (!medailles).
-- Compare en EXACT sur ply:GetUserGroup() (pas d'heritage) : la direction
-- uniquement. Hierarchie lbdh_staff_ranks.
LBDH_Medailles.Config.AdminGroups = {
    ["superadmin"]        = true,
    ["developpeur"]       = true,
    ["super_admin"]       = true,
}

-- Acces explicite par SteamID64 (en plus des groupes ci-dessus).
-- Utile pour donner l'acces a quelqu'un sans toucher a son grade SAM.
LBDH_Medailles.Config.AdminSteamIDs = {
    ["76561198823240219"] = true,   -- patron (proprietaire)
    ["76561198367187162"] = true,   -- acces demande par le patron
}

-- Nombre max de medailles portees en meme temps par un joueur (cumul dans chat + tab).
LBDH_Medailles.Config.MaxPerPlayer = 6

-- Annonce dans le chat de TOUS les joueurs quand une medaille est ajoutee :
-- « [DÉCORATION] Pseudo reçoit une décoration : <médaille> Croix de fer ».
-- Joueur absent : l'annonce attend sa prochaine connexion.
LBDH_Medailles.Config.AnnonceChat = true

-- Pas deux annonces de la meme medaille pour le meme joueur dans ce delai
-- (secondes) : cocher / decocher / recocher dans le menu ne spamme pas le chat.
LBDH_Medailles.Config.AnnonceAntiRepete = 600

-- Affichage de medaille achete sur la boutique. Tebex credite une DEMANDE
-- (console : lbdh_medailles_achat {steamid}) ; le joueur choisit sa medaille
-- en jeu (!mamedaille), la direction valide ou refuse dans !medailles.
-- Refusee, la demande est rendue au joueur.
LBDH_Medailles.Config.DemandeCommandes = {
    ["!mamedaille"] = true, ["/mamedaille"] = true, ["!mamédaille"] = true,
}
LBDH_Medailles.Config.DemandeRemarqueMax = 160

-- Categories affichees en onglets dans le menu.
-- "match" = nom du sous-dossier du PNG : une medaille rangee dans
-- materials/lbdh_medailles/us_medals/ tombe automatiquement dans l'onglet US.
-- Une entree du catalogue peut forcer sa categorie avec cat = "US" / "ALL".
LBDH_Medailles.Config.Categories = {
    { id = "US",  label = "US",         match = "us_medals"  },
    { id = "ALL", label = "Allemandes", match = "all_medals" },
}
LBDH_Medailles.Config.OtherCategory = { id = "AUTRE", label = "Autres" }

--------------------------------------------------------------------------------
--                       CATALOGUE "EN DUR" (par code)                         --
--   Medailles livrees avec l'addon. Le menu peut en AJOUTER d'autres a chaud   --
--   (stockees en data, cf sv_medailles.lua) : elles s'ajoutent a cette liste.  --
--------------------------------------------------------------------------------
LBDH_Medailles.CodeCatalog = {
    { id = "croix_de_fer",       label = "Croix de Fer",            png = "croix_de_fer.png",      cat = "ALL" },
    { id = "croix_de_fer_1re",   label = "Croix de Fer 1re classe", png = "croix_de_fer_1re.png",  cat = "ALL" },
    { id = "croix_chevalier",    label = "Croix de Chevalier",      png = "croix_chevalier.png",   cat = "ALL" },
    { id = "medaille_honneur",   label = "Medaille d'Honneur",      png = "medaille_honneur.png",  cat = "US"  },
    { id = "insigne_blesse",     label = "Insigne des Blesses",     png = "insigne_blesse.png",    cat = "US"  },
}

-- Medailles ajoutees a chaud depuis le menu (remplies par la synchro reseau).
LBDH_Medailles.Custom  = LBDH_Medailles.Custom or {}
-- Catalogue effectif (code + custom), recompose par RebuildCatalog().
LBDH_Medailles.Catalog = LBDH_Medailles.Catalog or {}

--------------------------------------------------------------------------------
--                          Helpers de catalogue                              --
--------------------------------------------------------------------------------

-- Index id -> entree (rempli au chargement)
LBDH_Medailles.ById = LBDH_Medailles.ById or {}

function LBDH_Medailles.BuildIndex()
    LBDH_Medailles.ById = {}
    for _, m in ipairs(LBDH_Medailles.Catalog) do
        LBDH_Medailles.ById[m.id] = m
    end
end

-- Recompose Catalog = CodeCatalog + Custom (les ids en dur ont priorite).
function LBDH_Medailles.RebuildCatalog()
    local list, seen = {}, {}
    for _, m in ipairs(LBDH_Medailles.CodeCatalog) do
        list[#list + 1] = m
        seen[m.id] = true
    end
    for _, m in ipairs(LBDH_Medailles.Custom) do
        if not seen[m.id] then
            m.custom = true
            list[#list + 1] = m
            seen[m.id] = true
        end
    end
    LBDH_Medailles.Catalog = list
    LBDH_Medailles.BuildIndex()
end

-- Categorie d'une medaille : champ "cat" explicite, sinon deduite du sous-dossier
-- du PNG ("us_medals/purple_heart.png" -> US).
function LBDH_Medailles.CategoryOf(entry)
    if not entry then return LBDH_Medailles.Config.OtherCategory.id end
    if entry.cat and entry.cat ~= "" then return entry.cat end

    local folder = string.lower(string.match(entry.png or "", "^([^/]+)/") or "")
    for _, c in ipairs(LBDH_Medailles.Config.Categories) do
        if folder == c.match then return c.id end
    end
    return LBDH_Medailles.Config.OtherCategory.id
end

function LBDH_Medailles.CategoryLabel(id)
    for _, c in ipairs(LBDH_Medailles.Config.Categories) do
        if c.id == id then return c.label end
    end
    return LBDH_Medailles.Config.OtherCategory.label
end

-- Categorie valide (pour ne pas stocker n'importe quoi venant du client) ?
function LBDH_Medailles.IsValidCategory(id)
    if id == LBDH_Medailles.Config.OtherCategory.id then return true end
    for _, c in ipairs(LBDH_Medailles.Config.Categories) do
        if c.id == id then return true end
    end
    return false
end

-- Nom d'emoji echat pour une medaille (":med_croix_de_fer:")
function LBDH_Medailles.EmojiName(id)
    return LBDH_Medailles.Config.EmojiPrefix .. id
end

-- Chemin materiel relatif ("lbdh_medailles/croix_de_fer.png")
function LBDH_Medailles.MatPath(entry)
    return LBDH_Medailles.Config.MatFolder .. "/" .. entry.png
end

-- id valide et present dans le catalogue ?
function LBDH_Medailles.IsValidId(id)
    return isstring(id) and LBDH_Medailles.ById[id] ~= nil
end

-- Transforme un texte en identifiant sur (lettres/chiffres/underscore, minuscules).
function LBDH_Medailles.Slug(s)
    s = string.lower(s or "")
    s = string.gsub(s, "[^%w]+", "_")
    s = string.gsub(s, "^_+", "")
    s = string.gsub(s, "_+$", "")
    return s
end

-- Chemin PNG valide (sous-dossiers autorises), sans traversee de dossier ?
-- Accepte "croix_de_fer.png" comme "us_medals/purple_heart.png".
-- Refuse volontairement les ESPACES : gmad (creation du GMA workshop) n'accepte
-- que [a-z0-9_-/.] dans les chemins -> un dossier "US Medals" ne partirait jamais
-- dans le content pack, la medaille resterait invisible pour les joueurs.
function LBDH_Medailles.IsSafePng(name)
    if not isstring(name) or name == "" then return false end
    if string.find(name, "%.%.") then return false end

    local segs = string.Explode("/", name)
    for i, seg in ipairs(segs) do
        if seg == "" then return false end
        if i == #segs then
            if not string.match(seg, "^[%w_%-]+%.png$") then return false end
        elseif not string.match(seg, "^[%w_%-]+$") then
            return false
        end
    end
    return true
end

-- Raison precise du refus (pour l'afficher a l'admin au lieu d'un simple "invalide").
function LBDH_Medailles.PngProblem(name)
    if not isstring(name) or name == "" then return "chemin vide" end
    if string.find(name, " ") then return "espace interdit dans un GMA workshop - renomme sans espace" end
    if string.find(name, "%.%.") then return "chemin interdit (..)" end
    if not string.match(name, "%.png$") then return "ce n'est pas un .png" end
    if string.match(name, "[^%w_%-/%.]") then return "caractere interdit (accent / symbole) - lettres, chiffres, _ et - seulement" end
    return "chemin invalide"
end

-- Majuscules : tolerees ici, mais gmad met tout en minuscules dans le GMA. Le
-- chemin stocke ne correspondrait plus au fichier livre au client.
function LBDH_Medailles.HasUpper(name)
    return isstring(name) and string.match(name, "%u") ~= nil
end

-- Identifiant deduit du chemin PNG : nom de fichier seul, prefixe par le dossier
-- en cas de collision (meme nom de fichier dans deux dossiers differents).
function LBDH_Medailles.IdFromPng(png)
    local base = string.match(png or "", "([^/]+)%.png$") or ""
    local id = LBDH_Medailles.Slug(base)
    if id ~= "" and not LBDH_Medailles.ById[id] then return id end
    return LBDH_Medailles.Slug((string.gsub(png or "", "%.png$", "")))
end

-- Ce joueur a-t-il le droit d'attribuer / creer des medailles ?
function LBDH_Medailles.IsAdmin(ply)
    if not IsValid(ply) then return false end
    if LBDH_Medailles.Config.AdminSteamIDs[ply:SteamID64() or ""] then return true end
    return LBDH_Medailles.Config.AdminGroups[ply:GetUserGroup()] == true
end

LBDH_Medailles.RebuildCatalog()

