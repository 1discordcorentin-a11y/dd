-- oink.industries
-- lua source: addons/globalmusic/lua/globalmusic/sh_util.lua
-- =====================================================================
--  GlobalMusic - Fonctions partagées (serveur + client)
-- =====================================================================

-- Le joueur a-t-il le droit d'utiliser le système ?
function GlobalMusic.CanUse(ply)
    if not IsValid(ply) then return true end -- console serveur (RCON)
    local group = string.lower(ply:GetUserGroup() or "")
    if GlobalMusic.Config.AllowedGroups[group] then return true end
    -- Sécurité supplémentaire : groupes hérités (ULX "superadmin" etc.)
    if ply:IsSuperAdmin() and GlobalMusic.Config.AllowedGroups["superadmin"] then return true end
    if ply:IsAdmin() and GlobalMusic.Config.AllowedGroups["admin"] then return true end
    return false
end

-- Convertit les liens de partage en liens de téléchargement direct
-- (Garry's Mod ne peut lire que des fichiers audio directs : mp3, ogg, wav)
function GlobalMusic.ConvertURL(url)
    url = string.Trim(url or "")

    -- ---------- Dropbox ----------
    if string.find(url, "dropbox.com", 1, true) then
        -- www.dropbox.com -> dl.dropboxusercontent.com (lien direct)
        url = string.gsub(url, "://www%.dropbox%.com", "://dl.dropboxusercontent.com")
        url = string.gsub(url, "://dropbox%.com", "://dl.dropboxusercontent.com")
        -- dl=0 -> dl=1
        url = string.gsub(url, "([?&])dl=0", "%1dl=1")
        url = string.gsub(url, "([?&])raw=0", "%1raw=1")
        return url
    end

    -- ---------- Google Drive ----------
    -- https://drive.google.com/file/d/ID/view?usp=sharing
    local id = string.match(url, "drive%.google%.com/file/d/([%w%-_]+)")
        or string.match(url, "drive%.google%.com/open%?id=([%w%-_]+)")
    if id then
        return "https://drive.google.com/uc?export=download&id=" .. id
    end

    -- ---------- OneDrive (lien 1drv.ms / onedrive.live.com) ----------
    if string.find(url, "onedrive.live.com", 1, true) and string.find(url, "redir?", 1, true) then
        return (string.gsub(url, "redir%?", "download?"))
    end

    -- Autres liens (Discord CDN, hébergement perso, catbox.moe...) : inchangés
    return url
end

function GlobalMusic.IsValidURL(url)
    return isstring(url) and #url > 10 and #url < 2048
        and (string.StartWith(url, "http://") or string.StartWith(url, "https://"))
end

