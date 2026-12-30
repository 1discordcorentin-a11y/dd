-- oink.industries
-- lua source: addons/ark_accueil/lua/ark_accueil/cl_accueil_parcours.lua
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

-- ============================================================================
--  L'ACCUEIL DES NOUVEAUX : l'editeur du parcours (staff, depuis /reperes).
--
--  Une carte par etape, dans l'ordre du parcours ; la vue de l'arrivee reste
--  en tete. Cliquer une carte ouvre ses textes a droite. Les fleches changent
--  l'ordre ; « Ajouter une etape » reprend une etape d'origine retiree ou un
--  lieu libre (arriver dans la zone suffit, son point se pose dans /reperes).
--  Rien ne part avant « Enregistrer » : le serveur controle, ecrit le fichier
--  et renvoie le parcours a tous.
--
--  Ecran de gestion : panneau opaque sur le jeu floute. ARK_UI est nil quand
--  ce fichier est lu (ark_ui se charge apres) : il est pris a l'ouverture.
-- ============================================================================

if not CLIENT then return end

local A = ARK_ACCUEIL
local S, COL = A.S, A.COL

local fen = nil          -- l'ecran (voile + panneau)
local brouillon = nil    -- les etapes en cours d'edition (entrees legeres)
local choisi = 0         -- 0 : la vue de l'arrivee ; sinon l'index dans le brouillon
local sale = false       -- modifie depuis le dernier parcours recu
local attente = 0        -- RealTime() : un envoi attend sa reponse

local FAIT = {
    mission   = "Prend une mission",
    presenter = "Se présente",
}

local function REPC()
    local REP = ARK_MISSIONS and ARK_MISSIONS.Reperes
    return REP, REP and REP._client
end

local function Copie(liste)
    local out = {}
    for i, d in ipairs(liste) do
        out[i] = { id = d.id, lieu = d.lieu or "", titre = d.titre or "", consigne = d.consigne or "" }
    end
    return out
end

