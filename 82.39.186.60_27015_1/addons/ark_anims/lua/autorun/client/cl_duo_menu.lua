-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/client/cl_duo_menu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- ── PAGE « DUO » DU MENU DES ANIMATIONS (client) ─────────────────────────────
--
--  À gauche les animations par pack, à droite les deux vrais personnages (soi et la personne devant soi) qui jouent
--  celle qu'on survole, à leur taille et à la distance du jeu. En dessous : à qui. Un clic envoie la demande.
--
--  Ouverture : bouton « Duo » de la roue des animations, ou `ark_duo`.
--  ARK_UI se charge après ark_anims : il n'est lu qu'à l'ouverture.

local D = ARK_DUO
if not D then return end

local PAGE = {}
D.Page = PAGE

-- ── les deux personnages ──────────────────────────────────────────────────
local perso = { {}, {} }              -- { corps, tete, flex, de = joueur montré }

local function Oter(m)
    if IsValid(m.tete) then m.tete:Remove() end
    if IsValid(m.corps) then m.corps:Remove() end
    m.tete, m.corps, m.de, m.seq = nil, nil, nil, nil
end

local function Habiller(m, ply)
    if IsValid(m.corps) and m.de == ply and m.modele == ply:GetModel() then return end
    Oter(m)
    local data = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]
    local modele = (data and data.body and data.body ~= "") and data.body or ply:GetModel()
    local corps = ClientsideModel(modele, RENDERGROUP_OPAQUE)
    if not IsValid(corps) then return end
    corps:SetNoDraw(true)
    corps:SetModelScale(D.Taille(ply), 0)
    if data and data.bodySkin then corps:SetSkin(data.bodySkin) else corps:SetSkin(ply:GetSkin()) end
    m.corps, m.de, m.modele = corps, ply, ply:GetModel()
    if data and data.head and data.head ~= "" then
        local tete = ClientsideModel(data.head, RENDERGROUP_OPAQUE)
        if IsValid(tete) then tete:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
        if IsValid(tete) then
            tete:SetNoDraw(true)
            tete:SetParent(corps)
            tete:AddEffects(EF_BONEMERGE)
            if ARK_HabillerTete then
                ARK_HabillerTete(tete, corps, { subMats = data.subMats, skin = data.skin, flexes = data.flexes,
                    hairBG = data.hairBG, bodySkin = data.bodySkin, owner = ply })
            end
            -- noms des flex lus une fois : rien à allouer dans le dessin
            m.flex = {}
            for f = 0, tete:GetFlexNum() - 1 do m.flex[f] = tete:GetFlexName(f) end
            m.tete = tete
        end
    end
end

-- l'animation montrée, de son début à sa fin, puis un temps d'arrêt
local ORDRE = { "anim", "debut", "boucle", "fin" }
local function Duree(d)
    if d.anim then return d.anim.duree end
    return (d.debut and d.debut.duree or 0) + math.max(d.boucle.duree, 3) + (d.fin and d.fin.duree or 0)
end

--- Phase et cycle à l'instant x de la démonstration.
function PAGE.Instant(d, x)
    for i = 1, #ORDRE do
        local nom = ORDRE[i]
        local ph = d[nom]
        if ph then
            local tient = nom == "boucle" and math.max(ph.duree, 3) or ph.duree
            if x < tient then return nom, nom == "boucle" and (x / ph.duree) % 1 or x / (ph.tout or ph.duree) end
            x = x - tient
        end
    end
    return nil
end

local ang = Angle()
local pos = Vector()
local camPos, camAng = Vector(), Angle()
local PAUSE = 0.8

-- les mains se rejoignent dans l'aperçu comme en jeu, quelles que soient les deux tailles
local function Raccorder(d, a, b, sens, ph, cycle)
    if not D.Raccords then return end
    local s = PAGE.seance
    if not s or s.d ~= d or s.j[1] ~= a or s.j[2] ~= b then
        if s then D.Detacher(s) end
        s = { d = d, j = { a, b }, cap = sens, apercu = true }
        PAGE.seance = s
    end
    local q = d[ph]
    D.Raccords(s, ph, cycle * (q.tout or q.duree), q.duree)
end

