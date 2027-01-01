-- oink.industries
-- lua source: addons/lp_tenues/lua/lp_tenues/sh_tenues.lua
--[[-------------------------------------------------------------------------
    lp_tenues : fonctions communes (client + serveur)
      LPTenues.Decoder("1=2;3=1")    → { [1] = 2, [3] = 1 }
      LPTenues.Encoder({ [1] = 2 })  → "1=2"   (valeurs 0 omises, trié, ≤ 64 caractères)
      LPTenues.Groupes(ent)          → bodygroups proposés pour ce modèle
      LPTenues.Nettoyer(ent, skin, t)→ skin et table limités à ce que le modèle permet
      LPTenues.AppliquerSur(ent, skin, chaine) → applique (nettoyé) et renvoie skin, chaine propres
---------------------------------------------------------------------------]]
local cfg = LPTenues.Config
local MAX = 64

function LPTenues.Decoder(chaine)
    local t = {}
    for paire in string.gmatch(tostring(chaine or ""), "[^;]+") do
        local id, val = string.match(paire, "^(%d+)=(%d+)$")
        if id then t[tonumber(id)] = tonumber(val) end
    end
    return t
end

function LPTenues.Encoder(t)
    local ids = {}
    for id, val in pairs(t or {}) do if val and val > 0 then ids[#ids + 1] = id end end
    table.sort(ids)
    local morceaux, long = {}, 0
    for _, id in ipairs(ids) do
        local m = id .. "=" .. t[id]
        if long + #m + 1 > MAX then break end
        morceaux[#morceaux + 1] = m
        long = long + #m + 1
    end
    return table.concat(morceaux, ";")
end

function LPTenues.Libelle(nom)
    nom = tostring(nom or "")
    local l = cfg.Libelles[string.lower(nom)]
    if l then return l end
    nom = string.gsub(nom, "[_%.]", " ")
    nom = string.Trim(nom)
    if nom == "" then return "Élément" end
    return string.upper(string.sub(nom, 1, 1)) .. string.sub(nom, 2)
end

-- un sous-modèle vide (« blank », « none »…) = « Aucun »
local function estVide(s)
    s = string.lower(tostring(s or ""))
    return s == "" or string.find(s, "blank", 1, true) or string.find(s, "empty", 1, true)
        or string.find(s, "none", 1, true) or string.find(s, "off", 1, true) == #s - 2
end

-- 1.6.0 : modèles « composés ». Certains packs ne se règlent pas pièce par pièce : un choix (« Polo noir ») pose
-- une forme ET une texture, parfois un accessoire accroché. Un adaptateur décrit ces choix à la place des
-- bodygroups du modèle ; tout le reste de lp_tenues (éditeur, vestiaires, Mes tenues, sauvegarde) ne voit que
-- des groupes { id, libelle, num, options } et des valeurs de 0 à num - 1, comme pour un modèle ordinaire.
--   a.Concerne(ent) → bool ; a.Groupes(ent) → liste de groupes (options, et en option familles / saute / note)
--   a.Appliquer(ent, skin, valeurs) ; a.Lire(ent) → valeurs portées
LPTenues.Adaptateurs = LPTenues.Adaptateurs or {}

function LPTenues.Adaptateur(ent)
    if not IsValid(ent) then return nil end
    for _, a in ipairs(LPTenues.Adaptateurs) do
        if a.Concerne(ent) then return a end
    end
end

function LPTenues.Groupes(ent)
    local out = {}
    if not IsValid(ent) then return out end
    local adapt = LPTenues.Adaptateur(ent)
    if adapt then return adapt.Groupes(ent) end
    for _, bg in ipairs(ent:GetBodyGroups() or {}) do
        if bg.num and bg.num > 1 and not cfg.Masquer[string.lower(bg.name or "")] then
            local options = {}
            local n = 0
            for i = 0, bg.num - 1 do
                local sm = bg.submodels and bg.submodels[i]
                if estVide(sm) then options[i] = "Aucun"
                else n = n + 1 options[i] = "Variante " .. n end
            end
            out[#out + 1] = { id = bg.id, nom = bg.name, libelle = LPTenues.Libelle(bg.name), num = bg.num, options = options }
        end
    end
    return out
end

function LPTenues.NombreSkins(ent)
    if not cfg.Skins or not IsValid(ent) then return 1 end
    return math.max(1, ent:SkinCount() or 1)
end

function LPTenues.Nettoyer(ent, skin, t)
    local propre = {}
    for _, g in ipairs(LPTenues.Groupes(ent)) do
        local v = tonumber(t and t[g.id]) or 0
        v = math.Clamp(math.floor(v), 0, g.num - 1)
        if g.saute and g.saute[v] then v = 0 end      -- 1.6.0 : choix retiré par l'adaptateur
        propre[g.id] = v
    end
    skin = math.Clamp(math.floor(tonumber(skin) or 0), 0, LPTenues.NombreSkins(ent) - 1)
    return skin, propre
end

-- 1.6.0 : pose un skin et des valeurs DÉJÀ nettoyées (bodygroups, ou choix d'un modèle composé)
function LPTenues.PoserGroupes(ent, skin, t)
    if not IsValid(ent) then return end
    ent:SetSkin(skin or 0)
    local adapt = LPTenues.Adaptateur(ent)
    if adapt then
        adapt.Appliquer(ent, skin or 0, t or {})
        return
    end
    for _, g in ipairs(LPTenues.Groupes(ent)) do ent:SetBodygroup(g.id, t and t[g.id] or 0) end
end

-- 1.6.0 : valeurs portées par une entité (bodygroups, ou choix d'un modèle composé)
function LPTenues.LireGroupes(ent)
    local t = {}
    if not IsValid(ent) then return t end
    local adapt = LPTenues.Adaptateur(ent)
    if adapt then return adapt.Lire(ent) end
    for _, g in ipairs(LPTenues.Groupes(ent)) do t[g.id] = ent:GetBodygroup(g.id) end
    return t
end

function LPTenues.AppliquerSur(ent, skin, chaine)
    if not IsValid(ent) then return 0, "" end
    local s, t = LPTenues.Nettoyer(ent, skin, LPTenues.Decoder(chaine))
    -- modèle composé sur une entité de référence du serveur (nettoyage d'une tenue enregistrée) : on ne pose
    -- rien dessus, l'adaptateur y accrocherait de vrais accessoires pour rien
    if SERVER and not ent:IsPlayer() and LPTenues.Adaptateur(ent) then
        ent:SetSkin(s)
    else
        LPTenues.PoserGroupes(ent, s, t)
    end
    return s, LPTenues.Encoder(t)
end

-- 1.6.0 : accessoires d'aperçu d'un modèle composé (modèles client accrochés à l'entité d'un DModelPanel, cachés,
-- dessinés à la main juste après elle : PostDrawModel). L'adaptateur remplit ent.LPTenuesExtras.
if CLIENT then
    function LPTenues.DessinerExtras(ent)
        local l = IsValid(ent) and ent.LPTenuesExtras
        if not l then return end
        for _, e in pairs(l) do
            if IsValid(e) then e:DrawModel() end
        end
    end
end

