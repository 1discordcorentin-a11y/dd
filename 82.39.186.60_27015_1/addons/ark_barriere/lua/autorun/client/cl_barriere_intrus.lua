-- oink.industries
-- lua source: addons/ark_barriere/lua/autorun/client/cl_barriere_intrus.lua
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

-- Reperage visuel des intrus signales par la barriere du village.
--
-- Deux couches complementaires :
--   * une FLECHE a l'ecran par intrus, qui indique sa direction et sa distance
--     meme a travers la carte (c'est elle qui guide, comme la perception du
--     mode ermite) ;
--   * un HALO sur l'intrus lui-meme quand il est assez proche pour que le
--     moteur l'ait replique au client.
--
-- Pourquoi les deux : le halo ne peut exister que si l'ENTITE existe cote
-- client, ce qui n'est vrai que dans la bulle de visibilite du joueur. Un intrus
-- a l'autre bout du village n'y est pas — c'est justement celui qu'on cherche.
-- Le serveur envoie donc aussi sa POSITION, dont la fleche se contente.
--
-- Le serveur n'envoie cette liste QU'AUX defenseurs (village proprietaire, grade
-- suffisant) : un client qui n'y a pas droit ne recoit rien du tout, il n'y a
-- donc aucune information a extraire d'ici.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

-- Meme teinte que l'alerte : rouge d'intrusion, lisible de loin.
local HALO_COLOR = Color(255, 60, 60)
local ARROW_COL  = Color(255, 70, 70)
local ARROW_EDGE = Color(40, 0, 0, 220)
local TEXT_COL   = Color(255, 225, 225)
local SHADOW_COL = Color(0, 0, 0, 200)

-- Au-dela, le halo n'apporte plus rien et coute cher a dessiner.
local MAX_DIST    = 12000
local MAX_DIST_SQ = MAX_DIST * MAX_DIST

-- Les FLECHES ont leur propre plafond, bien plus large que celui du halo.
--
-- Elles servent precisement a trouver l'intrus qu'on ne voit pas : leur
-- appliquer la limite du halo revenait a les eteindre dans le seul cas qui
-- compte. Le rectangle de la barriere de Konoha fait environ 32 000 unites de
-- diagonale (X -13682 -> 11293, Y -2000 -> 18182) ; un defenseur au sud et un
-- intrus au nord depassent 12 000 sans peine.
local ARROW_MAX_DIST    = 40000
local ARROW_MAX_DIST_SQ = ARROW_MAX_DIST * ARROW_MAX_DIST

