-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/cl_mission_terrain.lua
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

if SERVER then return end

-- ============================================================================
--  MISSIONS DE TERRAIN, COTE JOUEUR : la balise et le repere
--
--  Dans le monde : une colonne de lumiere sur la cible de l'etape (ou un cercle
--  au sol quand il faut chercher). A l'ecran : un losange avec le lieu et la
--  distance, une fleche au bord quand la cible est hors champ, une barre pendant
--  la remise.
--
--  AUCUN HOOK PERMANENT : les deux hooks n'existent que pendant une mission de
--  terrain, poses et retires par Rafraichir() a chaque progression recue. Tout ce
--  qui ne bouge pas (positions, textes, points du cercle) est calcule la, une
--  fois ; par image il ne reste que des lectures et des couleurs recyclees.
-- ============================================================================

ARK_MISSIONS = ARK_MISSIONS or {}
ARK_MISSIONS.Client = ARK_MISSIONS.Client or {}
local TC = ARK_MISSIONS.Client.Terrain or {}
ARK_MISSIONS.Client.Terrain = TC

local MAT_GLOW = Material("sprites/light_glow02_add")   -- HL2 de base : toujours monte
local MAT_BEAM = Material("sprites/physbeam")
local HAUT_COLONNE = 900
local POINTS_CERCLE = 28
local POUCE_EN_M = 0.0254

local OR = Color(232, 168, 72)
local scColonne = Color(OR.r, OR.g, OR.b, 160)
local scHalo    = Color(OR.r, OR.g, OR.b, 255)
local scCercle  = Color(OR.r, OR.g, OR.b, 140)
local scTexte   = Color(240, 236, 228, 255)
local scTexte2  = Color(200, 192, 180, 230)
local scOr      = Color(OR.r, OR.g, OR.b, 255)
local scFond    = Color(12, 12, 16, 170)

-- ── Etat calcule a chaque progression (jamais par image) ────────────────────
local actif = false
local cible, cibleHalo, cibleHaut   -- Vector
local zoneCentre, zoneR, cercle      -- recherche en cours
local libelle, sousLibelle = "", ""
local remiseDepuis, remiseDuree
local etapeVue, missionVue
local dernierM, texteDist = -1, ""
-- le bot a retrouver (le chat) : suivi a l'ecran par son index d'entite
local creatureIdx, texteRecherche = nil, "Cherchez autour de vous"
local conseilPres, conseilPeur = "", ""
local patience, textePatience = nil, ""
local scPatience = Color(OR.r, OR.g, OR.b, 255)
local ROUGE_P, VERT_P = Color(226, 84, 84), Color(118, 196, 110)
local dernierMC, texteDistC = -1, ""

-- LE LIEU EST SUR UN AUTRE NIVEAU DE LA CARTE (sh_mission_secteurs.lua) : la
-- balise montre d'abord le passage a prendre, puis le vrai lieu une fois de
-- l'autre cote. Recalcule deux fois par seconde, jamais par image.
local cibleReelle, libelleReel, sousLibelleReel
local passageVu          -- passage actuellement montre (nil : on va droit au lieu)
local ROUTE = "ARK_Mission_Terrain_Route"

local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

local function Vec(t) return istable(t) and Vector(t[1] or 0, t[2] or 0, t[3] or 0) or nil end