local function Dessiner(d, t0, px, py, w, h, tour)
    local A, B = perso[1], perso[2]
    if not (IsValid(A.corps) and IsValid(B.corps)) then return end
    local ta, tb = A.corps:GetModelScale(), B.corps:GetModelScale()
    local dist = D.Distance(d, ta, tb) or d.dA * ta + d.dB * tb
    local lateral = (d.cote or 0) * (ta + tb) * 0.5
    local sens = D.SENS[d.sens] or D.SENS.face
    local total = Duree(d)
    local x = (CurTime() - t0) % (total + PAUSE)
    local ph, cycle = PAGE.Instant(d, math.min(x, total - 0.001))
    Raccorder(d, A.corps, B.corps, sens, ph, cycle)

    local r = math.rad(tour)
    local loin = 165 * math.max(ta, tb, 0.9)
    local vise = 40 * math.max(ta, tb)
    camPos:SetUnpacked(math.cos(r) * loin, math.sin(r) * loin, vise + 12)
    camAng:SetUnpacked(math.deg(math.atan2(12, loin)), tour + 180, 0)
    cam.Start3D(camPos, camAng, 36, px, py, w, h, 5, 2000)
        render.SuppressEngineLighting(true)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)
        render.SetModelLighting(BOX_TOP, 1, 1, 1)
        render.SetModelLighting(BOX_FRONT, 0.85, 0.85, 0.85)
        render.SetModelLighting(BOX_RIGHT, 0.6, 0.6, 0.6)
        render.SetModelLighting(BOX_LEFT, 0.6, 0.6, 0.6)
        render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
        render.SetModelLighting(BOX_BACK, 0.4, 0.4, 0.4)
        for i = 1, 2 do
            local m = perso[i]
            local corps = m.corps
            if i == 1 then pos:SetUnpacked(-dist * 0.5, lateral * 0.5, 0) else pos:SetUnpacked(dist * 0.5, -lateral * 0.5, 0) end
            ang:SetUnpacked(0, sens[i], 0)
            corps:SetPos(pos)
            corps:SetAngles(ang)
            local seq = D.Seq(corps, d[ph][i == 1 and "a" or "b"])
            if seq then
                if m.seq ~= seq then
                    m.seq = seq
                    corps:ResetSequence(seq)
                    corps:SetPlaybackRate(0)
                end
                corps:SetCycle(math.min(cycle, 0.985))
            end
            corps:InvalidateBoneCache()
            corps:SetupBones()
            if ARK_ApplyOutfitShape and IsValid(m.de) then ARK_ApplyOutfitShape(corps, m.de) end
            corps:DrawModel()
            local tete = m.tete
            if IsValid(tete) then
                local fx = tete.ARK_Flexes
                if fx then
                    for f = 0, #m.flex do
                        local nom = m.flex[f]
                        if nom then tete:SetFlexWeight(f, fx[nom] or 0) end
                    end
                end
                tete:DrawModel()
                if ARK_DessinerCheveux then ARK_DessinerCheveux(tete) end
            end
        end
        render.SuppressEngineLighting(false)
    cam.End3D()
end

-- ── page ──────────────────────────────────────────────────────────────────
--- Y a-t-il au moins un duo à proposer sur ce modèle ?
function PAGE.Disponible()
    local lp = LocalPlayer()
    for i = 1, #D.Liste do
        if D.Proposable(lp, i) then return true end
    end
    return false
end

