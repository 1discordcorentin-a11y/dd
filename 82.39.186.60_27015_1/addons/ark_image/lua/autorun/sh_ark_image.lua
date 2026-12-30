-- oink.industries
-- lua source: addons/ark_image/lua/autorun/sh_ark_image.lua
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

-- ark_image — spawn d'images web en entites statiques.
-- Inspire de reimagetool (selenter-c) mais REECRIT : optimise (cache de materiaux
-- partage par URL), adapte Arkaia (permissions staff, antispam, conventions) et
-- SECURISE (whitelist de domaines = anti IP-grabber, anti-injection HTML stricte,
-- caps, TLS force).
-- ───────────────────────────────────────────────────────────────

ARK_IMAGE = ARK_IMAGE or {}

-- ── Limites (dupliquees en ConVar cote serveur, ces valeurs = defaut/fallback) ──
ARK_IMAGE.MAX_URL_LEN   = 512      -- longueur max d'une URL
ARK_IMAGE.MAX_SIZE      = 400      -- cote max d'une image (unites monde)
ARK_IMAGE.MIN_SIZE      = 8
ARK_IMAGE.MAX_PER_PLY   = 6        -- images simultanees par joueur
ARK_IMAGE.MAX_TOTAL     = 80       -- images simultanees sur la map
ARK_IMAGE.RENDER_DIST   = 8000     -- au-dela : pas de rendu ni de DHTML (perf + IP)

-- ── Whitelist de domaines (SECURITE #1 : anti IP-grabber) ──────────────────────
-- Chaque client charge l'image lui-meme -> l'hote voit son IP. On n'autorise donc
-- QUE des CDN d'images reputes (ne revendent/loggent pas les IP de facon hostile).
-- Match EXACT du host (pas de wildcard sous-domaine : evite i.imgur.com.evil.com).
ARK_IMAGE.ALLOWED_HOSTS = {
    ["i.imgur.com"]                    = true,
    ["cdn.discordapp.com"]             = true,
    ["media.discordapp.net"]           = true,
    ["i.gyazo.com"]                    = true,
    ["steamuserimages-a.akamaihd.net"] = true,
    ["images.steamusercontent.com"]    = true,
    ["media.tenor.com"]                = true,
    ["c.tenor.com"]                    = true,
}

-- Extensions d'image acceptees (verifiees sur le CHEMIN, avant tout ? de query).
ARK_IMAGE.ALLOWED_EXT = {
    png = true, jpg = true, jpeg = true, gif = true, webp = true,
}

-- Jeu de caracteres URL strict. Tout le reste est REJETE. Interdit notamment " < > `
-- espaces et caracteres de controle -> empeche de casser le <img src="..."> du DHTML
-- (injection HTML/JS). C'est le 2e pilier de securite avec la whitelist de domaines.
local URL_SAFE = "^[%w%-%._~:/%?#%[%]@!%$&'%(%)%*%+,;=%%]+$"

-- Extrait le host (minuscule) d'une URL https, ou nil.
local function extractHost(url)
    local host = string.match(url, "^https://([^/%?#]+)")
    return host and string.lower(host) or nil
end

-- Extrait l'extension du chemin (avant ? et #), en minuscule, ou nil.
local function extractExt(url)
    local path = string.match(url, "^https://[^/]+(/[^%?#]*)")
    if not path then return nil end
    local ext = string.match(path, "%.([%w]+)$")
    return ext and string.lower(ext) or nil
end

-- Valide une URL d'image. Retourne (true) ou (false, raison). MEME logique cote
-- client (pre-check UX) et serveur (autorite). Le serveur ne fait JAMAIS confiance
-- au client : il re-valide toujours.
function ARK_IMAGE.ValidateURL(url)
    if type(url) ~= "string" then return false, "URL invalide" end
    if #url < 12 or #url > ARK_IMAGE.MAX_URL_LEN then return false, "Longueur d'URL invalide" end
    if not string.match(url, "^https://") then return false, "HTTPS obligatoire" end
    if not string.match(url, URL_SAFE) then return false, "Caracteres interdits dans l'URL" end

    local host = extractHost(url)
    if not host or not ARK_IMAGE.ALLOWED_HOSTS[host] then
        return false, "Domaine non autorise (hebergeurs autorises : imgur, discord, gyazo, steam, tenor)"
    end

    local ext = extractExt(url)
    if not ext or not ARK_IMAGE.ALLOWED_EXT[ext] then
        return false, "Le lien doit pointer vers une image (.png .jpg .gif .webp)"
    end

    return true
end

-- Corrige quelques URL courantes vers leur forme "image directe" (QoL, cote client
-- avant l'envoi). Ne remplace jamais la validation serveur.
function ARK_IMAGE.NormalizeURL(url)
    if type(url) ~= "string" then return url end
    url = string.Trim(url)
    -- Passage en https EN PREMIER : les motifs ci-dessous n'ont ainsi qu'une
    -- seule forme a reconnaitre au lieu de deux.
    url = string.gsub(url, "^http://", "https://")

    -- Page imgur simple -> image directe.
    url = string.gsub(url, "^https://imgur%.com/([%w]+)$", "https://i.imgur.com/%1.png")

    -- Album et galerie imgur : https://imgur.com/a/tableau2-LWJwrjb
    --
    -- Le lien copie depuis la barre d'adresse porte un intitule suivi de
    -- l'identifiant. On garde ce qui suit le DERNIER tiret, l'intitule pouvant
    -- lui-meme en contenir.
    --
    -- LIMITE ASSUMEE : pour un album d'UNE image, cet identifiant est le plus
    -- souvent celui de l'image et le lien direct fonctionne. Pour un album de
    -- plusieurs images il designe l'ALBUM, et i.imgur.com ne rendra rien — il
    -- faudrait interroger l'API d'imgur. Le clic droit sur l'image puis
    -- « copier l'adresse de l'image » donne toujours un lien valide.
    for _, prefixe in ipairs({ "a", "gallery" }) do
        local id = string.match(url, "^https://imgur%.com/" .. prefixe .. "/[^/%?#]*%-([%w]+)$")
                or string.match(url, "^https://imgur%.com/" .. prefixe .. "/([%w]+)$")
        if id then
            url = "https://i.imgur.com/" .. id .. ".png"
            break
        end
    end

    return url
end

ARK_IMAGE.ALLOWED_HOSTS_LIST = {}
for h in pairs(ARK_IMAGE.ALLOWED_HOSTS) do ARK_IMAGE.ALLOWED_HOSTS_LIST[#ARK_IMAGE.ALLOWED_HOSTS_LIST + 1] = h end

