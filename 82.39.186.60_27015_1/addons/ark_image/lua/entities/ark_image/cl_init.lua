-- oink.industries
-- lua source: addons/ark_image/lua/entities/ark_image/cl_init.lua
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

-- Rendu client de l'image.
-- On N'UTILISE PLUS DHTML/GetHTMLMaterial : ces materiaux VGUI portent le flag $ignorez
-- et se dessinent A TRAVERS les murs / devant les joueurs (bug de depth irrecuperable).
-- A la place (approche reimagetool) : on TELECHARGE l'image (hote whitelist uniquement)
-- dans un cache disque puis on cree un VRAI Material() -> depth-buffer respecte, occlusion
-- normale. La geometrie de rendu (quad double-face oriente sur l'angle de l'entite) est
-- conservee telle quelle (elle positionnait deja l'image correctement).
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

ARK_IMAGE = ARK_IMAGE or {}

-- ── Cache d'images : HTTP -> fichier data/ -> Material() reel ───────────────────
local CACHE_DIR    = "arkaia_image_cache/"
local MAX_FILESIZE = 8 * 1024 * 1024   -- 8 Mo max par image

if not file.IsDir(CACHE_DIR, "DATA") then file.CreateDir(CACHE_DIR) end

local Cache = {}   -- [url] = { mat = IMaterial } | { loading = true } | { failed = true }

local function finishMat(url, dataPath)
    local mat = Material(dataPath, "noclamp smooth")
    if mat and not mat:IsError() then
        Cache[url] = { mat = mat }
    else
        Cache[url] = { failed = true }
    end
end

local function startDownload(url)
    local sha      = util.SHA256(url)
    local fname    = CACHE_DIR .. sha .. ".png"   -- extension arbitraire : Material decode par contenu
    local dataPath = "data/" .. fname

    -- Deja en cache disque (session precedente) -> pas de re-telechargement.
    if file.Exists(fname, "DATA") then finishMat(url, dataPath) return end

    http.Fetch(url, function(body, size, _, code)
        if code ~= 200 or not body or #body == 0 or #body > MAX_FILESIZE then
            Cache[url] = { failed = true } return
        end
        file.Write(fname, body)
        finishMat(url, dataPath)
    end, function()
        Cache[url] = { failed = true }
    end)
end

-- Retourne le Material pret pour cette URL, ou nil (en cours / echec). Lance le
-- telechargement au 1er appel.
function ARK_IMAGE.GetMaterial(url)
    if not url or url == "" then return nil end

    local c = Cache[url]
    if c then return c.mat end   -- mat = nil tant que pas pret

    -- Defense en profondeur : JAMAIS de fetch hors whitelist (anti IP-grab). Le serveur
    -- ne devrait envoyer que du valide, on re-verifie quand meme cote client.
    if not (ARK_IMAGE.ValidateURL and ARK_IMAGE.ValidateURL(url)) then
        Cache[url] = { failed = true } return nil
    end

    Cache[url] = { loading = true }   -- dedup : les autres entites meme URL ne re-fetchent pas
    startDownload(url)
    return nil
end

-- ── Rendu de l'entite : quad texture double-face ───────────────────────────────
local WHITE = Color(255, 255, 255, 255)

function ENT:Initialize()
    self:DrawShadow(false)
    -- Bornes de rendu genereuses et fixes (la taille reelle arrive en DTVar juste apres,
    -- mais on ne veut pas etre culle entre-temps). Base sur le cote max autorise.
    local m = (ARK_IMAGE.MAX_SIZE or 400) + 16
    self:SetRenderBounds(Vector(-m, -m, -m), Vector(m, m, m))
end

-- Passe opaque : NE RIEN dessiner. Empeche le modele porteur (cube) d'apparaitre comme
-- un prop sous l'image. Le rendu se fait uniquement via DrawTranslucent (le quad).
function ENT:Draw()
end

-- Groupe translucide : gere l'alpha des PNG (sinon transparence non blendee).
function ENT:GetRenderGroup()
    return RENDERGROUP_TRANSLUCENT
end

-- Rendu dans la passe translucide (RENDERGROUP_TRANSLUCENT -> DrawTranslucent, pas Draw).
function ENT:DrawTranslucent()
    local url = self:GetImgURL()
    if url == "" then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local dist = ARK_IMAGE.RENDER_DIST or 8000
    if lp:GetPos():DistToSqr(self:GetPos()) > (dist * dist) then return end

    local mat = ARK_IMAGE.GetMaterial(url)
    if not mat then return end   -- en cours de telechargement ou echec : rien a dessiner

    local ang = self:GetAngles()
    local r = ang:Right() * (self:GetImgWidth()  * 0.5)
    local u = ang:Up()    * (self:GetImgHeight() * 0.5)
    local p = self:GetPos()

    render.SetMaterial(mat)
    -- recto (UV 0,0 en haut-gauche)
    render.DrawQuad(p - r + u, p + r + u, p + r - u, p - r - u, WHITE)
    -- verso (ordre inverse) : visible des deux cotes
    render.DrawQuad(p - r - u, p + r - u, p + r + u, p - r + u, WHITE)
end