function PAGE.Ouvrir()
    local UI = ARK_UI
    if not UI or not UI.Frame then return end
    if IsValid(PAGE.f) then PAGE.f:Remove() end
    if not PAGE.Disponible() then
        if ARK_SendNotification then ARK_SendNotification("Duo", D.RAISONS.indispo[1], "error", 3) end
        return
    end

    local lp = LocalPlayer()
    local montre, t0 = nil, CurTime()
    local cible, prenom, nom, vu = nil, "", "", 0
    local tour, glisse, glisseX = 270, false, 0

    local f = UI.Frame({ title = "DUO", w = 1120, h = 700, accent = UI.GOLD })
    PAGE.f = f
    -- une page rouverte remplace l'ancienne, dont la suppression arrive après : seule la page en cours nettoie
    f.OnRemove = function()
        if PAGE.f ~= f then return end
        if PAGE.seance then D.Detacher(PAGE.seance) end
        PAGE.seance = nil
        Oter(perso[1])
        Oter(perso[2])
        PAGE.f = nil
    end

    -- la personne devant soi peut changer pendant que la page est ouverte
    local function Viser()
        vu = CurTime() + 0.25
        local p = D.CibleDevant(lp)
        if p ~= cible or not IsValid(perso[2].corps) then
            cible = p
            if p then prenom, nom = D.Nom(p) end
            Habiller(perso[1], lp)
            Habiller(perso[2], p or lp)
        end
    end

    local droite = vgui.Create("EditablePanel", f.Body)
    droite:Dock(RIGHT)
    droite:SetWide(UI.S(640))
    droite:DockMargin(UI.S(UI.SP.lg), 0, 0, 0)

    local bas = vgui.Create("DPanel", droite)
    bas:Dock(BOTTOM)
    bas:SetTall(UI.S(46))
    bas:DockMargin(0, UI.S(UI.SP.md), 0, 0)
    bas.Paint = function(_, _, h)
        if not cible then
            draw.SimpleText("Personne devant toi", UI.F("Body"), 0, h * 0.5, UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return
        end
        local w = draw.SimpleText(prenom, "ArkDuo_Prenom", 0, h * 0.5, UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(nom, "ArkDuo_NomB", w, h * 0.5, UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local scene = vgui.Create("DPanel", droite)
    scene:Dock(FILL)
    scene:SetCursor("sizewe")
    scene.Paint = function(s, w, h)
        UI.Draw(UI.S(UI.R.lg), 0, 0, w, h, UI.SURFACE_2)
        if CurTime() > vu then Viser() end
        if glisse then
            local mx = gui.MouseX()
            tour = (tour - (mx - glisseX) * 0.5) % 360
            glisseX = mx
        end
        if not montre then return end
        local x, y = s:LocalToScreen(0, 0)
        Dessiner(D.Issue(D.Liste[montre], 1), t0, x, y, w, h, tour)
    end
    scene.OnMousePressed = function(_, mc) if mc == MOUSE_LEFT then glisse, glisseX = true, gui.MouseX() end end
    scene.OnMouseReleased = function() glisse = false end
    scene.OnCursorExited = function() glisse = false end

    -- refuser toutes les demandes
    local reglage = vgui.Create("DPanel", f.Body)
    reglage:Dock(BOTTOM)
    reglage:SetTall(UI.S(46))
    reglage:DockMargin(0, UI.S(UI.SP.md), 0, 0)
    reglage.Paint = function(_, _, h)
        draw.SimpleText("Refuser les demandes", UI.F("Small"), UI.S(58 + UI.SP.md), h * 0.5, UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    reglage.Accent = UI.GOLD
    local inter = UI.Toggle(reglage, D.Refuse(), D.RefuserTout)
    inter:SetPos(0, math.floor((UI.S(46) - inter:GetTall()) * 0.5))

    local liste = UI.Scroll(f.Body)
    liste:Dock(FILL)

    local function Ligne(i, d)
        local permis = D.Permis(lp, i)
        local r = UI.Row(liste, { h = 46, clickable = true })
        r.PaintInner = function(_, w, h)
            if montre == i then UI.AccentBar(0, 0, h, UI.GOLD) end
            draw.SimpleText(d.nom, UI.F("Body"), UI.S(UI.SP.lg), h * 0.5, permis and UI.TEXT or UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if not permis then
                draw.SimpleText("VIP", UI.F("Tiny"), w - UI.S(UI.SP.md), h * 0.5, UI.GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        r.OnCursorEntered = function()
            if montre ~= i then montre, t0 = i, CurTime() end
        end
        r.DoClick = function()
            if not permis then surface.PlaySound("common/wpn_denyselect.wav") return end
            surface.PlaySound("ui/buttonclickrelease.wav")
            Viser()
            if D.Demander(i, cible) then f:Close() end
        end
        montre = montre or i
    end

    for _, pack in ipairs(D.Packs) do
        local titre = false
        for i, d in ipairs(D.Liste) do
            if d.pack == pack.cle and D.Proposable(lp, i) then
                if not titre then
                    titre = true
                    local t = vgui.Create("DPanel", liste)
                    t:Dock(TOP)
                    t:SetTall(UI.S(34))
                    t.Paint = function(_, _, h)
                        draw.SimpleText(pack.nom, UI.F("Small"), UI.S(2), h * 0.5, UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end
                end
                Ligne(i, d)
            end
        end
    end
    Viser()
end

concommand.Add("ark_duo", function() PAGE.Ouvrir() end)

