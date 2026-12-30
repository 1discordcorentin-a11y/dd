-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/client/cl_styles_menu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- ── PAGE « STYLES » DU MENU DES ANIMATIONS (client) ──────────────────────────
--
--  Un onglet par emploi (posture, marche, course, sprint, accroupi), la liste de
--  ses styles, et le mannequin du joueur qui joue en direct le style survolé ou
--  choisi. Le choix est un brouillon tant qu'on n'a pas cliqué « Enregistrer » :
--  le serveur revalide tout (sv_styles_anim.lua) et le pose sur le personnage.
--
--  Ouverture : bouton « Styles » de la roue des animations, ou `ark_styles`.
--  ARK_UI se charge après ark_anims : il n'est lu qu'à l'ouverture.

local S = ARK_STYLES
if not S then return end

local PAGE = {}
S.Page = PAGE

-- vitesses montrées par l'aperçu (u/s) : celles du jeu (touche marcher, déplacement normal, sprint, accroupi)
local APERCU_VITESSE = { marche = 100, course = 250, sprint = 400, accroupi = 75 }

-- ── styles absents DU JEU du joueur (report bug #2, 22/12/2026) ──────────────────────────────────────────────────────
-- « indisponible » lisait le modèle CHEZ LE JOUEUR. Un joueur voyait tout indisponible sauf « Calme » (idle_all_02, une
-- séquence du jeu de base), aperçu vide compris. Ce n'était pas sa tenue : les 903 modèles de tenue des articles incluent
-- m_anm.mdl ou f_anm.mdl. C'étaient ses fichiers. Les extensions wOS d'Arkaïa arrivent par m_anm.mdl (f_anm, z_anm)
-- -> player/wiltos/anim_base.mdl -> anim_extension_*.mdl (article 6). Un addon auquel le joueur est abonné passe devant :
--   - wOS DynaBase : son m_anm.mdl monte anim_dynamic_pointer, pas anim_base : il ne reste que le jeu de base ;
--   - le contenu d'autres serveurs : anim_base.mdl et anim_extension_*.mdl aux mêmes noms, avec d'autres séquences.
-- Le serveur a les bons fichiers : il revalide le choix sur SON modèle (sv_styles_anim.lua) et les autres joueurs voient
-- le style. Le menu laisse donc choisir un style absent du seul jeu du joueur, et dit pourquoi il ne le voit pas.
-- Reste bloqué : un style présent sur le corps du personnage mais pas sur son apparence du moment (le serveur le refuse).
local GLACE = Color(143, 208, 255)      -- cyan glacé de la charte : informer
-- wOS Animation Base et les articles 6 et 11 d'Arkaïa livrent ces fichiers à bon droit
local LEGITIMES = { ["757604550"] = true, ["3747781498"] = true, ["3788443911"] = true }
-- les extensions qui portent les séquences des styles (sh_styles_catalogue.lua, relevé du 22/12/2026)
local EXT_STYLES = { "riddick", "cyber", "cancer", "mod11", "ssa", "mod18", "dbz" }
local diag      -- { cause, action } : une fois par partie, au premier style absent montré (changer d'addons = relancer)

local function DansAddon(titre, chemin)
    local ok, oui = pcall(file.Exists, chemin, titre)
    return ok and oui
end
local function ExtensionsDansAddon(titre)
    local ok, trouves = pcall(file.Find, "models/player/wiltos/anim_*.mdl", titre)
    return ok and istable(trouves) and trouves[1] ~= nil
end

local function Diagnostic()
    if diag then return diag end
    diag = { cause = "Un addon abonné remplace les animations", action = "Ex. wOS DynaBase : désactive-le, relance le jeu" }
    for _, x in ipairs(EXT_STYLES) do
        if not file.Exists("models/player/wiltos/anim_extension_" .. x .. ".mdl", "GAME") then
            diag.cause, diag.action = "Contenu Arkaïa n°6 (animations) incomplet", "Relance le jeu pour finir le téléchargement"
            return diag
        end
    end
    local noms = {}
    local ok, addons = pcall(engine.GetAddons)
    if ok and istable(addons) then
        for _, a in ipairs(addons) do
            local titre = a.mounted and a.title
            if isstring(titre) and titre ~= "" and not LEGITIMES[tostring(a.wsid)]
                and (DansAddon(titre, "models/m_anm.mdl") or DansAddon(titre, "models/f_anm.mdl") or ExtensionsDansAddon(titre)) then
                noms[#noms + 1] = titre
            end
        end
    end
    if noms[1] then
        local nom = utf8.len(noms[1]) and utf8.len(noms[1]) > 34 and (string.sub(noms[1], 1, utf8.offset(noms[1], 33) - 1) .. "…") or noms[1]
        diag.cause = "Remplacé par : " .. nom .. (noms[2] and (" (+" .. (#noms - 1) .. ")") or "")
        diag.action = noms[2] and "Désactive ces addons puis relance le jeu" or "Désactive cet addon puis relance le jeu"
    end
    return diag
end

-- ── mannequin ─────────────────────────────────────────────────────────────
local corps, tete
local flexNoms = {}     -- index -> nom des flex de la tête, lu une fois (pas d'allocation dans le Paint)
local curSeq = -1       -- séquence posée sur le mannequin en cours (un nouveau mannequin repart de zéro)
local function Nettoyer()
    if IsValid(corps) then corps:Remove() end
    if IsValid(tete) then tete:Remove() end
    corps, tete = nil, nil
    curSeq = -1
end

local function Mannequin()
    if IsValid(corps) then return true end
    Nettoyer()
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    local data = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]
    local modele = (data and data.body and data.body ~= "") and data.body or ply:GetModel()
    corps = ClientsideModel(modele, RENDERGROUP_OPAQUE)
    if not IsValid(corps) then return false end
    corps:SetNoDraw(true)
    corps:SetPos(vector_origin)
    corps:SetAngles(angle_zero)
    local mt = data and data.head or ""
    if mt ~= "" then
        tete = ClientsideModel(mt, RENDERGROUP_OPAQUE)
        if IsValid(tete) then tete:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
        if IsValid(tete) then
            tete:SetNoDraw(true)
            tete:SetParent(corps)
            tete:AddEffects(EF_BONEMERGE)
            if ARK_HabillerTete then
                ARK_HabillerTete(tete, corps, { subMats = data.subMats, skin = data.skin, flexes = data.flexes,
                    hairBG = data.hairBG, bodySkin = data.bodySkin, owner = ply })
            end
            flexNoms = {}
            for fi = 0, tete:GetFlexNum() - 1 do flexNoms[fi] = tete:GetFlexName(fi) end
        end
    elseif data and data.bodySkin then
        corps:SetSkin(data.bodySkin)
    end
    return true
end

-- ce que joue le mannequin : une ou deux poses ({ seq, mx, cad }) ; l'accroupi alterne arrêt et avance (2,2 s chacun)
local poses = { {}, {} }
local nPoses, t0Poses = 1, 0
local function Jouer(emploi, st)
    st = st or S.DEFAUT[emploi]
    t0Poses = CurTime()
    local p1, p2 = poses[1], poses[2]
    if emploi == "attente" then
        p1.seq, p1.mx, p1.cad = st.seq, 0, 1
        nPoses = 1
        return
    end
    local v = APERCU_VITESSE[emploi] or 200
    local mv = st.seq or (st.dirs and st.dirs.f)
    local mx = (st.seq and not S.AvantSeul(st)) and 1 or 0
    local vsol = mv and S.Vsol(mv, "f")
    local cad = vsol and math.Clamp(v / vsol, S.CADENCE_MIN or 0.4, S.CADENCE_MAX or 2.4) or (st.cadence or 1)
    if emploi == "accroupi" then
        p1.seq, p1.mx, p1.cad = st.attente, 0, 1
        p2.seq, p2.mx, p2.cad = mv, mx, cad
        nPoses = 2
    else
        p1.seq, p1.mx, p1.cad = mv, mx, cad
        nPoses = 1
    end
end

local camPos, camAng, angCorps = Vector(), Angle(), Angle()
local function Dessiner(px, py, w, h, yaw)
    if not IsValid(corps) then return nil end
    local p = poses[1]
    if nPoses == 2 and (CurTime() - t0Poses) % 4.4 > 2.2 then p = poses[2] end
    local id = p.seq and corps:LookupSequence(p.seq) or -1
    if id < 0 then return false end
    if id ~= curSeq then
        curSeq = id
        corps:ResetSequence(id)
        corps:SetCycle(0)
    end
    corps:SetPlaybackRate(p.cad)
    corps:SetPoseParameter("move_x", p.mx)
    corps:SetPoseParameter("move_y", 0)
    corps:FrameAdvance(FrameTime())
    -- 12/12/2026 : l'apercu ne joue que la partie qui boucle (cl_styles_boucle.lua), comme sur le joueur
    if ARK_STYLES and ARK_STYLES.TenirBoucle then ARK_STYLES.TenirBoucle(corps, id, true) end
    angCorps:SetUnpacked(0, yaw, 0)
    corps:SetAngles(angCorps)

    local r = math.rad(30)
    camPos:SetUnpacked(math.cos(r) * 150, math.sin(r) * 150, 52)
    camAng:SetUnpacked(6, 210, 0)
    cam.Start3D(camPos, camAng, 34, px, py, w, h, 5, 2000)
        render.SuppressEngineLighting(true)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)
        render.SetModelLighting(BOX_TOP, 1, 1, 1)
        render.SetModelLighting(BOX_FRONT, 0.85, 0.85, 0.85)
        render.SetModelLighting(BOX_RIGHT, 0.5, 0.5, 0.5)
        render.SetModelLighting(BOX_LEFT, 0.5, 0.5, 0.5)
        render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
        render.SetModelLighting(BOX_BACK, 0.25, 0.25, 0.25)
        if ARK_ApplyOutfitShape then ARK_ApplyOutfitShape(corps, LocalPlayer()) end
        corps:DrawModel()
        if IsValid(tete) then
            local fx = tete.ARK_Flexes
            if fx then
                for fi = 0, #flexNoms do
                    local nom = flexNoms[fi]
                    if nom then tete:SetFlexWeight(fi, fx[nom] or 0) end
                end
            end
            tete:DrawModel()
            if ARK_DessinerCheveux then ARK_DessinerCheveux(tete) end
        end
        render.SuppressEngineLighting(false)
    cam.End3D()
    return true
end

-- ── page ──────────────────────────────────────────────────────────────────
-- le choix en vigueur : la réponse du serveur le pose tout de suite (S.Poser), la variable réseau suit
local function TexteCourant()
    local lp = LocalPlayer()
    return lp._arkStylesTxt or lp:GetNWString(S.NW, "")
end
local function Courant()
    return S.Decoder(TexteCourant())
end

function PAGE.Ouvrir(emploiDepart)
    local UI = ARK_UI
    if not UI or not UI.Frame then
        chat.AddText(Color(232, 168, 72), "[Styles] ", color_white, "Interface pas encore chargée, réessaie dans un instant.")
        return
    end
    if IsValid(PAGE.f) then PAGE.f:Remove() end
    if not Mannequin() then return end

    local brouillon = Courant()
    local emploiI = 1
    for i, e in ipairs(S.EMPLOIS) do if e.cle == emploiDepart then emploiI = i end end
    local survol = nil          -- style survolé (aperçu), sinon celui du brouillon
    local statut, statutT = "", 0
    local titre, modifie = "", false
    local etatApercu = "ok"     -- état du style montré par l'aperçu (Etat ci-dessous)
    local yaw, glisse, glisseX = 0, false, 0

    -- « ok » : sur le modèle du joueur. « jeu » : absent des fichiers de SON jeu, le serveur l'accepte (voir Diagnostic).
    -- « apparence » : sur le corps du personnage mais pas sur son apparence du moment (transformation…) : refusé.
    local function Etat(st)
        if not st then return "ok" end
        local ply = LocalPlayer()
        if S.PresentSur(ply, st) then return "ok" end
        if IsValid(corps) and string.lower(corps:GetModel() or "") ~= string.lower(ply:GetModel() or "")
            and S.PresentSur(corps, st) then
            return "apparence"
        end
        Diagnostic()
        return "jeu"
    end

    local f = UI.Frame({ title = "STYLES", sub = "Tes animations de base, pour ce personnage. Les autres joueurs les voient.",
        w = 1180, h = 720, accent = UI.GOLD })
    PAGE.f = f
    -- la suppression d'un panneau est différée : quand la page est rouverte, l'ANCIENNE part après que la nouvelle a
    -- pris le mannequin. Seule la page en cours nettoie (vu au banc : mannequin disparu à la réouverture).
    f.OnRemove = function()
        if PAGE.f ~= f then return end
        Nettoyer()
        PAGE.f, PAGE.Reponse = nil, nil
    end

    local noms = {}
    for i, e in ipairs(S.EMPLOIS) do noms[i] = e.nom end

    local liste, Remplir

    local function EmploiCle() return S.EMPLOIS[emploiI].cle end
    local function StyleChoisi(cle) return S.Style(cle, brouillon[cle]) end

    -- texte du mannequin et état du bouton, recalculés quand le choix ou le survol change (rien dans le Paint)
    local function MajEtat()
        local cle = EmploiCle()
        local st = survol or StyleChoisi(cle)
        if st and st.nom then
            titre = st.nom
        elseif cle == "sprint" and StyleChoisi("course") then
            titre = "Comme la course : " .. StyleChoisi("course").nom
        else
            titre = "Par défaut"
        end
        -- sprint sans style : l'aperçu joue celui de la course
        if cle == "sprint" and not st then st = StyleChoisi("course") end
        etatApercu = Etat(st)
        modifie = S.Encoder(brouillon) ~= TexteCourant()
    end
    local function MajApercu()
        local cle = EmploiCle()
        local st = survol or StyleChoisi(cle)
        -- sprint sans style : il prend celui de la course
        if cle == "sprint" and not st then st = StyleChoisi("course") end
        Jouer(cle, st)
        MajEtat()
    end

    local onglets = UI.Tabs(f.Body, noms, function(i)
        emploiI = i
        survol = nil
        Remplir()
        MajApercu()
    end)
    onglets.Index = emploiI

    local corpsPage = vgui.Create("EditablePanel", f.Body)
    corpsPage:Dock(FILL)

    -- colonne droite : mannequin + aide + boutons
    local droite = vgui.Create("EditablePanel", corpsPage)
    droite:Dock(RIGHT)
    droite:SetWide(UI.S(470))
    droite:DockMargin(UI.S(UI.SP.md), 0, 0, 0)

    local barre = vgui.Create("EditablePanel", droite)
    barre:Dock(BOTTOM)
    barre:SetTall(UI.S(44))
    barre:DockMargin(0, UI.S(UI.SP.sm), 0, 0)

    local bEnr = UI.Button(barre, "ENREGISTRER", { style = "primary", onClick = function()
        net.Start("ARK_Styles_Choisir")
            net.WriteString(S.Encoder(brouillon))
        net.SendToServer()
        statut, statutT = "Envoi…", CurTime()
    end })
    bEnr:Dock(RIGHT)
    bEnr:SetWide(UI.S(190))

    local bDefaut = UI.Button(barre, "PAR DÉFAUT", { onClick = function()
        brouillon[EmploiCle()] = nil
        survol = nil
        MajApercu()
    end })
    bDefaut:Dock(LEFT)
    bDefaut:SetWide(UI.S(140))

    local bTout = UI.Button(barre, "TOUT", { onClick = function()
        brouillon = {}
        survol = nil
        MajApercu()
    end })
    bTout:Dock(LEFT)
    bTout:DockMargin(UI.S(UI.SP.sm), 0, 0, 0)
    bTout:SetWide(UI.S(90))

    local apercu = vgui.Create("DPanel", droite)
    apercu:Dock(FILL)
    apercu:SetCursor("sizewe")
    apercu.Paint = function(s, w, h)
        UI.Draw(UI.S(UI.R.lg), 0, 0, w, h, UI.SURFACE_2)
        UI.Out(UI.S(UI.R.lg), 0, 0, w, h, UI.BORDER, 1)
        if glisse then
            local mx = gui.MouseX()
            yaw = yaw + (mx - glisseX) * 0.6
            glisseX = mx
        end
        local x, y = s:LocalToScreen(0, 0)
        local ok = Dessiner(x, y, w, h - UI.S(64), yaw)
        draw.SimpleText(titre, UI.F("H2"), w * 0.5, h - UI.S(44), UI.TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if ok == false and etatApercu == "jeu" and diag then
            -- absent du jeu du joueur : la cause et quoi faire, à la place du mannequin vide
            local cy = (h - UI.S(64)) * 0.5
            draw.SimpleText("ABSENT DE TON JEU", UI.F("Body"), w * 0.5, cy - UI.S(26), UI.TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(diag.cause, UI.F("Small"), w * 0.5, cy, GLACE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(diag.action, UI.F("Small"), w * 0.5, cy + UI.S(22), UI.MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Tu peux l'enregistrer : les autres joueurs le voient", UI.F("Small"),
                w * 0.5, h - UI.S(18), UI.MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            local txt, coul = S.EMPLOIS[emploiI].aide, UI.MUTED
            if etatApercu == "apparence" then
                txt, coul = "Pas avec ton apparence actuelle", UI.DANGER
            elseif ok == false then
                txt, coul = "Indisponible sur ton modèle", UI.DANGER
            end
            draw.SimpleText(txt, UI.F("Small"), w * 0.5, h - UI.S(18), coul, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        if statut ~= "" and CurTime() - statutT < 6 then
            draw.SimpleText(statut, UI.F("Small"), UI.S(UI.SP.md), UI.S(UI.SP.md), UI.GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        bEnr:SetEnabled2(modifie)
    end
    apercu.OnMousePressed = function(_, mc) if mc == MOUSE_LEFT then glisse, glisseX = true, gui.MouseX() end end
    apercu.OnMouseReleased = function() glisse = false end
    apercu.OnCursorExited = function() glisse = false end

    -- colonne gauche : la liste
    liste = UI.Scroll(corpsPage)
    liste:Dock(FILL)

    local TXT_DEFAUT = "Par défaut (animation du jeu)"
    local TXT_DEFAUT_SPRINT = "Par défaut (comme la course)"
    local function Ligne(st, cle)
        local r = UI.Row(liste, { h = 50, clickable = true })
        local etat = Etat(st)
        local dispo = etat ~= "apparence"
        local nom = st and st.nom or (cle == "sprint" and TXT_DEFAUT_SPRINT or TXT_DEFAUT)
        r.PaintInner = function(_, w, h)
            local choisi = (st and brouillon[cle] == st.id) or (not st and brouillon[cle] == nil)
            if choisi then UI.AccentBar(0, 0, h, UI.GOLD) end
            draw.SimpleText(nom, UI.F("Body"), UI.S(UI.SP.lg), h * 0.5, dispo and UI.TEXT or UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local x = w - UI.S(UI.SP.lg)
            if choisi then
                draw.SimpleText("✓", UI.F("H2"), x, h * 0.5, UI.SUCCESS, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                x = x - UI.S(34)
            end
            if not dispo then
                draw.SimpleText("indisponible", UI.F("Tiny"), x, h * 0.5, UI.DANGER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            elseif etat == "jeu" then
                draw.SimpleText("absent de ton jeu", UI.F("Tiny"), x, h * 0.5, GLACE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            elseif st and st.genre == "F" then
                draw.SimpleText("féminin", UI.F("Tiny"), x, h * 0.5, UI.VIOLET, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            elseif st and S.AvantSeul(st) then
                draw.SimpleText("vers l'avant", UI.F("Tiny"), x, h * 0.5, UI.MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        r.OnCursorEntered = function()
            survol = st or S.DEFAUT[cle]
            Jouer(cle, survol)
            MajEtat()
        end
        r.OnCursorExited = function()
            survol = nil
            MajApercu()
        end
        r.DoClick = function()
            if not dispo then surface.PlaySound("common/wpn_denyselect.wav") return end
            brouillon[cle] = st and st.id or nil
            surface.PlaySound("ui/buttonclickrelease.wav")
            MajEtat()
        end
    end

    Remplir = function()
        liste:Clear()
        local cle = EmploiCle()
        Ligne(nil, cle)
        for _, st in ipairs(S.STYLES[cle] or {}) do Ligne(st, cle) end
    end

    PAGE.Reponse = function(ok, msg)
        statut, statutT = msg, CurTime()
        if ok then brouillon = Courant() end
        MajEtat()
    end

    Remplir()
    MajApercu()
end

net.Receive("ARK_Styles_Reponse", function()
    local ok, msg, txt = net.ReadBool(), net.ReadString(), net.ReadString()
    -- le cache local suit tout de suite (sans attendre le relevé de 0,5 s)
    S.Poser(LocalPlayer(), txt)
    if PAGE.Reponse and IsValid(PAGE.f) then PAGE.Reponse(ok, msg) end
    if msg ~= "" then notification.AddLegacy(msg, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 3) end
end)

concommand.Add("ark_styles", function(_, _, args) PAGE.Ouvrir(args and args[1]) end)

