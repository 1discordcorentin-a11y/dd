-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_2d0e8d2ed894.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_pub/lua/","sunseteasy_pub/cl_images.lua",[=[
--[[
    Sunset EasyRP - PUBLICITES
    Images (client) : telechargement imgur, cache disque, defilement.

    Rien n'est telecharge tant que le joueur n'a vu aucune pub : la
    premiere pub dessinee appelle SunsetPub.DemarrerImages().
    Une image a la fois, gardee dans data/sunseteasy_pub/ (nom = CRC du
    lien) : au prochain join, pas de nouveau telechargement.
    Pas de DHTML (crash des clients 32 bits) : http.Fetch + Material().

    Defilement cale sur CurTime() : tous les joueurs et toutes les pubs
    changent d'image en meme temps.
]]--

SunsetPub = SunsetPub or {}

local DOSSIER = "sunseteasy_pub"

local tListe          -- liens recus du serveur (nil = pas encore recus)
local nIntervalle, nFondu
local tEtat  = {}     -- lien -> { mat, u0, v0, u1, v1 } ou { erreur = "..." }
local tEssais = {}    -- lien -> nombre d'echecs
local tFile  = {}     -- liens a traiter
local bDemarre, bOccupe = false, false

local function liste()
    if tListe then return tListe end
    -- avant la reponse du serveur : le meme fichier config, cote client
    local t, tVus = {}, {}
    for _, sBrut in ipairs(SunsetPub.Config.Images or {}) do
        local sLien = SunsetPub.NormaliserLien(sBrut)
        if sLien and not tVus[sLien] then
            tVus[sLien] = true
            t[#t + 1] = sLien
        end
    end
    return t
end

-- Largeur, hauteur et type ("png"/"jpg") lus dans l'en-tete du fichier.
local function enTete(s)
    if string.sub(s, 1, 8) == "\137PNG\r\n\26\n" and #s >= 24 then
        local function u32(i)
            local a, b, c, d = string.byte(s, i, i + 3)
            return ((a * 256 + b) * 256 + c) * 256 + d
        end
        return u32(17), u32(21), "png"
    end

    if string.sub(s, 1, 3) == "\255\216\255" then
        local i, n = 3, #s
        while i + 8 <= n do
            if string.byte(s, i) ~= 255 then
                i = i + 1
            else
                local m = string.byte(s, i + 1)
                if m == 255 then
                    i = i + 1
                elseif m == 0xD8 or m == 0x01 or (m >= 0xD0 and m <= 0xD7) then
                    i = i + 2
                else
                    -- SOF0..SOF15 (sauf DHT C4, JPG C8, DAC CC) : dimensions
                    if m >= 0xC0 and m <= 0xCF and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then
                        local h = string.byte(s, i + 5) * 256 + string.byte(s, i + 6)
                        local w = string.byte(s, i + 7) * 256 + string.byte(s, i + 8)
                        return w, h, "jpg"
                    end
                    i = i + 2 + string.byte(s, i + 2) * 256 + string.byte(s, i + 3)
                end
            end
        end
        return nil, nil, "jpg"
    end

    return nil
end

-- Recadrage centre en 16:9 (jamais deforme).
local function uvRecadrage(w, h)
    local nCible = 16 / 9
    if not w or not h or w <= 0 or h <= 0 then return 0, 0, 1, 1 end
    local r = w / h
    if r > nCible then
        local k = (1 - nCible / r) / 2
        return k, 0, 1 - k, 1
    end
    local k = (1 - r / nCible) / 2
    return 0, k, 1, 1 - k
end

local suivant

local function echec(sLien, sRaison)
    bOccupe = false
    tEssais[sLien] = (tEssais[sLien] or 0) + 1
    if tEssais[sLien] < 2 then
        -- un seul nouvel essai, une minute plus tard (imgur qui rame...)
        timer.Simple(60, function()
            tFile[#tFile + 1] = sLien
            suivant()
        end)
    else
        tEtat[sLien] = { erreur = sRaison }
        print(("[SunsetPub] Image non chargee : %s (%s)"):format(sLien, sRaison))
    end
    timer.Simple(0, suivant)
end

local function chargerMateriau(sLien, sChemin, sContenu)
    local w, h = enTete(sContenu)
    local mat = Material("data/" .. sChemin, "smooth mips")
    if not mat or mat:IsError() then
        tEtat[sLien] = { erreur = "image illisible par Garry's Mod" }
        print(("[SunsetPub] Image illisible : %s"):format(sLien))
        return
    end
    local u0, v0, u1, v1 = uvRecadrage(w, h)
    tEtat[sLien] = { mat = mat, u0 = u0, v0 = v0, u1 = u1, v1 = v1 }
end

function suivant()
    if bOccupe then return end
    local sLien = table.remove(tFile, 1)
    if not sLien then return end
    if tEtat[sLien] then return suivant() end

    local sBase = DOSSIER .. "/" .. util.CRC(sLien)
    for _, sExt in ipairs({ "png", "jpg" }) do
        local sChemin = sBase .. "." .. sExt
        if file.Exists(sChemin, "DATA") then
            chargerMateriau(sLien, sChemin, file.Read(sChemin, "DATA") or "")
            timer.Simple(0, suivant) -- un Material() par frame au plus
            return
        end
    end

    bOccupe = true
    http.Fetch(sLien, function(sCorps, nTaille, _, nCode)
        if nCode ~= 200 then return echec(sLien, "HTTP " .. tostring(nCode)) end
        if nTaille > (SunsetPub.Config.PoidsMax or 4194304) then return echec(sLien, "image trop lourde") end
        local _, _, sExt = enTete(sCorps)
        if not sExt then return echec(sLien, "pas un PNG/JPG (GIF et WEBP non supportes)") end

        file.CreateDir(DOSSIER)
        local sChemin = sBase .. "." .. sExt
        file.Write(sChemin, sCorps)
        bOccupe = false
        chargerMateriau(sLien, sChemin, sCorps)
        timer.Simple(0, suivant)
    end, function(sErr)
        echec(sLien, tostring(sErr))
    end)
end

-- Appelee par la premiere pub dessinee.
function SunsetPub.DemarrerImages()
    if bDemarre then return end
    bDemarre = true
    for _, sLien in ipairs(liste()) do tFile[#tFile + 1] = sLien end
    suivant()
end

-- Supprime du cache disque les images qui ne sont plus dans la config.
local function nettoyerCache(t)
    local tGarder = {}
    for _, sLien in ipairs(t) do tGarder[util.CRC(sLien)] = true end
    for _, sFichier in ipairs((file.Find(DOSSIER .. "/*", "DATA"))) do
        local sCrc = string.match(sFichier, "^(%d+)%.")
        if sCrc and not tGarder[sCrc] then file.Delete(DOSSIER .. "/" .. sFichier) end
    end
end

net.Receive("SunsetPub_Images", function()
    local t = {}
    for i = 1, net.ReadUInt(6) do t[i] = net.ReadString() end
    nIntervalle = net.ReadFloat()
    nFondu = net.ReadFloat()
    tListe = t
    nettoyerCache(t)
    if bDemarre then
        for _, sLien in ipairs(t) do
            if not tEtat[sLien] then tFile[#tFile + 1] = sLien end
        end
        suivant()
    end
end)

hook.Add("InitPostEntity", "SunsetPub_Demande", function()
    net.Start("SunsetPub_Demande")
    net.SendToServer()
end)

-- =====================================================
--  Defilement
-- =====================================================

local nFrame, tPretes = -1, {}

-- Images chargees, dans l'ordre de la config (calcule une fois par frame).
function SunsetPub.ImagesPretes()
    local f = FrameNumber()
    if f == nFrame then return tPretes end
    nFrame = f
    tPretes = {}
    for _, sLien in ipairs(liste()) do
        local e = tEtat[sLien]
        if e and e.mat then tPretes[#tPretes + 1] = e end
    end
    return tPretes
end

-- Image a afficher, image precedente (pendant le fondu) et avancement du
-- fondu (0 -> 1).
function SunsetPub.ImageCourante(t)
    local n = #t
    if n <= 1 then return t[1], nil, 1 end
    local nI = math.max(tonumber(nIntervalle or SunsetPub.Config.Intervalle) or 10, 1)
    local nF = math.Clamp(tonumber(nFondu or SunsetPub.Config.Fondu) or 0.8, 0.01, nI)
    local T = CurTime()
    local iCreneau = math.floor(T / nI)
    local nDans = T - iCreneau * nI
    local cur = t[iCreneau % n + 1]
    if nDans < nF then
        return cur, t[(iCreneau - 1) % n + 1], nDans / nF
    end
    return cur, nil, 1
end
]=])
A("addons/sunseteasy_pub/lua/","sunseteasy_pub/cl_rendu.lua",[=[
--[[
    Sunset EasyRP - PUBLICITES
    Rendu (client) : structure + image, et fantome du tool.

    Pour ne pas faire laguer :
      - le moteur n'appelle ENT:Draw que pour une pub dans le champ de
        vision et dans une zone visible de la map (render bounds + PVS) :
        aucun calcul d'angle a faire de notre cote ;
      - au-dela de Config.Distance : rien ; au-dela de 45 % de cette
        distance : plus les petits details (baguettes, projecteurs) ;
      - une face vue de dos n'est pas dessinee ;
      - la structure = un seul modele cube (PHX, livre avec GMod) redessine
        a chaque piece avec une matrice d'echelle : aucun contenu a
        telecharger pour les joueurs.

    /!\ HDR : image a Config.Luminosite (pas de blanc pur).
]]--

SunsetPub = SunsetPub or {}

surface.CreateFont("SunsetPub_Titre", { font = "Montserrat", size = 96, weight = 900, antialias = true })
surface.CreateFont("SunsetPub_Sous",  { font = "Montserrat", size = 48, weight = 700, antialias = true })

local MODELE  = "models/hunter/blocks/cube025x025x025.mdl"
local MATIERE = "models/debug/debugwhite" -- blanc eclaire par la map, teinte par piece
local LARG_2D = 1024                       -- largeur du canvas 3D2D d'une image

local csCube, vCubeTaille, vCubeCentre

local function cube()
    if IsValid(csCube) then return csCube end
    -- SUNSET PERF 28/10/2026 : modele garde dans SunsetPub (un lua refresh n'en cree plus un 2e)
    csCube = SunsetPub.csCube
    if not IsValid(csCube) then
        csCube = ClientsideModel(MODELE, RENDERGROUP_OPAQUE)
        if not IsValid(csCube) then return end
        csCube:SetNoDraw(true)
        csCube:SetMaterial(MATIERE)
        csCube:DrawShadow(false)
        SunsetPub.csCube = csCube
    end
    local mn, mx = csCube:GetModelBounds()
    vCubeTaille = mx - mn
    vCubeCentre = (mn + mx) * 0.5
    return csCube
end

-- SUNSET PERF 28/10/2026 : 240 Ko/s de dechets a la capture joueur du 28/10 (un LocalToWorld =
-- un Vector + un Angle par piece, une quinzaine d'objets par face, a chaque image et pour chaque
-- pub visible). Une pub ne bouge que si un admin la deplace : la position et l'angle de chaque
-- piece et de chaque face sont gardes sur l'entite (tCache) et recalcules seulement si sa
-- position, son angle ou sa geometrie changent. Memes valeurs, rendu identique.
local vVersOeil = Vector(0, 0, 0)

-- Dessine les pieces de la structure. cTeinte : couleur unique (fantome).
local function dessinerBoites(vPos, aAng, geo, bDetails, cTeinte, tCache)
    local cs = cube()
    if not cs then return end
    for i, b in ipairs(geo.boites) do
        if bDetails or not b.detail then
            if not b.matrice then
                local vEch = Vector(b.taille.x / vCubeTaille.x, b.taille.y / vCubeTaille.y, b.taille.z / vCubeTaille.z)
                local m = Matrix()
                m:Scale(vEch)
                b.matrice = m
                -- le centre du modele (mis a l'echelle) doit tomber sur b.pos
                local vDecal = Vector(vCubeCentre.x * vEch.x, vCubeCentre.y * vEch.y, vCubeCentre.z * vEch.z)
                vDecal:Rotate(b.ang)
                b.posModele = b.pos - vDecal
            end
            local wp, wa
            local tB = tCache and tCache[i]
            if tB then
                wp, wa = tB[1], tB[2]
            else
                wp, wa = LocalToWorld(b.posModele, b.ang, vPos, aAng)
                if tCache then tCache[i] = { wp, wa } end
            end
            local c = cTeinte or b.col
            cs:SetRenderOrigin(wp)
            cs:SetRenderAngles(wa)
            cs:EnableMatrix("RenderMultiply", b.matrice)
            render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
            cs:InvalidateBoneCache()
            cs:SetupBones()
            cs:DrawModel()
        end
    end
    render.SetColorModulation(1, 1, 1)
end

-- Ouvre un contexte 3D2D sur une face d'image et appelle fn(w, h).
-- tCache[i] = { wp, avant, angle 3D2D, origine, echelle, hauteur } de la face i.
local function dessinerFace(vPos, aAng, f, geo, fn, tCache, i, vEye)
    local tF = tCache and tCache[i]
    if not tF then
        local wp, wa = LocalToWorld(f.pos, f.ang, vPos, aAng)
        local a = Angle(wa.p, wa.y, wa.r)
        a:RotateAroundAxis(a:Up(), 90)
        a:RotateAroundAxis(a:Forward(), 90)
        local nEchelle = geo.W / LARG_2D
        local h = geo.H / nEchelle
        -- x 2D = Forward (droite vue de face), y 2D = Right (vers le bas)
        local vOrigine = wp - a:Forward() * (geo.W / 2) - a:Right() * (geo.H / 2)
        tF = { wp, wa:Forward(), a, vOrigine, nEchelle, h }
        if tCache then tCache[i] = tF end
    end
    -- face vue de dos : invisible en 3D2D de toute facon
    vVersOeil:Set(vEye or EyePos())
    vVersOeil:Sub(tF[1])
    if vVersOeil:Dot(tF[2]) <= 0 then return end

    cam.Start3D2D(tF[4], tF[3], tF[5])
        fn(LARG_2D, tF[6])
    cam.End3D2D()
end

local COL_FOND  = Color(24, 26, 34)
local COL_ORANG = Color(232, 140, 70)
local COL_TXT   = Color(196, 198, 208)

local function dessinerImage(e, w, h, nAlpha, L)
    surface.SetMaterial(e.mat)
    surface.SetDrawColor(L, L, L, nAlpha)
    surface.DrawTexturedRectUV(0, 0, w, h, e.u0, e.v0, e.u1, e.v1)
end

local function contenuPub(w, h)
    local tPretes = SunsetPub.ImagesPretes()
    if #tPretes == 0 then
        surface.SetDrawColor(COL_FOND)
        surface.DrawRect(0, 0, w, h)
        draw.SimpleText("SUNSET EASYRP", "SunsetPub_Titre", w / 2, h / 2 - 36, COL_ORANG, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Votre publicite ici", "SunsetPub_Sous", w / 2, h / 2 + 52, COL_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end

    local L = math.Clamp(tonumber(SunsetPub.Config.Luminosite) or 225, 0, 255)
    local cur, prev, f = SunsetPub.ImageCourante(tPretes)
    -- fond noir : une image PNG transparente ne laisse pas voir le cadre
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawRect(0, 0, w, h)
    if prev then dessinerImage(prev, w, h, 255, L) end
    dessinerImage(cur, w, h, 255 * f, L)
end

function SunsetPub.DessinerPub(ent)
    local geo = ent.PubGeo
    if not geo then return end

    local vPos = ent:GetPos()
    local tDist = SunsetPub.Config.Distance or {}
    local nMax = tonumber(tDist[ent:GetSupport()]) or 4000
    local vEye = EyePos()
    local d2 = vEye:DistToSqr(vPos)
    if d2 > nMax * nMax then return end

    SunsetPub.DemarrerImages() -- la premiere pub vue lance les telechargements

    local aAng = ent:GetAngles()
    -- geometrie monde gardee tant que la pub n'a pas bouge (comparaison exacte des flottants)
    local c = ent.PubCache
    if not c or c.geo ~= geo or c.pos.x ~= vPos.x or c.pos.y ~= vPos.y or c.pos.z ~= vPos.z
        or c.ang.p ~= aAng.p or c.ang.y ~= aAng.y or c.ang.r ~= aAng.r then
        c = { geo = geo, pos = vPos, ang = aAng, boites = {}, faces = {} }
        ent.PubCache = c
    end
    dessinerBoites(vPos, aAng, geo, d2 < (nMax * 0.45) ^ 2, nil, c.boites)
    for i, f in ipairs(geo.faces) do
        dessinerFace(vPos, aAng, f, geo, contenuPub, c.faces, i, vEye)
    end
end

-- =====================================================
--  Fantome du tool : la pub telle qu'elle sera posee
-- =====================================================

local COL_FANTOME = Color(80, 220, 140)

local function contenuFantome(w, h)
    surface.SetDrawColor(80, 220, 140, 60)
    surface.DrawRect(0, 0, w, h)
end

hook.Add("PostDrawTranslucentRenderables", "SunsetPub_Fantome", function(bDepth, bSkybox)
    if bDepth or bSkybox then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" or not wep.GetMode or wep:GetMode() ~= "sunset_pub" then return end
    if not SunsetPub.PeutEditer(ply) then return end

    local tr = ply:GetEyeTrace()
    if IsValid(tr.Entity) and tr.Entity:GetClass() == "sunseteasy_pub" then return end

    local sType = GetConVarString("sunset_pub_type")
    local pos, ang = SunsetPub.Placement(ply, tr, sType)
    if not pos then return end
    local geo = SunsetPub.Geometrie(sType, GetConVarNumber("sunset_pub_taille") / 100)
    if not geo then return end

    render.SetBlend(0.45)
    dessinerBoites(pos, ang, geo, true, COL_FANTOME)
    render.SetBlend(1)
    for _, f in ipairs(geo.faces) do
        dessinerFace(pos, ang, f, geo, contenuFantome)
    end
end)
]=])
A("addons/sunseteasy_pub/lua/","sunseteasy_pub/sh_config.lua",[=[
--[[
    Sunset EasyRP - PUBLICITES
    Configuration : le seul fichier a toucher.

    CHANGER LES PUBS : mets tes liens imgur dans Images ci-dessous et
    uploade ce fichier sur le serveur. C'est tout : le serveur le relit
    toutes les 5 s et les pubs changent chez tous les joueurs connectes,
    sans reboot ni deco/reco. (sunset_pub_recharger dans la console force
    la relecture tout de suite.)

      - 1 lien     -> l'image reste fixe sur toutes les pubs
      - plusieurs  -> elles defilent toutes en meme temps (Intervalle)
      - aucun      -> panneau "Votre publicite ici"

    Liens acceptes :  https://i.imgur.com/AbCdE12.png  (ou .jpg)
                      https://imgur.com/AbCdE12        (converti tout seul)
    PAS d'album (imgur.com/a/...) ni de galerie : ouvre l'image, clic droit
    > "Copier l'adresse de l'image".
    Format conseille : 1280 x 720 (16:9), PNG ou JPG, moins de 2 Mo.
    Une image d'un autre format est recadree au centre, jamais deformee.
    GIF animes et WEBP : non supportes par Garry's Mod.
]]--

SunsetPub = SunsetPub or {}

SunsetPub.Config = {
    Images = {
        "https://i.imgur.com/qW6MRg5.jpeg",
    },

    Intervalle = 10,   -- secondes entre deux images (si plusieurs liens)
    Fondu      = 0.8,  -- duree du fondu d'une image a l'autre (secondes)

    -- Distance max d'affichage (unites, 1 m ~ 52 unites). Au-dela : rien
    -- n'est dessine. Une pub hors de l'ecran n'est jamais dessinee non plus.
    Distance = {
        mur  = 3000,
        mat  = 4000,
        toit = 6000,
    },

    -- Luminosite de l'image (255 = max). Pas 255 : l'auto-exposition HDR
    -- eblouit avec un blanc pur.
    Luminosite = 225,

    -- Poids max d'une image telechargee (octets)
    PoidsMax = 4 * 1024 * 1024,

    -- Groupes qui peuvent poser / deplacer / supprimer les pubs
    -- (les superadmins le peuvent toujours)
    Groupes = {
        superadmin = true,
    },
}
]=])
A("addons/sunseteasy_pub/lua/","sunseteasy_pub/sh_supports.lua",[=[
--[[
    Sunset EasyRP - PUBLICITES
    Supports (partage) : dimensions, structure, collisions, placement,
    liens imgur, droits.

    Repere local d'une pub : +X = cote affiche (vers les passants),
    +Y = gauche vue de face, +Z = haut. Origine :
      mur  -> sur le mur, au centre de l'image
      mat  -> au sol, au pied du mat
      toit -> sur le toit, au pied de la structure
    Toutes les images sont en 16:9 : un meme lien va sur tous les supports.

    /!\ Les emplacements de sv_emplacements.lua ont ete calcules avec ces
    dimensions (volume libre, pas d'arbre ni de fenetre) : si tu les
    agrandis, verifie les pubs deja posees.
]]--

SunsetPub = SunsetPub or {}

SunsetPub.Supports = {
    mat  = { Nom = "Mat au sol",       W = 256, H = 144, Bas = 150, Epaisseur = 12, Marge = 6 },
    mur  = { Nom = "Support mural",    W = 160, H = 90,  Epaisseur = 4,  Marge = 5 },
    toit = { Nom = "Panneau sur toit", W = 420, H = 236, Bas = 110, Epaisseur = 10, Marge = 8 },
}
SunsetPub.Ordre = { "mat", "mur", "toit" }

-- Couleurs de la structure (gris neutres : jamais de blanc pur, HDR)
local COL_CADRE  = Color(38, 40, 46)
local COL_ALU    = Color(150, 153, 160)
local COL_POTEAU = Color(105, 108, 114)
local COL_SOMBRE = Color(62, 64, 70)
local COL_SPOT   = Color(30, 31, 35)

local ANG0 = Angle(0, 0, 0)

-- Echelle par pub (slider du tool) : 50 % a 150 %, par pas de 5 %.
function SunsetPub.Taille(n)
    n = math.Clamp(tonumber(n) or 1, 0.5, 1.5)
    return math.Round(n * 20) / 20
end

-- =====================================================
--  Geometrie
-- =====================================================

local function boite(t, x, y, z, sx, sy, sz, col, bDetail, ang)
    t[#t + 1] = {
        pos = Vector(x, y, z), taille = Vector(sx, sy, sz),
        col = col, detail = bDetail, ang = ang or ANG0,
    }
end

-- Cadre alu en relief autour d'une image de centre (x, 0, cz).
-- nSens = 1 : face vers +X, -1 : face vers -X.
local function baguettes(t, x, cz, W, H, m, nSens)
    local e = 2
    local px = x + nSens * e / 2
    boite(t, px, 0, cz + H / 2 + m / 2, e, W + 2 * m, m, COL_ALU, true)
    boite(t, px, 0, cz - H / 2 - m / 2, e, W + 2 * m, m, COL_ALU, true)
    boite(t, px,  W / 2 + m / 2, cz, e, m, H, COL_ALU, true)
    boite(t, px, -W / 2 - m / 2, cz, e, m, H, COL_ALU, true)
end

-- Bras horizontal (de x0 a x1, a la hauteur z) termine par un projecteur
-- incline de nPitch degres.
local function spot(t, x0, x1, y, z, s, nPitch)
    boite(t, (x0 + x1) / 2, y, z, math.abs(x1 - x0), 2.5 * s, 2.5 * s, COL_SOMBRE, true)
    boite(t, x1, y, z - 2 * s, 8 * s, 12 * s, 5 * s, COL_SPOT, true, Angle(nPitch, 0, 0))
end

local function construire(sType, s)
    local def = SunsetPub.Supports[sType]
    local W, H, m = def.W * s, def.H * s, def.Marge * s
    local T = def.Epaisseur * s
    local g = { W = W, H = H, boites = {}, faces = {}, convexes = {} }
    local b = g.boites

    if sType == "mur" then
        boite(b, T / 2, 0, 0, T, W + 2 * m, H + 2 * m, COL_CADRE)
        baguettes(b, T, 0, W, H, m, 1)
        for _, y in ipairs({ -W / 4, W / 4 }) do
            spot(b, 0, 26 * s, y, H / 2 + m + 8 * s, s, -35)
        end
        g.faces[1] = { pos = Vector(T + 0.8, 0, 0), ang = Angle(0, 0, 0) }
        g.convexes[1] = { Vector(0, -(W / 2 + m), -(H / 2 + m)), Vector(T + 2, W / 2 + m, H / 2 + m) }
        g.mins = Vector(-1, -(W / 2 + m + 2), -(H / 2 + m + 2))
        g.maxs = Vector(32 * s, W / 2 + m + 2, H / 2 + m + 16 * s)

    elseif sType == "mat" then
        local PB = def.Bas * s
        local cz = PB + H / 2
        local haut = PB + H + m
        boite(b, 0, 0, 1.5 * s, 36 * s, 36 * s, 3 * s, COL_SOMBRE)
        boite(b, 0, 0, (PB + 4) / 2, 12 * s, 12 * s, PB + 4, COL_POTEAU)
        boite(b, 0, 0, cz, T, W + 2 * m, H + 2 * m, COL_CADRE)
        baguettes(b, T / 2, cz, W, H, m, 1)
        baguettes(b, -T / 2, cz, W, H, m, -1)
        -- deux projecteurs au-dessus de chaque face
        for _, nSens in ipairs({ 1, -1 }) do
            for _, y in ipairs({ -W / 4, W / 4 }) do
                spot(b, nSens * T / 2, nSens * (T / 2 + 30 * s), y, haut + 1.5 * s, s, -35 * nSens)
            end
        end
        g.faces[1] = { pos = Vector(T / 2 + 0.8, 0, cz), ang = Angle(0, 0, 0) }
        g.faces[2] = { pos = Vector(-(T / 2 + 0.8), 0, cz), ang = Angle(0, 180, 0) }
        g.convexes[1] = { Vector(-7 * s, -7 * s, 0), Vector(7 * s, 7 * s, PB) }
        g.convexes[2] = { Vector(-(T / 2 + 2), -(W / 2 + m), PB - m), Vector(T / 2 + 2, W / 2 + m, haut) }
        g.mins = Vector(-(T / 2 + 40 * s), -(W / 2 + m + 4), 0)
        g.maxs = Vector(T / 2 + 40 * s, W / 2 + m + 4, haut + 12 * s)

    elseif sType == "toit" then
        local PB = def.Bas * s
        local cz = PB + H / 2
        local haut = PB + H + m
        local xp = -(T / 2 + 5 * s) -- poteaux juste derriere le panneau
        boite(b, 0, 0, cz, T, W + 2 * m, H + 2 * m, COL_CADRE)
        baguettes(b, T / 2, cz, W, H, m, 1)
        -- structure arriere : 3 poteaux + 2 traverses + jambes de force
        local hj = PB + H * 0.35
        local lj = math.sqrt((45 * s) ^ 2 + hj ^ 2)
        local aj = Angle(-math.deg(math.asin(hj / lj)), 0, 0)
        for _, y in ipairs({ -(W / 2 - 24 * s), 0, W / 2 - 24 * s }) do
            boite(b, xp, y, haut / 2, 10 * s, 10 * s, haut, COL_POTEAU)
            boite(b, xp - 22.5 * s, y, hj / 2, lj, 6 * s, 6 * s, COL_POTEAU, false, aj)
        end
        for _, z in ipairs({ PB + 15 * s, haut - 15 * s }) do
            boite(b, xp, 0, z, 8 * s, W - 40 * s, 6 * s, COL_POTEAU)
        end
        -- passerelle d'entretien devant + 3 projecteurs vers le haut
        boite(b, T / 2 + 17 * s, 0, PB - 10 * s, 34 * s, W + 2 * m, 3 * s, COL_SOMBRE)
        for _, y in ipairs({ -W / 3, 0, W / 3 }) do
            spot(b, T / 2 + 34 * s, T / 2 + 42 * s, y, PB - 7 * s, s, 40)
        end
        g.faces[1] = { pos = Vector(T / 2 + 0.8, 0, cz), ang = Angle(0, 0, 0) }
        g.convexes[1] = { Vector(-(T / 2 + 2), -(W / 2 + m), PB - m), Vector(T / 2 + 2, W / 2 + m, haut) }
        g.convexes[2] = { Vector(T / 2, -(W / 2 + m), PB - 12 * s), Vector(T / 2 + 34 * s, W / 2 + m, PB - 8 * s) }
        g.convexes[3] = { Vector(xp - 5 * s, -(W / 2 - 19 * s), 0), Vector(xp + 5 * s, W / 2 - 19 * s, haut) }
        g.mins = Vector(xp - 55 * s, -(W / 2 + m + 4), 0)
        g.maxs = Vector(T / 2 + 50 * s, W / 2 + m + 4, haut + 4)
    end

    return g
end

local tCache = {}

-- Geometrie d'un support a une taille donnee (cachee : la meme table sert
-- a toutes les pubs identiques).
function SunsetPub.Geometrie(sType, nTaille)
    if not SunsetPub.Supports[sType] then return nil end
    local s = SunsetPub.Taille(nTaille)
    local sCle = sType .. ":" .. s
    if not tCache[sCle] then tCache[sCle] = construire(sType, s) end
    return tCache[sCle]
end

-- =====================================================
--  Placement (tool + fantome client)
-- =====================================================

-- Renvoie pos, ang (ou nil, nil, raison) pour poser sType la ou vise ply.
function SunsetPub.Placement(ply, tr, sType)
    if not SunsetPub.Supports[sType] then return nil, nil, "Support inconnu." end
    if not tr or not tr.Hit or tr.HitSky then return nil, nil, "Vise une surface." end

    local n = tr.HitNormal
    if sType == "mur" then
        if math.abs(n.z) > 0.3 then return nil, nil, "Vise un mur." end
        local nh = Vector(n.x, n.y, 0)
        nh:Normalize()
        return tr.HitPos + nh * 0.2, Angle(0, nh:Angle().y, 0)
    end

    if n.z < 0.7 then return nil, nil, "Vise le sol ou le toit." end
    -- la pub se tourne vers l'admin qui la pose (pas de 5 degres)
    local nYaw = (ply:GetPos() - tr.HitPos):Angle().y
    return tr.HitPos, Angle(0, math.Round(nYaw / 5) * 5, 0)
end

-- =====================================================
--  Liens imgur
-- =====================================================

-- Lien imgur (ou lien direct .png/.jpg) -> lien direct vers l'image,
-- ou nil + raison.
function SunsetPub.NormaliserLien(sBrut)
    local s = string.Trim(tostring(sBrut or ""))
    if s == "" then return nil, "lien vide" end
    if not string.find(s, "^https?://") then s = "https://" .. s end

    local sHote, sChemin = string.match(s, "^https?://([^/]+)(/.*)$")
    if not sHote then return nil, "lien invalide" end
    sHote = string.lower(sHote)
    -- sans ?parametres ni #ancre (gsub renvoie 2 valeurs : passer par un local)
    local sPropre = string.gsub(sChemin, "[%?#].*$", "")
    sChemin = sPropre

    if sHote == "imgur.com" or sHote == "www.imgur.com" or sHote == "m.imgur.com" or sHote == "i.imgur.com" then
        if string.find(sChemin, "^/a/") or string.find(sChemin, "^/gallery/") or string.find(sChemin, "^/t/") then
            return nil, "album ou galerie imgur : ouvre l'image et copie l'adresse de l'image"
        end
        local sId, sExt = string.match(sChemin, "^/(%w+)%.?(%w*)$")
        if not sId then return nil, "lien imgur non reconnu" end
        sExt = string.lower(sExt)
        if sExt ~= "png" and sExt ~= "jpg" and sExt ~= "jpeg" then sExt = "png" end
        return "https://i.imgur.com/" .. sId .. "." .. sExt
    end

    local sBas = string.lower(sChemin)
    if not string.find(sBas, "%.png$") and not string.find(sBas, "%.jpe?g$") then
        return nil, "le lien doit finir par .png ou .jpg"
    end
    return "https://" .. sHote .. sChemin
end

-- =====================================================
--  Droits
-- =====================================================

function SunsetPub.PeutEditer(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply:IsSuperAdmin() then return true end
    local tGroupes = SunsetPub.Config and SunsetPub.Config.Groupes or {}
    return tGroupes[ply:GetUserGroup()] == true
end
]=])
A("addons/sunseteasy_purge/lua/","sunseteasy_purge/cl_ambiance.lua",[=[
--[[
    SunsetEasyRP - Purge d'Halloween
    Joueur : nuit, brouillard, ciel, filtre, sons

    De l'annonce a la fin des resultats (SPurge:Ambiance), en fondu :
      - nuit : le serveur assombrit l'eclairage de la carte (engine.LightStyle), ici on recharge les
        lightmaps une fois a chaque changement (petit a-coup voulu, a l'annonce et a la fin) ;
      - brouillard epais et sombre (remplace celui d'Halloween de sunseteasy_automn, qui s'efface) ;
      - ciel assombri, filtre de couleur terne et un peu rouge ;
      - sirene, cris de zombies au loin de temps en temps.
]]--

local P = SunsetPurge
local A = P.Config.Ambiance
local S = P.Config.Sons
local L = P.Config.LuneDeSang

local fFondu = 0
local fLune = 0          -- fondu de la lune de sang (0 = nuit normale, 1 = tout rouge)
local bNuitAppliquee = false
local sStyleVu = "m"

-- ---------------------------------------------------------------------------
-- Nuit : les lightmaps sont recalculees avec le style de lumiere pose par le serveur
-- ---------------------------------------------------------------------------
local function RechargerLumieres()
    if not A.Nuit then return end
    render.RedownloadAllLightmaps(true)
end

-- ---------------------------------------------------------------------------
-- Ciel : $color des 6 faces du ciel de la carte (remis a l'identique a la fin)
-- Les couleurs d'origine sont gardees dans SunsetPurge (survivent a un rechargement du fichier en
-- pleine purge : sinon on relevait le ciel deja assombri comme « origine » et il restait noir).
-- Un $color absent se lit (0, 0, 0) : on le traite comme (1, 1, 1), la couleur normale.
-- ---------------------------------------------------------------------------
P.CielOrig = P.CielOrig or {}
local tCielOrig = P.CielOrig
local function MateriauxCiel()
    local cv = GetConVar("sv_skyname")
    local sSky = cv and cv:GetString() or ""
    if sSky == "" then return {} end
    local tOut = {}
    for _, sBase in ipairs({ sSky, sSky .. "_hdr" }) do
        for _, sFace in ipairs({ "bk", "dn", "ft", "lf", "rt", "up" }) do
            local m = Material("skybox/" .. sBase .. sFace)
            if m and not m:IsError() then tOut[#tOut + 1] = m end
        end
    end
    return tOut
end

local tCielMats = {}
-- couleur du ciel : nuit (A.Ciel), qui vire au rouge pendant la lune de sang (L.Ciel)
local function TeinterCiel()
    local fx, fy, fz = Lerp(fLune, A.Ciel.x, L.Ciel.x), Lerp(fLune, A.Ciel.y, L.Ciel.y), Lerp(fLune, A.Ciel.z, L.Ciel.z)
    for _, m in ipairs(tCielMats) do
        local o = tCielOrig[m:GetName()]
        if o then m:SetVector("$color", Vector(o.x * fx, o.y * fy, o.z * fz)) end
    end
end

local function AssombrirCiel(b)
    if b then
        tCielMats = MateriauxCiel()
        for _, m in ipairs(tCielMats) do
            local sNom = m:GetName()
            if not tCielOrig[sNom] then
                local v = m:GetVector("$color")
                tCielOrig[sNom] = (v and not v:IsZero()) and v or Vector(1, 1, 1)
            end
        end
        TeinterCiel()
    else
        for _, m in ipairs(MateriauxCiel()) do
            m:SetVector("$color", tCielOrig[m:GetName()] or Vector(1, 1, 1))
        end
        for k in pairs(tCielOrig) do tCielOrig[k] = nil end
        tCielMats = {}
    end
end

-- fichier recharge apres la fin d'une purge alors que le ciel etait encore assombri : on le rend
if not P:Ambiance() and next(tCielOrig) then AssombrirCiel(false) end

-- ---------------------------------------------------------------------------
-- Sons
-- ---------------------------------------------------------------------------
local cvVolume = CreateClientConVar("sunset_purge_sons", "1", true, false, "Sons de la purge (sirene, cris) : 0 = coupes", 0, 1)

function P:JouerSon(sQuel)
    if not cvVolume:GetBool() then return end
    if sQuel == "sirene" then
        if S.SireneURL and S.SireneURL ~= "" then
            sound.PlayURL(S.SireneURL, "noblock", function(st) if IsValid(st) then st:SetVolume(0.8) st:Play() end end)
        else
            surface.PlaySound(S.Sirene)
        end
    elseif sQuel == "fin" then
        surface.PlaySound(S.Fin)
    elseif sQuel == "boss" then
        surface.PlaySound(S.Boss)
    elseif sQuel == "ravito" then
        surface.PlaySound(S.Ravitaillement)
    elseif sQuel == "lune" then
        surface.PlaySound(S.Sirene)
        surface.PlaySound(S.Lune)
    elseif sQuel == "cible" then
        surface.PlaySound(S.Cible)
    end
end

local fProchainCri = 0
local function Cris()
    if not cvVolume:GetBool() or #S.Cris == 0 then return end
    if CurTime() < fProchainCri then return end
    fProchainCri = CurTime() + math.Rand(S.CrisIntervalle[1], S.CrisIntervalle[2])
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    -- un cri qui vient d'une direction au hasard, assez loin
    local v = ply:GetPos() + Angle(0, math.random(0, 359), 0):Forward() * math.random(600, 1400) + Vector(0, 0, 60)
    sound.Play(S.Cris[math.random(#S.Cris)], v, 90, math.random(85, 105), 0.7)
end

-- ---------------------------------------------------------------------------
-- Dehors / dedans (comme StormFox 2) : le filtre de nuit s'adoucit a l'interieur
-- 4 fois par seconde, un trait vers le haut depuis les yeux : le ciel = dehors
-- ---------------------------------------------------------------------------
local fDehors, bDehors, fProchainDehors = 1, true, 0
local tTrCiel = { mask = MASK_SOLID_BRUSHONLY }
local vCiel = Vector(0, 0, 4000)
local function Dehors()
    local fNow = CurTime()
    if fNow >= fProchainDehors then
        fProchainDehors = fNow + 0.25
        local v = EyePos()
        tTrCiel.start, tTrCiel.endpos = v, v + vCiel
        local tr = util.TraceLine(tTrCiel)
        bDehors = tr.HitSky or not tr.Hit
    end
    fDehors = math.Approach(fDehors, bDehors and 1 or 0, FrameTime() * 1.5)
end

-- ---------------------------------------------------------------------------
-- Boucle
-- ---------------------------------------------------------------------------
local fProchainCiel = 0
hook.Add("Think", "SunsetPurge:Ambiance", function()
    local bAmb = P:Ambiance()
    local fCible = bAmb and 1 or 0
    if bAmb ~= bNuitAppliquee then
        bNuitAppliquee = bAmb
        AssombrirCiel(bAmb)
    end
    -- eclairage general de la carte change (debut, fin, purge_nuit) : on le recharge, un peu plus
    -- tard car le style de lumiere du serveur peut arriver apres la variable globale. Avec un
    -- light_environment, le serveur ne touche que la lumiere du ciel : rien a recharger.
    local sStyle = GetGlobalString("SPurge:Style", "m")
    if sStyle ~= sStyleVu then
        sStyleVu = sStyle
        timer.Simple(1, RechargerLumieres)
    end
    if bAmb then Dehors() end
    if bAmb and P:Phase() == P.PHASE_PURGE then Cris() end
    -- lune de sang : fondu en 2 s, ciel recolore 10 fois par seconde pendant le fondu seulement
    local fLuneCible = (bAmb and P:Lune()) and 1 or 0
    if fLune ~= fLuneCible then
        fLune = math.Approach(fLune, fLuneCible, FrameTime() * 0.5)
        if bAmb and (fLune == fLuneCible or CurTime() >= fProchainCiel) then
            fProchainCiel = CurTime() + 0.1
            TeinterCiel()
        end
    end
    if fFondu == fCible then return end
    fFondu = math.Approach(fFondu, fCible, FrameTime() * A.Fondu)
end)

-- Arrivee en pleine purge : lightmaps faites avec la nuit (le Think s'en charge au 1er passage)
hook.Add("InitPostEntity", "SunsetPurge:Ambiance", function()
    bNuitAppliquee = false
end)

-- ---------------------------------------------------------------------------
-- Brouillard
-- ---------------------------------------------------------------------------
local B = A.Brouillard
local function Brume(fScale)
    if fFondu <= 0.001 then return end
    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(B.debut * fScale)
    render.FogEnd(Lerp(fFondu, 12000, B.fin) * fScale)
    render.FogMaxDensity(B.densite * fFondu)
    local LB = L.Brouillard
    render.FogColor(Lerp(fLune, B.couleur[1], LB[1]), Lerp(fLune, B.couleur[2], LB[2]), Lerp(fLune, B.couleur[3], LB[3]))
    return true
end

hook.Add("SetupWorldFog", "SunsetPurge:Brume", function()
    return Brume(1)
end)

hook.Add("SetupSkyboxFog", "SunsetPurge:Brume", function(fScale)
    return Brume(fScale)
end)

-- Ciel noye dans la brume (facon Silent Hill) : le ciel de la carte est recouvert de la couleur du
-- brouillard (C.Ambiance.CielBrume = 1 : entierement, 0 : ciel de nuit visible). Sans ca, le
-- brouillard clair efface le decor lointain mais laisse un ciel sombre au-dessus : ca jure.
hook.Add("PostDraw2DSkyBox", "SunsetPurge:CielBrume", function()
    local fA = fFondu * (A.CielBrume or 0)
    if fA <= 0.01 then return end
    local LB = L.Brouillard
    render.OverrideDepthEnable(true, false)
    cam.Start2D()
        surface.SetDrawColor(Lerp(fLune, B.couleur[1], LB[1]), Lerp(fLune, B.couleur[2], LB[2]), Lerp(fLune, B.couleur[3], LB[3]), 255 * fA)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    cam.End2D()
    render.OverrideDepthEnable(false, false)
end)

-- ---------------------------------------------------------------------------
-- Filtre de couleur (une table reutilisee)
-- ---------------------------------------------------------------------------
local tMod = {}
hook.Add("RenderScreenspaceEffects", "SunsetPurge:Filtre", function()
    if fFondu <= 0.01 then return end
    -- a l'interieur, filtre a 45 % : les pieces eclairees ne sont pas noyees dans la nuit
    local fForce = fFondu * (0.45 + 0.55 * fDehors)
    for k, v in pairs(A.Filtre) do
        local fBase = (k == "$pp_colour_contrast" or k == "$pp_colour_colour") and 1 or 0
        tMod[k] = Lerp(fForce, fBase, v)
    end
    if fLune > 0 then tMod["$pp_colour_addr"] = tMod["$pp_colour_addr"] + L.Rouge * fLune end
    DrawColorModify(tMod)
end)

function P:FonduAmbiance()
    return fFondu
end
]=])
A("addons/sunseteasy_purge/lua/","sunseteasy_purge/cl_garage.lua",[=[
--[[
    SunsetEasyRP - Purge d'Halloween
    Joueur : fenetre des garages de la purge (E sur une borne)

    Liste simple des vehicules achetes au concessionnaire : « Sortir » a cote de chacun, et
    « Ranger mes vehicules » en bas. La liste est renvoyee par le serveur apres chaque action.
]]--

local P = SunsetPurge

local vFenetre, vListe
local cRouge = Color(225, 35, 35)
local tVehicules, eGarage, iSortis, iMax = {}, nil, 0, 1

local function Envoyer(iCode, iId)
    net.Start(P.NET)
        net.WriteUInt(iCode, 4)
        net.WriteEntity(eGarage)
        if iId then net.WriteUInt(iId, 32) end
    net.SendToServer()
end

local function Remplir()
    local SUI = SunsetUI
    local C = SUI.Col
    if not IsValid(vListe) then return end
    vListe:Clear()
    if #tVehicules == 0 then
        local v = vListe:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(SUI.R(5))
        function v:Paint(w, h)
            draw.SimpleText("Tu n'as aucun vehicule disponible.", SUI.Font("SemiBold", 0.85), w / 2, h / 2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end
    for _, t in ipairs(tVehicules) do
        local v = vListe:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(SUI.R(2.8))
        v:DockMargin(0, 0, 0, SUI.R(0.35))
        function v:Paint(w, h)
            SUI.BoxStroke(SUI.R(0.6), 0, 0, w, h, C.CardO, C.StrokeO)
            draw.SimpleText(SUI.Ellipsis(t.nom, SUI.Font("Bold", 0.85), w - SUI.R(10)), SUI.Font("Bold", 0.85), SUI.R(0.9), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local b = v:Add("SUI.Button")
        b:Dock(RIGHT)
        b:DockMargin(0, SUI.R(0.4), SUI.R(0.4), SUI.R(0.4))
        b:SetWide(SUI.R(7))
        if t.sorti then
            b:SetLabel("Sorti")
            b:SetStyle("ghost")
            b:SetEnabled(false)
        else
            b:SetLabel("Sortir")
            b:SetStyle(iSortis >= iMax and "ghost" or "accent")
            b.DoClick = function() Envoyer(P.CL_GARAGE_SORTIR, t.id) end
        end
    end
end

function P:RecevoirGarage()
    eGarage = net.ReadEntity()
    tVehicules = {}
    for i = 1, net.ReadUInt(8) do
        tVehicules[i] = { id = net.ReadUInt(32), nom = net.ReadString(), sorti = net.ReadBool() }
    end
    iSortis, iMax = net.ReadUInt(8), net.ReadUInt(8)

    local SUI = SunsetUI
    if not (SUI and SUI.CreateMenu) then return end
    if IsValid(vFenetre) then Remplir() return end

    local C = SUI.Col
    local vMenu, vWin = SUI.CreateMenu({ w = 34, h = 32, bNotice = false })
    vFenetre = vMenu
    function vMenu:OnThink()
        -- loin de la borne : on ferme
        if not IsValid(eGarage) or eGarage:GetPos():DistToSqr(LocalPlayer():GetPos()) > 250 * 250 then self:Close() end
    end
    vWin:DockPadding(SUI.R(1.4), SUI.R(1.2), SUI.R(1.4), SUI.R(1.2))

    local vTete = vWin:Add("DPanel")
    vTete:Dock(TOP)
    vTete:SetTall(SUI.R(3.4))
    function vTete:Paint(w, h)
        draw.SimpleText("GARAGE DE LA PURGE", SUI.Font("Bold", 1.2), 0, 0, cRouge)
        draw.SimpleText(("Vehicules sortis : %d / %d"):format(iSortis, iMax), SUI.Font("SemiBold", 0.78), 0, SUI.R(1.9), C.Muted)
    end

    local vBas = vWin:Add("DPanel")
    vBas:Dock(BOTTOM)
    vBas:SetTall(SUI.R(2.5))
    vBas:DockMargin(0, SUI.R(0.8), 0, 0)
    vBas.Paint = nil
    local bRanger = vBas:Add("SUI.Button")
    bRanger:Dock(LEFT)
    bRanger:SetWide(SUI.R(14))
    bRanger:SetLabel("Ranger mes vehicules")
    bRanger:SetStyle("ghost")
    bRanger.DoClick = function() Envoyer(P.CL_GARAGE_RANGER) end
    local bFermer = vBas:Add("SUI.Button")
    bFermer:Dock(RIGHT)
    bFermer:SetWide(SUI.R(7))
    bFermer:SetLabel("Fermer")
    bFermer:SetStyle("close")
    bFermer.DoClick = function() vMenu:Close() end

    vListe = vWin:Add("SUI.Scroll")
    vListe:Dock(FILL)
    Remplir()
end
]=])
A("addons/sunseteasy_purge/lua/","sunseteasy_purge/cl_hud.lua",[=[
--[[
    SunsetEasyRP - Purge d'Halloween
    Joueur : HUD (haut a gauche), annonces, fil des kills, ecran de mort, barre du boss,
    ravitaillement, ecran des gagnants, reception des messages du serveur

    Cout par image : une dizaine de rectangles et de textes ; toutes les chaines sont preparees a
    la reception des donnees ou 4 fois par seconde (temps restant), jamais construites par image.
]]--

local P = SunsetPurge
local C = P.Config

-- ---------------------------------------------------------------------------
-- Donnees recues
-- ---------------------------------------------------------------------------
P.Moi = P.Moi or { k = 0, m = 0, z = 0, pts = 0, serie = 0, record = 0, rang = 0, total = 0 }
P.Top = P.Top or {}
P.ClassementComplet = P.ClassementComplet or {}
local tFil = {}          -- fil des kills : { tueur, victime, pts, t }
local tBandeau           -- annonce : { texte, couleur, fin }
local tMort              -- { tueur, quand, ent, pos }
local tResultats         -- { lignes, fin }
local tRecap             -- { titre, sous, cases, lignes, fin } : la soiree du joueur
local tPointsAdmin       -- { points, garages, fin }

-- textes prepares
local T = { k = "0", m = "0", z = "0", pts = "0", rang = "", serie = "", temps = "", phase = "", top = {},
    boss = C.Boss.Nom .. " est en ville", bossNom = string.upper(C.Boss.Nom),
    bossEnrage = string.upper(C.Boss.Nom) .. "  -  ENRAGE",
    -- touche du menu prise dans la config (C.ToucheMenu)
    aide = string.upper(input.GetKeyName(C.ToucheMenu) or "F6") .. " ou !purge  -  menu, classement, armes" }

local function PreparerMoi()
    local M = P.Moi
    T.k, T.m, T.z, T.pts = tostring(M.k), tostring(M.m), tostring(M.z), P:FormatNombre(M.pts)
    T.rang = M.rang > 0 and ("Rang #%d / %d"):format(M.rang, M.total) or "Pas encore classe"
    T.serie = ("Serie %d  -  record %d"):format(M.serie, M.record)
end

local function PreparerTop()
    T.top = {}
    for i, t in ipairs(P.Top) do
        T.top[i] = { nom = t.nom, pts = P:FormatNombre(t.pts) .. " pts" }
    end
end

local tCouleursGenre = {
    [0] = Color(235, 230, 235), [1] = Color(255, 70, 60), [2] = Color(255, 170, 60),
    [3] = Color(190, 90, 255), [4] = Color(90, 220, 140),
}

net.Receive(P.NET, function()
    local iCode = net.ReadUInt(4)
    if iCode == P.SV_STATS then
        local M = P.Moi
        M.k, M.m, M.z = net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(16)
        M.pts = net.ReadUInt(32)
        M.serie, M.record = net.ReadUInt(12), net.ReadUInt(12)
        M.rang, M.total = net.ReadUInt(12), net.ReadUInt(12)
        PreparerMoi()
    elseif iCode == P.SV_TOP then
        local n = net.ReadUInt(3)
        if n == 7 then
            -- classement complet (menu)
            local tOut = {}
            for i = 1, net.ReadUInt(8) do
                tOut[i] = { nom = net.ReadString(), sid = net.ReadString(), pts = net.ReadUInt(32),
                    k = net.ReadUInt(16), m = net.ReadUInt(16), z = net.ReadUInt(16), record = net.ReadUInt(12) }
            end
            P.ClassementComplet = tOut
            P.MonRang, P.NbClasses = net.ReadUInt(12), net.ReadUInt(12)
            if P.OnClassement then P:OnClassement() end
            return
        end
        P.Top = {}
        for i = 1, n do P.Top[i] = { nom = net.ReadString(), pts = net.ReadUInt(32) } end
        PreparerTop()
    elseif iCode == P.SV_ANNONCE then
        local iGenre = net.ReadUInt(3)
        local s = net.ReadString()
        if iGenre == 7 then return P:JouerSon(s) end
        if iGenre == 5 then
            local tP = string.Explode("\t", s)
            table.insert(tFil, 1, { tueur = tP[1] or "?", victime = tP[2] or "?", pts = "+" .. (tP[3] or "0"), t = CurTime() })
            if #tFil > 5 then tFil[6] = nil end
            return
        end
        local c = tCouleursGenre[iGenre] or tCouleursGenre[0]
        tBandeau = { texte = s, couleur = c, fin = CurTime() + 7 }
        chat.AddText(Color(255, 60, 50), "[PURGE] ", c, s)
    elseif iCode == P.SV_RESULTATS then
        local tL = {}
        for i = 1, net.ReadUInt(4) do
            tL[i] = { nom = net.ReadString(), pts = P:FormatNombre(net.ReadUInt(32)) .. " pts",
                k = net.ReadUInt(16) .. " kills", argent = "+" .. P:FormatNombre(net.ReadUInt(32)) .. " $" }
        end
        tResultats = { lignes = tL, fin = CurTime() + C.ResultatsSecondes }
    elseif iCode == P.SV_MORT then
        local sTueur = net.ReadString()
        tMort = { tueur = sTueur ~= "" and ("Tue par " .. sTueur) or "Tu es mort", quand = net.ReadFloat(),
            ent = net.ReadEntity(), pos = LocalPlayer():EyePos() }
    elseif iCode == P.SV_RECAP then
        P:RecevoirRecap()
    elseif iCode == P.SV_MENU then
        local sOnglet = net.ReadString()
        if P.OuvrirMenu then P:OuvrirMenu(sOnglet ~= "" and sOnglet or nil) end
    elseif iCode == P.SV_CHOIX then
        P.MonChoix = { p = net.ReadUInt(6), s = net.ReadUInt(6) }
        if P.OnChoix then P:OnChoix() end
    elseif iCode == P.SV_GARAGE then
        if P.RecevoirGarage then P:RecevoirGarage() end
    elseif iCode == P.SV_POINTS then
        local tPts, tGar = {}, {}
        for i = 1, net.ReadUInt(10) do tPts[i] = net.ReadVector() end
        for i = 1, net.ReadUInt(6) do tGar[i] = { pos = net.ReadVector(), sortie = net.ReadVector() } end
        tPointsAdmin = { points = tPts, garages = tGar, fin = CurTime() + 30 }
    end
end)

local MajProtection -- plus bas : transparence des joueurs proteges

-- Nouvelle purge : remise a zero de l'affichage
hook.Add("Think", "SunsetPurge:HUDPhase", function()
    local iPhase = P:Phase()
    if iPhase == P.SPhaseVue then return end
    if iPhase == P.PHASE_ANNONCE and (P.SPhaseVue or 0) == P.PHASE_RIEN then
        P.Moi = { k = 0, m = 0, z = 0, pts = 0, serie = 0, record = 0, rang = 0, total = 0 }
        P.Top, tFil, tMort, tRecap = {}, {}, nil, nil
        PreparerMoi()
        PreparerTop()
    end
    P.SPhaseVue = iPhase
    MajProtection(iPhase)
end)

-- ---------------------------------------------------------------------------
-- Polices (a l'echelle de l'ecran)
-- ---------------------------------------------------------------------------
local fS = 1
local function Polices()
    fS = math.max(0.7, ScrH() / 1080)
    local function F(sNom, iTaille, iPoids)
        -- memes polices que les HUD Sunset (Montserrat Bold / SemiBold, cf. Sunset:CreateFont)
        surface.CreateFont(sNom, { font = iPoids >= 800 and "Montserrat Bold" or "Montserrat SemiBold", size = math.Round(iTaille * fS), weight = iPoids, extended = true, antialias = true })
    end
    F("SPurge_Titre", 30, 900)
    F("SPurge_Temps", 24, 800)
    F("SPurge_Valeur", 22, 800)
    F("SPurge_Texte", 15, 700)
    F("SPurge_Petit", 12, 700)
    F("SPurge_Annonce", 30, 800)
    F("SPurge_Mort", 44, 900)
end
Polices()
hook.Add("OnScreenSizeChanged", "SunsetPurge:Polices", Polices)

-- ---------------------------------------------------------------------------
-- Couleurs
-- ---------------------------------------------------------------------------
local cFond = Color(12, 6, 10, 225)
local cFond2 = Color(30, 12, 18, 235)
local cRouge = Color(225, 35, 35)
local cRougeSombre = Color(120, 10, 15)
local cOrange = Color(255, 150, 50)
local cTexte = Color(240, 232, 236)
local cGris = Color(160, 140, 150)
local cTrait = Color(255, 255, 255, 14)
local cTrait2 = Color(255, 255, 255, 90)
local tMedailles = { Color(255, 194, 75), Color(201, 212, 239), Color(226, 154, 99) }
local cNoir = Color(0, 0, 0, 200)
local cVert = Color(90, 220, 140)
local cViolet = Color(190, 90, 255)
local cBarreFond = Color(40, 10, 15, 230)

local tTmp = Color(0, 0, 0)
local function Alpha(c, a)
    tTmp.r, tTmp.g, tTmp.b, tTmp.a = c.r, c.g, c.b, a
    return tTmp
end

local function S(n) return math.Round(n * fS) end

-- ---------------------------------------------------------------------------
-- Temps restant (4 fois par seconde)
-- ---------------------------------------------------------------------------
local fProchainTexte = 0
local sVague, sCaisse, sLune, sCible, sCibleDist = "", "", "", "", ""
local bMoiCible = false
local function MajTextes()
    local fNow = CurTime()
    if fNow < fProchainTexte then return end
    fProchainTexte = fNow + 0.25
    local iPhase = P:Phase()
    local bLune = P:Lune()
    if iPhase == P.PHASE_ANNONCE then
        T.phase = "La purge commence dans"
        T.temps = P:FormatTemps(GetGlobalFloat("SPurge:Debut") - fNow)
    elseif iPhase == P.PHASE_PURGE then
        T.phase = bLune and ("LUNE DE SANG  -  points x" .. C.LuneDeSang.Multiplicateur)
            or (P:MortSubite() and "MORT SUBITE  -  points x2" or "Fin de la purge dans")
        T.temps = P:FormatTemps(GetGlobalFloat("SPurge:Fin") - fNow)
    else
        T.phase, T.temps = "La purge est terminee", ""
    end
    local fVague = GetGlobalFloat("SPurge:Vague", 0)
    sVague = fVague > fNow and ("VAGUE DE ZOMBIES  -  " .. P:FormatTemps(fVague - fNow)) or ""
    sLune = bLune and ("LUNE DE SANG  -  " .. P:FormatTemps(GetGlobalFloat("SPurge:Lune", 0) - fNow)) or ""
    local sNomCible = GetGlobalString("SPurge:CibleNom", "")
    bMoiCible = sNomCible ~= "" and P:Cible() == LocalPlayer()
    if sNomCible ~= "" then
        local sReste = P:FormatTemps(GetGlobalFloat("SPurge:CibleFin", 0) - fNow)
        sCible = bMoiCible and ("TU ES LA CIBLE  -  tiens " .. sReste) or ("CIBLE : " .. sNomCible .. "  -  " .. sReste)
        local vPos = GetGlobalVector("SPurge:CiblePos", vector_origin)
        sCibleDist = ("CIBLE  %s  -  %d m"):format(sNomCible, math.Round(LocalPlayer():GetPos():Distance(vPos) * 0.01905))
    else
        sCible = ""
    end
    local vC = GetGlobalVector("SPurge:CaissePos", vector_origin)
    if vC ~= vector_origin and IsValid(LocalPlayer()) then
        sCaisse = ("Ravitaillement a %d m"):format(math.Round(LocalPlayer():GetPos():Distance(vC) * 0.01905))
    else
        sCaisse = ""
    end
end

-- ---------------------------------------------------------------------------
-- Panneau haut gauche (tables reutilisees : rien de neuf par image)
-- ---------------------------------------------------------------------------
local tCases = { { "", "KILLS" }, { "", "MORTS" }, { "", "ZOMBIES" }, { "", "POINTS" } }
local tLignes = { {}, {}, {}, {}, {}, {} }
local nLignes = 0
local function Ligne(sTxt, c)
    nLignes = nLignes + 1
    tLignes[nLignes][1], tLignes[nLignes][2] = sTxt, c
end
local function Panneau()
    local x, y, w = S(20), S(20), S(340)
    local iPad = S(14)

    -- en-tete
    local hTete = S(70)
    draw.RoundedBoxEx(S(10), x, y, w, hTete, cFond2, true, true, false, false)
    surface.SetDrawColor(cRouge)
    surface.DrawRect(x, y + hTete - S(3), w, S(3))
    draw.SimpleText("LA PURGE", "SPurge_Titre", x + iPad, y + S(10), cRouge)
    local bLune = P:Lune()
    local bSubite = (P:MortSubite() or bLune) and P:Phase() == P.PHASE_PURGE
    local cPhase = bSubite and Alpha(bLune and cRouge or cOrange, 155 + 100 * math.abs(math.sin(CurTime() * 3))) or cGris
    draw.SimpleText(T.phase, "SPurge_Petit", x + iPad, y + hTete - S(12), cPhase, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(T.temps, "SPurge_Temps", x + w - iPad, y + S(12), cTexte, TEXT_ALIGN_RIGHT)
    y = y + hTete

    -- corps
    local hCorps = S(62) + S(26) + S(8) + #T.top * S(22) + S(6)
    nLignes = 0
    if sLune ~= "" then Ligne(sLune, cRouge) end
    if sCible ~= "" then Ligne(sCible, cOrange) end
    if sVague ~= "" then Ligne(sVague, cRouge) end
    if GetGlobalInt("SPurge:BossVie", 0) > 0 then Ligne(T.boss, cViolet) end
    if sCaisse ~= "" then Ligne(sCaisse, cVert) end
    hCorps = hCorps + nLignes * S(20) + S(24)
    draw.RoundedBoxEx(S(10), x, y, w, hCorps, cFond, false, false, true, true)

    -- 4 compteurs
    tCases[1][1], tCases[2][1], tCases[3][1], tCases[4][1] = T.k, T.m, T.z, T.pts
    local wCase = (w - iPad * 2) / 4
    local yC = y + S(10)
    for i, c in ipairs(tCases) do
        local cx = x + iPad + wCase * (i - 0.5)
        draw.SimpleText(c[1], "SPurge_Valeur", cx, yC, i == 4 and cOrange or cTexte, TEXT_ALIGN_CENTER)
        draw.SimpleText(c[2], "SPurge_Petit", cx, yC + S(28), cGris, TEXT_ALIGN_CENTER)
        if i > 1 then
            surface.SetDrawColor(cTrait)
            surface.DrawRect(x + iPad + wCase * (i - 1), yC + S(4), 1, S(40))
        end
    end
    local yL = y + S(62)
    draw.SimpleText(T.rang, "SPurge_Texte", x + iPad, yL, cTexte)
    draw.SimpleText(T.serie, "SPurge_Petit", x + w - iPad, yL + S(2), cGris, TEXT_ALIGN_RIGHT)
    yL = yL + S(26)
    surface.SetDrawColor(cTrait)
    surface.DrawRect(x + iPad, yL, w - iPad * 2, 1)
    yL = yL + S(8)

    -- top 3
    for i, t in ipairs(T.top) do
        draw.RoundedBox(S(4), x + iPad, yL + S(5), S(8), S(8), tMedailles[i])
        draw.SimpleText(t.nom, "SPurge_Texte", x + iPad + S(16), yL, cTexte)
        draw.SimpleText(t.pts, "SPurge_Texte", x + w - iPad, yL, tMedailles[i], TEXT_ALIGN_RIGHT)
        yL = yL + S(22)
    end
    yL = yL + S(6)

    -- vague / boss / ravitaillement
    for i = 1, nLignes do
        local l = tLignes[i]
        draw.SimpleText(l[1], "SPurge_Texte", x + iPad, yL, l[2])
        yL = yL + S(20)
    end
    draw.SimpleText(T.aide, "SPurge_Petit", x + iPad, yL + S(4), cGris)
    return y + hCorps
end

-- fil des kills sous le panneau
local function Fil(y)
    local x = S(20)
    local fNow = CurTime()
    y = y + S(10)
    for _, f in ipairs(tFil) do
        local fAge = fNow - f.t
        if fAge < 8 then
            local a = fAge > 6 and (8 - fAge) / 2 * 255 or 255
            surface.SetFont("SPurge_Texte")
            local w1 = surface.GetTextSize(f.tueur)
            local w2 = surface.GetTextSize(f.victime)
            local wTot = w1 + w2 + S(70)
            draw.RoundedBox(S(6), x, y, wTot, S(24), Alpha(cNoir, a * 0.8))
            draw.SimpleText(f.tueur, "SPurge_Texte", x + S(8), y + S(4), Alpha(cRouge, a))
            draw.SimpleText(">", "SPurge_Texte", x + S(14) + w1, y + S(4), Alpha(cGris, a))
            draw.SimpleText(f.victime, "SPurge_Texte", x + S(28) + w1, y + S(4), Alpha(cTexte, a))
            draw.SimpleText(f.pts, "SPurge_Petit", x + wTot - S(8), y + S(6), Alpha(cOrange, a), TEXT_ALIGN_RIGHT)
            y = y + S(28)
        end
    end
end

local function Bandeau()
    if not tBandeau then return end
    local fReste = tBandeau.fin - CurTime()
    if fReste <= 0 then tBandeau = nil return end
    local a = math.min(1, fReste) * 255
    local cx, y = ScrW() / 2, S(150)
    surface.SetFont("SPurge_Annonce")
    local tw, th = surface.GetTextSize(tBandeau.texte)
    draw.RoundedBox(S(8), cx - tw / 2 - S(24), y, tw + S(48), th + S(18), Alpha(cNoir, a * 0.85))
    surface.SetDrawColor(Alpha(tBandeau.couleur, a))
    surface.DrawRect(cx - tw / 2 - S(24), y + th + S(15), tw + S(48), S(3))
    draw.SimpleText(tBandeau.texte, "SPurge_Annonce", cx, y + S(8), Alpha(tBandeau.couleur, a), TEXT_ALIGN_CENTER)
end

local function BarreBoss()
    local iVie = GetGlobalInt("SPurge:BossVie", 0)
    if iVie <= 0 then return end
    local iMax = math.max(1, GetGlobalInt("SPurge:BossVieMax", 1))
    local bEnrage = GetGlobalInt("SPurge:BossPhase", 0) >= 2
    local w, h = S(520), S(18)
    local x, y = ScrW() / 2 - w / 2, S(96)
    local cBarre = bEnrage and Alpha(cRouge, 170 + 85 * math.abs(math.sin(CurTime() * 6))) or cRouge
    draw.SimpleText(bEnrage and T.bossEnrage or T.bossNom, "SPurge_Texte", ScrW() / 2, y - S(4), bEnrage and cRouge or cViolet, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    draw.RoundedBox(S(4), x, y, w, h, cBarreFond)
    draw.RoundedBox(S(4), x + 2, y + 2, math.max(0, (w - 4) * iVie / iMax), h - 4, cBarre)
    -- reperes des phases (invocation, enrage)
    surface.SetDrawColor(cTrait2)
    surface.DrawRect(x + w * C.Boss.Invocation.SeuilVie, y, 2, h)
    surface.DrawRect(x + w * C.Boss.Enrage.SeuilVie, y, 2, h)
    draw.SimpleText(P:FormatNombre(iVie) .. " PV", "SPurge_Petit", ScrW() / 2, y + h / 2, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- ---------------------------------------------------------------------------
-- Camera sur le tueur (joueur, zombie ou boss) pendant l'attente avant la reapparition
-- ---------------------------------------------------------------------------
local function CameraActive()
    if not C.CameraTueur or not tMort then return false end
    local e = tMort.ent
    if not IsValid(e) or e:IsDormant() then return false end
    if e:IsPlayer() then return e:Alive() and e ~= LocalPlayer() end
    return true
end

local tVue = {}
local tTrace = { mask = MASK_SOLID_BRUSHONLY }
local vCam
local vHaut = Vector(0, 0, 26)
hook.Add("CalcView", "SunsetPurge:CameraTueur", function(ply, vOrigine, aAngles, fFov)
    if ply:Alive() or not P:Active() or not CameraActive() then vCam = nil return end
    local e = tMort.ent
    local vCible = e:IsPlayer() and e:EyePos() or (e:WorldSpaceCenter() + vHaut)
    -- on se place du cote de la victime : on voit le tueur de face
    local vDir = tMort.pos - vCible
    vDir.z = 0
    if vDir:LengthSqr() < 1 then vDir = e:GetForward() end
    vDir:Normalize()
    local fRecul = 95 * math.max(1, e:GetModelScale())
    tTrace.start = vCible
    tTrace.endpos = vCible + vDir * fRecul + vHaut + vDir:Angle():Right() * 26
    local tr = util.TraceLine(tTrace)
    local vFin = tr.Hit and (tr.HitPos + tr.HitNormal * 8) or tTrace.endpos
    vCam = vCam and LerpVector(math.min(1, FrameTime() * 4), vCam, vFin) or Vector(vOrigine)
    tVue.origin = vCam
    tVue.angles = (vCible - vCam):Angle()
    tVue.fov = fFov
    tVue.drawviewer = false
    return tVue
end)

local function EcranMort()
    local ply = LocalPlayer()
    if not tMort or ply:Alive() then return end
    local fReste = tMort.quand - CurTime()
    local bCam = CameraActive()
    local cx, cy = ScrW() / 2, bCam and ScrH() * 0.74 or ScrH() * 0.4
    draw.SimpleTextOutlined(tMort.tueur, "SPurge_Mort", cx, cy, cRouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, cNoir)
    local yTxt = cy + S(50)
    local e = tMort.ent
    if bCam and e:IsPlayer() then
        draw.SimpleTextOutlined(("Il lui reste %d PV"):format(math.max(0, e:Health())), "SPurge_Texte", cx, cy + S(38), cOrange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, cNoir)
        yTxt = cy + S(72)
    end
    draw.SimpleTextOutlined(fReste > 0 and ("Reapparition dans %d s"):format(math.ceil(fReste)) or "Reapparition...",
        "SPurge_Annonce", cx, yTxt, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, cNoir)
end

local function Protection()
    local ply = LocalPlayer()
    local fReste = ply:GetNWFloat("SPurge:Protege", 0) - CurTime()
    if fReste <= 0 or not ply:Alive() then return end
    draw.SimpleText(("PROTEGE  -  %.1f s  (tirer annule la protection)"):format(fReste), "SPurge_Texte",
        ScrW() / 2, ScrH() * 0.72, cVert, TEXT_ALIGN_CENTER)
end

local vCaisseHaut = Vector()
local function Caisse()
    local vC = GetGlobalVector("SPurge:CaissePos", vector_origin)
    if vC == vector_origin then return end
    vCaisseHaut:Set(vC)
    vCaisseHaut.z = vCaisseHaut.z + 50
    local t = vCaisseHaut:ToScreen()
    if not t.visible then return end
    draw.SimpleText("RAVITAILLEMENT", "SPurge_Texte", t.x, t.y, cVert, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(sCaisse, "SPurge_Petit", t.x, t.y + S(2), cTexte, TEXT_ALIGN_CENTER)
end

-- ---------------------------------------------------------------------------
-- La Cible : marqueur au-dessus de sa derniere position connue, alerte pour la Cible elle-meme
-- ---------------------------------------------------------------------------
local vCibleHaut = Vector()
local tLosange = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Cible()
    if sCible == "" then return end
    local fPulse = math.abs(math.sin(CurTime() * 4))
    if bMoiCible then
        draw.SimpleTextOutlined(sCible, "SPurge_Annonce", ScrW() / 2, ScrH() * 0.8, Alpha(cOrange, 160 + 95 * fPulse), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, cNoir)
        draw.SimpleTextOutlined("Tout le monde voit ta position", "SPurge_Texte", ScrW() / 2, ScrH() * 0.8 + S(28), cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, cNoir)
        return
    end
    local vC = GetGlobalVector("SPurge:CiblePos", vector_origin)
    if vC == vector_origin then return end
    vCibleHaut:Set(vC)
    vCibleHaut.z = vCibleHaut.z + 90
    local t = vCibleHaut:ToScreen()
    if not t.visible then return end
    local r = S(9)
    tLosange[1].x, tLosange[1].y = t.x, t.y - r
    tLosange[2].x, tLosange[2].y = t.x + r, t.y
    tLosange[3].x, tLosange[3].y = t.x, t.y + r
    tLosange[4].x, tLosange[4].y = t.x - r, t.y
    draw.NoTexture()
    surface.SetDrawColor(Alpha(cOrange, 150 + 105 * fPulse))
    surface.DrawPoly(tLosange)
    draw.SimpleTextOutlined(sCibleDist, "SPurge_Texte", t.x, t.y - r - S(4), cOrange, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, cNoir)
end

-- Boss enrage : lueur rouge autour de lui
hook.Add("Think", "SunsetPurge:BossLueur", function()
    if GetGlobalInt("SPurge:BossPhase", 0) < 2 then return end
    local e = GetGlobalEntity("SPurge:Boss")
    if not IsValid(e) or e:IsDormant() then return end
    local d = DynamicLight(e:EntIndex())
    if not d then return end
    d.pos = e:WorldSpaceCenter()
    d.r, d.g, d.b = 255, 25, 10
    d.brightness = 3
    d.decay = 1000
    d.size = 260 + 80 * math.abs(math.sin(CurTime() * 5))
    d.dietime = CurTime() + 0.2
end)

-- ---------------------------------------------------------------------------
-- Ecran de fin : gagnants (si recompenses) puis « ta soiree »
-- ---------------------------------------------------------------------------
local function NomArme(s)
    if s == "" then return end
    if s == "vehicule" then return "Vehicule" end
    local t = weapons.GetStored(s)
    local n = (t and t.PrintName) or s
    if string.sub(n, 1, 1) == "#" then n = language.GetPhrase(string.sub(n, 2)) end
    return n
end

function P:RecevoirRecap()
    local iRang, iTotal, iPts = net.ReadUInt(12), net.ReadUInt(12), net.ReadUInt(32)
    local k, m, z, iRecord = net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(12)
    local iBoss, iParZombies = net.ReadUInt(8), net.ReadUInt(16)
    local sArme, nArme = net.ReadString(), net.ReadUInt(16)
    local sNem, nNem = net.ReadString(), net.ReadUInt(16)
    local sVic, nVic = net.ReadString(), net.ReadUInt(16)
    local tL = {}
    local sNomArme = NomArme(sArme)
    if sNomArme then tL[#tL + 1] = { "Arme favorite", ("%s  (%d kill%s)"):format(sNomArme, nArme, nArme > 1 and "s" or "") } end
    if sNem ~= "" then tL[#tL + 1] = { "Ta nemesis", ("%s  (t'a tue %d fois)"):format(sNem, nNem) } end
    if sVic ~= "" then tL[#tL + 1] = { "Ta victime preferee", ("%s  (%d fois)"):format(sVic, nVic) } end
    if iParZombies > 0 then tL[#tL + 1] = { "Devore par les zombies", iParZombies .. " fois" } end
    if iBoss > 0 then tL[#tL + 1] = { "Boss combattus", tostring(iBoss) } end
    tRecap = {
        rang = iRang > 0 and ("#%d sur %d"):format(iRang, iTotal) or "Non classe",
        pts = P:FormatNombre(iPts) .. " pts",
        cases = { { tostring(k), "KILLS" }, { tostring(m), "MORTS" }, { tostring(z), "ZOMBIES" }, { tostring(iRecord), "MEILLEURE SERIE" } },
        lignes = tL,
        fin = CurTime() + C.ResultatsSecondes,
    }
end

local function HauteurResultats()
    return S(90) + math.max(1, #tResultats.lignes) * S(46) + S(20)
end

local function DessinerResultats(x, y, w, h)
    local tL = tResultats.lignes
    local hLigne = S(46)
    draw.RoundedBox(S(12), x, y, w, h, cFond)
    surface.SetDrawColor(cRouge)
    surface.DrawRect(x, y + S(70), w, S(3))
    draw.SimpleText("FIN DE LA PURGE", "SPurge_Titre", x + w / 2, y + S(20), cRouge, TEXT_ALIGN_CENTER)
    for i, l in ipairs(tL) do
        local yL = y + S(90) + (i - 1) * hLigne
        local c = tMedailles[i] or cTexte
        draw.SimpleText("#" .. i, "SPurge_Valeur", x + S(24), yL, c)
        draw.SimpleText(l.nom, "SPurge_Valeur", x + S(80), yL, cTexte)
        draw.SimpleText(l.pts .. "  -  " .. l.k, "SPurge_Petit", x + S(80), yL + S(26), cGris)
        draw.SimpleText(l.argent, "SPurge_Valeur", x + w - S(24), yL, cVert, TEXT_ALIGN_RIGHT)
    end
    if #tL == 0 then
        draw.SimpleText("Aucun gagnant cette fois.", "SPurge_Texte", x + w / 2, y + S(100), cGris, TEXT_ALIGN_CENTER)
    end
end

local function HauteurRecap()
    return S(140) + #tRecap.lignes * S(28) + S(14)
end

local function DessinerRecap(x, y, w, h)
    local iPad = S(24)
    draw.RoundedBox(S(12), x, y, w, h, cFond)
    draw.SimpleText("TA SOIREE", "SPurge_Titre", x + iPad, y + S(14), cTexte)
    draw.SimpleText(tRecap.rang, "SPurge_Valeur", x + w - iPad, y + S(12), cOrange, TEXT_ALIGN_RIGHT)
    draw.SimpleText(tRecap.pts, "SPurge_Petit", x + w - iPad, y + S(38), cGris, TEXT_ALIGN_RIGHT)
    surface.SetDrawColor(cRouge)
    surface.DrawRect(x, y + S(62), w, S(3))
    local wCase = (w - iPad * 2) / 4
    for i, c in ipairs(tRecap.cases) do
        local cx = x + iPad + wCase * (i - 0.5)
        draw.SimpleText(c[1], "SPurge_Valeur", cx, y + S(76), cTexte, TEXT_ALIGN_CENTER)
        draw.SimpleText(c[2], "SPurge_Petit", cx, y + S(104), cGris, TEXT_ALIGN_CENTER)
    end
    local yL = y + S(136)
    for _, l in ipairs(tRecap.lignes) do
        draw.SimpleText(l[1], "SPurge_Texte", x + iPad, yL, cGris)
        draw.SimpleText(l[2], "SPurge_Texte", x + w - iPad, yL, cTexte, TEXT_ALIGN_RIGHT)
        yL = yL + S(28)
    end
end

local function EcranFin()
    local fNow = CurTime()
    if tResultats and fNow > tResultats.fin then tResultats = nil end
    if tRecap and fNow > tRecap.fin then tRecap = nil end
    if not tResultats and not tRecap then return end
    local w = S(560)
    local hR = tResultats and HauteurResultats() or 0
    local hP = tRecap and HauteurRecap() or 0
    local iEcart = (hR > 0 and hP > 0) and S(14) or 0
    local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - (hR + iEcart + hP) / 2
    if tResultats then DessinerResultats(x, y, w, hR) end
    if tRecap then DessinerRecap(x, y + hR + iEcart, w, hP) end
end

hook.Add("HUDPaint", "SunsetPurge:HUD", function()
    if P:Phase() == P.PHASE_RIEN then
        if tResultats or tRecap then EcranFin() end
        return
    end
    MajTextes()
    local yBas = Panneau()
    if P:Phase() == P.PHASE_PURGE then
        Fil(yBas)
        BarreBoss()
        Cible()
        EcranMort()
        Protection()
        Caisse()
    end
    Bandeau()
    EcranFin()
end)

-- Cadavres des zombies : s'effacent apres C.Zombies.Cadavres s (fondu du moteur, puis retrait au cas ou)
-- (et les headcrabs morts que le moteur detache de la tete des zombies, qui ont leur propre ragdoll)
hook.Add("CreateClientsideRagdoll", "SunsetPurge:Cadavres", function(eProprio, eRagdoll)
    local bZombie = IsValid(eProprio) and eProprio:GetNWBool("SPurge:Zombie", false)
    local bCrabe = P:Ambiance() and IsValid(eRagdoll) and string.find(eRagdoll:GetModel() or "", "headcrab", 1, true)
    if not bZombie and not bCrabe then return end
    timer.Simple(C.Zombies.Cadavres, function()
        if IsValid(eRagdoll) then eRagdoll:SetSaveValue("m_bFadingOut", true) end
    end)
    timer.Simple(C.Zombies.Cadavres + 2, function()
        if IsValid(eRagdoll) then eRagdoll:Remove() end
    end)
end)

-- Joueur protege : dessine a moitie transparent
-- (SUNSET PERF 21/12/2026 : un joueur sans protection n'est reverifie que 4 fois par seconde, et plus deux fois par image)
local tSansProtection = setmetatable({}, { __mode = "k" })
local bFondu = false
local function AvantJoueur(ply)
    local fT = CurTime()
    if (tSansProtection[ply] or 0) > fT then return end
    if ply:GetNWFloat("SPurge:Protege", 0) > fT then
        render.SetBlend(0.45)
        bFondu = true
    else
        tSansProtection[ply] = fT + 0.25
    end
end
local function ApresJoueur()
    if not bFondu then return end
    bFondu = false
    render.SetBlend(1)
end
-- SUNSET PERF 22/12/2026 : branches seulement pendant la purge (et ses resultats : la derniere protection peut encore courir)
function MajProtection(iPhase)
    if iPhase == P.PHASE_PURGE or iPhase == P.PHASE_RESULTATS then
        hook.Add("PrePlayerDraw", "SunsetPurge:Protection", AvantJoueur)
        hook.Add("PostPlayerDraw", "SunsetPurge:Protection", ApresJoueur)
    else
        hook.Remove("PrePlayerDraw", "SunsetPurge:Protection")
        hook.Remove("PostPlayerDraw", "SunsetPurge:Protection")
        ApresJoueur()
    end
end
MajProtection(P:Phase()) -- rechargement a chaud

-- Points d'apparition et garages (admin, purge_points_voir) pendant 30 s
local cPoint, cGarage = Color(255, 60, 60), Color(90, 220, 140)
local vMin, vMax = Vector(-8, -8, 0), Vector(8, 8, 72)
hook.Add("PostDrawTranslucentRenderables", "SunsetPurge:PointsAdmin", function(bDepth, bSky)
    if bSky or not tPointsAdmin then return end
    if CurTime() > tPointsAdmin.fin then tPointsAdmin = nil return end
    for _, v in ipairs(tPointsAdmin.points) do
        render.DrawWireframeBox(v, angle_zero, vMin, vMax, cPoint, true)
    end
    for _, g in ipairs(tPointsAdmin.garages) do
        render.DrawWireframeBox(g.pos, angle_zero, vMin * 2, vMax, cGarage, true)
        render.DrawLine(g.pos + Vector(0, 0, 40), g.sortie, cGarage, true)
    end
end)
]=])
A("addons/sunseteasy_purge/lua/","sunseteasy_purge/cl_menu.lua",[=[
--[[
    SunsetEasyRP - Purge d'Halloween
    Joueur : menu de la purge (touche C.ToucheMenu, !purge ou purge_menu)

    En Lua pur avec le kit SunsetUI (opti_lib_sunsetlibrary), comme les autres menus Sunset en
    version Lua : pas de navigateur, rien de lourd a l'ouverture, meme rendu pour tout le monde.
    Onglets : Classement (rafraichi toutes les 3 s tant que le menu est ouvert), Armes (une
    principale + un pistolet, redonnes a chaque apparition), Regles, Admin (admins seulement).
]]--

local P = SunsetPurge
local CFG = P.Config

local SUI, C
local vMenu, vContenu
local sOnglet = "classement"
local tOnglets = {}
local tSel = { p = 0, s = 0 }
local cRougePurge = Color(225, 35, 35)

local function F(sPoids, fRem) return SUI.Font(sPoids, fRem) end
local function R(n) return SUI.R(n) end

local function Demander()
    net.Start(P.NET)
        net.WriteUInt(P.CL_CLASSEMENT, 4)
    net.SendToServer()
end

local function Admin(iAction, iArg)
    net.Start(P.NET)
        net.WriteUInt(P.CL_ADMIN, 4)
        net.WriteUInt(iAction, 4)
        net.WriteUInt(iArg or 0, 12)
    net.SendToServer()
end

local function Titre(vParent, sTitre, sSous)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(R(3.4))
    v:DockMargin(0, 0, 0, R(0.8))
    local sHaut = SUI.Upper(sTitre)
    function v:Paint(w, h)
        draw.SimpleText(sHaut, F("Bold", 1.3), 0, 0, C.Txt)
        local s = isfunction(sSous) and sSous() or sSous
        if s and s ~= "" then draw.SimpleText(s, F("SemiBold", 0.8), 0, R(2), C.Muted) end
    end
    return v
end

-- ---------------------------------------------------------------------------
-- Classement
-- ---------------------------------------------------------------------------
local tColonnes = {
    { titre = "#", w = 3, champ = "rang" },
    { titre = "Joueur", champ = "nom" },
    { titre = "Points", w = 6, champ = "pts" },
    { titre = "Kills", w = 5, champ = "k" },
    { titre = "Morts", w = 5, champ = "m" },
    { titre = "Zombies", w = 6, champ = "z" },
    { titre = "Serie max", w = 6.5, champ = "record" },
}
local tMedailles = { Color(255, 194, 75), Color(201, 212, 239), Color(226, 154, 99) }

local tColCache, iColW = nil, -1
local function Colonnes(w)
    if w == iColW then return tColCache end
    local iFixe = 0
    for _, c in ipairs(tColonnes) do if c.w then iFixe = iFixe + R(c.w) end end
    local tX, x = {}, 0
    for i, c in ipairs(tColonnes) do
        local cw = c.w and R(c.w) or math.max(R(8), w - iFixe)
        tX[i] = { x0 = x, x1 = x + cw }
        x = x + cw
    end
    tColCache, iColW = tX, w
    return tX
end

local vLignes
local function RemplirClassement()
    if not IsValid(vLignes) then return end
    vLignes:Clear()
    local tC = P.ClassementComplet or {}
    local sMoi = LocalPlayer():SteamID64()
    if #tC == 0 then
        local v = vLignes:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(R(6))
        function v:Paint(w, h)
            draw.SimpleText(P:Phase() == P.PHASE_RIEN and "Aucune purge en cours." or "Personne n'a encore marque de points.",
                F("SemiBold", 0.85), w / 2, h / 2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end
    for i, t in ipairs(tC) do
        local v = vLignes:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(R(2.3))
        v:DockMargin(0, 0, 0, R(0.25))
        local tTxt = { tostring(i), t.nom, P:FormatNombre(t.pts), tostring(t.k), tostring(t.m), tostring(t.z), tostring(t.record) }
        local bMoi = t.sid == sMoi
        function v:Paint(w, h)
            draw.RoundedBox(R(0.6), 0, 0, w, h, bMoi and SUI.Alpha(C.Acc2, 40) or (i <= 3 and C.Card2O or C.RowO))
            local tX = Colonnes(w)
            for j, c in ipairs(tColonnes) do
                local col = tX[j]
                local cTxt = (j == 1 and tMedailles[i]) or (j == 3 and C.Acc1) or C.Txt
                local sF = (j <= 3) and F("Bold", 0.85) or F("SemiBold", 0.85)
                local s = j == 2 and SUI.Ellipsis(tTxt[j], sF, col.x1 - col.x0 - R(1.2)) or tTxt[j]
                if j == 2 then
                    draw.SimpleText(s, sF, col.x0 + R(0.6), h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                else
                    draw.SimpleText(s, sF, (col.x0 + col.x1) / 2, h / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
        end
    end
end

function P:OnClassement()
    if sOnglet == "classement" then RemplirClassement() end
end

local function PageClassement(vP)
    Titre(vP, "Classement de la purge", function()
        if (P.MonRang or 0) > 0 then return ("Ton rang : #%d sur %d  -  kill %d pts, zombie %d pts, boss %d pts a partager"):format(
            P.MonRang, P.NbClasses, CFG.Points.Kill, CFG.Points.Zombie, CFG.Points.Boss) end
        return ("Kill %d pts, zombie %d pts, boss %d pts a partager, ravitaillement %d pts"):format(
            CFG.Points.Kill, CFG.Points.Zombie, CFG.Points.Boss, CFG.Points.Ravitaillement)
    end)
    local vTete = vP:Add("DPanel")
    vTete:Dock(TOP)
    vTete:SetTall(R(1.9))
    vTete:DockMargin(0, 0, R(1), R(0.3))
    function vTete:Paint(w, h)
        local tX = Colonnes(w)
        for j, c in ipairs(tColonnes) do
            local col = tX[j]
            c.sHaut = c.sHaut or SUI.Upper(c.titre)
            local s = c.sHaut
            if j == 2 then
                draw.SimpleText(s, F("Bold", 0.68), col.x0 + R(0.6), h / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(s, F("Bold", 0.68), (col.x0 + col.x1) / 2, h / 2, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end
    local vScroll = vP:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    vLignes = vScroll
    RemplirClassement()
end

-- ---------------------------------------------------------------------------
-- Armes
-- ---------------------------------------------------------------------------
local function Section(vParent, sTitre)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(R(1.8))
    v:DockMargin(0, R(0.6), 0, R(0.4))
    function v:Paint(w, h) draw.SimpleText(SUI.Upper(sTitre), F("Bold", 0.72), 0, h / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
end

local function Cartes(vParent, sListe, sCle)
    local tArmes = P:ArmesDisponibles(sListe)
    table.insert(tArmes, 1, { index = 0, nom = "Aucune" })
    local vGrille = vParent:Add("DIconLayout")
    vGrille:Dock(TOP)
    vGrille:SetSpaceX(R(0.6))
    vGrille:SetSpaceY(R(0.6))
    for _, a in ipairs(tArmes) do
        local b = vGrille:Add("DButton")
        b:SetText("")
        b:SetSize(R(10), R(3.2))
        b.fH = 0
        function b:Paint(w, h)
            local bOn = tSel[sCle] == a.index
            self.fH = SUI.Approach(self.fH, self:IsHovered() and 1 or 0, 14)
            if bOn then
                SUI.Accent(R(0.7), 0, 0, w, h)
            else
                SUI.BoxStroke(R(0.7), 0, 0, w, h, self.fH > 0.5 and C.HoverO or C.CardO, C.StrokeO)
            end
            draw.SimpleText(a.nom, F("Bold", 0.85), w / 2, h / 2, bOn and C.White or (a.index == 0 and C.Muted or C.Txt), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return true
        end
        function b:DoClick()
            SUI.Sound("click")
            tSel[sCle] = a.index
        end
    end
    vGrille:InvalidateLayout(true)
    vGrille:SizeToChildren(false, true)
end

local function PageArmes(vP)
    Titre(vP, "Tes armes", "Tu les recois a chaque apparition, avec tes armes perma du F1 et des munitions. Elles ne tombent pas a ta mort.")
    local t = P.MonChoix or {}
    tSel.p, tSel.s = t.p or 0, t.s or 0
    Section(vP, "Arme principale")
    Cartes(vP, "Principales", "p")
    Section(vP, "Pistolet")
    Cartes(vP, "Secondaires", "s")
    local vBas = vP:Add("DPanel")
    vBas:Dock(BOTTOM)
    vBas:SetTall(R(2.6))
    vBas.Paint = nil
    local b = vBas:Add("SUI.Button")
    b:Dock(RIGHT)
    b:SetWide(R(12))
    b:SetLabel(SUI.Upper("Valider"))
    function b:DoClick()
        net.Start(P.NET)
            net.WriteUInt(P.CL_ARMES, 4)
            net.WriteUInt(tSel.p, 6)
            net.WriteUInt(tSel.s, 6)
        net.SendToServer()
    end
end

function P:OnChoix()
    if sOnglet == "armes" then
        local t = P.MonChoix or {}
        tSel.p, tSel.s = t.p or 0, t.s or 0
    end
end

-- ---------------------------------------------------------------------------
-- Regles
-- ---------------------------------------------------------------------------
-- Une ligne par regle : un DLabel du moteur coupe son texte vers 1000 caracteres, d'ou un
-- label par ligne
local function LignesRegles()
    local B = CFG.BonusKill
    local tBonus = {}
    if B.vie then tBonus[#tBonus + 1] = "te rend ta vie" end
    if (tonumber(B.armure) or 0) > 0 then tBonus[#tBonus + 1] = "remonte ton armure a " .. B.armure end
    local tL = {
        "Pendant la purge, tous les crimes sont permis dans toute la ville.",
        "",
        "-  Tout le monde est Citoyen : plus de metiers, plus de medecin. Tu reapparais au bout de " .. CFG.RespawnSecondes .. " s sur un point du centre-ville, protege " .. CFG.ProtectionSecondes .. " s (tirer annule la protection).",
        "-  Tes armes perma du F1 et les armes choisies dans l'onglet Armes te sont redonnees a chaque apparition, avec des munitions" .. ((tonumber(CFG.ArmureDepart) or 0) > 0 and (" et au moins " .. CFG.ArmureDepart .. " d'armure") or "") .. ".",
        "-  Les achats F4, les props et les safezones sont coupes. La Zone GF est fermee.",
        "-  Chaque kill rapporte " .. CFG.Points.Kill .. " points" .. (#tBonus > 0 and (" et " .. table.concat(tBonus, " et ")) or "") .. ".",
        "-  A " .. CFG.Series.PrimeDes .. " kills d'affilee, ta tete est mise a prix : celui qui te tue gagne la prime.",
        "-  Des zombies rodent dans les rues (" .. CFG.Points.Zombie .. " points chacun). Toutes les " .. CFG.Vagues.TouteLesMinutes .. " minutes, une vague arrive, suivie du boss " .. CFG.Boss.Nom .. " : ses " .. CFG.Points.Boss .. " points sont partages entre ceux qui le blessent. A moitie mort, il appelle des zombies ; a la fin, il enrage.",
    }
    if CFG.Cible.Active then
        tL[#tL + 1] = "-  Toutes les " .. CFG.Cible.TouteLesMinutes .. " minutes, le n°1 devient LA CIBLE : tout le monde voit sa position. Celui qui l'abat gagne " .. CFG.Cible.PointsChasseur .. " points ; s'il tient " .. P:FormatTemps(CFG.Cible.DureeSecondes) .. ", c'est lui qui en gagne " .. CFG.Cible.PointsSurvie .. "."
    end
    if CFG.LuneDeSang.Active then
        tL[#tL + 1] = "-  Une fois dans la soiree, sans prevenir, la LUNE DE SANG se leve : " .. CFG.LuneDeSang.DureeMinutes .. " minutes de zombies en masse, et tous les points comptent x" .. CFG.LuneDeSang.Multiplicateur .. "."
    end
    tL[#tL + 1] = "-  Toutes les " .. CFG.Ravitaillement.TouteLesMinutes .. " minutes, un ravitaillement tombe en ville : le premier qui l'ouvre (E) le garde."
    tL[#tL + 1] = "-  Des garages sont ouverts en ville : appuie sur E sur une borne pour sortir tes vehicules."
    if CFG.MortSubiteMinutes > 0 then
        tL[#tL + 1] = "-  Les " .. CFG.MortSubiteMinutes .. " dernieres minutes : MORT SUBITE, tous les points sont doubles."
    end
    local tR = {}
    for i, v in ipairs(CFG.Recompenses) do tR[i] = "#" .. i .. " " .. P:FormatNombre(v) .. " $" end
    tL[#tL + 1] = ""
    tL[#tL + 1] = "A la fin, les " .. #CFG.Recompenses .. " premiers gagnent de l'argent : " .. table.concat(tR, ", ") .. "."
    tL[#tL + 1] = "Chacun retrouve ensuite son metier."
    return tL
end

local function PageRegles(vP)
    Titre(vP, "Regles de la purge", "")
    local vScroll = vP:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    for _, sLigne in ipairs(LignesRegles()) do
        local l = vScroll:Add("DLabel")
        l:Dock(TOP)
        l:DockMargin(0, 0, 0, R(0.35))
        l:SetFont(F("SemiBold", 0.9))
        l:SetTextColor(C.Txt)
        l:SetWrap(true)
        l:SetAutoStretchVertical(true)
        l:SetText(sLigne == "" and " " or sLigne)
    end
end

-- ---------------------------------------------------------------------------
-- Admin
-- ---------------------------------------------------------------------------
local function PageAdmin(vP)
    Titre(vP, "Admin", function()
        local iPhase = P:Phase()
        if iPhase == P.PHASE_ANNONCE then return "Annonce en cours : debut dans " .. P:FormatTemps(GetGlobalFloat("SPurge:Debut") - CurTime()) end
        if iPhase == P.PHASE_PURGE then return "Purge en cours : fin dans " .. P:FormatTemps(GetGlobalFloat("SPurge:Fin") - CurTime()) end
        return "Aucune purge en cours. Lancer = " .. CFG.AnnonceSecondes / 60 .. " min d'annonce, puis la purge."
    end)
    local tBoutons = {
        { "Lancer 3 h", function() Admin(P.ADM_LANCER, 180) end, "accent" },
        { "Lancer 2 h", function() Admin(P.ADM_LANCER, 120) end, "ghost" },
        { "Lancer 1 h", function() Admin(P.ADM_LANCER, 60) end, "ghost" },
        { "Prolonger 30 min", function() Admin(P.ADM_PROLONGER, 30) end, "ghost" },
        { "Lancer une vague", function() Admin(P.ADM_VAGUE) end, "ghost" },
        { "Lacher un ravitaillement", function() Admin(P.ADM_RAVITO) end, "ghost" },
        { "Zombies on / off", function() Admin(P.ADM_ZOMBIES) end, "ghost" },
        { "Voir les points (30 s)", function() Admin(P.ADM_POINTS) end, "ghost" },
        { "Lune de sang", function() Admin(P.ADM_LUNE) end, "ghost" },
        { "Designer la Cible", function() Admin(P.ADM_CIBLE) end, "ghost" },
        { "Terminer la purge", function()
            Derma_Query("Terminer la purge maintenant ? Les recompenses seront donnees.", "Purge",
                "Terminer", function() Admin(P.ADM_ARRETER) end, "Annuler")
        end, "danger" },
    }
    local vGrille = vP:Add("DIconLayout")
    vGrille:Dock(TOP)
    vGrille:SetSpaceX(R(0.6))
    vGrille:SetSpaceY(R(0.6))
    for _, t in ipairs(tBoutons) do
        local b = vGrille:Add("SUI.Button")
        b:SetSize(R(14), R(2.6))
        b:SetLabel(t[1])
        b:SetStyle(t[3])
        b.DoClick = t[2]
    end
    local vAide = vP:Add("DLabel")
    vAide:Dock(TOP)
    vAide:DockMargin(0, R(1.2), 0, 0)
    vAide:SetFont(F("SemiBold", 0.78))
    vAide:SetTextColor(C.Muted)
    vAide:SetWrap(true)
    vAide:SetAutoStretchVertical(true)
    vAide:SetText("Console : purge_start [minutes] [annonce en s], purge_stop, purge_annuler (sans recompenses), purge_prolonger [minutes].\n"
        .. "Points d'apparition : purge_point_ajouter / purge_point_retirer (en plus des points automatiques du centre-ville).\n"
        .. "Garages : purge_garage_ajouter (borne a tes pieds, les vehicules sortent la ou tu vises) / purge_garage_retirer.")
end

-- ---------------------------------------------------------------------------
-- Fenetre
-- ---------------------------------------------------------------------------
local tPages = { classement = PageClassement, armes = PageArmes, regles = PageRegles, admin = PageAdmin }

local function Afficher(sId)
    sOnglet = sId
    for id, b in pairs(tOnglets) do b:SetActive(id == sId) end
    if not IsValid(vContenu) then return end
    vContenu:Clear()
    vLignes = nil
    tPages[sId](vContenu)
end

-- sOngletVoulu (facultatif) : onglet a afficher, ex. "armes" au lancement de la purge
function P:OuvrirMenu(sOngletVoulu)
    if IsValid(vMenu) then
        if sOngletVoulu and tPages[sOngletVoulu] then Afficher(sOngletVoulu) return end
        vMenu:Close()
        return
    end
    if sOngletVoulu and tPages[sOngletVoulu] then sOnglet = sOngletVoulu end
    SUI = SunsetUI
    if not (SUI and SUI.CreateMenu) then
        chat.AddText(cRougePurge, "[PURGE] ", color_white, "Menu indisponible (kit SunsetUI absent).")
        return
    end
    C = SUI.Col
    Demander()

    local vWin
    vMenu, vWin = SUI.CreateMenu({ w = 72, h = 46, iToggleKey = CFG.ToucheMenu, bNotice = false })
    local fProchaineDemande = CurTime() + 3
    function vMenu:OnThink()
        if CurTime() > fProchaineDemande then
            fProchaineDemande = CurTime() + 3
            if sOnglet == "classement" then Demander() end
        end
    end

    local vSide = vWin:Add("DPanel")
    vSide:Dock(LEFT)
    vSide:SetWide(R(15))
    vSide:DockPadding(R(1.2), R(1.2), R(1.2), R(1.2))
    function vSide:Paint(w, h)
        draw.RoundedBoxEx(R(1.2), 0, 0, w, h, C.Side, true, false, true, false)
    end

    local vMarque = vSide:Add("DPanel")
    vMarque:Dock(TOP)
    vMarque:SetTall(R(4.4))
    vMarque:DockMargin(0, 0, 0, R(0.8))
    function vMarque:Paint(w, h)
        draw.SimpleText("LA PURGE", F("Bold", 1.5), R(0.4), R(0.3), cRougePurge)
        draw.SimpleText("Halloween " .. os.date("%Y"), F("SemiBold", 0.78), R(0.4), R(2.5), C.Muted)
    end

    tOnglets = {}
    local tListe = {
        { "classement", "Classement", "trophy" },
        { "armes", "Armes", "target" },
        { "regles", "Regles", "map" },
    }
    if P:EstAdmin(LocalPlayer()) then tListe[#tListe + 1] = { "admin", "Admin", "activity" } end
    for _, t in ipairs(tListe) do
        local b = vSide:Add("SUI.SideTab")
        b:Dock(TOP)
        b:SetTall(R(2.6))
        b:DockMargin(0, 0, 0, R(0.35))
        b:SetLabel(t[2])
        b:SetIcon(t[3])
        b.DoClick = function() Afficher(t[1]) end
        tOnglets[t[1]] = b
    end

    local vFermer = vSide:Add("SUI.Button")
    vFermer:Dock(BOTTOM)
    vFermer:SetTall(R(2.4))
    vFermer:SetLabel("Fermer")
    vFermer:SetStyle("close")
    vFermer.DoClick = function() vMenu:Close() end

    vContenu = vWin:Add("DPanel")
    vContenu:Dock(FILL)
    vContenu:DockPadding(R(1.6), R(1.4), R(1.6), R(1.4))
    vContenu.Paint = nil

    if not tPages[sOnglet] or (sOnglet == "admin" and not tOnglets.admin) then sOnglet = "classement" end
    Afficher(sOnglet)
end

concommand.Add("purge_menu", function() P:OuvrirMenu() end)

-- Touche du menu (hors chat / console / autre menu au clavier)
hook.Add("PlayerButtonDown", "SunsetPurge:Touche", function(ply, iBouton)
    if iBouton ~= CFG.ToucheMenu or not IsFirstTimePredicted() then return end
    -- hors purge, la touche reste au menu principal du serveur (opti_sunset_f5menu) ; !purge marche toujours
    if P:Phase() == P.PHASE_RIEN then return end
    if ply ~= LocalPlayer() or gui.IsGameUIVisible() or vgui.GetKeyboardFocus() then return end
    if IsValid(vMenu) then return end -- la fenetre se ferme elle-meme avec la meme touche
    P:OuvrirMenu()
end)
]=])
A("addons/sunseteasy_purge/lua/","sunseteasy_purge/sh_config.lua",[=[
--[[
    SunsetEasyRP - Purge d'Halloween
    Configuration (partagee serveur / joueurs)
]]--

SunsetPurge = SunsetPurge or {}
local C = {}
SunsetPurge.Config = C

-- ---------------------------------------------------------------------------
-- Deroulement
-- ---------------------------------------------------------------------------
C.DureeMinutes = 180          -- duree par defaut (purge_start sans argument)
C.AnnonceSecondes = 300       -- annonce avant le debut (sirene, la nuit tombe)
C.ResultatsSecondes = 25      -- ecran des gagnants a la fin
C.MortSubiteMinutes = 30      -- les X dernieres minutes : points doubles (0 = jamais)

-- Grades qui peuvent lancer / arreter la purge et poser les points (en plus de superadmin)
C.AdminRanks = {
    ["superadmin"] = true,
}

-- Grades du staff : gardent physgun / toolgun pendant la purge (moderation)
C.StaffRanks = {
    ["superadmin"] = true,
    ["gerant"] = true,
    ["responsablestaff"] = true,
    ["admin"] = true,
    ["modo"] = true,
    ["modostg"] = true,
    ["modojnr"] = true,
    ["modosnr"] = true,
    ["supermodo"] = true,
    ["chefmodo"] = true,
    ["adminjnr"] = true,
    ["adminsnr"] = true,
}

-- Touche du menu (en plus de !purge dans le chat et de la commande console purge_menu)
C.ToucheMenu = KEY_F9

-- ---------------------------------------------------------------------------
-- Regles pendant la purge
-- ---------------------------------------------------------------------------
C.Metier = "TEAM_CITIZEN"     -- nom de la variable du metier impose a tous (Citoyen)
C.RespawnSecondes = 6         -- reapparition automatique apres la mort (pas de medecin)
C.ProtectionSecondes = 4      -- protection a l'apparition (annulee des qu'on tire)
C.Munitions = 1000            -- reserve de munitions donnee pour chaque arme, a chaque apparition
C.ArmureDepart = 75           -- armure minimale a chaque apparition (un pack boutique plus fort est garde)
C.SafezonesActives = false    -- false = les zones « armes interdites » ne protegent plus personne
C.BloquerF4 = true            -- achats F4 (entites, caisses d'armes, armes, munitions) interdits
C.BloquerProps = true         -- pas de props poses pendant la purge (murs, abris)
C.RetirerOutils = true        -- physgun / gravity gun / toolgun retires (sauf staff)
C.OutilsRetires = {
    ["weapon_physgun"] = true,
    ["weapon_physcannon"] = true,
    ["gmod_tool"] = true,
}
C.LibererPrisonniers = true   -- prison police (Realistic Police) et arrestations DarkRP levees au debut
C.FermerZoneGF = true         -- joueurs sortis de la Zone GF au debut, entree fermee pendant la purge

-- Bonus de kill (comme en Zone GF) : le tueur regagne toute sa vie et remonte son armure a cette valeur
-- (jamais baissee : 0 = pas de bonus d'armure, celui qui en a plus la garde)
C.BonusKill = { vie = false, armure = 0 }

-- Vehicule detruit pendant la purge : retire au bout de X s, il peut ressortir a un garage
C.VehiculeDetruitSecondes = 30

-- ---------------------------------------------------------------------------
-- Armes au choix (onglet « Armes » du menu)
-- Chaque joueur choisit UNE arme principale et UN pistolet : il les recoit a chaque apparition,
-- avec ses armes perma du F1. Elles ne tombent pas a la mort.
-- A REMPLIR : classe de l'arme (celle du spawnmenu) + nom affiche. Une classe qui n'existe pas
-- sur le serveur est ignoree (elle n'apparait pas dans le menu).
-- ---------------------------------------------------------------------------
C.Armes = {
    Principales = {
        { classe = "tfa_ins2_mk18", nom = "Mk18" },
        { classe = "tfa_ins2_famas", nom = "Famas" },
        { classe = "tfa_ins2_eftm4a1", nom = "M4A1" },
    },
    Secondaires = {
        { classe = "tfa_ins2_deagle", nom = "Deagle" },
        { classe = "tfa_m29satan", nom = "Satan" },
    },
}

-- ---------------------------------------------------------------------------
-- Points et recompenses
-- ---------------------------------------------------------------------------
C.Points = {
    Kill = 10,                -- tuer un joueur
    Zombie = 2,               -- tuer un zombie
    Boss = 200,               -- boss : partages entre ceux qui l'ont blesse (au prorata des degats)
    BossDernierCoup = 50,     -- en plus, pour celui qui l'acheve
    Ravitaillement = 5,       -- ouvrir une caisse de ravitaillement
}

-- Series : annonce a ces paliers, et prime sur la tete du joueur a partir de PrimeDes kills
C.Series = {
    Annonces = { [5] = true, [10] = true, [15] = true, [20] = true, [25] = true, [30] = true },
    PrimeDes = 5,             -- prime a partir de 5 kills d'affilee
    PrimeBase = 20,           -- prime a 5 kills
    PrimeParKill = 5,         -- +5 par kill en plus
}

-- Argent DarkRP donne au top 5 a la fin (un joueur deconnecte le recoit a sa prochaine connexion)
C.Recompenses = { 100000, 50000, 25000, 10000, 5000 }

C.ClassementTaille = 50       -- lignes du classement dans le menu

-- ---------------------------------------------------------------------------
-- Points d'apparition (centre-ville de rp_rockford_v2b)
-- Automatiques : pris dans les rues du centre (cachettes de la chasse aux citrouilles,
-- en exterieur et au niveau de la rue), plus ceux poses a la main (purge_point_ajouter).
-- ---------------------------------------------------------------------------
C.Centre = Vector(-5000, -4700, 0)
C.RayonCentre = 3200
C.PointsAuto = true
C.EcartPoints = 300           -- distance minimale entre deux points automatiques
C.MaxPointsAuto = 150

-- ---------------------------------------------------------------------------
-- Zombies
-- ---------------------------------------------------------------------------
C.Zombies = {
    Actifs = true,
    Max = 10,                 -- zombies a la fois (hors vague)
    Intervalle = 3,           -- s entre deux apparitions
    DistMin = 700,            -- jamais plus pres d'un joueur que ca
    DistMax = 2200,           -- apparaissent a moins de ca d'un joueur
    DistDisparition = 3800,   -- plus aucun joueur a cette distance pendant 30 s : retire
    Degats = 2.5,             -- multiplicateur des degats des zombies sur les joueurs
    Headcrabs = false,        -- false = les crabes lâches par les zombies sont retires (perf)
    Cadavres = 5,             -- s avant que le cadavre d'un zombie disparaisse
    PartEnVille = 0.5,        -- part des zombies qui errent dans toute la ville (les autres viennent vers les joueurs)
    DistChasse = 1200,        -- un zombie errant ne charge qu'un joueur a moins de ca
    Types = {
        { classe = "npc_zombie", poids = 55, vie = 250 },
        { classe = "npc_fastzombie", poids = 35, vie = 150 },
        { classe = "npc_poisonzombie", poids = 10, vie = 400 },
    },
}

-- Vagues : toutes les X minutes, plus de zombies pendant Duree s, puis le boss arrive
C.Vagues = {
    Actives = true,
    TouteLesMinutes = 30,
    Duree = 180,
    Max = 35,                 -- zombies a la fois pendant la vague
    Intervalle = 1,
    ParSeconde = 3,           -- zombies qui apparaissent a chaque fois pendant la vague (ils reviennent vite)
    -- que des zombies rapides pendant la vague
    Types = {
        { classe = "npc_fastzombie", poids = 1, vie = 150 },
    },
}

C.Boss = {
    Classe = "npc_antlionguard", -- zombie rapide (court, saute)
    Echelle = 1.3,            -- taille
    Vie = 20000,              -- + VieParJoueur par joueur connecte
    VieParJoueur = 50,
    Degats = 100.0,           -- ses coups font 100x plus mal
    Couleur = Color(255, 70, 70),
    Nom = "Le Boucher",
    -- a 50 % de vie : il appelle des zombies autour de lui
    Invocation = { SeuilVie = 0.5, Nombre = 6 },
    -- a 25 % de vie : enrage (plus gros, rouge vif, ses coups font encore Degats fois plus mal)
    Enrage = { SeuilVie = 0.25, Echelle = 2.2, Degats = 1.5, Couleur = Color(255, 20, 20), Invocation = 4 },
}

-- ---------------------------------------------------------------------------
-- Lune de sang : une fois dans la soiree, a un moment tire au hasard (entre 25 % et 75 % de la purge).
-- Ciel et brouillard rouges, plus de zombies, points multiplies pendant DureeMinutes.
-- ---------------------------------------------------------------------------
C.LuneDeSang = {
    Active = true,
    DureeMinutes = 5,
    Multiplicateur = 3,       -- points x3
    ZombiesMax = 32,          -- zombies a la fois pendant la lune
    Intervalle = 1,
    Brouillard = { 70, 4, 8 }, -- couleur du brouillard
    Ciel = Vector(0.5, 0.03, 0.03),
    Rouge = 0.09,             -- rouge ajoute au filtre de couleur
}

-- ---------------------------------------------------------------------------
-- La Cible : toutes les X minutes, le n°1 du classement (vivant) est montre a tout le monde.
-- Celui qui l'abat gagne PointsChasseur ; s'il tient DureeSecondes, il gagne PointsSurvie.
-- Sa position est mise a jour toutes les PositionSecondes (pas en direct : il peut se cacher).
-- ---------------------------------------------------------------------------
C.Cible = {
    Active = true,
    TouteLesMinutes = 20,
    DureeSecondes = 180,
    PointsChasseur = 60,
    PointsSurvie = 40,
    PositionSecondes = 2,
}

-- Camera sur le tueur pendant l'attente avant la reapparition
C.CameraTueur = true

-- ---------------------------------------------------------------------------
-- Ravitaillements : une caisse lâchee dans une rue toutes les X minutes, au premier qui l'ouvre (E)
-- ---------------------------------------------------------------------------
C.Ravitaillement = {
    Actif = true,
    TouteLesMinutes = 5,
    DureeVie = 300,           -- s avant qu'elle disparaisse si personne ne l'ouvre
    Modele = "models/items/ammocrate_smg1.mdl",
    -- un contenu tire au hasard (poids) ; arme = classe donnee en plus de son equipement
    Contenus = {
        { poids = 35, nom = "Armure lourde", armure = 150 },
        { poids = 25, nom = "Soins complets", vie = 150 },
        { poids = 25, nom = "ARX 160", arme = "tfa_ins2_arx160" },
        { poids = 10, nom = "Plasma Rifle", arme = "weapon_neon_rifle" },
    },
}

-- ---------------------------------------------------------------------------
-- Garages de la purge : poses par un admin (purge_garage_ajouter), presents seulement
-- pendant la purge. Le joueur y sort les vehicules achetes au concessionnaire (RCD).
-- ---------------------------------------------------------------------------
C.Garages = {
    Actifs = true,
    Modele = "models/props_wasteland/controlroom_storagecloset001b.mdl",
    DistanceUtilisation = 200,
    DistanceRangement = 700,  -- « Ranger » range ses vehicules a moins de ca du garage
    MaxVehicules = 1,         -- vehicules sortis a la fois par joueur pendant la purge
}

-- ---------------------------------------------------------------------------
-- Ambiance
-- ---------------------------------------------------------------------------
C.Ambiance = {
    Nuit = true,
    StyleNuit = "g",          -- eclairage de la carte : "b" = presque noir, "m" = normal (en jeu : purge_nuit)
    SoleilSeul = true,        -- carte avec light_environment : seule la lumiere du ciel baisse (lampes gardees)
    Brouillard = { debut = 0, fin = 1900, densite = 0.96, couleur = { 175, 175, 170 } },  -- blanc facon Silent Hill
    Ciel = Vector(0.06, 0.04, 0.06),       -- couleur du ciel (multiplie)
    CielBrume = 1,            -- ciel recouvert de la couleur du brouillard (1 = entierement, 0 = ciel de nuit)
    -- filtre « clair de lune » : legerement bleute, les zones sombres foncent plus que
    -- les claires (contraste) ; adouci a l'interieur
    Filtre = {
        ["$pp_colour_addr"] = -0.02,
        ["$pp_colour_addg"] = -0.005,
        ["$pp_colour_addb"] = 0.025,
        ["$pp_colour_brightness"] = -0.02,
        ["$pp_colour_contrast"] = 1.05,
        ["$pp_colour_colour"] = 1,
        ["$pp_colour_mulr"] = 0,
        ["$pp_colour_mulg"] = 0,
        ["$pp_colour_mulb"] = 0,
    },
    Fondu = 0.25,             -- vitesse du fondu (1 = 1 s)
}

C.Sons = {
    Sirene = "ambient/alarms/klaxon1.wav",
    -- lien direct vers un mp3 de sirene (facultatif, joue a la place de Sirene) :
    SireneURL = "",
    Fin = "ambient/alarms/warningbell1.wav",
    Cris = {
        "npc/zombie/zombie_voice_idle1.wav",
        "npc/zombie/zombie_voice_idle6.wav",
        "npc/fast_zombie/fz_alert_far1.wav",
        "npc/zombie_poison/pz_call1.wav",
    },
    CrisIntervalle = { 35, 80 },
    Boss = "npc/fast_zombie/fz_scream1.wav",
    Lune = "npc/zombie_poison/pz_alert1.wav",
    Cible = "buttons/blip2.wav",
    Ravitaillement = "buttons/blip1.wav",
}
]=])
A("addons/sunseteasy_purge/lua/","sunseteasy_purge/sh_etat.lua",[=[
--[[
    SunsetEasyRP - Purge d'Halloween
    Etat partage (variables globales reseau) et petits outils communs

    Variables globales (posees par le serveur, lues partout, y compris par d'autres addons) :
      SPurge:Phase        0 = rien, 1 = annonce, 2 = purge, 3 = resultats
      SPurge:Active       true pendant la purge (phase 2) : medecin, NLR, safezones s'effacent
      SPurge:Ambiance     true de l'annonce a la fin des resultats : nuit, brouillard
      SPurge:SansSafezone true pendant la purge si les safezones sont coupees (opti_gms_zone)
      SPurge:Debut / SPurge:Fin   CurTime du debut et de la fin de la purge
      SPurge:MortSubite   points doubles
      SPurge:Vague        CurTime de fin de la vague en cours (0 = pas de vague)
      SPurge:Boss         entite du boss (NULL sinon), vie dans son NWInt SPurge:BossVie
      SPurge:Caisse       entite du ravitaillement en cours (NULL sinon)
      SPurge:Lune         CurTime de fin de la lune de sang (0 = pas de lune)
      SPurge:Cible        joueur marque (NULL sinon), SPurge:CibleFin, SPurge:CiblePos (mise a jour toutes les 2 s)
      SPurge:BossPhase    0 normal, 1 a invoque, 2 enrage
]]--

SunsetPurge = SunsetPurge or {}
local P = SunsetPurge

P.PHASE_RIEN, P.PHASE_ANNONCE, P.PHASE_PURGE, P.PHASE_RESULTATS = 0, 1, 2, 3
P.NET = "SunsetPurge"

-- messages serveur -> joueur
P.SV_STATS, P.SV_TOP, P.SV_ANNONCE, P.SV_RESULTATS, P.SV_GARAGE, P.SV_MENU, P.SV_POINTS, P.SV_CHOIX, P.SV_MORT, P.SV_RECAP =
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10
-- messages joueur -> serveur
P.CL_CLASSEMENT, P.CL_ARMES, P.CL_GARAGE_SORTIR, P.CL_GARAGE_RANGER, P.CL_ADMIN = 1, 2, 3, 4, 5
-- actions admin
P.ADM_LANCER, P.ADM_ARRETER, P.ADM_PROLONGER, P.ADM_ZOMBIES, P.ADM_VAGUE, P.ADM_RAVITO, P.ADM_POINTS, P.ADM_LUNE, P.ADM_CIBLE =
    1, 2, 3, 4, 5, 6, 7, 8, 9

function P:Phase() return GetGlobalInt("SPurge:Phase", 0) end
function P:Active() return GetGlobalBool("SPurge:Active", false) end
function P:Ambiance() return GetGlobalBool("SPurge:Ambiance", false) end
function P:MortSubite() return GetGlobalBool("SPurge:MortSubite", false) end
-- lune de sang en cours (SPurge:Lune = CurTime de sa fin)
function P:Lune() return GetGlobalFloat("SPurge:Lune", 0) > CurTime() end
-- joueur marque comme la Cible (NULL sinon)
function P:Cible() return GetGlobalEntity("SPurge:Cible") end

function P:EstAdmin(ply)
    if not IsValid(ply) then return true end -- console serveur
    return ply:IsSuperAdmin() or P.Config.AdminRanks[ply:GetUserGroup()] == true
end

function P:EstStaff(ply)
    return IsValid(ply) and (ply:IsSuperAdmin() or P.Config.StaffRanks[ply:GetUserGroup()] == true)
end

-- 3725 -> "1:02:05", 125 -> "02:05"
function P:FormatTemps(s)
    s = math.max(0, math.floor(s))
    local h, m, sec = math.floor(s / 3600), math.floor(s / 60) % 60, s % 60
    if h > 0 then return string.format("%d:%02d:%02d", h, m, sec) end
    return string.format("%02d:%02d", m, sec)
end

-- 12500 -> "12 500"
function P:FormatNombre(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local sSigne = ""
    if string.sub(s, 1, 1) == "-" then sSigne, s = "-", string.sub(s, 2) end
    local sOut = string.reverse(string.gsub(string.reverse(s), "(%d%d%d)", "%1 "))
    return sSigne .. string.Trim(sOut)
end

-- Armes du menu : uniquement celles qui existent sur le serveur (index d'origine conserve)
function P:ArmesDisponibles(sListe)
    local tOut = {}
    for i, t in ipairs(P.Config.Armes[sListe] or {}) do
        if weapons.GetStored(t.classe) or (SERVER and list.Get("Weapon")[t.classe]) then
            tOut[#tOut + 1] = { index = i, classe = t.classe, nom = t.nom }
        end
    end
    return tOut
end
]=])
A("addons/sunseteasy_qg/lua/","sunseteasy_qg/cl_admin.lua",[=[
--[[
    QG : placement par un superadmin (/qgadmin ou sunset_qg_admin).
    À gauche la liste des QG, à droite ses réglages. Les points se posent à la position du joueur.
    « Voir la zone » dessine le cylindre de l'intérieur et les entrées dans le monde.
]]--

local Q = SunsetQG
local SUI, C

local iChoisi                   -- id du QG ouvert dans le menu
local bZone = false

local function Op(sOp, iLieu, sTexte, n)
    Q.Envoyer(Q.ACT_ADMIN, function()
        net.WriteString(sOp)
        net.WriteUInt(iLieu or 0, 8)
        net.WriteString(sTexte or "")
        net.WriteInt(n or 0, 16)
    end)
end

local function Remplir(vD, l, W)
    local y, iH, iE = 0, SUI.R(2.4), SUI.R(0.7)

    local function Etiquette(s, c)
        local v = SUI.Label(vD, s, "Medium", 0.8, c or C.Muted)
        v:SetPos(0, y)
        y = y + SUI.R(1.5)
    end
    local function Bouton(s, sStyle, x, w, f)
        local v = vD:Add("SUI.Button")
        v:SetLabel(s)
        v:SetStyle(sStyle)
        v:SetFontSize(0.8)
        v:SetPos(x, y)
        v:SetSize(w, iH)
        v.DoClick = f
        return v
    end
    -- Champ enregistré avec Entrée ou le bouton OK
    local function Champ(s, sValeur, sOp, x, w, bNombre)
        local v = SUI.Label(vD, s, "Medium", 0.8, C.Muted)
        v:SetPos(x, y)
        local vE = vD:Add("SUI.Entry")
        vE:SetPos(x, y + SUI.R(1.5))
        vE:SetSize(w - SUI.R(3.4), iH)
        vE:SetMaxLength(bNombre and 5 or 60)
        vE:SetNumeric(bNombre == true)
        vE:SetValue(sValeur)
        local function Valider()
            if bNombre then Op(sOp, l.id, "", math.Clamp(tonumber(vE:GetValue()) or 0, 0, 30000)) else Op(sOp, l.id, vE:GetValue()) end
        end
        vE.OnEnter = Valider
        local vOk = vD:Add("SUI.Button")
        vOk:SetLabel("OK")
        vOk:SetStyle("ghost")
        vOk:SetFontSize(0.8)
        vOk:SetPos(x + w - SUI.R(3), y + SUI.R(1.5))
        vOk:SetSize(SUI.R(3), iH)
        vOk.DoClick = Valider
    end

    Champ("Nom", l.nom, "nom", 0, W)
    y = y + SUI.R(4.6)
    local w3 = math.floor((W - iE * 2) / 3)
    Champ(l.villa and "Places par villa" or "Places", tostring(l.places), "places", 0, w3, true)
    if not l.villa then
        Champ("Rayon de l'intérieur", tostring(l.rayon), "rayon", w3 + iE, w3, true)
        Champ("Hauteur", tostring(l.hauteur), "hauteur", (w3 + iE) * 2, w3, true)
    end
    y = y + SUI.R(4.9)

    -- villas : l'arrivée vient de l'addon sunseteasy_villa, il n'y a que l'entrée à poser
    if l.villa then
        Etiquette(l.arrivee and "Intérieur : réglé tout seul" or "Intérieur : la villa n'est pas prévue sur cette map (addon sunseteasy_villa).", l.arrivee and C.Green or C.Red)
        if l.arrivee then Bouton("Aller dans la villa", "ghost", 0, SUI.R(14), function() Op("aller_dedans", l.id) end) end
    else
        Etiquette(l.arrivee and "Intérieur : posé" or "Intérieur : place-toi là où les joueurs arrivent, puis clique.", l.arrivee and C.Green or C.Gold)
        Bouton(l.arrivee and "Déplacer l'arrivée ici" or "Arrivée ici", l.arrivee and "ghost" or "accent", 0, SUI.R(14), function() Op("arrivee", l.id) end)
        if l.arrivee then
            Bouton("Aller à l'intérieur", "ghost", SUI.R(14) + iE, SUI.R(11), function() Op("aller_dedans", l.id) end)
            local vZ = Bouton(bZone and "Cacher la zone" or "Voir la zone", "ghost", SUI.R(25) + iE * 2, SUI.R(9), function(self)
                bZone = not bZone
                self:SetLabel(bZone and "Cacher la zone" or "Voir la zone")
            end)
        end
    end
    y = y + iH + SUI.R(1.2)

    Etiquette(#l.entrees > 0 and ("Entrées : " .. #l.entrees) or Q.Dire(l,
        "Entrées : mets-toi devant la porte en la regardant, puis clique.", "Entrée : l'objet se pose 2 m devant toi, là où tu regardes."), #l.entrees > 0 and C.Green or C.Gold)
    Bouton(Q.Dire(l, "Ajouter une entrée ici", "Poser l'objet devant moi"), #l.entrees > 0 and "ghost" or "accent", 0, SUI.R(14), function() Op("entree", l.id) end)
    y = y + iH + SUI.R(0.5)

    local iBas = vD:GetTall() - iH
    local vListe = vD:Add("SUI.Scroll")
    vListe:SetPos(0, y)
    vListe:SetSize(W, iBas - y - SUI.R(0.8))
    local v0 = LocalPlayer():GetPos()
    for i, e in ipairs(l.entrees) do
        local v = vListe:AddRow("DPanel", SUI.R(2.6), SUI.R(0.35))
        function v:Paint(w, h)
            SUI.BoxStroke(SUI.R(0.6), 0, 0, w, h, C.RowO, C.StrokeO)
            draw.SimpleText(("Entrée %d, à %d m d'ici"):format(i, math.Round(v0:Distance(e.pos) * 0.01905)), SUI.Font("SemiBold", 0.82),
                SUI.R(0.9), h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        for k, b in ipairs({ { "Retirer", "danger", "retirer_entree" }, { "Y aller", "ghost", "aller_entree" } }) do
            local vB = v:Add("SUI.Button")
            vB:SetLabel(b[1])
            vB:SetStyle(b[2])
            vB:SetFontSize(0.76)
            vB:SetSize(SUI.R(5.6), SUI.R(1.9))
            vB:SetPos(W - SUI.R(1.2) - k * SUI.R(6), SUI.R(0.35))
            function vB:DoClick() Op(b[3], l.id, "", i) end
        end
    end

    y = iBas
    local sSupprimer = Q.Dire(l, "Supprimer ce QG", "Retirer les villas")
    local vS = Bouton(sSupprimer, "danger", W - SUI.R(16), SUI.R(16))
    function vS:DoClick()
        if (self.fConfirme or 0) > CurTime() then iChoisi = nil Op("supprimer", l.id) return end
        self.fConfirme = CurTime() + 3
        self:SetLabel("Cliquer encore pour supprimer")
        timer.Simple(3, function() if IsValid(self) then self:SetLabel(sSupprimer) end end)
    end
end

function Q.MenuAdmin()
    if not LocalPlayer():IsSuperAdmin() then return end
    SUI = SunsetUI
    if not SUI or not SUI.CreateMenu then return end
    C = SUI.Col
    if IsValid(Q.vAdmin) then Q.vAdmin:Remove() end

    local vMenu, vWin = SUI.CreateMenu({ w = 64, h = 44, bNotice = false })
    Q.vAdmin = vMenu
    local iM = SUI.R(1.6)
    local W, H = vWin:GetWide(), vWin:GetTall()

    local vTitre = SUI.Label(vWin, "Placement des QG", "Bold", 1.35, C.Txt)
    vTitre:SetPos(iM, SUI.R(1.5))
    local vX = vWin:Add("SUI.Button")
    vX:SetStyle("close")
    vX:SetIcon("x")
    vX:SetSize(SUI.R(2.3), SUI.R(2.3))
    vX:SetPos(W - iM - vX:GetWide(), SUI.R(1.35))
    function vX:DoClick() vMenu:Close() end

    local y, wG = SUI.R(5), SUI.R(18)
    local vListe = vWin:Add("SUI.Scroll")
    vListe:SetPos(iM, y)
    vListe:SetSize(wG, H - y - SUI.R(7.6))
    local vNouveau = vWin:Add("SUI.Button")
    vNouveau:SetLabel("Nouveau QG")
    vNouveau:SetStyle("accent")
    vNouveau:SetFontSize(0.85)
    vNouveau:SetPos(iM, H - SUI.R(4))
    vNouveau:SetSize(wG, SUI.R(2.4))
    function vNouveau:DoClick()
        iChoisi = "nouveau"
        Op("creer", 0, "Nouveau QG")
    end
    local vVillas = vWin:Add("SUI.Button")
    vVillas:SetLabel("Ajouter les villas")
    vVillas:SetStyle("ghost")
    vVillas:SetFontSize(0.85)
    vVillas:SetPos(iM, H - SUI.R(6.9))
    vVillas:SetSize(wG, SUI.R(2.4))
    function vVillas:DoClick()
        iChoisi = "nouveau"
        Op("creer_villa", 0)
    end

    local vDetail
    local xD = iM * 2 + wG
    local wD = W - xD - iM

    function vMenu:Rafraichir()
        local bVillas = false
        for _, l in ipairs(Q.Lieux) do bVillas = bVillas or l.villa == true end
        vVillas:SetVisible(not bVillas)
        if iChoisi == "nouveau" then iChoisi = Q.Lieux[#Q.Lieux] and Q.Lieux[#Q.Lieux].id end
        if not iChoisi or not Q.Lieu(iChoisi) then iChoisi = Q.Lieux[1] and Q.Lieux[1].id end

        vListe:Clear()
        for _, l in ipairs(Q.Lieux) do
            local v = vListe:AddRow("SUI.Button", SUI.R(2.7), SUI.R(0.4))
            v:SetLabel(l.nom .. (Q.Pret(l) and "" or " (à finir)"))
            v:SetStyle(l.id == iChoisi and "success" or "ghost")
            v:SetAlign(TEXT_ALIGN_LEFT)
            v:SetFontSize(0.85)
            function v:DoClick()
                iChoisi = l.id
                -- pas dans le clic lui-même : la liste (et ce bouton) est refaite
                timer.Simple(0, function() if IsValid(vMenu) then vMenu:Rafraichir() end end)
            end
        end

        if IsValid(vDetail) then vDetail:Remove() end
        local l = iChoisi and Q.Lieu(iChoisi)
        if l then
            vDetail = SUI.Container(vWin)
        else
            vDetail = SUI.EmptyPanel(vWin, "flag", "Aucun QG sur cette map", "Clique sur « Nouveau QG » pour commencer.")
        end
        vDetail:SetPos(xD, y)
        vDetail:SetSize(wD, H - y - SUI.R(1.6))
        if l then Remplir(vDetail, l, wD) end
    end
    vMenu:Rafraichir()
end
concommand.Add("sunset_qg_admin", Q.MenuAdmin)

hook.Add("SunsetQG.Lieux", "SunsetQG:Admin", function()
    if IsValid(Q.vAdmin) then Q.vAdmin:Rafraichir() end
end)

------------------------------------------------------------------------ zone dans le monde
local cZone, cEntree = Color(255, 177, 85), Color(46, 230, 168)
hook.Add("PostDrawTranslucentRenderables", "SunsetQG:Zone", function(bProfondeur, bCiel)
    if not bZone or bProfondeur or bCiel or not LocalPlayer():IsSuperAdmin() then return end
    for _, l in ipairs(Q.Lieux) do
        local a = not l.villa and l.arrivee
        if a then
            local vP1, vP2
            for i = 0, 24 do
                local f = math.rad(i * 15)
                local x, y = a.x + math.cos(f) * l.rayon, a.y + math.sin(f) * l.rayon
                local v1, v2 = Vector(x, y, a.z + 2), Vector(x, y, a.z + l.hauteur)
                if vP1 then
                    render.DrawLine(vP1, v1, cZone, true)
                    render.DrawLine(vP2, v2, cZone, true)
                end
                render.DrawLine(v1, v2, cZone, true)
                vP1, vP2 = v1, v2
            end
        end
        for _, e in ipairs(l.entrees) do
            render.DrawLine(e.pos, e.pos + Vector(0, 0, 80), cEntree, false)
        end
    end
end)
]=])
A("addons/sunseteasy_qg/lua/","sunseteasy_qg/cl_hud.lua",[=[
--[[
    QG : affichage en jeu, au style Épuré (outils Sunset.Epure de la librairie).
      - dans le monde : le nom du QG au-dessus de l'entrée, « Sortie » au point d'arrivée ;
      - sous le viseur : la touche E quand on est à portée ;
      - en haut à gauche, dans un QG : à qui il est et combien on est ;
      - après une invitation : la direction de l'entrée, jusqu'à ce qu'on entre.
]]--

local Q = SunsetQG
local C = Q.Config

local DIST_PANNEAU = 500 * 500

Q.Guide = nil       -- { lieu, nom, fin } : invitation à suivre

-- Le menu ne propose que les amis Steam. Revérifié ici : avec un jeu trafiqué, on ne peut toujours pas déranger un inconnu.
net.Receive("SunsetQG:Invite", function()
    local p, l, sNom = net.ReadEntity(), Q.Lieu(net.ReadUInt(8)), net.ReadString()
    if not l or not IsValid(p) or not p:IsPlayer() or p:GetFriendStatus() ~= "friend" then return end
    Q.Guide = { lieu = l.id, nom = sNom, fin = CurTime() + C.InvitationDuree }
    notification.AddLegacy(sNom .. Q.Dire(l, " t'invite dans son QG (" .. l.nom .. "). Va à l'entrée et appuie sur E.",
        " t'invite dans sa villa. Va à l'entrée des villas et appuie sur E."), NOTIFY_HINT, 5)
    surface.PlaySound("buttons/blip1.wav")
end)

-- La villa où se trouve cette position, session ou pas
function Q.VillaA(v)
    for _, l in ipairs(Q.Lieux) do
        if l.villa and l.arrivee and Q.DansLieu(l, v) then return l end
    end
end

------------------------------------------------------------------------ points proches (4 fois par seconde)
local tPanneaux = {}        -- { pos, titre, sous }
local tAction               -- { texte } sous le viseur
local vObjet                -- SUNSET PERF 22/12/2026 : l'entrée des villas, gardée (recherchée si elle est recréée)

local function Chercher()
    tPanneaux, tAction = {}, nil
    local ply = LocalPlayer()
    if not IsValid(ply) or not Q.Lieux[1] then return end
    local v = ply:GetPos()
    local iSession = Q.SessionDe(ply)
    local bLibre = ply:Alive() and not ply:InVehicle()

    if iSession ~= 0 then
        local l = Q.Etat and Q.Lieu(Q.Etat.lieu)
        if not l or not l.arrivee then return end
        tPanneaux[1] = { pos = l.arrivee, titre = "Sortie", sous = "E" }
        if bLibre and Q.APortee(ply, l.arrivee) then tAction = Q.Dire(l, "Sortir ou gérer le QG", "Sortir ou gérer la villa") end
        return
    end

    -- dans la villa sans session (staff en noclip, superadmin qui aménage) : la sortie marche quand même
    local lVilla = Q.VillaA(v)
    if lVilla then
        tPanneaux[1] = { pos = lVilla.arrivee, titre = "Sortie", sous = "E" }
        if bLibre and Q.APortee(ply, lVilla.arrivee) then tAction = "Sortir de la villa" end
        return
    end

    -- l'entrée des villas a son propre écran : pas de texte en plus, sauf si l'objet n'est pas là
    -- (cherché seulement près d'une entrée de villa : FindByClass parcourt toutes les entités)
    local bObjet
    for _, l in ipairs(Q.Lieux) do
        if Q.Pret(l) then
            for _, e in ipairs(l.entrees) do
                local bPres = v:DistToSqr(e.pos) < DIST_PANNEAU
                if bPres and l.villa and bObjet == nil then
                    if not IsValid(vObjet) then vObjet = ents.FindByClass("sunset_villa_entree")[1] end
                    bObjet = IsValid(vObjet)
                end
                if bPres and not (l.villa and bObjet) then
                    tPanneaux[#tPanneaux + 1] = { pos = e.pos, titre = l.nom, sous = "E pour entrer" }
                end
            end
        end
    end
    if bLibre then
        local l = Q.EntreeProche(ply)
        if l then tAction = Q.Dire(l, "Entrer : " .. l.nom, "Choisir une villa") end
    end

    if Q.Guide and (Q.Guide.fin < CurTime() or not Q.Lieu(Q.Guide.lieu)) then Q.Guide = nil end
end
timer.Create("SunsetQG:Points", 0.25, 0, Chercher)
Q.Chercher = Chercher

hook.Add("SunsetQG.Change", "SunsetQG:HUD", function(iSession)
    if iSession ~= 0 then Q.Guide = nil end
    Chercher()
end)

------------------------------------------------------------------------ panneaux dans le monde
local cBlanc, cAmbre, cOmbre = Color(238, 240, 255), Color(255, 177, 85), Color(0, 0, 0, 200)
local vHaut = Vector(0, 0, 66)

hook.Add("PostDrawTranslucentRenderables", "SunsetQG", function(bProfondeur, bCiel)
    if bProfondeur or bCiel or not tPanneaux[1] then return end
    local vOeil = EyePos()
    local sTitre, sSous = Sunset:Font3D2D("Bold", 60), Sunset:Font3D2D("Bold", 34)
    for _, p in ipairs(tPanneaux) do
        -- toujours tourné vers le joueur
        local v = p.pos + vHaut
        local iYaw = math.deg(math.atan2(vOeil.y - v.y, vOeil.x - v.x))
        cam.Start3D2D(v, Angle(0, iYaw + 90, 90), 0.1)
            draw.SimpleText(p.titre, sTitre, 3, 4, cOmbre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(p.titre, sTitre, 0, 0, cBlanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(p.sous, sSous, 2, 51, cOmbre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(p.sous, sSous, 0, 48, cAmbre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end)

------------------------------------------------------------------------ à l'écran
local E

-- [E] Entrer : Planque du port
local function DessinerAction()
    local sPolice = Sunset:CreateFont("Bold", 16)
    local wT = E.LargeurTouche("E")
    local w = wT + E.U(8) + E.Largeur(tAction, sPolice)
    local x, y = math.Round((ScrW() - w) / 2), math.floor(ScrH() * 0.62)
    E.Touche(x, y, "E")
    E.Texte(tAction, sPolice, x + wT + E.U(8), y, E.cTexte)
end

-- | QG de Maxime                3/8
-- | /qg pour inviter
local function DessinerBandeau(t, l)
    local h = E.U(42)
    local x, y = E.U(25), E.Pile("hg", "qg", 7, h)
    local w = E.Trait(x, y, h, E.cAmbre)
    local sGras, sPetit = Sunset:CreateFont("Bold", 17), Sunset:CreateFont("Bold", 14)
    local xT = x + w + E.U(9)
    local sA, sDe = Q.Dire(l, "Ton QG", "Ta villa"), Q.Dire(l, "QG de ", "Villa de ")
    local wTitre = E.Texte(t.bMoi and sA or (sDe .. t.nom), sGras, xT, y + E.U(10), E.cTexte)
    E.Texte(t.n .. "/" .. l.places, sGras, xT + wTitre + E.U(8), y + E.U(10), E.cAmbre)
    local sBas = Q.Dire(l, "/qg", "/mavilla") .. (t.bMoi and not t.essai and " pour inviter ou sortir" or " pour sortir")
    if t.essai then sBas = "Essai : encore " .. Q.VillaReste(t.essai) .. ", " .. sBas end
    E.Texte(sBas, sPetit, xT, y + E.U(31), E.cGris)
end

-- Direction de l'entrée la plus proche du QG où on est invité
local function DessinerGuide(G)
    local l = Q.Lieu(G.lieu)
    if not l or not l.entrees[1] then return end
    local v = LocalPlayer():GetPos()
    local ePres, fPres
    for _, e in ipairs(l.entrees) do
        local d = v:DistToSqr(e.pos)
        if not fPres or d < fPres then ePres, fPres = e, d end
    end
    if fPres < (l.villa and 260 or 160) ^ 2 then return end        -- arrivé : l'entrée se voit
    local p = (ePres.pos + vHaut):ToScreen()
    if not p.visible then return end
    local m = E.U(90)
    local x, y = math.Clamp(p.x, m, ScrW() - m), math.Clamp(p.y, m, ScrH() - m)
    E.Texte(Q.Dire(l, "QG de ", "Villa de ") .. G.nom, Sunset:CreateFont("Bold", 15), x, y, E.cTexte, TEXT_ALIGN_CENTER)
    -- 1 unité = 1,905 cm (règle de Source)
    E.Texte(math.Round(math.sqrt(fPres) * 0.01905) .. " m", Sunset:CreateFont("Bold", 13), x, y + E.U(18), E.cAmbre, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "SunsetQG", function()
    local t, G = Q.Etat, Q.Guide
    if not tAction and not t and not G then return end
    E = E or (Sunset and Sunset.Epure)
    if not E or not LocalPlayer():Alive() then return end
    if t then
        local l = Q.Lieu(t.lieu)
        if l then DessinerBandeau(t, l) end
    elseif G then
        DessinerGuide(G)
    end
    if tAction and not IsValid(Q.vMenu) then DessinerAction() end
end)
]=])
A("addons/sunseteasy_qg/lua/","sunseteasy_qg/cl_isolation.lua",[=[
--[[
    QG : isolation côté client.

    Quand on est dans une session, les joueurs qui n'en font pas partie sont passés en « NoDraw » :
    le modèle, l'ombre, le pseudo au-dessus de la tête, les cartes et le chat local s'appuient déjà
    tous sur GetNoDraw(). Leurs animaux, traînées et armes suivent. Leurs pas et les sons joués par le
    client sont coupés ; un son que le serveur joue lui-même sur un joueur ne passe pas par ici.

    Dans la pièce sans session (superadmin qui aménage), ou en mode spectateur sur quelqu'un qui n'est dans
    aucun groupe : les joueurs en session sont cachés aussi. On ne voit jamais deux groupes à la fois.

    Hors d'un QG il ne reste qu'un test de nombre 5 fois par seconde : aucun hook de dessin ni de son
    n'est posé (l'ancienne isolation de la Zone GF, qui bouclait à chaque image, avait été retirée).
]]--

local Q = SunsetQG

local iMoi = 0                                       -- ma session, ou celle du joueur que je regarde (staff)
local bActif = false                                 -- l'isolation tourne
Q.Caches = Q.Caches or {}                            -- [joueur] = true : caché par nous
Q.CachesEnt = Q.CachesEnt or {}                      -- [entité] = true : arme, traînée, animal caché par nous
local tCaches, tEnt = Q.Caches, Q.CachesEnt

-- Animaux : entités à part, avec leur propriétaire dans un champ
local ANIMAUX = { ["ashop_pet"] = "owner", ["defcon_pet"] = "Owner" }
-- SUNSET PERF 22/12/2026 : [animal] = champ du propriétaire. Rempli en entrant, complété par OnEntityCreated, relu en
-- entier toutes les 2 s, au lieu de parcourir toutes les entités 10 fois par seconde.
local tAnimaux, fAnimaux = {}, 0

local function LireAnimaux()
    fAnimaux = CurTime() + 2
    tAnimaux = {}
    for sClasse, sChamp in pairs(ANIMAUX) do
        for _, e in ipairs(ents.FindByClass(sClasse)) do tAnimaux[e] = sChamp end
    end
end

local function Etranger(p)
    return p ~= LocalPlayer() and p:GetNWInt(Q.NW, 0) ~= iMoi
end

local function CacherEnt(e)
    if e:GetNoDraw() then return end
    e:SetNoDraw(true)
    tEnt[e] = true
end

local function Cacher(p)
    if not p:GetNoDraw() then
        p:SetNoDraw(true)
        tCaches[p] = true
    end
    for _, e in ipairs(p:GetChildren()) do CacherEnt(e) end
end

local function MontrerTout()
    for p in pairs(tCaches) do
        -- un staff en noclip est rendu invisible par le serveur : on ne le dévoile pas
        -- (un joueur assis est aussi en « noclip » pour le moteur, dans un siège ou en voiture : lui, on le remontre)
        if IsValid(p) and (p:GetMoveType() ~= MOVETYPE_NOCLIP or p:InVehicle()) then p:SetNoDraw(false) end
        tCaches[p] = nil
    end
    for e in pairs(tEnt) do
        if IsValid(e) then e:SetNoDraw(false) end
        tEnt[e] = nil
    end
end

local function ProprioAnimal(e, sChamp)
    local p = e[sChamp]
    return isentity(p) and IsValid(p) and p:IsPlayer() and p or nil
end

local function Appliquer()
    local bRemontrer = false
    for _, p in ipairs(player.GetAll()) do
        if Etranger(p) then
            Cacher(p)
        elseif tCaches[p] then
            bRemontrer = true
        end
    end
    -- un joueur vient de rejoindre ma session : on remontre tout puis on recache les autres
    if bRemontrer then
        MontrerTout()
        for _, p in ipairs(player.GetAll()) do
            if Etranger(p) then Cacher(p) end
        end
    end
    if CurTime() >= fAnimaux then LireAnimaux() end
    for e, sChamp in pairs(tAnimaux) do
        local p = IsValid(e) and ProprioAnimal(e, sChamp)
        if p and Etranger(p) then CacherEnt(e) end
    end
end

------------------------------------------------------------------------ hooks posés seulement dans un QG
local tHooks = {
    -- filet entre deux passages : un joueur qui vient d'apparaître n'est pas encore en NoDraw
    PrePlayerDraw = function(p)
        if Etranger(p) then return true end
    end,
    PlayerFootstep = function(p)
        if Etranger(p) then return true end
    end,
    EntityEmitSound = function(t)
        local e = t.Entity
        if not IsValid(e) then return end
        if not e:IsPlayer() then
            e = e:GetOwner()
            if not IsValid(e) or not e:IsPlayer() then return end
        end
        if Etranger(e) then return false end
    end,
    OnEntityCreated = function(e)
        local sChamp = IsValid(e) and ANIMAUX[e:GetClass()]
        if sChamp then tAnimaux[e] = sChamp end
    end,
}

local function Changer(iSession, bIsoler)
    iMoi, bActif = iSession, bIsoler
    if not bIsoler then
        for sHook in pairs(tHooks) do hook.Remove(sHook, "SunsetQG") end
        MontrerTout()
        tAnimaux = {}
        Q.Etat = nil
    else
        MontrerTout()
        LireAnimaux()
        for sHook, fn in pairs(tHooks) do hook.Add(sHook, "SunsetQG", fn) end
    end
    hook.Run("SunsetQG.Change", iSession)
end

-- La caméra est dans un QG (le joueur, ou la vue libre du mode spectateur)
local function CameraDedans()
    if not Q.Lieux[1] then return false end
    local v = EyePos()
    for _, l in ipairs(Q.Lieux) do if Q.DansLieu(l, v) then return true end end
    return false
end

function Q.Suivre()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local i = ply:GetNWInt(Q.NWVue, -1)
    if i < 0 then i = Q.SessionDe(ply) end
    local b = i ~= 0 or CameraDedans()
    if i ~= iMoi or b ~= bActif then Changer(i, b) end
    if b then Appliquer() end
end
timer.Create("SunsetQG:Suivi", 0.2, 0, Q.Suivre)

------------------------------------------------------------------------ réception
net.Receive("SunsetQG:Lieux", function()
    local s = util.Decompress(net.ReadData(net.ReadUInt(16)))
    local t = s and util.JSONToTable(s)
    if not istable(t) then return end
    local tLieux = {}
    for i, v in ipairs(t) do
        local l = { id = v.id, nom = v.nom, places = v.places, rayon = v.rayon, hauteur = v.hauteur, yaw = v.y or 0, entrees = {}, villa = v.villa }
        if v.a then l.arrivee = Vector(v.a[1], v.a[2], v.a[3]) end
        for k, e in ipairs(v.e or {}) do
            l.entrees[k] = { pos = Vector(e.p[1], e.p[2], e.p[3]), yaw = e.y or 0 }
        end
        tLieux[i] = l
    end
    Q.Lieux = tLieux
    hook.Run("SunsetQG.Lieux")
end)

-- Action vers le serveur (fEcrire ajoute les paramètres)
function Q.Envoyer(iAction, fEcrire)
    net.Start("SunsetQG:Action")
        net.WriteUInt(iAction, 4)
        if fEcrire then fEcrire() end
    net.SendToServer()
end

hook.Add("InitPostEntity", "SunsetQG", function()
    timer.Simple(3, function() Q.Envoyer(Q.ACT_PRET) end)
end)
if IsValid(LocalPlayer()) then Q.Envoyer(Q.ACT_PRET) end     -- rechargement à chaud

concommand.Add("sunset_qg", function() Q.Envoyer(Q.ACT_MENU) end)
]=])

