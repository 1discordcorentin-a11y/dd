-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/dir/sh_dir.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : équipements DIR (Trafic de la DIR) — partagé
    Véhicules concernés : ENT.LPDir = true (réglage « dir » du générateur).

    - Triflash de toit : se lève et se rabat (touche J), pictogramme au choix
      (touche B : Accident, Attention, Bouchon, Rétrécissement, Travaux).
      Levé, ses 3 feux clignotent ; il peut rester levé en roulant.
    - PMV (panneau à messages variables) : texte libre tapé par le joueur
      (touche N : menu), affiché en lettres orange sur l'écran du PMV.

    Tout le monde peut s'en servir (assis dans le véhicule). Le serveur est seul
    à décider : touches lues côté serveur, texte validé (longueur, caractères,
    fréquence) et journalisé. État partagé par variables réseau NW2 :
      lpd_tri (bool) : triflash levé ; lpd_picto (int) : pictogramme ; lpd_txt (string) : message.
---------------------------------------------------------------------------]]
LPDir = LPDir or {}
local D = LPDir

D.TOUCHE_TRIFLASH = KEY_J
D.TOUCHE_PICTO    = KEY_B
D.TOUCHE_MENU     = KEY_N   -- (Glide : N = point mort, sans effet en boîte auto)

D.TEXTE_MAX   = 64     -- caractères au total
D.LIGNE_MAX   = 16     -- (ancien affichage sur 2 lignes ; le texte défile maintenant sur une ligne)
D.DELAI_TEXTE = 2      -- secondes minimum entre deux messages d'un même joueur
D.DELAI_TOUCHE = 0.4   -- anti-répétition des touches J et B
D.VIT_TRI     = 0.7    -- fraction / s (≈ 1,4 s pour lever ou rabattre)
D.DIST_DESSIN = 2000   -- au-delà, ni texte ni feux (économie)

-- Pictogrammes du triflash (skins du modèle W4nou)
D.PICTOS = {
    { nom = "Accident",       skin = 0 },
    { nom = "Attention",      skin = 1 },
    { nom = "Bouchon",        skin = 2 },
    { nom = "Rétrécissement", skin = 3 },
    { nom = "Travaux",        skin = 4 },
}

-- Messages proposés dans le menu (le joueur peut aussi taper le sien)
D.MESSAGES = {
    "ACCIDENT", "RALENTIR", "BOUCHON", "TRAVAUX", "VOIE FERMEE",
    "DANGER", "ACCIDENT 500 M", "SERREZ A DROITE", "SERREZ A GAUCHE", "INTERVENTION EN COURS",
}

-- Géométrie par modèle.
--   triflash : repère du MODÈLE (comme Photon) — position et angle replié / levé ;
--              feux : positions dans le repère du triflash (avant mise à l'échelle).
--   ecran    : coins de l'écran du PMV dans le repère GLIDE du véhicule (relevés avec
--              lp_glide_pos) : haut-gauche et bas-droit vus de derrière le véhicule.
D.MODELES = {
    ["models/rytrak/renault_trafic.mdl"] = {
        triflash = {
            model = "models/w4nou/triflash/triflash_accident.mdl", echelle = 2.5,
            replie = { pos = Vector(0, -65, 100.2), ang = Angle(-90, -90, 0) },
            leve   = { pos = Vector(-1, -88, 127.5), ang = Angle(0, -90, 0) },
            feux = { Vector(2.8, 0, 3.2), Vector(2.8, 7.25, -8.25), Vector(2.8, -7.25, -8.25) },
        },
        -- Écran du PMV : calculé depuis la boîte du modèle « pmv » posé sur le toit
        -- (face tournée vers l'arrière, zone lumineuse = proportion de la face).
        -- Pour imposer un cadre relevé en jeu : ecran = { hg = Vector(...), bd = Vector(...) } (repère Glide).
        pmv = { motif = "pmv_fr", largeur = 0.90, hauteur = 0.62, decalage_z = 2.2 }, -- texte remonté (15/10)
    },
}

function D.Geo(ent)
    return D.MODELES[ent:GetModel()]
end

-- Véhicule DIR où le joueur est assis (ou nil)
function D.VehiculeDe(ply)
    if not IsValid(ply) or not ply.GlideGetVehicle then return nil end
    local ent = ply:GlideGetVehicle()
    if IsValid(ent) and ent.LPDir and D.Geo(ent) then return ent end
    return nil
end

-- Texte accepté : majuscules, chiffres, espaces, ponctuation simple et lettres accentuées
local PERMIS = {}
for c in string.gmatch("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,;:!?-'/%+()<>=", ".") do PERMIS[c] = true end
for _, c in ipairs({ "É", "È", "Ê", "Ë", "À", "Â", "Ç", "Ô", "Î", "Ï", "Û", "Ù", "Ü" }) do PERMIS[c] = true end
local MAJ = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["ç"] = "Ç",
              ["ô"] = "Ô", ["î"] = "Î", ["ï"] = "Ï", ["û"] = "Û", ["ù"] = "Ù", ["ü"] = "Ü" }

-- Nettoie un texte (même règle côté client pour l'aperçu et côté serveur pour décider)
function D.Nettoyer(txt)
    if not isstring(txt) then return "" end
    txt = string.sub(txt, 1, 256)
    if not utf8.len(txt) then return "" end -- UTF-8 invalide (texte forgé) : refusé
    local out, n = {}, 0
    for _, code in utf8.codes(txt) do
        local c = utf8.char(code)
        c = MAJ[c] or string.upper(c)
        if c == "\n" or c == "\t" then c = " " end
        if PERMIS[c] then
            if not (c == " " and out[#out] == " ") then
                n = n + 1
                out[#out + 1] = c
                if n >= D.TEXTE_MAX then break end
            end
        end
    end
    return string.Trim(table.concat(out))
end

-- Sous-chaîne en caractères UTF-8 (i à j inclus ; j absent = jusqu'à la fin)
local function USub(s, i, j)
    local a = utf8.offset(s, i)
    if not a then return "" end
    local b = j and utf8.offset(s, j + 1)
    return string.sub(s, a, b and (b - 1) or nil)
end

-- Découpe en lignes de D.LIGNE_MAX caractères (sans couper les mots si possible)
function D.Lignes(txt)
    local lignes, cur = {}, ""
    for mot in string.gmatch(txt, "%S+") do
        while utf8.len(mot) > D.LIGNE_MAX do
            if cur ~= "" then lignes[#lignes + 1] = cur cur = "" end
            lignes[#lignes + 1] = USub(mot, 1, D.LIGNE_MAX)
            mot = USub(mot, D.LIGNE_MAX + 1)
        end
        if cur == "" then
            cur = mot
        elseif utf8.len(cur) + 1 + utf8.len(mot) <= D.LIGNE_MAX then
            cur = cur .. " " .. mot
        else
            lignes[#lignes + 1] = cur
            cur = mot
        end
    end
    if cur ~= "" then lignes[#lignes + 1] = cur end
    return lignes
end

