-- oink.industries
-- lua source: addons/ark_traits/lua/autorun/sh_ark_traits.lua
-- LES TRAITS DU VISAGE : joues creuses, pommettes, machoire, menton.
--
-- Quatre formes AJOUTEES a la fin des tetes head_01 / head_02, qui se dosent
-- de 0 a 1 sans piece qui surgit. Les formes d'origine des visages ne se
-- dosent pas (elles cachent des pieces sous la peau) : le reglage fin passe
-- uniquement par celles-ci.
--
-- Le reglage vit dans la table des formes du visage (flex / ark_flex_data),
-- sous le NOM de la forme, comme les morphs du catalogue. Tout ce qui recopie
-- un visage (clones, vol d'apparence, portraits, escouade, barbe qui suit la
-- machoire) l'emporte donc deja, sans colonne ni champ reseau en plus.
-- Pas de cle = 0 = le visage d'avant : les personnages existants ne changent
-- pas. Tant que les tetes publiees n'ont pas ces formes, les rendus ignorent
-- les noms inconnus (GetFlexIDByName rend nil) : le code peut partir avant.
--
-- NOMS COURTS ET HUITIEMES, VOULUS : la table des formes part vers les clones
-- dans une chaine reseau de 199 caracteres au plus (SetNWString). Quatre cles
-- « sculpt_* » a 0.3 la portaient a 217 ; t_jo / t_po / t_ma / t_me en
-- huitiemes (0.125, 0.375... s'ecrivent court en JSON) : 185 au pire.
--
-- La cle enregistree est le nom de la forme : on ajoute a la fin de la
-- liste, on ne renomme jamais une forme.

if SERVER then AddCSLuaFile() end

ARK_TRAITS = ARK_TRAITS or {}
local T = ARK_TRAITS

T.CRANS = 8        -- 0 = absent, 8 = a fond ; poids = cran / 8
T.LISTE = {
    { cle = "joues",     forme = "t_jo", nom = "Joues creuses" },
    { cle = "pommettes", forme = "t_po", nom = "Pommettes" },
    { cle = "machoire",  forme = "t_ma", nom = "Mâchoire carrée" },
    { cle = "menton",    forme = "t_me", nom = "Menton" },
}

local function Cran(v)
    v = tonumber(v)
    if not v or v ~= v or v == math.huge or v == -math.huge then return 0 end
    return math.Clamp(math.floor(v + 0.5), 0, T.CRANS)
end
T.Cran = Cran

-- crans : { joues = 0..8, ... } (nil = rien). Retire les anciens traits de la
-- table des formes, puis pose les nouveaux. Reborne tout : c'est ce que le
-- serveur appelle sur ce qu'envoie l'ecran.
function T.Ecrire(flexes, crans)
    if not istable(flexes) then return end
    for _, t in ipairs(T.LISTE) do flexes[t.forme] = nil end
    if not istable(crans) then return end
    for _, t in ipairs(T.LISTE) do
        local c = Cran(crans[t.cle])
        if c > 0 then flexes[t.forme] = c / T.CRANS end
    end
end

-- Les crans d'une table de formes ; nil quand elle n'en porte aucun.
function T.Lire(flexes)
    if not istable(flexes) then return nil end
    local out, porte = {}, false
    for _, t in ipairs(T.LISTE) do
        local c = Cran((tonumber(flexes[t.forme]) or 0) * T.CRANS)
        out[t.cle] = c
        if c > 0 then porte = true end
    end
    return porte and out or nil
end

