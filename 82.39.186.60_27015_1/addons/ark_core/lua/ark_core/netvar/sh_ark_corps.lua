-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/netvar/sh_ark_corps.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- VISAGE DES CORPS SANS JOUEUR (clones, leurres, faux corps) : une seule porte (16/12/2026).
--
-- Chaque clone portait sept variables NW natives (tete, yeux, visage, cheveux, flexes) : 0,5 a 1,5 Ko par clone,
-- envoyes a tous les joueurs et repris dans le paquet de chaque arrivant, celui qui a deborde le 15/12. Elles peuvent
-- passer en NW2 : elles ne partent qu'aux joueurs qui voient le clone. Le meme bloc de code etait recopie dans
-- quatre fichiers ; il est ici.
--
--   serveur : ARK_CORPS.PoserVisage(corps, ply.Ark_CharacterData)
--   client  : ARK_CORPS.Texte(corps, "Ark_HeadModel"), ARK_CORPS.Entier(corps, "Ark_HairBodygroup", -1),
--             ARK_CORPS.Flexes(corps)  -> texte JSON complet, "" si absent
--
-- `ark_corps_nw2 1` les y met, 0 = NW natifs, comme avant. La lecture accepte toujours les deux. A 0 par defaut tant
-- qu'un clone relance n'a pas ete vu complet par un vrai client (defaut du moteur 5455, plus bas) : ensuite, 1.
ARK_CORPS = ARK_CORPS or {}

-- Les flexes peuvent depasser la longueur d'une chaine NW2 (511) : ils partent en plusieurs variables.
-- En NW natif la limite est 199 : le texte arrivait coupe, donc illisible, et le clone perdait son visage regle.
local CLES_FLEXES = { "Ark_FlexDataJSON", "Ark_FlexDataJSON2", "Ark_FlexDataJSON3" }
local TAILLE = 500

-- CHAQUE VALEUR PORTE UNE MARQUE UNIQUE. Defaut ouvert du moteur (garrysmod-issues 5455) : quand une entite reprend le
-- numero d'une entite supprimee, les clients ne recoivent jamais les NW2 restees egales a celles de l'ancienne. Un
-- clone relance avec le meme visage arrivait donc sans tete. La marque (« 1f| ») rend chaque valeur differente ; elle
-- est retiree a la lecture. 9 caracteres au plus : 500 + 9 tient sous les 511 d'une chaine NW2.
local function LireNW2(corps, cle)
    return string.match(corps:GetNW2String(cle, ""), "^%x+|(.*)$") or ""
end

if SERVER then
    local cvNW2 = CreateConVar("ark_corps_nw2", "0", FCVAR_NONE,
        "1 = visage des clones envoye aux seuls joueurs qui les voient (NW2), 0 = a tous (NW natifs)", 0, 1)

    local TEXTES = {
        { "ark_eye_submat_left",  "Ark_EyeSubMatL" },
        { "ark_eye_submat_right", "Ark_EyeSubMatR" },
        { "ark_face_submat",      "Ark_FaceSubMat" },
        { "ark_hair_submat",      "Ark_HairSubMat" },
        { "ark_marques_corps",    "Ark_MarquesCorps" },     -- cicatrices du corps : un clone sans elles se trahirait
    }

    -- Poids arrondis au millieme : 0.52999997138977 pese trois fois 0.53 pour le meme visage.
    local function FlexesEnTexte(flexes)
        local t = isstring(flexes) and util.JSONToTable(flexes) or flexes
        if not istable(t) then return "" end
        local court = {}
        for nom, poids in pairs(t) do
            court[nom] = isnumber(poids) and math.Round(poids, 3) or poids
        end
        return util.TableToJSON(court) or ""
    end

    function ARK_CORPS.PoserVisage(corps, fiche)
        if not IsValid(corps) or not istable(fiche) then return end
        local tete = fiche.ark_head_model
        if not isstring(tete) or tete == "" then return end

        local nw2 = cvNW2:GetBool()
        ARK_CORPS.serie = (ARK_CORPS.serie or 0) + 1
        local marque = string.format("%x|", ARK_CORPS.serie)
        local function Texte(cle, v)
            if nw2 then corps:SetNW2String(cle, marque .. v) else corps:SetNWString(cle, v) end
        end

        Texte("Ark_HeadModel", tete)
        for _, c in ipairs(TEXTES) do
            local v = fiche[c[1]]
            -- Une chaine NW native s'arrete a 199 caracteres : une cicatrice de moins, plutot qu'une cicatrice coupee.
            if c[1] == "ark_marques_corps" and isstring(v) and #v > 199 then v = string.match(string.sub(v, 1, 200), "^(.*);") end
            if isstring(v) and v ~= "" then Texte(c[2], v) end
        end

        local coiffure = tonumber(fiche.ark_hair_bodygroup)
        if coiffure then
            -- En texte aussi : un entier egal se perdrait de la meme facon.
            if nw2 then Texte("Ark_HairBodygroup", tostring(coiffure)) else corps:SetNWInt("Ark_HairBodygroup", coiffure) end
        end

        local flexes = FlexesEnTexte(fiche.ark_flex_data)
        if flexes == "" then return end
        if not nw2 then Texte(CLES_FLEXES[1], flexes) return end
        for i, cle in ipairs(CLES_FLEXES) do
            local bout = string.sub(flexes, (i - 1) * TAILLE + 1, i * TAILLE)
            if bout == "" then break end
            Texte(cle, bout)
        end
    end
end

function ARK_CORPS.Texte(corps, cle)
    local v = LireNW2(corps, cle)
    if v ~= "" then return v end
    return corps:GetNWString(cle, "")
end

function ARK_CORPS.Entier(corps, cle, repli)
    return tonumber(LireNW2(corps, cle)) or corps:GetNWInt(cle, repli)
end

function ARK_CORPS.Flexes(corps)
    local t = ARK_CORPS.Texte(corps, CLES_FLEXES[1])
    if #t < TAILLE then return t end
    return t .. LireNW2(corps, CLES_FLEXES[2]) .. LireNW2(corps, CLES_FLEXES[3])
end

