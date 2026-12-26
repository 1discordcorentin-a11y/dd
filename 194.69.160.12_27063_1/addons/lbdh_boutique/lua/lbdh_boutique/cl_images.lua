-- oink.industries
-- lua source: addons/lbdh_boutique/lua/lbdh_boutique/cl_images.lua
--[[ LBDH Boutique — visuels des packs (client).

     GMod ne sait pas afficher une image distante dans du Derma : on télécharge
     le fichier dans data/ puis on en fait un Material(). Le cache disque évite
     de retélécharger à chaque session ; le cache mémoire évite de refaire un
     Material() à chaque frame.

     Tout échoue proprement : pas d'image = le menu dessine un cartouche à la
     place, jamais d'erreur Lua. ]]

LBDH_BOUTIQUE = LBDH_BOUTIQUE or {}
LBDH_BOUTIQUE.Images = LBDH_BOUTIQUE.Images or {}

local DIR = "lbdh_boutique"

local cache = {}   -- url -> IMaterial | false (false = échec définitif, on n'insiste plus)
local pending = {} -- url -> { callbacks }

file.CreateDir(DIR)

-- Extension annoncée par l'URL, si elle en annonce une. Beaucoup de CDN (Steam,
-- Discord, Tebex...) servent des images sans extension : l'absence de résultat
-- ici n'est PAS un rejet, on tranchera sur les octets après téléchargement.
local function extensionOf(url)
    local path = string.match(url, "^[^?#]+") or url
    local ext = string.lower(string.match(path, "%.([%a%d]+)$") or "")

    if ext == "jpeg" then ext = "jpg" end
    if ext ~= "png" and ext ~= "jpg" then return nil end

    return ext
end

--[[ Format réel d'un fichier, d'après ses premiers octets.

     Material() ne lit dans data/ que le PNG et le JPG ; le reste (webp, gif,
     svg...) est inexploitable. Le nom de fichier ne fait pas foi — une URL Steam
     comme .../ugc/<id>/<hash>/?imw=5000 n'a aucune extension et sert pourtant du
     JPEG — donc on identifie sur le contenu, seule source fiable. ]]
local function sniffExtension(body)
    if not body or #body < 12 then return nil end

    local b = { string.byte(body, 1, 12) }

    -- \x89 P N G
    if b[1] == 0x89 and b[2] == 0x50 and b[3] == 0x4E and b[4] == 0x47 then return "png" end

    -- \xFF \xD8 \xFF (SOI + marqueur JPEG)
    if b[1] == 0xFF and b[2] == 0xD8 and b[3] == 0xFF then return "jpg" end

    -- RIFF....WEBP : cas assez fréquent pour mériter d'être nommé en console.
    if b[1] == 0x52 and b[2] == 0x49 and b[3] == 0x46 and b[4] == 0x46
        and b[9] == 0x57 and b[10] == 0x45 and b[11] == 0x42 and b[12] == 0x50 then
        return nil, "WebP"
    end

    return nil
end

--[[ `mips` génère les niveaux de mipmap de la texture.

     Sans eux, le GPU échantillonne la texture pleine résolution même quand elle
     est affichée bien plus petite : les détails fins crépitent au lieu de se
     fondre. C'est très visible sur le feuillage d'un posing dans le bandeau, et
     encore plus sur les emblèmes de packs — 1254 px affichés dans 190, soit une
     réduction de 6,6x. Avec les mipmaps, le GPU prend un niveau déjà réduit et
     correctement filtré. ]]
local function loadMaterial(path)
    local mat = Material("data/" .. path, "noclamp smooth mips")
    if not mat or mat:IsError() then return nil end
    return mat
end

local function finish(url, mat)
    cache[url] = mat or false

    for _, cb in ipairs(pending[url] or {}) do
        if mat then cb(mat) end
    end

    pending[url] = nil
end

--[[ Récupère le visuel d'un pack.
     `callback(material)` n'est appelé QUE en cas de succès (immédiat ou après
     téléchargement). L'appelant dessine son fallback tant qu'il n'a rien reçu. ]]
function LBDH_BOUTIQUE.Images.Get(url, callback)
    if not isstring(url) or url == "" then return end

    local cached = cache[url]
    if cached ~= nil then
        if cached then callback(cached) end
        return
    end

    -- Un téléchargement est déjà en cours pour cette URL : on s'y accroche.
    if pending[url] then
        table.insert(pending[url], callback)
        return
    end

    local key = util.CRC(url)

    -- Déjà sur le disque d'une session précédente ? L'URL n'annonçant pas toujours
    -- son format, on essaie les deux extensions possibles.
    for _, ext in ipairs(extensionOf(url) and { extensionOf(url) } or { "png", "jpg" }) do
        local path = DIR .. "/" .. key .. "." .. ext

        if file.Exists(path, "DATA") then
            local mat = loadMaterial(path)
            if mat then
                cache[url] = mat
                callback(mat)
                return
            end
            file.Delete(path) -- fichier corrompu : on retélécharge
        end
    end

    pending[url] = { callback }

    http.Fetch(url, function(body, size, _, code)
        if code ~= 200 or not body or size == 0 then
            finish(url, nil)
            return
        end

        local ext, named = sniffExtension(body)

        if not ext then
            -- Une seule fois par URL : `cache[url] = false` empêche tout réessai.
            MsgN("[LBDH Boutique] Visuel ignoré (" .. (named or "format inconnu") ..
                ", GMod ne lit que le PNG et le JPG) : " .. url)
            finish(url, nil)
            return
        end

        local path = DIR .. "/" .. key .. "." .. ext
        file.Write(path, body)

        if not file.Exists(path, "DATA") then
            finish(url, nil)
            return
        end

        finish(url, loadMaterial(path))
    end, function()
        finish(url, nil)
    end)
end

