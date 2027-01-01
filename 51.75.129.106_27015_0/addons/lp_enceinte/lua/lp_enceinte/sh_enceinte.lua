-- oink.industries
-- lua source: addons/lp_enceinte/lua/lp_enceinte/sh_enceinte.lua
-- lp_enceinte 2 : fonctions partagées
local cfg = LPEnceinte.Config
local E = LPEnceinte

E.OP = { LIEN = 1, RADIO = 2, ARRET = 3, VOLUME = 4, PRENDRE = 5, COUPER = 6, SAISIR = 7, MENU = 8 }
E.BITS = 4

function E.EstEnceinte(ent)
    return IsValid(ent) and ent:GetClass() == "sent_streamradio" and ent:GetNW2Bool("lpenc", false)
end
function E.Proprietaire(ent)
    if not IsValid(ent) then return nil end
    return ent:GetNW2Entity("lpenc_proprio")
end

-- nom d'hôte d'une adresse http(s), en minuscules ; nil si ce n'est pas un lien web
function E.Hote(url)
    if not isstring(url) or #url > 500 then return nil end
    local h = url:match("^[Hh][Tt][Tt][Pp][Ss]?://([^/:%?#@]+)")
    return h and h:lower() or nil
end
function E.DomaineAutorise(url)
    local h = E.Hote(url)
    if not h then return false end
    for _, d in ipairs(cfg.Domaines) do
        if h == d or h:sub(-(#d + 1)) == "." .. d then return true end
    end
    for _, r in ipairs(cfg.Radios) do if r.url == url then return true end end
    return false
end
function E.EstYouTube(url)
    local h = E.Hote(url) or ""
    return h:find("youtube%.com$") ~= nil or h:find("youtu%.be$") ~= nil
end

