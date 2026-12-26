-- oink.industries
-- lua source: addons/limule/lua/limule/ui/sh_credits.lua
--[[ Crédits : qui fait la lib et ses addons, et ce qu'ils doivent à d'autres (polices, icônes, sons, code).
     Montrés dans Préférences > Crédits (Limule.UI.OpenCredits). Un addon donne les siens dans sa déclaration :
       Limule.Addon({ id = "monaddon", name = "Mon addon", author = "Moi", credits = {
           { name = "Font Awesome", role = "Icônes de la carte", author = "Fonticons", license = "CC BY 4.0",
             url = "https://fontawesome.com" },
       } })
     ou après coup : Limule.Credits.Add("monaddon", { name = "...", ... }).
     name et role : texte, clé de traduction ou { fr = "...", en = "..." } ; url en https:// seulement. ]]--

Limule.Credits = Limule.Credits or {}
local Cr = Limule.Credits
Cr.Extra = Cr.Extra or {}

-- La lib elle-même. sample : l'échantillon dessiné sur la carte (paint, icon, text, mono, sound).
Cr.Lib = {
    by = "Limule",
    testers = { "panpito", "ironmat14" },
    items = {
        { name = "paint", role = "limule.ui.credits.role_paint", author = "Jaffies (Wanou)", license = "MIT",
          url = "https://github.com/Jaffies/paint", sample = "paint" },
        { name = "Phosphor Icons", role = "limule.ui.credits.role_icons", author = "Phosphor Icons", license = "MIT",
          url = "https://phosphoricons.com", sample = "icon" },
        { name = "Manrope", role = "limule.ui.credits.role_text", author = "Manrope Project Authors", license = "OFL 1.1",
          url = "https://github.com/googlefonts/manrope", sample = "text" },
        { name = "JetBrains Mono", role = "limule.ui.credits.role_mono", author = "JetBrains Mono Authors",
          license = "OFL 1.1", url = "https://github.com/JetBrains/JetBrainsMono", sample = "mono" },
        { name = "limule.ui.credits.sounds", role = "limule.ui.credits.role_sounds", author = "Google, Material Design",
          license = "CC BY 4.0", url = "https://m2.material.io/design/sound/sound-resources.html", sample = "sound" },
    },
}

local MAX_TEXT, MAX_ITEMS = 120, 32

local function okText(v)
    if isstring(v) then return v ~= "" and #v <= MAX_TEXT end
    if not istable(v) then return false end
    for k, s in pairs(v) do
        if not isstring(s) or #s > MAX_TEXT then return false end
        if isnumber(k) and k ~= 1 then return false end
    end
    return next(v) ~= nil
end

--[[ Vérifie une ligne de crédit ; renvoie une copie propre, ou nil et la raison.
     Champs : name (obligatoire), role, author, license, url (https://), sample (lib). ]]--
function Cr.Check(entry)
    if not istable(entry) then return nil, "entry must be a table" end
    if not okText(entry.name) then return nil, "name expected (text, key or { fr =, en = }, " .. MAX_TEXT .. " chars max)" end
    local out = { name = entry.name }
    for _, k in ipairs({ "role", "author", "license" }) do
        if entry[k] ~= nil then
            if not okText(entry[k]) then return nil, k .. ": text expected (" .. MAX_TEXT .. " chars max)" end
            out[k] = entry[k]
        end
    end
    if entry.url ~= nil then
        if not isstring(entry.url) or #entry.url > 300 or not string.match(entry.url, "^https://[%w%-%.]+%.%a+") then
            return nil, "url: https:// address expected"
        end
        out.url = entry.url
    end
    if isstring(entry.sample) then out.sample = entry.sample end
    return out
end

local warned = {}
local function warnOnce(owner, err)
    local key = owner .. ":" .. err
    if warned[key] then return end
    warned[key] = true
    Limule.Log("limule").warn("credits of %s: %s", owner, err)
end

-- Ajoute une ligne aux crédits d'un addon (en plus de celles de sa déclaration). Renvoie true, ou false et la raison.
function Cr.Add(owner, entry)
    if not Limule.IsValidId(owner) then error("Limule.Credits.Add: addon id expected", 2) end
    local clean, err = Cr.Check(entry)
    if not clean then
        warnOnce(owner, err)
        return false, err
    end
    local list = Cr.Extra[owner]
    if not list then list = {} Cr.Extra[owner] = list end
    if #list >= MAX_ITEMS then return false, "too many credits" end
    list[#list + 1] = clean
    return true
end

--[[ Addons à créditer, triés par nom : { id, label, author, icon, version, items = { lignes vérifiées } }.
     Un addon y figure s'il donne un auteur ou au moins une ligne ; une ligne invalide est sautée (avertie une fois). ]]--
function Cr.Addons()
    local out = {}
    for id, addon in pairs(Limule.Addons or {}) do
        local items = {}
        local declared = addon.def and addon.def.credits
        if istable(declared) then
            for i, e in ipairs(declared) do
                if i > MAX_ITEMS then break end
                local clean, err = Cr.Check(e)
                if clean then items[#items + 1] = clean else warnOnce(id, err) end
            end
        end
        for _, e in ipairs(Cr.Extra[id] or {}) do items[#items + 1] = e end
        if addon.author or #items > 0 then
            out[#out + 1] = { id = id, label = addon.label, author = addon.author, icon = addon.icon,
                version = addon.version, items = items }
        end
    end
    table.sort(out, function(a, b)
        return string.lower(Limule.Text(a.label) or a.id) < string.lower(Limule.Text(b.label) or b.id)
    end)
    return out
end

