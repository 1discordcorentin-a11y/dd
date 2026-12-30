-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/cl_mission_reperes.lua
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
--  REPERES DE MISSION, COTE STAFF : le panneau (/reperes) et l'affichage des
--  reperes dans le monde.
--
--  LE PANNEAU SE LIT PAR MISSION. Celui qui pose les reperes (un moderateur
--  qui ne connait pas les missions) choisit une mission : il voit ce que le
--  joueur y fait, puis ses etapes dans l'ordre — DEPART, ETAPE, ARRIVEE —,
--  chacune avec ce qu'il faut poser et, par village, combien il y en a deja
--  sur combien conseilles (vert : assez, orange : trop peu, rouge : aucun).
--  Cliquer une etape la prend pour « Poser ici » et montre ses reperes. Le
--  dernier choix, « Tous les reperes », garde la liste complete et ses filtres.
--
--  Panneau a droite de l'ecran, clavier laisse au jeu : on marche jusqu'a
--  l'endroit voulu, on pose. Cliquer un repere de la liste le charge dans le
--  formulaire (modifier, replacer ici, y aller, supprimer).
--
--  Affichage dans le monde : cercles au sol pour les zones, colonnes pour les
--  points, nom et role au-dessus (« Le chat perdu · depart »). Les deux hooks
--  n'existent que tant qu'il est allume ; ce qui est a portee se recalcule 4
--  fois par seconde, les cercles une fois par repere. Rien n'est alloue par
--  image.
--
--  ARK_UI est nil quand ce fichier est lu (ark_ui se charge apres) : il est
--  pris a l'ouverture.
-- ============================================================================

ARK_MISSIONS = ARK_MISSIONS or {}
local REP = ARK_MISSIONS.Reperes
if not REP or not REP.USAGES then return end

local IsValid, floor, max, clamp = IsValid, math.floor, math.max, math.Clamp
local SimpleText = draw.SimpleText
local TA_L, TA_C, TA_R, TA_T = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP

local UI
local K = ScrH() / 1080
local function S(v) return max(1, floor(v * K)) end

local F_H1, F_H2, F_BODYB, F_SMALL, F_TINY = "ArkUI_H1", "ArkUI_H2", "ArkUI_BodyB", "ArkUI_Small", "ArkUI_Tiny"
local POUCE_EN_M = 0.0254
local PORTEE_VUE, PORTEE_NOM = 4000, 2500
local MAX_VUS, MAX_NOMS = 60, 25
local POINTS_CERCLE = 24
local TOUS = "tous"

local VERT, ORANGE, ROUGE = Color(118, 196, 110), Color(236, 176, 70), Color(226, 84, 84)

local RC = REP._client or { liste = {}, affiche = false }
REP._client = RC

-- couleurs de brouillon : un anneau, aucune allocation au dessin
local ANNEAU, ia = {}, 0
for i = 1, 16 do ANNEAU[i] = Color(0, 0, 0, 255) end
local function CA(col, a)
    ia = ia % 16 + 1
    local c = ANNEAU[ia]
    c.r, c.g, c.b, c.a = col.r, col.g, col.b, a or col.a or 255
    return c
end

local function Action(a, ecrire)
    net.Start(REP.NET_ACTION)
    net.WriteUInt(a, REP.BITS_ACTION)
    if ecrire then ecrire() end
    net.SendToServer()
end

-- ── Reception ───────────────────────────────────────────────────────────────
local Ouvrir

local function Recevoir(t)
    local liste, compte = {}, {}
    for _, e in ipairs(istable(t.reperes) and t.reperes or {}) do
        local def = REP.USAGES[tonumber(e.u) or 0]
        local village = REP.VILLAGES[tonumber(e.v) or 0]
        if def and village and e.x and e.y and e.z then
            local pos = Vector(tonumber(e.x) or 0, tonumber(e.y) or 0, tonumber(e.z) or 0)
            local rayon = tonumber(e.r) or 0
            local suffixe = (def.zone and rayon > 0) and (" · " .. floor(rayon) .. " u") or ""
            local role = REP.RoleDe(def.cle)
            liste[#liste + 1] = {
                id = tonumber(e.i) or 0, nom = tostring(e.n or "?"), def = def, village = village,
                pos = pos, cap = tonumber(e.c) or 0, rayon = rayon,
                haut = pos + Vector(0, 0, 110), etiquette = pos + Vector(0, 0, 128),
                -- la liste « tous » dit l'usage ; la liste d'une etape, le village
                sous = def.nom .. " · " .. (REP.VILLAGE_COURT[village] or village) .. suffixe,
                sousEtape = (REP.VILLAGE_COURT[village] or village) .. suffixe,
                -- au-dessus du repere, dans le monde : la mission et le role
                sousMonde = (role or def.nom) .. " · " .. (REP.VILLAGE_COURT[village] or village),
            }
            local c = compte[def.cle] or {}
            compte[def.cle] = c
            c[village] = (c[village] or 0) + 1
        end
    end
    RC.liste, RC.compte = liste, compte
    RC.carte = tostring(t.carte or game.GetMap())
    RC.lecture = t.lecture == true
    RC.vus, RC.noms = {}, {}
    if RC.edition then
        local encore = false
        for _, e in ipairs(liste) do if e.id == RC.edition then encore = true break end end
        if not encore then RC.edition = nil end
    end
    if t.ouvrir then
        Ouvrir()
    elseif IsValid(RC.pnl) then
        RC.pnl:Rafraichir()
    end