--- Points du cercle de recherche, posés sur le sol (une trace par point, une fois).
local function CalculerCercle(centre, r)
    local pts = {}
    for i = 0, POINTS_CERCLE do
        local a = (i / POINTS_CERCLE) * math.pi * 2
        local p = centre + Vector(math.cos(a) * r, math.sin(a) * r, 0)
        local tr = util.TraceLine({ start = p + Vector(0, 0, 400), endpos = p - Vector(0, 0, 1200), mask = MASK_SOLID_BRUSHONLY })
        pts[#pts + 1] = (tr.Hit and tr.HitPos or p) + Vector(0, 0, 6)
    end
    return pts
end

local function DansZone()
    local ply = LocalPlayer()
    return zoneCentre ~= nil and IsValid(ply) and ply:GetPos():DistToSqr(zoneCentre) <= zoneR * zoneR
end

-- ── Dessin dans le monde ────────────────────────────────────────────────────
local function DansLeMonde(depth, sky)
    if depth or sky or not actif then return end
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    -- ni reflets ni refraction d'eau : la balise n'y apporte rien et y coute
    local rt = render.GetRenderTarget()
    if rt and string.find(string.lower(rt:GetName() or ""), "water", 1, true) then return end

    local t = RealTime()
    local pouls = 0.8 + 0.2 * math.sin(t * 3.2)

    if cercle and not passageVu then
        render.SetMaterial(MAT_BEAM)
        scCercle.a = 90 + 70 * pouls
        render.StartBeam(#cercle)
        for i = 1, #cercle do
            render.AddBeam(cercle[i], 10, i / #cercle * 8, scCercle)
        end
        render.EndBeam()
    end

    -- dans la zone de recherche, pas de colonne au centre : c'est au joueur de
    -- chercher, le cercle lui dit seulement qu'il est au bon endroit. Le chat
    -- suivi, lui, se voit : pas de colonne non plus.
    local suivi = creatureIdx and IsValid(Entity(creatureIdx))
    if cible and not suivi and not (cercle and DansZone()) then
        render.SetMaterial(MAT_BEAM)
        scColonne.a = 110 + 60 * pouls
        render.DrawBeam(cible, cibleHaut, 22, 0, 6, scColonne)
        render.SetMaterial(MAT_GLOW)
        local taille = 70 * pouls
        render.DrawSprite(cibleHalo, taille, taille, scHalo)
    end
end

-- ── Repere a l'ecran ────────────────────────────────────────────────────────
local fleche = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local function DessinerFleche(cx, cy, ang, taille)
    -- triangle pointe vers `ang` (radians, 0 = haut), sommets en sens horaire
    local s, c = math.sin(ang), math.cos(ang)
    local function Pt(i, px, py)
        fleche[i].x = cx + px * c - py * s
        fleche[i].y = cy + px * s + py * c
    end
    Pt(1, 0, -taille)
    Pt(2, taille * 0.7, taille * 0.6)
    Pt(3, -taille * 0.7, taille * 0.6)
    draw.NoTexture()
    surface.SetDrawColor(scOr)
    surface.DrawPoly(fleche)
end

local H_EFFRAYE = 3

--- Le chat suivi a l'ecran : losange au-dessus de lui, son nom, la distance,
--- et tout pres ce qu'il faut faire. Rend faux si ce client ne le connait
--- pas encore (trop loin) : la balise habituelle prend le relais.
local function SuivreCreature(ply, sw, sh)
    local ent = Entity(creatureIdx)
    if not IsValid(ent) then return false end
    local pos = ent:GetPos()
    local d = ply:GetPos():Distance(pos)
    local m = math.floor(d * POUCE_EN_M)
    if m ~= dernierMC then
        dernierMC = m
        texteDistC = m .. " m"
    end
    pos.z = pos.z + 30
    local ecran = pos:ToScreen()
    if ecran.visible then
        local x, y = ecran.x, ecran.y
        local r = S(8)
        draw.NoTexture()
        surface.SetDrawColor(scOr)
        fleche[1].x, fleche[1].y = x, y - r
        fleche[2].x, fleche[2].y = x + r, y
        fleche[3].x, fleche[3].y = x, y + r
        surface.DrawPoly(fleche)
        fleche[1].x, fleche[1].y = x, y + r
        fleche[2].x, fleche[2].y = x - r, y
        fleche[3].x, fleche[3].y = x, y - r
        surface.DrawPoly(fleche)
        draw.SimpleTextOutlined(libelle, "ArkUI_BodyB", x, y - S(14), scTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, scFond)
        draw.SimpleTextOutlined(texteDistC, "ArkUI_Small", x, y + S(12), scOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, scFond)
    end
    -- ce qu'il faut faire, sous le viseur
    local conseil
    if ent:GetHumeur() == H_EFFRAYE then
        conseil = conseilPeur
    elseif d <= 170 then
        conseil = conseilPres
    end
    if conseil then
        draw.SimpleTextOutlined(conseil, "ArkUI_BodyB", sw * 0.5, sh * 0.5 + S(60), scOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, scFond)
    end
    return true
end

local function AEcran()
    if not actif or not cible then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local sw, sh = ScrW(), ScrH()
    draw.SimpleTextOutlined(sousLibelle, "ArkUI_Small", sw * 0.5, S(92), scTexte2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, scFond)

    -- patience du chat porte
    if patience then
        local bw, bh = S(200), S(7)
        local bx, by = sw * 0.5 - bw * 0.5, sh * 0.5 + S(84)
        surface.SetDrawColor(scFond)
        surface.DrawRect(bx - 2, by - 2, bw + 4, bh + 4)
        local t = math.Clamp(patience, 0, 1)
        scPatience.r = ROUGE_P.r + (VERT_P.r - ROUGE_P.r) * t
        scPatience.g = ROUGE_P.g + (VERT_P.g - ROUGE_P.g) * t
        scPatience.b = ROUGE_P.b + (VERT_P.b - ROUGE_P.b) * t
        surface.SetDrawColor(scPatience)
        surface.DrawRect(bx, by, bw * t, bh)
        draw.SimpleTextOutlined(textePatience, "ArkUI_Small", sw * 0.5, by - S(6), scTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, scFond)
    end

    -- le chat, s'il est connu de ce client
    if creatureIdx and SuivreCreature(ply, sw, sh) then return end

    -- dans la zone de recherche : rien ne pointe, il faut chercher
    if cercle and DansZone() then
        draw.SimpleTextOutlined(texteRecherche, "ArkUI_BodyB", sw * 0.5, S(116), scOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, scFond)
        return
    end

    local m = math.floor(ply:GetPos():Distance(cible) * POUCE_EN_M)
    if m ~= dernierM then
        dernierM = m
        texteDist = m .. " m"
    end

    local ecran = cibleHalo:ToScreen()
    local marge = S(60)
    local dedans = ecran.visible and ecran.x > marge and ecran.x < sw - marge and ecran.y > marge and ecran.y < sh - marge

    if dedans then
        local x, y = ecran.x, ecran.y
        local r = S(9)
        draw.NoTexture()
        surface.SetDrawColor(scOr)
        fleche[1].x, fleche[1].y = x, y - r
        fleche[2].x, fleche[2].y = x + r, y
        fleche[3].x, fleche[3].y = x, y + r
        surface.DrawPoly(fleche)
        fleche[1].x, fleche[1].y = x, y + r
        fleche[2].x, fleche[2].y = x - r, y
        fleche[3].x, fleche[3].y = x, y - r
        surface.DrawPoly(fleche)
        draw.SimpleTextOutlined(libelle, "ArkUI_BodyB", x, y - S(16), scTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, scFond)
        draw.SimpleTextOutlined(texteDist, "ArkUI_Small", x, y + S(14), scOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, scFond)
    else
        -- hors champ : fleche sur un cercle autour du centre de l'ecran
        local ep = EyePos()
        local lacet = math.deg(math.atan2(cible.y - ep.y, cible.x - ep.x))
        local rel = math.rad(math.AngleDifference(EyeAngles().y, lacet))
        local rayon = math.min(sw, sh) * 0.34
        local cx, cy = sw * 0.5 + math.sin(rel) * rayon, sh * 0.5 - math.cos(rel) * rayon
        DessinerFleche(cx, cy, rel, S(13))
        draw.SimpleTextOutlined(texteDist, "ArkUI_Small", cx, cy + S(18), scOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, scFond)
    end

    -- remise : barre sous le viseur
    if remiseDepuis then
        local k = math.Clamp((CurTime() - remiseDepuis) / (remiseDuree or 1.5), 0, 1)
        local bw, bh = S(220), S(8)
        local bx, by = sw * 0.5 - bw * 0.5, sh * 0.5 + S(48)
        surface.SetDrawColor(scFond)
        surface.DrawRect(bx - 2, by - 2, bw + 4, bh + 4)
        surface.SetDrawColor(scOr)
        surface.DrawRect(bx, by, bw * k, bh)
        draw.SimpleTextOutlined("Remise…", "ArkUI_Small", sw * 0.5, by - S(6), scTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, scFond)
    end
end

-- ── Allumage / extinction ───────────────────────────────────────────────────
--- Pose la balise sur `pos` (sol du lieu ou centre du passage).
local function Viser(pos)
    cible = pos
    cibleHalo = pos + Vector(0, 0, 24)
    cibleHaut = pos + Vector(0, 0, HAUT_COLONNE)
    dernierM = -1
end

--- Le joueur et le lieu sont-ils au meme niveau de la carte ? Sinon la balise
--- vise le passage a prendre et le dit (« Frontière : pays neutre »), et le
--- bandeau rappelle ou se trouve le lieu.
local function Router()
    if not cibleReelle then return end
    local SEC = ARK_MISSIONS.Secteurs
    local ply = LocalPlayer()
    local p, versId
    if SEC and SEC.Prochain and IsValid(ply) then p, versId = SEC.Prochain(ply:GetPos(), cibleReelle) end
    if p == passageVu then return end
    passageVu = p
    if p then
        libelle = SEC.Libelle(p) or "Passage"
        sousLibelle = sousLibelleReel .. "  ·  le lieu est " .. (SEC.Ou(versId) or "de l'autre côté")
        Viser(p.entree)
    else
        libelle, sousLibelle = libelleReel, sousLibelleReel
        Viser(cibleReelle)
    end
end

local function Allumer()
    if actif then return end
    actif = true
    hook.Add("PostDrawTranslucentRenderables", "ARK_Mission_Terrain_Balise", DansLeMonde)
    hook.Add("HUDPaint", "ARK_Mission_Terrain_Repere", AEcran)
    timer.Create(ROUTE, 0.5, 0, Router)
end

local function Eteindre()
    actif = false
    cible, cibleHalo, cibleHaut, zoneCentre, zoneR, cercle = nil, nil, nil, nil, nil, nil
    cibleReelle, passageVu = nil, nil
    remiseDepuis = nil
    hook.Remove("PostDrawTranslucentRenderables", "ARK_Mission_Terrain_Balise")
    hook.Remove("HUDPaint", "ARK_Mission_Terrain_Repere")
    timer.Remove(ROUTE)
end
TC.Eteindre = Eteindre

--- Relit la mission active et la progression recues ; appelee a chaque message
--- de mission (cl_mission_net.lua). Pose ou retire les hooks.
function TC.Rafraichir()
    local C = ARK_MISSIONS.Client
    local mid = C.ActiveMission
    local cfg = mid and ARK_MISSIONS.GetMissionConfig(mid)
    local p = C.ActiveProgress or {}
    if not (cfg and cfg.mission_kind == "terrain" and istable(cfg.etapes)) or p.terrain_fini then
        etapeVue, missionVue = nil, nil
        Eteindre()
        return
    end
    local n = p.etape or 1
    local e = cfg.etapes[n]
    if not e then Eteindre() return end

    -- nouvelle etape : on l'annonce (bandeau du suivi de mission)
    if missionVue == mid and etapeVue and n > etapeVue and C.ShowProgressNotification then
        C.ShowProgressNotification(e.texte or "Étape suivante", "", OR)
    end
    missionVue, etapeVue = mid, n

    local objets = ARK_MISSIONS.OBJETS or {}
    local nomObjet
    for i = n, 1, -1 do
        local x = cfg.etapes[i]
        if x and x.objet then nomObjet = objets[x.objet] and objets[x.objet].nom break end
    end
    nomObjet = nomObjet or "l'objet"

    cible, zoneCentre, zoneR, cercle = nil, nil, nil, nil
    creatureIdx, patience = nil, nil
    local recit = istable(p.recit) and p.recit or nil
    local nomChat = recit and isstring(recit.nom) and recit.nom or "le chat"
    texteRecherche = "Cherchez autour de vous"
    local suivre = (e.type == "creature" and p.revele) or (e.type == "porter" and p.echappe)
    if suivre and tonumber(p.creature) then
        -- le chat se suit a l'ecran ; la zone (ou l'endroit de sa fuite) reste
        -- en repli tant que ce client ne le voit pas
        creatureIdx = tonumber(p.creature)
        libelle = e.type == "porter" and ("Rattraper " .. nomChat) or nomChat
        conseilPres = e.type == "porter" and "Accroupi, doucement · Utiliser pour le reprendre" or "Accroupi, doucement · Utiliser pour l'apprivoiser"
        conseilPeur = nomChat .. " a peur : laissez-le se calmer"
        cible = (e.type == "porter" and Vec(p.echappe_pos)) or Vec(p.zone)
    elseif e.type == "porter" and not p.porte and p.objet_pos then
        cible = Vec(p.objet_pos)
        libelle = "Reprendre : " .. nomObjet
    elseif p.zone and not p.revele then
        zoneCentre = Vec(p.zone)
        zoneR = tonumber(p.zone[4]) or 800
        cercle = CalculerCercle(zoneCentre, zoneR)
        cible = zoneCentre
        libelle = "Zone de recherche"
        if e.type == "creature" then
            libelle = "On l'a vu ici"
            texteRecherche = "Écoutez : " .. nomChat .. " miaule de temps en temps"
        end
    elseif p.cible then
        cible = Vec(p.cible)
        libelle = (e.type == "ramasser") and nomObjet or (p.cible_nom or "Destination")
    end
    sousLibelle = string.format("%s  ·  étape %d/%d", e.texte or "", n, #cfg.etapes)
    remiseDepuis = (e.type == "porter" and p.porte) and tonumber(p.remise_depuis) or nil
    remiseDuree = e.maintien or 1.5
    if e.type == "porter" and p.porte and tonumber(p.patience) then
        patience = tonumber(p.patience)
        textePatience = "Patience de " .. nomChat
    end

    if not cible then Eteindre() return end
    -- le vrai lieu ; Router() decide s'il faut d'abord montrer un passage
    cibleReelle, libelleReel, sousLibelleReel = cible, libelle, sousLibelle
    passageVu = false   -- force le premier calcul (nil = « droit au lieu »)
    Router()
    Allumer()
end

hook.Add("OnScreenSizeChanged", "ARK_Mission_Terrain_Ecran", function()
    dernierM = -1
end)

print("[ARK MISSIONS] Balise des missions de terrain chargée")

