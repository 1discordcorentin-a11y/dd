-- oink.industries
-- lua source: addons/limule/lua/limule/core/sh_version.lua
-- Version de la lib et comparaison semver ("3", "3.1", "v3.1.2", "3.1.2-beta.1").

Limule.Version = "3.0.4"
Limule.WorkshopID = 3842060768 -- article « LimuleLib - Content » (polices, sons, images)

-- Vitrine « Découvrir plus d'addons » : lien de la boutique (bouton caché tant qu'il est vide)
-- et catalogue { { id = "limdiscord", name = "Discord Suite", desc = "Une phrase." }, ... }.
-- Seuls les addons que le serveur n'a pas sont proposés. Remplacés par ceux de versions.json quand il est lu
-- (champ « store » et produits marqués « catalog »).
-- {lang} devient la langue du joueur (fr, en ou ru ; en sinon). versions.json peut le remplacer (champ « store »).
Limule.StoreURL = "https://limule.dev/{lang}/addons"
Limule.Catalog = {}

-- Mises à jour et nouveautés : dépôt public Littlelimule/limule-versions (format dans son README).
Limule.VersionsURL = "https://raw.githubusercontent.com/Littlelimule/limule-versions/main/versions.json"
Limule.NewsURL = "https://raw.githubusercontent.com/Littlelimule/limule-versions/main/news.json"
-- Adresses de secours, lues seulement si la première ne répond pas (nil : pas de secours).
Limule.VersionsBackupURL = nil
Limule.NewsBackupURL = nil

Limule.Semver = Limule.Semver or {}
local V = Limule.Semver

-- Renvoie { major, minor, patch, pre } ou nil si la chaîne n'est pas une version.
function V.Parse(str)
    if not isstring(str) then return nil end
    str = string.Trim(str)

    local core, pre = string.match(str, "^v?([%d%.]+)%-?([%w%.%-]*)$")
    if not core then return nil end

    local parts = string.Explode(".", core)
    if #parts > 3 then return nil end

    local nums = {}
    for i = 1, 3 do
        local n = parts[i] and tonumber(parts[i]) or 0
        if not n or parts[i] == "" then return nil end
        nums[i] = n
    end

    return { major = nums[1], minor = nums[2], patch = nums[3], pre = pre ~= "" and pre or nil }
end

-- Pré-versions : beta.2 > beta.1, et les numéros se comparent en nombres.
local function comparePre(a, b)
    if a == b then return 0 end
    if not a then return 1 end  -- une version finale passe devant sa pré-version
    if not b then return -1 end

    local pa, pb = string.Explode(".", a), string.Explode(".", b)
    for i = 1, math.max(#pa, #pb) do
        local x, y = pa[i], pb[i]
        if x == nil then return -1 end
        if y == nil then return 1 end
        if x ~= y then
            local nx, ny = tonumber(x), tonumber(y)
            if nx and ny then return nx < ny and -1 or 1 end
            if nx then return -1 end
            if ny then return 1 end
            return x < y and -1 or 1
        end
    end
    return 0
end

-- -1, 0 ou 1 ; nil si l'une des deux n'est pas une version.
function V.Compare(a, b)
    a, b = V.Parse(a), V.Parse(b)
    if not a or not b then return nil end

    for _, k in ipairs({ "major", "minor", "patch" }) do
        if a[k] ~= b[k] then return a[k] < b[k] and -1 or 1 end
    end
    return comparePre(a.pre, b.pre)
end

-- Vrai si `have` vaut au moins `need`.
function V.AtLeast(have, need)
    local c = V.Compare(have, need)
    return c ~= nil and c >= 0
end