end

if ARK_BIGNET and ARK_BIGNET.Receive then
    ARK_BIGNET.Receive(REP.NET_LISTE, Recevoir, "reperes")
end

-- ── Affichage dans le monde ─────────────────────────────────────────────────
local MAT_BEAM = Material("sprites/physbeam")
local MAT_GLOW = Material("sprites/light_glow02_add")
local ANG_NOM = Angle(0, 0, 90)
local scTrait, scHalo, scNom, scSous = Color(0, 0, 0), Color(0, 0, 0), Color(255, 255, 255), Color(0, 0, 0)

--- Points du cercle d'une zone, poses au sol : une trace par point, une fois.
local function Cercle(e)
    if e._cercle then return e._cercle end
    local pts = {}
    for i = 0, POINTS_CERCLE do
        local a = (i / POINTS_CERCLE) * math.pi * 2
        local p = e.pos + Vector(math.cos(a) * e.rayon, math.sin(a) * e.rayon, 0)
        local tr = util.TraceLine({ start = p + Vector(0, 0, 300), endpos = p - Vector(0, 0, 900), mask = MASK_SOLID_BRUSHONLY })
        pts[#pts + 1] = (tr.Hit and tr.HitPos or p) + Vector(0, 0, 6)
    end
    e._cercle = pts
    return pts
end

--- Ce qui est a portee, les plus proches d'abord : 4 fois par seconde.
local function MajVisibles()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local p = ply:GetPos()
    local vus, noms = {}, {}
    local d2max, n2max = PORTEE_VUE * PORTEE_VUE, PORTEE_NOM * PORTEE_NOM
    for _, e in ipairs(RC.liste) do
        local d2 = p:DistToSqr(e.pos)
        if d2 <= d2max then
            e._d2 = d2
            vus[#vus + 1] = e
        end
    end
    table.sort(vus, function(a, b) return a._d2 < b._d2 end)
    for i = #vus, MAX_VUS + 1, -1 do vus[i] = nil end
    for _, e in ipairs(vus) do
        if e._d2 <= n2max and #noms < MAX_NOMS then noms[#noms + 1] = e end
        if e.def.zone and e.rayon > 0 then Cercle(e) end
    end
    RC.vus, RC.noms = vus, noms
end

local function DansLeMonde(depth, sky)
    if depth or sky then return end
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    local vus = RC.vus
    if not vus or #vus == 0 then return end
    local pouls = 0.85 + 0.15 * math.sin(RealTime() * 3)

    render.SetMaterial(MAT_BEAM)
    for i = 1, #vus do
        local e = vus[i]
        local col = e.def.couleur
        scTrait.r, scTrait.g, scTrait.b, scTrait.a = col.r, col.g, col.b, 150 * pouls
        local c = e._cercle
        if c then
            render.StartBeam(#c)
            for j = 1, #c do render.AddBeam(c[j], 8, j / #c * 6, scTrait) end
            render.EndBeam()
        end
        render.DrawBeam(e.pos, e.haut, 10, 0, 3, scTrait)
    end

    render.SetMaterial(MAT_GLOW)
    for i = 1, #vus do
        local e = vus[i]
        local col = e.def.couleur
        scHalo.r, scHalo.g, scHalo.b, scHalo.a = col.r, col.g, col.b, 255
        render.DrawSprite(e.haut, 36 * pouls, 36 * pouls, scHalo)
    end

    -- les noms, tournes vers la camera
    local noms = RC.noms
    if not noms or #noms == 0 then return end
    ANG_NOM.y = EyeAngles().y - 90
    local ech = 0.22 / K
    for i = 1, #noms do
        local e = noms[i]
        local col = e.def.couleur
        scSous.r, scSous.g, scSous.b, scSous.a = col.r, col.g, col.b, 255
        cam.Start3D2D(e.etiquette, ANG_NOM, ech)
            SimpleText(e.nom, F_H1, 0, 0, scNom, TA_C, TEXT_ALIGN_BOTTOM)
            SimpleText(e.sousMonde, F_SMALL, 0, S(4), scSous, TA_C, TA_T)
        cam.End3D2D()
    end
end

local function Afficher(etat)
    RC.affiche = etat == true
    if RC.affiche then
        MajVisibles()
        timer.Create("ARK_Mission_Reperes_Vue", 0.25, 0, MajVisibles)
        hook.Add("PostDrawTranslucentRenderables", "ARK_Mission_Reperes_Monde", DansLeMonde)
    else
        timer.Remove("ARK_Mission_Reperes_Vue")
        hook.Remove("PostDrawTranslucentRenderables", "ARK_Mission_Reperes_Monde")
        RC.vus, RC.noms = {}, {}
        -- panneau ferme et affichage eteint : plus besoin des mises a jour
        if not IsValid(RC.pnl) then Action(REP.A.FERMER) end
    end
end

-- ── Le guide : l'etape choisie, les compteurs ───────────────────────────────
local function Mission() return RC.mission ~= TOUS and REP.MISSION[RC.mission] or nil end
local function Etape()
    local mi = Mission()
    return mi and mi.etapes[RC.etape or 0] or nil
end

--- Les morceaux « Konoha 2/3 · Kiri 0/3 · Neutre 1/2 » d'une etape, en
--- couleur (vert : assez, orange : trop peu, rouge : aucun), leurs largeurs
--- mesurees ici (jamais dans le Paint).
local function Compteurs(et)
    if et.auto then return { { txt = "Automatique : rien à poser", col = UI.MUTED } } end
    local c = RC.compte and RC.compte[et.usage] or {}
    local out = {}
    local function Morceau(nom, n, but)
        local col
        if but then col = (n >= but and VERT) or (n > 0 and ORANGE) or ROUGE else col = UI.MUTED end
        local txt = nom .. " " .. n .. (but and ("/" .. but) or "")
        if #out > 0 then out[#out + 1] = { txt = "  ·  ", col = UI.DIM } end
        out[#out + 1] = { txt = txt, col = col }
    end
    if et.village then
        for _, v in ipairs(REP.VILLAGES_JOUABLES) do Morceau(v, c[v] or 0, et.village) end
    end
    if et.neutre or (c.Neutre or 0) > 0 then Morceau("Neutre", c.Neutre or 0, et.neutre) end
    if not et.village and not et.neutre and #out == 0 then Morceau("Posés", 0, nil) end
    surface.SetFont(F_SMALL)
    for _, m in ipairs(out) do m.w = surface.GetTextSize(m.txt) end
    return out
end

-- ── Le panneau ──────────────────────────────────────────────────────────────
local function Choix(parent, liste, avecTous, surChoix)
    local cb = vgui.Create("DComboBox", parent)
    cb:SetTall(S(34))
    cb:SetFont(F_SMALL)
    cb:SetSortItems(false)
    if avecTous then cb:AddChoice(avecTous, false) end
    for _, v in ipairs(liste) do cb:AddChoice(v[1], v[2]) end
    cb.OnSelect = function(_, _, _, data) surChoix(data) end
    return cb
end

local function ChoixUsages()
    local t = {}
    for _, u in ipairs(REP.USAGES) do t[#t + 1] = { u.nom, u.cle } end
    return t
end

--- Le formulaire dit QUI peut etre envoye au repere (« Tous les villages »,
--- « Konoha seulement »…) ; le filtre de la liste, simplement le village.
local function ChoixVillages(pourFiltre)
    local t = {}
    for _, v in ipairs(REP.VILLAGES) do
        local txt = pourFiltre and (v == "Neutre" and "Neutre (tous)" or v) or (REP.VILLAGE_LIBELLE[v] or v)
        t[#t + 1] = { txt, v }
    end
    return t
end

local function ChoixMissions()
    local t = {}
    for _, mi in ipairs(REP.MISSIONS) do
        t[#t + 1] = { mi.nom .. (mi.pret and "" or "  (à venir)"), mi.cle }
    end
    t[#t + 1] = { "Tous les repères (liste complète)", TOUS }
    return t
end

--- Choisit l'option dont la donnee vaut `data` (DComboBox ne range une donnee
--- que si elle est vraie : on parcourt donc les choix, pas les donnees).
local function Selectionner(cb, data)
    if data == nil or not istable(cb.Choices) then return end
    for i = 1, #cb.Choices do
        if istable(cb.Data) and cb.Data[i] == data then cb:ChooseOptionID(i) return end
    end
end

Ouvrir = function()
    UI = ARK_UI
    if not UI or not UI.Button then return end
    if IsValid(RC.pnl) then RC.pnl:Rafraichir() return end
    K = ScrH() / 1080

    local m = vgui.Create("EditablePanel")
    local w = S(460)
    m:SetSize(w, ScrH() - S(120))
    m:SetPos(ScrW() - w - S(18), S(60))
    m:MakePopup()
    m:SetKeyboardInputEnabled(false)
    m.Ne = SysTime()
    RC.pnl = m
    RC.form = RC.form or { usage = "chat_zone", village = "Konoha", rayon = 600, nom = "" }
    RC.mission = RC.mission or "chat_perdu"
    local F = RC.form

    UI.PrendreEchap(m, function(p) p:Remove() end)
    m.OnRemove = function(self)
        if RC.pnl == self then RC.pnl = nil end
        if not RC.affiche then Action(REP.A.FERMER) end
    end

    m.Paint = function(self, pw, ph)
        local k = UI.EaseOut(clamp((SysTime() - self.Ne) / 0.22, 0, 1))
        UI.Shadow(S(16), 0, 0, pw, ph, CA(UI.SHADOW, 220 * k), S(30), S(40))
        UI.Draw(S(16), 0, 0, pw, ph, CA(UI.SURFACE, 250 * k))
        UI.Out(S(16), 0, 0, pw, ph, CA(UI.BORDER, 255 * k), 1)
        UI.Draw(S(6), S(18), S(18), S(3), S(40), CA(UI.GOLD, 255 * k))
        SimpleText("REPÈRES DE MISSION", F_H1, S(32), S(16), CA(UI.TEXT, 255 * k), TA_L, TA_T)
        SimpleText(self.SousTitre or "", F_TINY, S(33), S(48), CA(RC.lecture and UI.DANGER or UI.MUTED, 255 * k), TA_L, TA_T)
    end

    -- entete : titre peint, bouton fermer
    local haut = vgui.Create("DPanel", m)
    haut:Dock(TOP)
    haut:SetTall(S(70))
    haut.Paint = nil
    local fermer = UI.Button(haut, "✕", { style = "ghost", h = 34, onClick = function() m:Remove() end })
    fermer:Dock(RIGHT)
    fermer:SetWide(S(34))
    fermer:DockMargin(0, S(16), S(16), S(20))

    -- affichage dans le monde
    local ligneAff = vgui.Create("DPanel", m)
    ligneAff:Dock(TOP)
    ligneAff:SetTall(S(34))
    ligneAff:DockMargin(S(18), 0, S(18), S(6))
    ligneAff.Paint = function(_, _, h)
        SimpleText("Afficher les repères dans le monde", F_SMALL, 0, h * 0.5, UI.TEXT, TA_L, TA_C)
    end
    local tog = UI.Toggle(ligneAff, RC.affiche, function(etat) Afficher(etat) end)
    tog:Dock(RIGHT)
    tog:DockMargin(0, S(2), 0, S(2))

    -- la mission
    local lMission = vgui.Create("DPanel", m)
    lMission:Dock(TOP)
    lMission:SetTall(S(34))
    lMission:DockMargin(S(18), 0, S(18), S(6))
    lMission.Paint = nil
    local cMission = Choix(lMission, ChoixMissions(), nil, function(d)
        if RC.mission == d then return end
        RC.mission = d
        RC.etape = nil
        RC.edition = nil
        m:ChoisirEtape()
    end)
    cMission:Dock(FILL)

    -- l'accueil des nouveaux : son parcours se modifie (ark_accueil). Sur la
    -- ligne de la mission : le guide prend deja toute la hauteur.
    local parcours = UI.Button(lMission, "Modifier le parcours", { style = "ghost", h = 34, w = 190, onClick = function()
        if ARK_ACCUEIL and ARK_ACCUEIL.OuvrirParcours then ARK_ACCUEIL.OuvrirParcours() end
    end })
    parcours:Dock(RIGHT)
    parcours:DockMargin(S(8), 0, 0, 0)
    parcours:SetVisible(false)

    -- ── le guide de la mission : ce que fait le joueur, puis les etapes ─────
    -- Il defile au-dela d'une hauteur : sept etapes ou plus passaient sous le
    -- formulaire et ecrasaient la liste des reperes poses.
    local guideBoite = UI.Scroll(m)
    guideBoite:Dock(TOP)
    guideBoite:DockMargin(S(18), 0, S(18), S(8))
    local guide = vgui.Create("DPanel", guideBoite)
    guide:Dock(TOP)
    guide.Lignes, guide.Rangs = {}, {}
    guide:SetCursor("hand")
    local HAUT_RANG = S(58)

    function guide:Preparer()
        local mi = Mission()
        guideBoite:SetVisible(mi ~= nil)
        if not mi then return end
        -- largeur du panneau, pas GetWide : dans la zone qui defile, le guide n'a
        -- pas encore sa largeur au premier remplissage (texte coupe mot par mot)
        local lw = w - S(36) - S(8)
        self.Lignes = UI.Wrap(mi.resume or "", F_SMALL, lw - S(24))
        for i = 4, #self.Lignes do self.Lignes[i] = nil end
        self.Note = (not mi.pret) and "À venir : les lieux peuvent déjà être préparés." or nil
        self.Rangs = {}
        local y = S(12) + #self.Lignes * S(20) + (self.Note and S(22) or 0) + S(8)
        for i, et in ipairs(mi.etapes) do
            local role = REP.ROLES[et.role] or REP.ROLES.etape
            self.Rangs[i] = {
                y = y, et = et, role = role,
                titre = UI.Clip(i .. ". " .. (et.titre or ""), F_BODYB, lw - S(124)),
                usage = et.usage and REP.USAGE[et.usage] and REP.USAGE[et.usage].nom or nil,
                morceaux = Compteurs(et),
            }
            y = y + HAUT_RANG + S(6)
        end
        self:SetTall(y + S(6))
        guideBoite:SetTall(math.min(y + S(6), math.max(S(220), m:GetTall() - S(620))))
        guideBoite:InvalidateLayout()
    end

    guide.Paint = function(self, gw, gh)
        UI.Draw(S(12), 0, 0, gw, gh, UI.SURFACE_2)
        UI.Out(S(12), 0, 0, gw, gh, UI.BORDER, 1)
        local y = S(12)
        for _, l in ipairs(self.Lignes) do
            SimpleText(l, F_SMALL, S(12), y, UI.TEXT, TA_L, TA_T)
            y = y + S(20)
        end
        if self.Note then SimpleText(self.Note, F_SMALL, S(12), y, ORANGE, TA_L, TA_T) end
        for i, r in ipairs(self.Rangs) do
            local choisi = RC.etape == i
            local x0, rw = S(8), gw - S(16)
            UI.Draw(S(8), x0, r.y, rw, HAUT_RANG, choisi and UI.SURFACE_3 or UI.SURFACE)
            UI.Draw(S(4), x0, r.y, S(4), HAUT_RANG, r.role.couleur)
            if choisi then UI.Out(S(8), x0, r.y, rw, HAUT_RANG, UI.GOLD, 1) end
            -- role (DEPART / ETAPE / ARRIVEE) en pastille, titre de l'etape
            local pw = S(84)
            UI.Draw(S(6), x0 + S(12), r.y + S(8), pw, S(20), CA(r.role.couleur, 60))
            SimpleText(r.role.nom, F_TINY, x0 + S(12) + pw * 0.5, r.y + S(18), r.role.couleur, TA_C, TEXT_ALIGN_CENTER)
            SimpleText(r.titre, F_BODYB, x0 + S(12) + pw + S(10), r.y + S(18), r.et.auto and UI.MUTED or UI.TEXT, TA_L, TEXT_ALIGN_CENTER)
            -- ce qui est deja pose, par village
            local x = x0 + S(14)
            for _, mc in ipairs(r.morceaux) do
                SimpleText(mc.txt, F_SMALL, x, r.y + S(40), mc.col, TA_L, TEXT_ALIGN_CENTER)
                x = x + (mc.w or 0)
            end
        end
    end

    guide.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT then return end
        local _, my = self:CursorPos()
        for i, r in ipairs(self.Rangs) do
            if my >= r.y and my <= r.y + HAUT_RANG then
                if not r.et.auto then
                    surface.PlaySound("ui/buttonclickrelease.wav")
                    RC.etape = i
                    RC.edition = nil
                    m:ChoisirEtape()
                else
                    surface.PlaySound("common/wpn_denyselect.wav")
                end
                return
            end
        end
    end

    -- filtres (liste complete seulement)
    local filtres = vgui.Create("DPanel", m)
    filtres:Dock(TOP)
    filtres:SetTall(S(34))
    filtres:DockMargin(S(18), 0, S(18), S(8))
    filtres.Paint = nil
    local fUsage = Choix(filtres, ChoixUsages(), "Tous les usages", function(d) RC.filtreUsage = d or nil m:Remplir() end)
    local fVillage = Choix(filtres, ChoixVillages(true), "Tous les repères", function(d) RC.filtreVillage = d or nil m:Remplir() end)
    fUsage:Dock(LEFT)
    fVillage:Dock(FILL)
    fVillage:DockMargin(S(8), 0, 0, 0)
    filtres.PerformLayout = function(_, fw) fUsage:SetWide(floor((fw - S(8)) * 0.55)) end

    -- titre de la liste
    local titreListe = vgui.Create("DPanel", m)
    titreListe:Dock(TOP)
    titreListe:SetTall(S(24))
    titreListe:DockMargin(S(20), 0, S(18), S(2))
    titreListe.Paint = function(_, _, h)
        SimpleText(m.TitreListe or "", F_SMALL, 0, h * 0.5, UI.MUTED, TA_L, TEXT_ALIGN_CENTER)
    end

    -- ── formulaire (en bas) ────────────────────────────────────────────────
    local form = vgui.Create("DPanel", m)
    form:Dock(BOTTOM)
    form:SetTall(S(344))
    form:DockMargin(S(18), S(8), S(18), S(16))
    form.Paint = function(_, fw, fh)
        UI.Draw(S(12), 0, 0, fw, fh, UI.SURFACE_2)
        UI.Out(S(12), 0, 0, fw, fh, UI.BORDER, 1)
        SimpleText(form.Titre or "", F_H2, S(14), S(12), RC.edition and UI.GOLD or UI.TEXT, TA_L, TA_T)
        -- les deux listes, nommees ; et en clair qui sera envoye a ce repere
        local demi = floor((fw - S(24) - S(8)) / 2)
        SimpleText("Usage", F_SMALL, S(14), S(84), UI.MUTED, TA_L, TA_T)
        SimpleText("Qui peut y être envoyé", F_SMALL, S(12) + demi + S(10), S(84), UI.MUTED, TA_L, TA_T)
        if form.UsageFixe then
            -- par mission : l'usage est celui de l'etape, il ne se choisit pas
            UI.Draw(S(8), S(12), S(106), demi, S(34), UI.INPUT)
            UI.Out(S(8), S(12), S(106), demi, S(34), UI.BORDER, 1)
            SimpleText(form.UsageFixe, F_SMALL, S(22), S(123), UI.TEXT, TA_L, TEXT_ALIGN_CENTER)
        end
        SimpleText(form.Acces or "", F_SMALL, S(14), S(146), UI.GOLD, TA_L, TA_T)
        -- le niveau de la carte ou l'on se tient : un lieu dans un souterrain
        -- ou au pays neutre est atteint par son passage, sans rien poser de plus
        SimpleText(form.Lieu or "", F_SMALL, S(14), S(214), UI.MUTED, TA_L, TA_T)
        local y = S(286)
        for _, l in ipairs(form.Aide or {}) do
            SimpleText(l, F_SMALL, S(14), y, UI.MUTED, TA_L, TA_T)
            y = y + S(20)
        end
    end

    -- Le niveau ou se tient le staff, relu deux fois par seconde (texte refait
    -- seulement quand il change).
    form.Think = function(self)
        local t = RealTime()
        if (self._lieuT or 0) > t then return end
        self._lieuT = t + 0.5
        local SEC = ARK_MISSIONS.Secteurs
        local ply = LocalPlayer()
        local id, nomLieu
        if SEC and SEC.De and IsValid(ply) then id, nomLieu = SEC.De(ply:GetPos()) end
        if id == self._lieuId then return end
        self._lieuId = id
        if not id then
            self.Lieu = nil
        elseif id == "neutre" then
            self.Lieu = "Ici : pays neutre · guidé par la frontière"
        elseif id == "konoha" or id == "kiri" then
            self.Lieu = "Ici : " .. tostring(nomLieu)
        else
            self.Lieu = "Ici : " .. tostring(nomLieu) .. " · guidé par son entrée"
        end
    end

    local nom = UI.Input(form, "", { host = m, h = 36 })
    nom:SetFont(F_SMALL)
    nom:SetPos(S(12), S(44))
    nom.Paint = function(self, ew, eh)
        UI.Draw(S(8), 0, 0, ew, eh, UI.INPUT)
        UI.Out(S(8), 0, 0, ew, eh, self:HasFocus() and UI.GOLD or UI.BORDER, 1)
        if self:GetText() == "" and not self:HasFocus() then
            SimpleText("Nom du lieu (affiché aux joueurs)", F_SMALL, S(8), eh * 0.5, UI.DIM, TA_L, TA_C)
        end
        self:DrawTextEntryText(UI.TEXT, CA(UI.GOLD, 120), UI.TEXT)
    end
    nom.OnChange = function(self) F.nom = self:GetValue() or "" end

    local usage = Choix(form, ChoixUsages(), nil, function(d) F.usage = d m:MajForm() end)
    local village = Choix(form, ChoixVillages(), nil, function(d) F.village = d m:MajForm() end)

    local rayonTxt = vgui.Create("DPanel", form)
    rayonTxt.Paint = function(self, rw, rh)
        local def = REP.USAGE[F.usage]
        if not (def and def.zone) then return end
        if self._r ~= F.rayon then
            self._r = F.rayon
            self._txt = F.rayon .. " u  ·  " .. floor(F.rayon * POUCE_EN_M) .. " m"
        end
        SimpleText("Rayon", F_SMALL, 0, rh * 0.5, UI.MUTED, TA_L, TA_C)
        SimpleText(self._txt, F_SMALL, rw, rh * 0.5, UI.TEXT, TA_R, TA_C)
    end
    local function Rayon(d)
        F.rayon = clamp(F.rayon + d, REP.RAYON_MIN, REP.RAYON_MAX)
    end
    local moins = UI.Button(form, "−", { style = "ghost", h = 34, onClick = function() Rayon(input.IsShiftDown() and -250 or -50) end })
    local plus = UI.Button(form, "+", { style = "ghost", h = 34, onClick = function() Rayon(input.IsShiftDown() and 250 or 50) end })

    local poser = UI.Button(form, "Poser ici", { style = "primary", h = 40, onClick = function()
        local def = REP.USAGE[F.usage]
        if not def then return end
        local n = REP.NettoyerNom(F.nom)
        if n == "" then surface.PlaySound("common/wpn_denyselect.wav") nom:RequestFocus() return end
        local ecrire = function()
            if RC.edition then net.WriteUInt(RC.edition, REP.BITS_ID) end
            net.WriteUInt(def.code, REP.BITS_USAGE)
            net.WriteUInt(REP.VILLAGE_CODE[F.village] or 1, REP.BITS_VILLAGE)
            net.WriteString(n)
            net.WriteUInt(def.zone and F.rayon or 0, REP.BITS_RAYON)
        end
        Action(RC.edition and REP.A.MODIFIER or REP.A.AJOUTER, ecrire)
    end })
    local ici = UI.Button(form, "Replacer ici", { style = "ghost", h = 34, onClick = function()
        if RC.edition then Action(REP.A.DEPLACER, function() net.WriteUInt(RC.edition, REP.BITS_ID) end) end
    end })
    local aller = UI.Button(form, "Y aller", { style = "ghost", h = 34, onClick = function()
        if RC.edition then Action(REP.A.TP, function() net.WriteUInt(RC.edition, REP.BITS_ID) end) end
    end })
    local suppr = UI.Button(form, "Supprimer", { style = "ghost", h = 34, color = UI.DANGER, onClick = function()
        local id, n = RC.edition, form.NomEdite or "?"
        if not id then return end
        UI.Confirm{
            title = "Supprimer « " .. n .. " » ?",
            text = "Les missions ne pourront plus tirer ce lieu.",
            confirm = "SUPPRIMER", danger = true,
            onConfirm = function() Action(REP.A.SUPPRIMER, function() net.WriteUInt(id, REP.BITS_ID) end) end,
        }
    end })
    local nouveau = UI.Button(form, "Nouveau", { style = "ghost", h = 34, onClick = function()
        RC.edition = nil
        F.nom = ""
        nom:SetText("")
        m:MajForm()
        m:Remplir()
    end })

    form.PerformLayout = function(_, fw)
        local x, lw = S(12), fw - S(24)
        nom:SetPos(x, S(44)) nom:SetSize(lw, S(36))
        local demi = floor((lw - S(8)) / 2)
        usage:SetPos(x, S(106)) usage:SetSize(demi, S(34))
        village:SetPos(x + demi + S(8), S(106)) village:SetSize(lw - demi - S(8), S(34))
        moins:SetPos(x, S(172)) moins:SetSize(S(40), S(34))
        plus:SetPos(x + lw - S(40), S(172)) plus:SetSize(S(40), S(34))
        rayonTxt:SetPos(x + S(52), S(172)) rayonTxt:SetSize(lw - S(104), S(34))
        poser:SetPos(x, S(238)) poser:SetSize(lw, S(40))
        if RC.edition then
            local t = floor((lw - S(16)) / 3)
            ici:SetPos(x, S(286)) ici:SetSize(t, S(34))
            aller:SetPos(x + t + S(8), S(286)) aller:SetSize(t, S(34))
            suppr:SetPos(x + (t + S(8)) * 2, S(286)) suppr:SetSize(lw - (t + S(8)) * 2, S(34))
            nouveau:SetPos(fw - S(12) - S(96), S(8)) nouveau:SetSize(S(96), S(30))
        end
    end

    function m:MajForm()
        local def = REP.USAGE[F.usage] or REP.USAGES[1]
        local zone = def.zone == true
        local et = Etape()
        moins:SetVisible(zone) plus:SetVisible(zone) rayonTxt:SetVisible(zone)
        local edit = RC.edition ~= nil
        ici:SetVisible(edit) aller:SetVisible(edit) suppr:SetVisible(edit) nouveau:SetVisible(edit)
        -- par mission, l'usage est celui de l'etape (la liste se cache)
        usage:SetVisible(et == nil)
        form.UsageFixe = et and def.nom or nil
        poser.Label = edit and "Enregistrer" or "Poser ici"
        if edit then
            form.Titre = UI.Clip("« " .. (form.NomEdite or "") .. " »", F_H2, S(260))
        elseif et then
            -- pas de string.upper : il ne connait pas les lettres accentuees
            form.Titre = UI.Clip("Poser : " .. (et.titre or def.nom), F_H2, S(400))
        else
            form.Titre = "NOUVEAU REPÈRE"
        end
        form.Acces = REP.VILLAGE_AIDE[F.village] or ""
        form.Aide = edit and {} or UI.Wrap((et and et.texte) or def.aide or "", F_SMALL, S(376))
        for i = 3, #form.Aide do form.Aide[i] = nil end
        form:InvalidateLayout(true)
    end

    --- L'etape choisie : son usage devient celui du formulaire, le village se
    --- regle sur ce qu'elle demande (neutre seulement / village seulement), la
    --- liste montre ses reperes.
    function m:ChoisirEtape()
        local mi = Mission()
        if mi then
            local et = mi.etapes[RC.etape or 0]
            if not et or et.auto then
                RC.etape = nil
                for i, x in ipairs(mi.etapes) do
                    if not x.auto then RC.etape = i break end
                end
                et = mi.etapes[RC.etape or 0]
            end
            if et then
                F.usage = et.usage
                local def = REP.USAGE[et.usage]
                if def and def.rayon and not RC.edition then F.rayon = def.rayon end
                if et.neutre and not et.village then
                    F.village = "Neutre"
                elseif et.village and not et.neutre and F.village == "Neutre" then
                    local moi = LocalPlayer()
                    local f = IsValid(moi) and moi:GetNWString("CharacterFaction", "") or ""
                    F.village = REP.VILLAGE_CODE[f] and f ~= "Neutre" and f or REP.VILLAGES_JOUABLES[1]
                end
                Selectionner(usage, F.usage)
                Selectionner(village, F.village)
            end
        end
        -- UNE MISSION SANS RIEN A POSER (Cargaison perdue : ses lieux sont
        -- tires automatiquement). L'outil gardait le formulaire et l'usage de
        -- la mission vue avant — un moderateur posait alors des reperes de
        -- livraison en croyant preparer la cargaison, et la liste montrait
        -- tous les reperes melanges. On le dit, et on ne propose rien a poser.
        m.SansRepere = mi ~= nil and Etape() == nil
        if m.SansRepere then RC.edition = nil end
        form:SetVisible(not m.SansRepere)
        filtres:SetVisible(mi == nil)
        parcours:SetVisible(RC.mission == "accueil" and ARK_ACCUEIL ~= nil and ARK_ACCUEIL.OuvrirParcours ~= nil)
        guide:Preparer()
        self:MajForm()
        self:Remplir()
        self:InvalidateLayout(true)
    end

    --- Charge un repere dans le formulaire.
    local function Editer(e)
        RC.edition = e.id
        form.NomEdite = e.nom
        F.nom, F.usage, F.village = e.nom, e.def.cle, e.village
        if e.def.zone and e.rayon > 0 then F.rayon = e.rayon end
        nom:SetText(e.nom)
        Selectionner(usage, F.usage)
        Selectionner(village, F.village)
        m:MajForm()
        m:Remplir()
    end

    -- ── la liste (entre le guide et le formulaire) ─────────────────────────
    local defil = UI.Scroll(m)
    defil:Dock(FILL)
    defil:DockMargin(S(18), 0, S(10), 0)
    RC.lignes = {}

    function m:Remplir()
        defil:Clear()
        RC.lignes = {}
        local ply = LocalPlayer()
        local p = IsValid(ply) and ply:GetPos() or vector_origin
        local et = Etape()
        if Mission() and not et then
            self.TitreListe = "Rien à poser pour cette mission"
            local vide = UI.Empty(defil, "Lieux automatiques",
                "Cette mission choisit ses lieux seule : aucun repère à poser")
            vide:Dock(TOP)
            vide:SetTall(S(110))
            return
        end
        local liste = {}
        for _, e in ipairs(RC.liste) do
            local garder
            if et then
                garder = e.def.cle == et.usage
            else
                garder = (not RC.filtreUsage or e.def.cle == RC.filtreUsage) and (not RC.filtreVillage or e.village == RC.filtreVillage)
            end
            if garder then
                e._d2 = p:DistToSqr(e.pos)
                liste[#liste + 1] = e
            end
        end
        table.sort(liste, function(a, b) return a._d2 < b._d2 end)
        if et then
            self.TitreListe = (#liste == 0 and "Aucun repère posé pour cette étape" or ("Déjà posés pour cette étape : " .. #liste))
        else
            self.TitreListe = #liste .. " repère" .. (#liste > 1 and "s" or "")
        end
        if #liste == 0 then
            local vide = UI.Empty(defil, "Aucun repère", "Marchez jusqu'à l'endroit, puis « Poser ici »")
            vide:Dock(TOP)
            vide:SetTall(S(110))
            return
        end
        for _, e in ipairs(liste) do
            local r = UI.Row(defil, { h = 52, clickable = true, accent = e.def.couleur })
            local nomAff = UI.Clip(e.nom, F_SMALL, S(250))
            local sousAff = UI.Clip(et and e.sousEtape or e.sous, F_TINY, S(270))
            r.Dist = ""
            r.PaintInner = function(self, rw, rh)
                local choisi = RC.edition == e.id
                if choisi then UI.Out(S(10), 0, 0, rw, rh, UI.GOLD, 1) end
                SimpleText(nomAff, F_SMALL, S(14), rh * 0.5 - S(9), choisi and UI.GOLD or UI.TEXT, TA_L, TA_C)
                SimpleText(sousAff, F_TINY, S(14), rh * 0.5 + S(11), UI.MUTED, TA_L, TA_C)
                SimpleText(self.Dist, F_SMALL, rw - S(12), rh * 0.5, UI.MUTED, TA_R, TA_C)
            end
            r.DoClick = function() surface.PlaySound("ui/buttonclickrelease.wav") Editer(e) end
            r.Repere = e
            RC.lignes[#RC.lignes + 1] = r
        end
        self.Prochaine = 0
    end

    function m:Rafraichir()
        self.SousTitre = RC.carte .. "  ·  " .. #RC.liste .. " repère" .. (#RC.liste > 1 and "s" or "")
            .. (RC.lecture and "  ·  FICHIER ILLISIBLE, LECTURE SEULE" or "")
        if RC.edition then
            for _, e in ipairs(RC.liste) do
                if e.id == RC.edition then form.NomEdite = e.nom break end
            end
        end
        guide:Preparer()
        self:MajForm()
        self:Remplir()
        self:InvalidateLayout(true)
        if RC.affiche then MajVisibles() end
    end

    -- distances : deux fois par seconde, pas a chaque image
    function m:Think()
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            if self.UIArmee then self:Remove() end
            return
        end
        self.UIArmee = true
        local now = RealTime()
        if now < (self.Prochaine or 0) then return end
        self.Prochaine = now + 0.5
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local p = ply:GetPos()
        for _, r in ipairs(RC.lignes) do
            if IsValid(r) then
                local mtr = floor(p:Distance(r.Repere.pos) * POUCE_EN_M)
                if r._m ~= mtr then
                    r._m = mtr
                    r.Dist = mtr .. " m"
                end
            end
        end
    end

    -- choix initiaux une fois tout defini : un choix appelle son OnSelect
    Selectionner(fUsage, RC.filtreUsage) if not RC.filtreUsage then fUsage:ChooseOptionID(1) end
    Selectionner(fVillage, RC.filtreVillage) if not RC.filtreVillage then fVillage:ChooseOptionID(1) end
    Selectionner(usage, F.usage)
    Selectionner(village, F.village)
    nom:SetText(F.nom or "")
    local mission = RC.mission
    RC.mission = nil
    Selectionner(cMission, mission)
    if RC.mission == nil then RC.mission = mission m:ChoisirEtape() end
    m:Rafraichir()
end

hook.Add("OnScreenSizeChanged", "ARK_Mission_Reperes_Ecran", function()
    K = ScrH() / 1080
    if IsValid(RC.pnl) then RC.pnl:Remove() end
end)

-- Rechargement a chaud avec l'affichage allume : les hooks pointent sur les
-- nouvelles fonctions.
if RC.affiche then Afficher(true) end