--- « Konoha 1 · Kiri 0 » : les points poses pour un usage (liste de /reperes).
local function Points(usage)
    if not usage then return "Partout", false end
    local REP, RC = REPC()
    local c = RC and RC.compte and RC.compte[usage] or {}
    local villages = REP and REP.VILLAGES_JOUABLES or { "Konoha", "Kiri" }
    local morceaux, total = {}, 0
    for _, v in ipairs(villages) do
        morceaux[#morceaux + 1] = v .. " " .. (c[v] or 0)
        total = total + (c[v] or 0)
    end
    return table.concat(morceaux, " · "), total == 0
end

--- Ce qu'une entree du brouillon devient (origine ou lieu libre).
local function Etape(d) return d and A.EtapeDe(d) or nil end

--- Le nom d'une etape : le lieu saisi, sinon celui d'origine, sinon son titre
--- (se presenter n'a pas de lieu). Un lieu ajoute sans nom reste « Nouveau lieu ».
local function NomEtape(d, et)
    if d and d.lieu and d.lieu ~= "" then return d.lieu end
    if not et then return "La vue de l'arrivée" end
    if et.ajoutee then return "Nouveau lieu" end
    return et.lieu or et.titre or "Nouveau lieu"
end

--- Le premier lieu libre pas encore dans le brouillon, de preference sans point.
local function LieuLibre()
    local pris = {}
    for _, d in ipairs(brouillon) do pris[d.id] = true end
    local _, RC = REPC()
    local repli
    for id = A.ID_LIBRE + 1, A.ID_MAX do
        if not pris[id] then
            local c = RC and RC.compte and RC.compte["accueil_lieu" .. (id - A.ID_LIBRE)]
            if not (c and next(c)) then return id end
            repli = repli or id
        end
    end
    return repli
end

function A.FermerParcours()
    if IsValid(fen) then fen:Remove() end
    fen = nil
end

local Construire

--- Le parcours recu du serveur : le brouillon repart de lui, l'outil des
--- reperes se remet a jour.
function A.ParcoursRecu()
    brouillon, sale, attente = nil, false, 0
    local _, RC = REPC()
    if RC and IsValid(RC.pnl) and RC.pnl.Rafraichir then RC.pnl:Rafraichir() end
    if IsValid(fen) then Construire() end
end

function A.OuvrirParcours()
    local UI = ARK_UI
    if not (UI and UI.Button) then return end
    if IsValid(fen) then fen:Remove() end
    brouillon = brouillon or Copie(A.ETAPES)
    if choisi > #brouillon then choisi = 0 end

    local W, H = S(900), math.min(S(640), ScrH() - S(80))
    local px, py = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
    local MARGE, HAUT, BAS = S(28), S(100), S(72)
    local LW = S(480)
    local RX = MARGE + LW + S(22)
    local RW = W - RX - MARGE
    local CARTE, ECART = S(66), S(8)

    fen = vgui.Create("EditablePanel")
    fen:SetSize(ScrW(), ScrH())
    fen:SetPos(0, 0)
    fen:MakePopup()
    fen:SetKeyboardInputEnabled(false)
    fen.Accent = UI.GOLD
    fen.Ne = SysTime()
    UI.PrendreEchap(fen, function() A.FermerParcours() end)

    -- ecran de gestion : jeu floute, voile sombre, panneau opaque
    fen.Paint = function(self, w, h)
        local k = UI.EaseOut(math.Clamp((SysTime() - self.Ne) / 0.22, 0, 1))
        UI.Blur(0, 0, w, h)
        surface.SetDrawColor(5, 7, 11, 194 * k)
        surface.DrawRect(0, 0, w, h)
    end
    fen.Think = function(self)
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            if self.UIArmee then A.FermerParcours() end
            return
        end
        self.UIArmee = true
    end

    local p = vgui.Create("EditablePanel", fen)
    p:SetPos(px, py)
    p:SetSize(W, H)
    p.Accent = UI.GOLD
    p.Paint = function(self, w, h)
        local r = S(14)
        UI.Shadow(r, 0, 0, w, h, UI.C(COL.NOIR, 150), S(24), S(34))
        UI.Draw(r, 0, 0, w, h, UI.C(COL.VERRE, 252))
        UI.Out(r, 0, 0, w, h, COL.FILET, 1)
        A.Texte(self.Fil or "", "ARK_Accueil_Sur", MARGE, S(26), COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        A.Texte("Parcours des nouveaux", "ARK_Accueil_Bulle", MARGE, S(46), COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        A.Texte(self.Compte or "", "ARK_Accueil_Chiffre", w - MARGE - S(46), S(58), COL.MUET, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(255, 255, 255, 18)
        surface.DrawRect(MARGE, h - BAS, w - MARGE * 2, 1)
        surface.DrawRect(RX - S(11), HAUT, 1, h - HAUT - BAS - S(14))
        if sale then
            A.Texte("Non enregistré", "ARK_Accueil_Petit", self.XSale or 0, h - BAS / 2, COL.MUET, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    local fermer = UI.Button(p, "✕", { style = "ghost", h = 34, w = 34, onClick = function() A.FermerParcours() end })
    fermer:SetPos(W - MARGE - S(34), S(40))

    -- ── les cartes ─────────────────────────────────────────────────────────
    local liste = UI.Scroll(p)
    liste:SetPos(MARGE, HAUT)
    liste:SetSize(LW, H - HAUT - BAS - S(14))

    -- ── le detail de l'etape choisie ───────────────────────────────────────
    local det = vgui.Create("EditablePanel", p)
    det:SetPos(RX, HAUT)
    det:SetSize(RW, H - HAUT - BAS - S(14))
    det.Accent = UI.GOLD
    det.Paint = function(self, w, h)
        A.Texte(self.Titre or "", "ARK_Accueil_Grand", 0, 0, COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        for _, l in ipairs(self.Libelles or {}) do
            A.Texte(l[1], "ARK_Accueil_Sur", 0, l[2], COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        for _, l in ipairs(self.Infos or {}) do
            A.Texte(l[1], "ARK_Accueil_Texte", 0, l[3], COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            A.Texte(l[2], "ARK_Accueil_TexteB", w, l[3], l[4] and UI.DANGER or COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end

    local remplir = false
    local function Champ(cle, max)
        local e = UI.Input(det, "", { host = fen, h = 38 })
        e:SetFont("ARK_Accueil_Corps")
        e.Paint = function(self, ew, eh)
            UI.Draw(S(8), 0, 0, ew, eh, UI.INPUT)
            UI.Out(S(8), 0, 0, ew, eh, self:HasFocus() and UI.GOLD or UI.BORDER, 1)
            if self:GetText() == "" and not self:HasFocus() then
                draw.SimpleText(self.Indice or "", "ARK_Accueil_Corps", S(10), eh * 0.5, UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            self:DrawTextEntryText(UI.TEXT, UI.C(UI.GOLD, 120), UI.TEXT)
        end
        e.AllowInput = function(self) return (utf8.len(self:GetValue() or "") or 0) >= max end
        e.OnChange = function(self)
            local d = brouillon[choisi]
            local v = self:GetValue() or ""
            -- SetText du remplissage peut revenir ici : meme texte, rien ne change
            if remplir or not d or (d[cle] or "") == v then return end
            d[cle] = v
            sale = true
            if cle == "lieu" and p.MajCarte then p.MajCarte() end
        end
        return e
    end
    local cLieu = Champ("lieu", A.LIEU_MAX)
    local cTitre = Champ("titre", A.TITRE_MAX)
    local cConsigne = Champ("consigne", A.CONSIGNE_MAX)

    local retirer = UI.Button(det, "Retirer l'étape", { style = "ghost", h = 36, color = UI.DANGER, onClick = function()
        if not brouillon[choisi] or #brouillon <= 1 then return end
        table.remove(brouillon, choisi)
        choisi = math.min(choisi, #brouillon)
        sale = true
        Construire()
    end })

    -- « Ajouter une etape » : le choix s'ouvre ici, dans le detail (rien hors du panneau)
    local choix = UI.Scroll(det)
    choix:SetVisible(false)
    local ajout = false

    --- Le detail : les champs de l'etape choisie, ou ce que fait la vue.
    local function Detail()
        local d = brouillon[choisi]
        local et = Etape(d)
        remplir = true
        ajout = false
        choix:SetVisible(false)
        local y = S(36)
        det.Libelles, det.Infos = {}, {}
        p.Fil = "Repères › Accueil des nouveaux › " .. NomEtape(d, et)
        if not et then
            det.Titre = "La vue de l'arrivée"
            cLieu:SetVisible(false) cTitre:SetVisible(false) cConsigne:SetVisible(false) retirer:SetVisible(false)
            -- sans point, la camera tourne autour de lui : rien n'est saute
            local pts = Points("accueil_vue")
            det.Infos[1] = { "Ce qu'il fait", "Regarde son village", y }
            det.Infos[2] = { "Place", "Toujours en premier", y + S(26) }
            det.Infos[3] = { "Points posés", pts, y + S(52) }
            remplir = false
            return
        end
        det.Titre = UI.Clip(NomEtape(d, et), "ARK_Accueil_Grand", RW)
        local o = A.ORIGINE[d.id]
        -- se presenter se fait n'importe ou : pas de lieu a nommer
        local aLieu = et.action ~= "presenter"
        cLieu:SetVisible(aLieu) cTitre:SetVisible(true) retirer:SetVisible(true)
        retirer:SetEnabled2(#brouillon > 1)
        if aLieu then
            det.Libelles[#det.Libelles + 1] = { "LIEU", y }
            cLieu:SetPos(0, y + S(20)) cLieu:SetSize(RW, S(38))
            cLieu:SetText(d.lieu or "")
            cLieu.Indice = o and o.lieu or "Nom du lieu"
            y = y + S(70)
        end
        det.Libelles[#det.Libelles + 1] = { "EN ROUTE", y }
        cTitre:SetPos(0, y + S(20)) cTitre:SetSize(RW, S(38))
        cTitre:SetText(d.titre or "")
        cTitre.Indice = o and o.titre or ("Va à : " .. (d.lieu ~= "" and d.lieu or "…"))
        y = y + S(70)
        -- se presenter : la consigne suit la touche du joueur, elle ne s'ecrit pas
        local consigne = et.action ~= "presenter"
        cConsigne:SetVisible(consigne)
        if consigne then
            det.Libelles[#det.Libelles + 1] = { "SUR PLACE", y }
            cConsigne:SetPos(0, y + S(20)) cConsigne:SetSize(RW, S(38))
            cConsigne:SetText(d.consigne or "")
            cConsigne.Indice = o and o.consigne or "Rien de plus"
            y = y + S(70)
        end
        y = y + S(6)
        local pts, vide = Points(et.usage)
        if et.usage and vide and et.repli then pts, vide = "Lieu trouvé seul", false end
        det.Infos[1] = { "Ce qu'il fait", FAIT[et.action] or "Arrive dans la zone", y }
        det.Infos[2] = { "Place", choisi == #brouillon and "Arrivée" or ("Étape " .. choisi), y + S(26) }
        det.Infos[3] = { "Points posés", vide and "Aucun : étape sautée" or pts, y + S(52), vide }
        retirer:SetPos(0, det:GetTall() - S(36)) retirer:SetSize(S(170), S(36))
        remplir = false
    end

    -- triangle des fleches, rempli sur place (aucune allocation au dessin)
    local tri = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
    local function Fleche(parent, haut, surClic)
        local b = vgui.Create("DButton", parent)
        b:SetText("")
        b:SetSize(S(30), S(26))
        b.Hover = 0
        b.Paint = function(self, w, h)
            local actif = self:IsEnabled()
            self.Hover = UI.Approach(self.Hover, (actif and self:IsHovered()) and 1 or 0, FrameTime(), 14)
            UI.Draw(S(6), 0, 0, w, h, UI.C(COL.BLANC, 10 + 18 * self.Hover))
            local cx, cy, t = w / 2, h / 2, S(5)
            if haut then
                tri[1].x, tri[1].y = cx, cy - t * 0.6
                tri[2].x, tri[2].y = cx + t, cy + t * 0.6
                tri[3].x, tri[3].y = cx - t, cy + t * 0.6
            else
                tri[1].x, tri[1].y = cx - t, cy - t * 0.6
                tri[2].x, tri[2].y = cx + t, cy - t * 0.6
                tri[3].x, tri[3].y = cx, cy + t * 0.6
            end
            draw.NoTexture()
            local c = actif and (self.Hover > 0.5 and COL.OR or COL.TEXTE) or COL.MUET
            surface.SetDrawColor(c.r, c.g, c.b, actif and 255 or 70)
            surface.DrawPoly(tri)
        end
        b.DoClick = function(self)
            surface.PlaySound("ui/buttonclickrelease.wav")
            surClic()
        end
        return b
    end

    local cartes = {}

    local function Carte(i)
        local d = brouillon[i]
        local c = vgui.Create("DButton", liste)
        c:SetText("")
        c:Dock(TOP)
        c:DockMargin(0, 0, S(10), ECART)
        c:SetTall(CARTE)
        c.Hover = 0
        c.Index = i or 0
        function c:Textes()
            local et = Etape(brouillon[self.Index])
            local role, nom, fait, pts, vide
            if not et then
                role, nom, fait = "Départ", "La vue de l'arrivée", "Toujours en premier"
                pts = Points("accueil_vue")
            else
                local dd = brouillon[self.Index]
                role = self.Index == #brouillon and "Arrivée" or "Étape"
                nom = NomEtape(dd, et)
                fait = FAIT[et.action] or "Arrive dans la zone"
                pts, vide = Points(et.usage)
                if et.usage and vide and et.repli then pts, vide = "Lieu trouvé seul", false end
                if vide and et.usage then pts = "Aucun point posé" end
            end
            self.Num = self.Index == 0 and "" or tostring(self.Index)
            self.Nom = UI.Clip(nom, "ARK_Accueil_Titre", LW - S(150))
            -- la ligne du bas : role et geste a gauche, points a droite, sans chevauchement
            surface.SetFont("ARK_Accueil_Petit")
            local pw = surface.GetTextSize(pts)
            self.Sous = UI.Clip(role .. " · " .. fait, "ARK_Accueil_Petit", LW - S(16) - S(84) - pw - S(14) - S(48))
            self.Pts, self.Vide = pts, vide
            self._lieu = brouillon[self.Index] and brouillon[self.Index].lieu
        end
        c:Textes()
        c.Paint = function(self, w, h)
            self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
            local on = choisi == self.Index
            local dd = brouillon[self.Index]
            if dd and dd.lieu ~= self._lieu then self:Textes() end
            UI.Draw(S(12), 0, 0, w, h, on and UI.C(COL.OR, 22) or UI.C(COL.BLANC, 6 + 8 * self.Hover))
            UI.Out(S(12), 0, 0, w, h, on and COL.OR or UI.C(COL.BLANC, 18 + 24 * self.Hover), 1)
            A.Texte(self.Num, "ARK_Accueil_Chiffre", S(24), h / 2, on and COL.OR or COL.MUET, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            A.Texte(self.Nom, "ARK_Accueil_Titre", S(48), S(12), COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            A.Texte(self.Sous, "ARK_Accueil_Petit", S(48), S(38), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            A.Texte(self.Pts, "ARK_Accueil_Petit", w - S(84), S(38), self.Vide and UI.DANGER or COL.GLACE_T, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
        c.DoClick = function(self)
            surface.PlaySound("ui/buttonclickrelease.wav")
            choisi = self.Index
            Detail()
            p.Fil = "Repères › Accueil des nouveaux › " .. (self.Nom or "")
        end
        if i then
            local monte = Fleche(c, true, function()
                if i <= 1 then return end
                brouillon[i], brouillon[i - 1] = brouillon[i - 1], brouillon[i]
                choisi, sale = i - 1, true
                Construire()
            end)
            local descend = Fleche(c, false, function()
                if i >= #brouillon then return end
                brouillon[i], brouillon[i + 1] = brouillon[i + 1], brouillon[i]
                choisi, sale = i + 1, true
                Construire()
            end)
            monte:SetEnabled(i > 1)
            descend:SetEnabled(i < #brouillon)
            c.PerformLayout = function(self, w, h)
                monte:SetPos(w - S(74), (h - S(26)) / 2)
                descend:SetPos(w - S(40), (h - S(26)) / 2)
            end
        end
        return c
    end

    function p.MajCarte()
        for _, c in ipairs(cartes) do
            if IsValid(c) and c.Index == choisi then c:Textes() p.Fil = "Repères › Accueil des nouveaux › " .. (c.Nom or "") end
        end
        local d = brouillon[choisi]
        if d then det.Titre = UI.Clip(NomEtape(d, Etape(d)), "ARK_Accueil_Grand", RW) end
    end

    -- ── le bas : ajouter, retablir, enregistrer ────────────────────────────
    --- L'etape choisie s'insere juste apres l'etape selectionnee.
    local function Inserer(d)
        local ou = math.Clamp(choisi + 1, 1, #brouillon + 1)
        table.insert(brouillon, ou, d)
        choisi, sale = ou, true
        Construire()
        if A.ORIGINE[d.id] == nil and IsValid(cLieu) then cLieu:RequestFocus() end
    end

    --- Les choix d'ajout : les etapes d'origine retirees, puis un nouveau lieu.
    local function Choix()
        local pris, l = {}, {}
        for _, d in ipairs(brouillon) do pris[d.id] = true end
        for _, o in ipairs(A.ETAPES_ORIGINE) do
            if not pris[o.id] then
                l[#l + 1] = { nom = o.lieu or o.titre, fait = FAIT[o.action] or "Arrive dans la zone", usage = o.usage,
                              d = { id = o.id, lieu = o.lieu or "", titre = o.titre or "", consigne = o.consigne or "" } }
            end
        end
        local libre = LieuLibre()
        if libre then
            l[#l + 1] = { nom = "Nouveau lieu", fait = "Arrive dans la zone", usage = "accueil_lieu" .. (libre - A.ID_LIBRE),
                          d = { id = libre, lieu = "", titre = "", consigne = "" } }
        end
        return l
    end

    local function DetailAjout(l)
        remplir = true
        ajout = true
        det.Libelles, det.Infos = {}, {}
        det.Titre = "Ajouter une étape"
        p.Fil = "Repères › Accueil des nouveaux › Ajouter une étape"
        cLieu:SetVisible(false) cTitre:SetVisible(false) cConsigne:SetVisible(false) retirer:SetVisible(false)
        choix:Clear()
        choix:SetPos(0, S(36))
        choix:SetSize(RW, det:GetTall() - S(36) - S(34))
        choix:SetVisible(true)
        for _, o in ipairs(l) do
            local b = vgui.Create("DButton", choix)
            b:SetText("")
            b:Dock(TOP)
            b:DockMargin(0, 0, S(10), S(6))
            b:SetTall(S(50))
            b.Hover = 0
            b.Option = o.nom
            b.Nom = UI.Clip(o.nom, "ARK_Accueil_Titre", RW - S(40))
            b.Sous = UI.Clip(o.fait .. " · " .. Points(o.usage), "ARK_Accueil_Petit", RW - S(40))
            b.Paint = function(self, w, h)
                self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
                UI.Draw(S(10), 0, 0, w, h, UI.C(COL.BLANC, 6 + 8 * self.Hover))
                UI.Out(S(10), 0, 0, w, h, self.Hover > 0.5 and COL.OR or UI.C(COL.BLANC, 18 + 24 * self.Hover), 1)
                A.Texte(self.Nom, "ARK_Accueil_Titre", S(14), S(8), COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                A.Texte(self.Sous, "ARK_Accueil_Petit", S(14), S(30), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
            b.DoClick = function()
                surface.PlaySound("ui/buttonclickrelease.wav")
                Inserer(o.d)
            end
        end
        local ou = math.Clamp(choisi + 1, 1, #brouillon + 1)
        det.Infos[1] = { "Se place", ou > #brouillon and "Arrivée" or ("Étape " .. ou), det:GetTall() - S(24) }
        remplir = false
    end

    local ajouter = UI.Button(p, "Ajouter une étape", { style = "ghost", h = 38, w = 190, onClick = function()
        -- deuxieme clic : on revient a l'etape choisie
        if ajout then Detail() return end
        local l = #brouillon < A.ETAPES_MAX and Choix() or {}
        if #l == 0 then surface.PlaySound("common/wpn_denyselect.wav") return end
        surface.PlaySound("ui/buttonclickrelease.wav")
        DetailAjout(l)
    end })
    ajouter:SetPos(MARGE, H - BAS + (BAS - S(38)) / 2)

    local origine = UI.Button(p, "Rétablir l'origine", { style = "ghost", h = 38, w = 190, onClick = function()
        brouillon = Copie(A.ETAPES_ORIGINE)
        choisi, sale = 0, true
        Construire()
    end })
    origine:SetPos(MARGE + S(200), H - BAS + (BAS - S(38)) / 2)

    local enregistrer = UI.Button(p, "Enregistrer", { style = "primary", h = 38, w = 170, onClick = function()
        if not sale or RealTime() < attente then return end
        for i, d in ipairs(brouillon) do
            if not A.ORIGINE[d.id] and A.Nettoyer(d.lieu, A.LIEU_MAX) == "" then
                choisi = i
                Construire()
                surface.PlaySound("common/wpn_denyselect.wav")
                if IsValid(cLieu) then cLieu:RequestFocus() end
                return
            end
        end
        net.Start(A.NET.EDITER)
        net.WriteUInt(#brouillon, A.BITS_ETAPE)
        for _, d in ipairs(brouillon) do
            net.WriteUInt(d.id, A.BITS_ID)
            net.WriteString(A.Nettoyer(d.lieu, A.LIEU_MAX))
            net.WriteString(A.Nettoyer(d.titre, A.TITRE_MAX))
            net.WriteString(A.Nettoyer(d.consigne, A.CONSIGNE_MAX))
        end
        net.SendToServer()
        attente = RealTime() + 3
    end })
    enregistrer:SetPos(W - MARGE - enregistrer:GetWide(), H - BAS + (BAS - S(38)) / 2)
    p.XSale = W - MARGE - enregistrer:GetWide() - S(14)

    p.Think = function()
        enregistrer:SetEnabled2(sale and RealTime() >= attente)
        ajouter:SetEnabled2(#brouillon < A.ETAPES_MAX)
    end

    --- Les cartes et le detail, refaits apres chaque changement de liste.
    Construire = function()
        if not IsValid(fen) then return end
        brouillon = brouillon or Copie(A.ETAPES)
        if choisi > #brouillon then choisi = #brouillon end
        liste:Clear()
        cartes = { Carte(nil) }
        for i = 1, #brouillon do cartes[#cartes + 1] = Carte(i) end
        p.Compte = #brouillon .. " / " .. A.ETAPES_MAX
        local c = cartes[choisi + 1]
        p.Fil = "Repères › Accueil des nouveaux › " .. (c and c.Nom or "")
        Detail()
    end
    Construire()
end