-- Duree de vie d'une liste recue.
--
-- Le serveur rediffuse a chaque balayage tant qu'il y a des intrus (1 Hz). S'il
-- se tait, c'est que la zone s'est videe, que la barriere a ete desarmee, ou
-- qu'on n'est plus destinataire (retrogradation, changement de village, perso
-- d'animation, mode staff). Dans les trois derniers cas il ne peut PAS nous
-- envoyer de liste vide : on ne fait plus partie de ses cibles. Sans cette
-- expiration, les fleches resteraient a l'ecran jusqu'a la deconnexion.
local LIST_TTL = 4

-- Plafond de fleches dessinees simultanement. Une escouade entiere qui franchit
-- la barriere ne doit pas transformer l'ecran en couronne illisible ni faire
-- payer un HUDPaint proportionnel au nombre d'assaillants.
local MAX_ARROWS = 8

-- [i] = { ent = Entity|nil, pos = Vector, name = string }
local intruders = {}
local lastRecv  = 0

-- Liste encore valable ? Une liste vide n'expire pas : il n'y a rien a effacer.
local function ListAlive()
    if #intruders == 0 then return false end
    if CurTime() - lastRecv > LIST_TTL then
        intruders = {}
        return false
    end
    return true
end

net.Receive("ARK_Barriere_Intrus", function()
    local count = net.ReadUInt(8)
    local list  = {}

    for _ = 1, count do
        local e = net.ReadEntity()

        -- Trois floats, pas net.ReadVector : cote serveur la position est
        -- ecrite en clair pour ne pas etre bornee a +/-16384 (la carte deborde
        -- de cette limite en Y).
        --
        -- Lus dans TROIS variables et non en arguments de Vector() : Lua ne
        -- garantit pas l'ordre d'evaluation des arguments d'un appel, et sur un
        -- flux qui avance a chaque lecture cela suffirait a intervertir X et Z.
        local px = net.ReadFloat()
        local py = net.ReadFloat()
        local pz = net.ReadFloat()
        local pos = Vector(px, py, pz)

        local name = net.ReadString()

        -- L'entite peut etre invalide (hors bulle de visibilite) : ce n'est pas
        -- une erreur, la position suffit a la fleche.
        list[#list + 1] = { ent = IsValid(e) and e or nil, pos = pos, name = name }
    end

    intruders = list
    lastRecv  = CurTime()
end)

-- Police du titre : Reggae One (licence libre OFL), livree par l'article Workshop 10.
-- Sous Linux une police se demande par son fichier, ailleurs par son nom.
local POLICE = system.IsLinux() and "arkaia_reggae_one.ttf" or "Arkaia Reggae"

local function CreateFonts()
    local s = math.min(ScrW() / 1920, ScrH() / 1080)
    surface.CreateFont("ArkBarriere_Nom", {
        font = POLICE, size = math.floor(19 * s), weight = 700, antialias = true,
    })
    surface.CreateFont("ArkBarriere_Dist", {
        font = POLICE, size = math.floor(16 * s), weight = 500, antialias = true,
    })
end
CreateFonts()
hook.Add("OnScreenSizeChanged", "ARK_Barriere_Fonts", CreateFonts)

-- ─── Halos (uniquement ce que le client possede vraiment) ──────────────────

local function LiveEntities()
    local lp = LocalPlayer()
    if not IsValid(lp) then return nil end
    if not ListAlive() then return nil end

    local origin = lp:GetPos()
    local out

    for i = 1, #intruders do
        local e = intruders[i].ent
        if IsValid(e) and e ~= lp and e:Alive() and not e:GetNoDraw() then
            if origin:DistToSqr(e:GetPos()) <= MAX_DIST_SQ then
                out = out or {}
                out[#out + 1] = e
            end
        end
    end

    return out
end

hook.Add("PreDrawHalos", "ARK_Barriere_IntrusHalos", function()
    local targets = LiveEntities()
    if not targets then return end

    -- Les deux derniers arguments : additif, et surtout IGNORE Z — c'est lui qui
    -- rend le halo visible A TRAVERS LES MURS.
    -- ARK.HaloAdd quand il existe : il herite des plafonds distance/nombre du
    -- projet (cl_halo_optim), donc une vague d'intrus ne fait pas chuter les FPS.
    if ARK and ARK.HaloAdd then
        ARK.HaloAdd(targets, HALO_COLOR, 2, 2, 1, true, true)
    else
        halo.Add(targets, HALO_COLOR, 2, 2, 1, true, true)
    end
end)

-- ─── Fleches ───────────────────────────────────────────────────────────────

local poly = { {}, {}, {} }

local function DrawArrow(x, y, ang, size, col)
    local c, s = math.cos(ang), math.sin(ang)
    local bc, bs = math.cos(ang + math.rad(140)), math.sin(ang + math.rad(140))
    local dc, ds = math.cos(ang - math.rad(140)), math.sin(ang - math.rad(140))

    -- Table reutilisee : une fleche par intrus et par frame, inutile d'allouer
    -- trois tables a chaque fois.
    poly[1].x, poly[1].y = x + c * size,         y + s * size
    poly[2].x, poly[2].y = x + bc * size * 0.72, y + bs * size * 0.72
    poly[3].x, poly[3].y = x + dc * size * 0.72, y + ds * size * 0.72

    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(poly)
end

local function Label(text, font, x, y)
    draw.SimpleText(text, font, x + 1, y + 1, SHADOW_COL, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(text, font, x,     y,     TEXT_COL,   TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "ARK_Barriere_IntrusFleches", function()
    if not ListAlive() then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local eyePos = EyePos()
    local eyeAng = EyeAngles()

    -- Base de la camera, calculee UNE fois pour toutes les fleches de la frame.
    local camFwd, camRight, camUp = eyeAng:Forward(), eyeAng:Right(), eyeAng:Up()

    local sw, sh = ScrW(), ScrH()
    local cx, cy = sw * 0.5, sh * 0.5
    local radius = math.min(sw, sh) * 0.42
    local scale  = math.min(sw / 1920, sh / 1080)
    local size   = 20 * scale

    local drawn = 0

    for i = 1, #intruders do
        if drawn >= MAX_ARROWS then break end

        local data = intruders[i]
        local pos  = data.pos
        if not pos then continue end

        local distSq = eyePos:DistToSqr(pos)
        if distSq > ARROW_MAX_DIST_SQ then continue end

        drawn = drawn + 1

        -- Cap de la cible, projete sur la base de la CAMERA.
        --
        -- On ne passe deliberement pas par ToScreen pour l'orientation : derriere
        -- la camera la projection se retourne, et la fleche pointerait a
        -- l'oppose exact de l'intrus — le pire resultat possible pour un repere
        -- cense guider.
        --
        -- Produits scalaires sur Forward/Right/Up plutot que WorldToLocal : le
        -- repere local de Source a son Y vers la GAUCHE, une convention facile a
        -- inverser par erreur. Ici il n'y a rien a se rappeler, camRight EST la
        -- droite de l'ecran.
        local d      = pos - eyePos
        local front  = d:Dot(camFwd)
        local scrX   = d:Dot(camRight)
        local scrY   = -d:Dot(camUp)      -- l'axe Y de l'ecran descend

        local ang = math.atan2(scrY, scrX)

        local dist = math.floor(math.sqrt(distSq) / 16)

        -- Devant et dans le cadre : on pose le repere SUR la cible.
        local onScreen = false
        if front > 0 then
            local scr = pos:ToScreen()
            if scr.visible
                and scr.x > 0 and scr.x < sw
                and scr.y > 0 and scr.y < sh then
                onScreen = true

                -- Chevron pose SOUS la cible et pointant vers elle.
                DrawArrow(scr.x, scr.y + 26 * scale, -math.pi / 2, size * 0.72, ARROW_EDGE)
                DrawArrow(scr.x, scr.y + 24 * scale, -math.pi / 2, size * 0.6,  ARROW_COL)

                Label(data.name or "Intrus", "ArkBarriere_Nom", scr.x, scr.y - 6 * scale)
                Label(dist .. " m", "ArkBarriere_Dist", scr.x, scr.y + 12 * scale)
            end
        end

        if not onScreen then
            local x = cx + math.cos(ang) * radius
            local y = cy + math.sin(ang) * radius

            -- Liseré sombre dessous : la fleche reste lisible sur un ciel clair.
            DrawArrow(x, y, ang, size * 1.18, ARROW_EDGE)
            DrawArrow(x, y, ang, size, ARROW_COL)

            -- Etiquettes repoussees vers le centre, sinon elles sortent du cadre
            -- quand la fleche est collee au bord.
            local lx = cx + math.cos(ang) * (radius - 30 * scale)
            local ly = cy + math.sin(ang) * (radius - 30 * scale)

            Label(data.name or "Intrus", "ArkBarriere_Nom", lx, ly - 9 * scale)
            Label(dist .. " m", "ArkBarriere_Dist", lx, ly + 9 * scale)
        end
    end
end)

-- Changement de personnage / de village : on repart d'une liste vide plutot que
-- de garder des reperes herites d'un role qu'on n'a plus.
hook.Add("ShutDown", "ARK_Barriere_IntrusReset", function()
    intruders = {}
    lastRecv  = 0
end)

