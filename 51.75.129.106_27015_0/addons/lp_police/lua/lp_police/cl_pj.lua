-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_pj.lua
--[[-------------------------------------------------------------------------
    lp_police : Police judiciaire (client) — 1.18.0 (16/12)

    - Page « Enquêtes » de la tablette (officiers PN et Chef PJ) : liste des dossiers, dossier détaillé
      (résumé, personnes liées, photos, chronologie), notes, procès-verbaux d'audition, photos.
    - Appareil photo : depuis un dossier, « Prendre une photo » ferme la tablette ; clic gauche = photo,
      molette = zoom, clic droit = annuler. La photo (JPEG) est envoyée au serveur par morceaux.
    - Photos affichées à la demande : téléchargées une fois, gardées dans data/lp_police/photos_cache/.
    - Repère « Présentation OPJ » à l'écran des PJ quand un agent amène un suspect à l'accueil.
    Données du serveur : sv_pj.lua.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local T = LPPolice.TabletteUI
if not T or not T.Outils then return end
local U = LPPolice.UI
local C, S = U.C, U.S
local cfg = LPPolice.Config
local CP = cfg.PJ
local CPh = CP.Photos
local O = T.Outils
local PJ = LPPolice.PJ

local function envoyer(action, ecrire)
    net.Start("LPPolice.PJ")
        net.WriteUInt(action, 4)
        if ecrire then ecrire() end
    net.SendToServer()
end
PJ.Action = envoyer

local function statut(n) return CP.Statuts[n] or CP.Statuts[1] end
local function typeNom(n) return CP.Types[n] or "Autre" end
local ROLE_COUL = { { 90, 42, 46 }, { 34, 56, 95 }, { 31, 58, 44 }, { 74, 58, 34 } }
local ROLE_TEXTE = { C.RougeC, C.BleuC, C.VertC, C.Ambre }

-- texte avec retours à la ligne → lignes coupées à la largeur
local function lignes(t, police, w, max)
    local out = {}
    for para in string.gmatch((tostring(t or "")) .. "\n", "(.-)\n") do
        if para == "" then out[#out + 1] = ""
        else for _, l in ipairs(H.Lignes(para, police, w)) do out[#out + 1] = l end end
        if max and #out >= max then break end
    end
    while #out > 0 and out[#out] == "" do out[#out] = nil end
    return out
end

---------------------------------------------------------------- photos : cache et téléchargement
local DIR = "lp_police/photos_cache"
file.CreateDir(DIR)
local cache = {}        -- [id] = { mat, morceaux, total }
local fileDemandes, prochaine = {}, 0

local function cheminCache(id) return DIR .. "/" .. id .. ".jpg" end

function PJ.PhotoMat(ph)
    local c = cache[ph.id]
    if c and c.mat then return c.mat end
    if c and (not c.essai or RealTime() - c.essai < 20) then return nil end   -- téléchargement en cours (nouvel essai après 20 s)
    local f = cheminCache(ph.id)
    if file.Exists(f, "DATA") and file.Size(f, "DATA") == ph.taille then
        local m = Material("../data/" .. f, "smooth")
        cache[ph.id] = { mat = (m and not m:IsError()) and m or nil }
        return cache[ph.id].mat
    end
    cache[ph.id] = { morceaux = {}, essai = RealTime() }
    fileDemandes[#fileDemandes + 1] = ph.id
end

-- une demande toutes les 0,35 s (le serveur limite la fréquence des actions)
hook.Add("Think", "LPPolice.PJPhotos", function()
    if #fileDemandes == 0 or RealTime() < prochaine then return end
    prochaine = RealTime() + 0.35
    local id = table.remove(fileDemandes, 1)
    envoyer(8, function() net.WriteUInt(id, 32) end)
end)

net.Receive("LPPolice.PJPhotoData", function()
    local id, n, total, t = net.ReadUInt(32), net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(16)
    local data = net.ReadData(t)
    local c = cache[id]
    if not c or not c.morceaux or total < 1 or n > total then return end
    c.morceaux[n] = data
    c.total = total
    for i = 1, total do if not c.morceaux[i] then return end end
    local tout = table.concat(c.morceaux, "", 1, total)
    file.Write(cheminCache(id), tout)
    local m = Material("../data/" .. cheminCache(id), "smooth")
    cache[id] = { mat = (m and not m:IsError()) and m or nil }
    if not cache[id].mat then cache[id].essai = RealTime() end
end)

---------------------------------------------------------------- appareil photo
local A = nil      -- { dossier, numero, fov, fin, declencher }
local RT

local function quitterAppareil(rouvrir)
    local d = A
    A = nil
    if rouvrir and d then
        T.pjOuvrir = d.dossier
        timer.Simple(0.1, function() LPPolice.OuvrirTablette("enquetes") end)
    end
end

function PJ.Appareil(dossierId, numero)
    if IsValid(T.voile) then T.voile:Fermer() end
    A = { dossier = dossierId, numero = numero, fov = 70, fin = RealTime() + 90 }
    surface.PlaySound("buttons/lightswitch2.wav")
end

local function envoyerPhoto(dossierId, data, legende)
    local total = math.ceil(#data / CPh.Morceau)
    local i = 0
    timer.Create("LPPolice.PJEnvoi", 0.06, total, function()
        i = i + 1
        local m = string.sub(data, (i - 1) * CPh.Morceau + 1, i * CPh.Morceau)
        net.Start("LPPolice.PJPhoto")
            net.WriteUInt(dossierId, 32)
            net.WriteUInt(i, 8)
            net.WriteUInt(total, 8)
            if i == 1 then net.WriteString(string.sub(legende or "", 1, CP.Max.Legende)) end
            net.WriteUInt(#m, 16)
            net.WriteData(m, #m)
        net.SendToServer()
    end)
end

-- prise de vue : rendu de la vue du joueur dans une texture à la taille de la photo, puis capture JPEG
hook.Add("PostRender", "LPPolice.PJPhoto", function()
    if not A or not A.declencher then return end
    A.declencher = false
    local w, h = CPh.Largeur, CPh.Hauteur
    RT = RT or GetRenderTargetEx("lp_pj_photo_rt", w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGB888)
    local lp = LocalPlayer()
    local data
    render.PushRenderTarget(RT)
        render.Clear(0, 0, 0, 255, true, true)
        render.RenderView({ origin = lp:EyePos(), angles = lp:EyeAngles(), x = 0, y = 0, w = w, h = h, fov = A.fov,
            drawviewmodel = false, drawhud = false, dopostprocess = true })
        local q = CPh.Qualite
        repeat
            data = render.Capture({ format = "jpeg", x = 0, y = 0, w = w, h = h, quality = q, alpha = false })
            q = q - 15
        until not data or #data <= CPh.TailleMax or q < 20
    render.PopRenderTarget()
    local d = A
    quitterAppareil(false)
    if not data or #data == 0 or #data > CPh.TailleMax then
        H.Notifier("La photo n'a pas pu être prise.", 1)
        return
    end
    surface.PlaySound("npc/scanner/scanner_photo1.wav")
    timer.Simple(0, function() H.DemanderTexte("Photo · " .. d.numero, "Légende de la photo (facultatif)", "", function(t)
        envoyerPhoto(d.dossier, data, string.Trim(t or ""))
        T.pjOuvrir = d.dossier
        timer.Simple(0.4, function() LPPolice.OuvrirTablette("enquetes") end)
    end, function()
        envoyerPhoto(d.dossier, data, "")
        T.pjOuvrir = d.dossier
        timer.Simple(0.4, function() LPPolice.OuvrirTablette("enquetes") end)
    end, "Enregistrer", "Sans légende") end)
end)

-- touches pendant la prise de vue (seulement en mode appareil : les autres commandes sont bloquées)
hook.Add("PlayerBindPress", "LPPolice.PJPhoto", function(ply, bind, presse)
    if not A or not presse then return end
    if string.find(bind, "+attack2", 1, true) then quitterAppareil(true) return true end
    if string.find(bind, "+attack", 1, true) then A.declencher = true return true end
    if string.find(bind, "invprev", 1, true) then A.fov = math.max(20, A.fov - 5) return true end
    if string.find(bind, "invnext", 1, true) then A.fov = math.min(90, A.fov + 5) return true end
end)

hook.Add("CalcView", "LPPolice.PJPhoto", function(ply, origine, angles, fov)
    if not A then return end
    return { origin = origine, angles = angles, fov = A.fov, drawviewer = false }
end)

hook.Add("HUDShouldDraw", "LPPolice.PJPhoto", function(nom)
    if A and (nom == "CHudCrosshair" or nom == "CHudWeaponSelection") then return false end
end)

hook.Add("HUDPaint", "LPPolice.PJPhoto", function()
    if not A then return end
    if not LPPolice.AccesEnquetes(LocalPlayer()) or RealTime() > A.fin or LPPolice.EstMenotte(LocalPlayer()) then
        quitterAppareil(false)
        return
    end
    local P, LH = U.P, U.LH
    local sw, sh = ScrW(), ScrH()
    -- cadre 16:9 (zone photographiée)
    local fw = math.min(sw * 0.86, sh * 0.86 * 16 / 9)
    local fh = fw * 9 / 16
    local x, y = (sw - fw) / 2, (sh - fh) / 2
    surface.SetDrawColor(0, 0, 0, 150)
    surface.DrawRect(0, 0, sw, y) surface.DrawRect(0, y + fh, sw, sh - y - fh)
    surface.DrawRect(0, y, x, fh) surface.DrawRect(x + fw, y, sw - x - fw, fh)
    local c, l = S(28), S(3)
    for _, p in ipairs({ { x, y, 1, 1 }, { x + fw, y, -1, 1 }, { x, y + fh, 1, -1 }, { x + fw, y + fh, -1, -1 } }) do
        H.Rect(p[3] > 0 and p[1] or p[1] - c, p[4] > 0 and p[2] or p[2] - l, c, l, C.Blanc, 230)
        H.Rect(p[3] > 0 and p[1] or p[1] - l, p[4] > 0 and p[2] or p[2] - c, l, c, C.Blanc, 230)
    end
    H.Rond(sw / 2, sh / 2, S(3), C.Blanc, 200)
    H.Rond(x + S(22), y + S(22), S(6), C.Rouge, 150 + 105 * math.abs(math.sin(RealTime() * 3)))
    H.Texte("PHOTO · " .. A.numero, P.Gras, x + S(36), y + S(22) - U.LH.Gras / 2, C.Blanc)
    H.Texte("Zoom " .. math.floor(70 / A.fov * 10 + 0.5) / 10 .. "×", P.Gras, x + fw - S(16), y + S(22) - U.LH.Gras / 2, C.Blanc, 255, 2)
    local aide = "Clic gauche : photographier   ·   Molette : zoom   ·   Clic droit : annuler"
    local aw = H.Largeur(aide, P.Texte) + S(32)
    H.Boite((sw - aw) / 2, y + fh + S(14), aw, S(34), S(17), { 11, 20, 40 }, 220)
    H.Texte(aide, P.Texte, sw / 2, y + fh + S(14) + (S(34) - LH.Texte) / 2, C.Texte, 255, 1)
end)

---------------------------------------------------------------- présentation OPJ (repère vers l'accueil)
local presentation
LPPolice.Recu.pj_presentation = function(d)
    presentation = { pos = Vector(tonumber(d.x) or 0, tonumber(d.y) or 0, tonumber(d.z) or 0), par = d.par or "?", n = d.n or 1, fin = CurTime() + 90 }
    surface.PlaySound("buttons/blip1.wav")
end
hook.Add("HUDPaint", "LPPolice.PJPresentation", function()
    if not presentation then return end
    if CurTime() > presentation.fin or not LPPolice.EstPJ(LocalPlayer()) then presentation = nil return end
    local pos = presentation.pos
    local dist = LocalPlayer():GetPos():Distance(pos)
    if dist < 250 then presentation = nil return end
    local ec = (pos + Vector(0, 0, 60)):ToScreen()
    if not ec.visible then return end
    local P = U.P
    local x, y = math.Clamp(ec.x, S(80), ScrW() - S(80)), math.Clamp(ec.y, S(80), ScrH() - S(80))
    H.Rond(x, y, S(14), C.RougeF, 230)
    H.Icone("police", x, y, S(14), C.RougeC)
    H.Texte("Présentation OPJ · " .. math.floor(dist / 52.5) .. " m", P.Gras, x, y + S(20), C.Texte, 255, 1)
    H.Texte(presentation.par .. " · " .. presentation.n .. " personne(s)", P.Petit, x, y + S(20) + U.LH.Gras, C.Gris, 255, 1)
end)

---------------------------------------------------------------- page « Enquêtes »
-- bloc de texte (titre + texte multi-lignes)
local function bloc(titre, texte, vide, couleur)
    local P, LH = U.P, U.LH
    local l = vgui.Create("DPanel")
    l:Dock(TOP)
    l:DockMargin(0, 0, S(6), S(10))
    l.Paint = function(self, w, h)
        O.carte(0, 0, w, h)
        H.Texte(titre, P.Label, S(16), S(14), C.Doux)
        local ls = self.lignes or {}
        if #ls == 0 then H.Texte(vide or "—", P.Texte, S(16), S(14) + LH.Label + S(6), C.Doux) end
        for i, t in ipairs(ls) do H.Texte(t, P.Texte, S(16), S(14) + LH.Label + S(6) + (i - 1) * (LH.Texte + S(3)), couleur or C.Texte) end
    end
    l.PerformLayout = function(self, w)
        self.lignes = (texte and texte ~= "") and lignes(texte, P.Texte, w - S(32), 40) or {}
        self:SetTall(S(14) + LH.Label + S(6) + math.max(1, #self.lignes) * (LH.Texte + S(3)) + S(14))
    end
    return l
end

-- rangée de choix (pastilles) : options = { "A", "B" } ; sel() → index ; choisir(i)
local function choix(parent, options, sel, choisir, couleurs)
    local P, LH = U.P, U.LH
    local r = vgui.Create("EditablePanel", parent)
    local x = 0
    for i, nom in ipairs(options) do
        local b = vgui.Create("DButton", r)
        b:SetText("")
        local bw = H.Largeur(nom, P.Gras) + S(28)
        b:SetPos(x, 0)
        b:SetSize(bw, S(30))
        x = x + bw + S(6)
        b.v = 0
        b.Paint = function(self, w, h)
            self.v = U.Approche(self.v, sel() == i and 1 or (self:IsHovered() and 0.3 or 0), 14)
            local fond = couleurs and couleurs[i] and couleurs[i].fond or C.Bleu
            local tc = couleurs and couleurs[i] and couleurs[i].texte or C.Blanc
            H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, fond, self.v))
            H.Texte(nom, P.Gras, w / 2, (h - LH.Gras) / 2, H.Melange(C.Gris, tc, self.v), 255, 1)
        end
        b.DoClick = function() choisir(i) surface.PlaySound("ui/buttonclick.wav") end
    end
    r.largeur = x
    return r
end

local function pageEnquetes(p)
    local P, LH = U.P, U.LH
    local e = { filtre = "", statut = 0 }
    local gW = S(330)
    local logo = U.Mat(CP.Logo or "lp_police/pj_logo.png")
    p.Paint = function(self, w)
        if logo then U.Image(logo, 0, S(2), S(44), S(44)) end
        local P2 = U.P
        local x0 = logo and S(56) or 0
        H.Texte("Enquêtes", P2.Titre, x0, 0, C.Texte)
        H.Texte("Police judiciaire · dossiers d'enquête · officiers et Chef PJ", P2.Petit, x0, U.LH.Titre + S(2), C.Gris)
    end

    local function recharger() envoyer(0, function() net.WriteString(e.filtre) net.WriteUInt(e.statut, 3) end) end

    local nouveau = U.Bouton(p, "+ Nouveau dossier", "primaire", function() p:Formulaire() end)
    local champ = U.Champ(p, "Titre, nom, enquêteur…")
    champ:SetPos(0, S(58))
    champ.OnChange = function(self) self.attente = RealTime() + 0.45 end
    champ.Think = function(self)
        if self.attente and RealTime() > self.attente then
            self.attente = nil
            e.filtre = string.Trim(self:GetText())
            recharger()
        end
    end
    local onglets = vgui.Create("EditablePanel", p)
    onglets:SetPos(0, S(106))
    onglets:SetTall(S(32))
    for _, o in ipairs({ { 0, "En cours" }, { 3, "Transmis" }, { 4, "Classés" }, { 7, "Tous" } }) do
        local b = vgui.Create("DButton", onglets)
        b:SetText("")
        b:Dock(LEFT) b:DockMargin(0, 0, S(6), 0)
        b:SetWide(H.Largeur(o[2], P.Gras) + S(24))
        b.v = 0
        b.Paint = function(self, w, h)
            self.v = U.Approche(self.v, e.statut == o[1] and 1 or (self:IsHovered() and 0.25 or 0), 14)
            H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, C.Blanc, self.v * 0.92))
            H.Texte(o[2], P.Gras, w / 2, (h - LH.Gras) / 2, H.Melange(C.Gris, { 17, 17, 17 }, self.v), 255, 1)
        end
        b.DoClick = function() e.statut = o[1] recharger() surface.PlaySound("ui/buttonclick.wav") end
    end
    local liste = U.Defilement(p)
    liste:SetPos(0, S(148))
    local droite = vgui.Create("EditablePanel", p)
    p.PerformLayout = function(self, w, h)
        nouveau:SetPos(w - S(190), S(4))
        nouveau:SetSize(S(190), S(38))
        champ:SetSize(gW, S(40))
        onglets:SetWide(gW)
        liste:SetSize(gW, h - S(148))
        droite:SetPos(gW + S(16), S(58))
        droite:SetSize(w - gW - S(16), h - S(58))
    end

    ---------------------------------------------------------------- liste
    local function remplir(d)
        liste:Clear()
        local choisi = T.donnees.pj_dossier and T.donnees.pj_dossier.id
        for i, f in ipairs(d.liste or {}) do
            local b = liste:Add("DButton")
            b:SetText("")
            b:Dock(TOP)
            b:SetTall(S(62))
            b:DockMargin(0, 0, S(6), S(6))
            b.v = 0
            U.Echelonner(b, i)
            b.Paint = function(self, w, h)
                local pr = U.Progression(self)
                local a, dx = 255 * pr, (1 - pr) * S(12)
                self.v = U.Approche(self.v, choisi == f.id and 1 or (self:IsHovered() and 0.4 or 0), 14)
                H.BoiteBord(dx, 0, w - dx, h, S(12), H.Melange(C.Carte, C.Actif, self.v), choisi == f.id and C.Bleu or C.Bord, a)
                H.Texte(H.Couper(f.titre, P.Gras, w - dx - S(110)), P.Gras, dx + S(14), S(12), C.Texte, a)
                H.Texte(H.Couper(PJ.Numero(f.id) .. " · " .. typeNom(f.type) .. " · " .. U.Date(f.d), P.Petit, w - dx - S(28)), P.Petit,
                    dx + S(14), S(12) + LH.Gras + S(4), C.Gris, a)
                local st = statut(f.statut)
                U.Pastille(st.nom, w - S(12) - H.Largeur(st.nom, P.Label) - S(16), S(12), st.fond, st.texte, a)
            end
            b.DoClick = function() envoyer(1, function() net.WriteUInt(f.id, 32) end) surface.PlaySound("ui/buttonclick.wav") end
        end
        if #(d.liste or {}) == 0 then
            local v = liste:Add("DPanel") v:Dock(TOP) v:SetTall(S(50))
            v.Paint = function() H.Texte("Aucun dossier.", P.Texte, 0, S(14), C.Doux) end
        end
    end

    local function vide()
        droite:Clear()
        p.dossier, p.mode = nil, nil
        local v = vgui.Create("DPanel", droite)
        v:Dock(FILL)
        v.Paint = function(_, w, h)
            H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
            if logo then U.Image(logo, w / 2 - S(48), h / 2 - S(120), S(96), S(96), 90) end
            H.Texte("Choisis un dossier, ou « + Nouveau dossier ».", P.Texte, w / 2, h / 2 + S(4), C.Gris, 255, 1)
            H.Texte("Notes, auditions et photos sont visibles des officiers et du Chef PJ.", P.Petit, w / 2, h / 2 + S(4) + LH.Texte + S(6), C.Doux, 255, 1)
        end
    end

    ---------------------------------------------------------------- visionneuse de photo
    local function visionneuse(d, ph)
        local v = vgui.Create("EditablePanel", p)
        v:SetPos(0, 0)
        v:SetSize(p:GetWide(), p:GetTall())
        v.t0 = RealTime()
        v.OnMousePressed = function(self) self:Remove() end
        v.Paint = function(self, w, h)
            local a = 255 * U.Sortie((RealTime() - self.t0) / 0.2)
            H.Boite(0, 0, w, h, S(16), { 8, 10, 15 }, a * 0.96)
            local m = PJ.PhotoMat(ph)
            local iw = math.min(w - S(40), (h - S(130)) * 16 / 9)
            local ih = iw * 9 / 16
            local ix, iy = (w - iw) / 2, S(20)
            if m then U.Image(m, ix, iy, iw, ih, a) else
                H.Boite(ix, iy, iw, ih, S(10), C.Carte, a)
                O.chargement(w, iy * 2 + ih)
            end
            H.Texte(ph.leg ~= "" and ph.leg or "Sans légende", P.Moyen, ix, iy + ih + S(12), C.Texte, a)
            H.Texte("Prise par " .. ph.a .. " · " .. os.date("%d/%m/%Y à %H:%M", ph.d or 0) .. " · " .. math.floor((ph.taille or 0) / 1024) .. " Ko",
                P.Petit, ix, iy + ih + S(12) + LH.Moyen + S(4), C.Gris, a)
        end
        local fermer = U.Bouton(v, "Fermer", "neutre", function() v:Remove() end)
        local leg = U.Bouton(v, "Légende", "fantome", function()
            local ouvrirDialogue = LPHud and LPHud.DemanderTexte or Derma_StringRequest
            ouvrirDialogue("Légende", "Nouvelle légende de la photo", ph.leg or "", function(t)
                envoyer(10, function() net.WriteUInt(ph.id, 32) net.WriteString(string.sub(string.Trim(t or ""), 1, CP.Max.Legende)) end)
                v:Remove()
            end, nil, "Enregistrer", "Annuler")
        end)
        local sup = U.Bouton(v, "Supprimer", "danger", function()
            local ouvrirDialogue = LPHud and LPHud.Confirmer or Derma_Query
            ouvrirDialogue("Supprimer définitivement cette photo du dossier " .. d.numero .. " ?", "Supprimer la photo",
                "Supprimer", function() envoyer(9, function() net.WriteUInt(ph.id, 32) end) if IsValid(v) then v:Remove() end end, "Annuler")
        end)
        v.PerformLayout = function(self, w, h)
            fermer:SetPos(w - S(20) - S(110), h - S(58)) fermer:SetSize(S(110), S(38))
            leg:SetPos(w - S(20) - S(110) - S(8) - S(110), h - S(58)) leg:SetSize(S(110), S(38))
            sup:SetPos(S(20), h - S(58)) sup:SetSize(S(120), S(38))
        end
    end

    ---------------------------------------------------------------- dossier
    function p:Dossier(d)
        droite:Clear()
        self.dossier = d
        self.mode = "dossier"
        local recu = RealTime()
        local st = statut(d.statut)
        local haut = vgui.Create("EditablePanel", droite)
        haut:Dock(TOP)
        haut:SetTall(S(128))
        haut.Paint = function(_, w, h)
            local a = 255 * U.Sortie((RealTime() - recu) / 0.3)
            H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord, a)
            local x = S(18)
            if logo then U.Image(logo, S(18), S(20), S(64), S(64), a) x = S(98) end
            local px = x
            px = px + U.Pastille(d.numero, px, S(20), C.Champ, C.BleuC, a) + S(6)
            px = px + U.Pastille(typeNom(d.type), px, S(20), C.Champ, C.Gris, a) + S(6)
            U.Pastille(st.nom, px, S(20), st.fond, st.texte, a)
            H.Texte(H.Couper(d.titre, P.Grand, w - x - S(16)), P.Grand, x, S(46), C.Texte, a)
            local sous = "Ouvert le " .. os.date("%d/%m/%Y", d.dc or 0) .. " par " .. (d.auteur ~= "" and d.auteur or "?")
                .. " · mis à jour le " .. os.date("%d/%m à %H:%M", d.dm or 0)
            H.Texte(H.Couper(sous, P.Petit, w - x - S(16)), P.Petit, x, S(46) + LH.Grand + S(4), C.Gris, a)
            H.Texte(H.Couper("Enquêteurs : " .. (d.enqueteurs ~= "" and d.enqueteurs or "—"), P.Petit, w - x - S(16)), P.Petit, x,
                S(46) + LH.Grand + S(4) + LH.Petit + S(4), C.BleuC, a)
        end
        local barre = vgui.Create("EditablePanel", droite)
        barre:Dock(TOP)
        barre:DockMargin(0, S(10), 0, S(10))
        barre:SetTall(S(38))
        local bx = 0
        local function bouton(texte, style, fn)
            local b = U.Bouton(barre, texte, style, fn)
            local bw = H.Largeur(texte, P.Bouton) + S(30)
            b:SetPos(bx, 0)
            b:SetSize(bw, S(38))
            bx = bx + bw + S(8)
            return b
        end
        bouton("Note", "neutre", function() p:Entree(d, 1) end)
        bouton("Audition (PV)", "neutre", function() p:Entree(d, 2) end)
        bouton("Lier une personne", "neutre", function() p:Lier(d) end)
        local bp = bouton("Prendre une photo", "primaire", function()
            if #(d.photos or {}) >= CPh.Max then return H.Notifier("Ce dossier a déjà " .. CPh.Max .. " photos.", 1) end
            PJ.Appareil(d.id, d.numero)
        end)
        bp:SetActif(#(d.photos or {}) < CPh.Max)
        bouton("Modifier", "fantome", function() p:Formulaire(d) end)

        local defil = U.Defilement(droite)
        defil:Dock(FILL)
        defil:AddItem(bloc("RÉSUMÉ DES FAITS", d.resume, "Pas encore de résumé : « Modifier » pour en écrire un."))

        -- personnes liées
        local pers = vgui.Create("DPanel")
        pers:Dock(TOP)
        pers:DockMargin(0, 0, S(6), S(10))
        local nP = #(d.personnes or {})
        pers:SetTall(S(14) + LH.Label + S(10) + math.max(1, nP) * S(40) + S(8))
        pers.Paint = function(_, w, h)
            O.carte(0, 0, w, h)
            H.Texte("PERSONNES LIÉES (" .. nP .. ")", P.Label, S(16), S(14), C.Doux)
            if nP == 0 then H.Texte("Aucune personne liée.", P.Texte, S(16), S(14) + LH.Label + S(12), C.Doux) end
        end
        for i, x in ipairs(d.personnes or {}) do
            local l = vgui.Create("EditablePanel", pers)
            l:SetPos(S(10), S(14) + LH.Label + S(10) + (i - 1) * S(40))
            l:SetTall(S(36))
            l.Paint = function(self, w, h)
                if self:IsHovered() or self:IsChildHovered() then H.Boite(0, 0, w, h, S(8), C.Actif) end
                local role = CP.Roles[x.role] or "?"
                local rw = U.Pastille(role, S(6), (h - S(22)) / 2, ROLE_COUL[x.role] or C.Champ, ROLE_TEXTE[x.role] or C.Gris)
                local tx = S(6) + math.max(rw, S(96)) + S(10)
                H.Texte(H.Couper(x.nom, P.Gras, w * 0.4), P.Gras, tx, (h - LH.Gras) / 2 - (x.prec ~= "" and S(7) or 0), C.Texte)
                if x.prec ~= "" then H.Texte(H.Couper(x.prec, P.Petit, w - tx - S(220)), P.Petit, tx, (h - LH.Gras) / 2 + LH.Gras - S(6), C.Gris) end
                if x.fpr then U.Pastille("FPR " .. x.fpr, w - S(300), (h - S(22)) / 2, C.RougeF, C.RougeC) end
                if x.enLigne then H.Rond(tx - S(6), h / 2, S(3), C.Vert) end
            end
            if x.perso > 0 then
                local fb = U.Bouton(l, "Fiche", "fantome", function()
                    U.Requete(3, function() net.WriteUInt(x.perso, 32) end)
                end)
                fb.place = 1
            end
            local rb = U.Bouton(l, "Retirer", "fantome", function()
                local ouvrirDialogue = LPHud and LPHud.Confirmer or Derma_Query
                ouvrirDialogue("Retirer " .. x.nom .. " du dossier ?", "Personne liée", "Retirer", function()
                    envoyer(6, function() net.WriteUInt(d.id, 32) net.WriteUInt(x.id, 32) end)
                end, "Annuler")
            end)
            l.PerformLayout = function(self, w, h)
                for _, c in ipairs(self:GetChildren()) do
                    c:SetSize(S(84), S(28))
                    c:SetPos(c.place == 1 and (w - S(180)) or (w - S(90)), (h - S(28)) / 2)
                end
            end
            pers.PerformLayout = function(self, w) for _, c in ipairs(self:GetChildren()) do c:SetWide(w - S(20)) end end
        end
        defil:AddItem(pers)

        -- photos
        local nPh = #(d.photos or {})
        local ph = vgui.Create("DPanel")
        ph:Dock(TOP)
        ph:DockMargin(0, 0, S(6), S(10))
        ph.Paint = function(_, w, h)
            O.carte(0, 0, w, h)
            H.Texte("PHOTOS (" .. nPh .. " / " .. CPh.Max .. ")", P.Label, S(16), S(14), C.Doux)
            if nPh == 0 then H.Texte("Aucune photo : « Prendre une photo » ferme la tablette et ouvre l'appareil.", P.Texte, S(16), S(14) + LH.Label + S(12), C.Doux) end
        end
        local vignettes = {}
        for _, photo in ipairs(d.photos or {}) do
            local b = vgui.Create("DButton", ph)
            b:SetText("")
            b.v = 0
            b.Paint = function(self, w, h)
                self.v = U.Approche(self.v, self:IsHovered() and 1 or 0, 14)
                H.Boite(0, 0, w, h, S(8), H.Melange(C.Bord, C.Bleu, self.v))
                local m = PJ.PhotoMat(photo)
                if m then U.Image(m, 2, 2, w - 4, h - 4) else
                    H.Boite(2, 2, w - 4, h - 4, S(7), C.Champ)
                    H.Icone("camera", w / 2, h / 2, S(18), C.Doux)
                end
                if photo.leg ~= "" then
                    H.Rect(2, h - S(22), w - 4, S(20), { 0, 0, 0 }, 170)
                    H.Texte(H.Couper(photo.leg, P.Petit, w - S(12)), P.Petit, S(6), h - S(21), C.Texte)
                end
            end
            b.DoClick = function() visionneuse(d, photo) surface.PlaySound("ui/buttonclick.wav") end
            vignettes[#vignettes + 1] = b
        end
        ph.PerformLayout = function(self, w)
            local col = 4
            local vw = math.floor((w - S(32) - (col - 1) * S(8)) / col)
            local vh = math.floor(vw * 9 / 16)
            for i, b in ipairs(vignettes) do
                local c, r = (i - 1) % col, math.floor((i - 1) / col)
                b:SetPos(S(16) + c * (vw + S(8)), S(14) + LH.Label + S(10) + r * (vh + S(8)))
                b:SetSize(vw, vh)
            end
            local rangs = math.max(1, math.ceil(#vignettes / col))
            self:SetTall(S(14) + LH.Label + S(10) + (#vignettes > 0 and (rangs * (vh + S(8))) or (LH.Texte + S(8))) + S(8))
        end
        defil:AddItem(ph)

        -- chronologie (notes, PV, événements), du plus récent au plus ancien
        local parPers = {}
        for _, x in ipairs(d.personnes or {}) do parPers[x.id] = x.nom end
        local chrono = vgui.Create("DPanel")
        chrono:Dock(TOP)
        chrono:DockMargin(0, 0, S(6), S(10))
        chrono.PerformLayout = function(self, w)
            self.l = {}
            local hT = S(14) + LH.Label + S(10)
            for _, en in ipairs(d.entrees or {}) do
                local ls = lignes(en.t, en.type == 3 and P.Petit or P.Texte, w - S(150), 30)
                local hh = (en.type == 3 and 0 or (LH.Gras + S(4))) + #ls * ((en.type == 3 and LH.Petit or LH.Texte) + S(3)) + S(12)
                self.l[#self.l + 1] = { en = en, ls = ls, h = hh }
                hT = hT + hh
            end
            self:SetTall(math.max(hT + S(8), S(70)))
        end
        chrono.Paint = function(self, w, h)
            O.carte(0, 0, w, h)
            H.Texte("CHRONOLOGIE", P.Label, S(16), S(14), C.Doux)
            local y = S(14) + LH.Label + S(10)
            if #(self.l or {}) == 0 then H.Texte("Rien pour l'instant.", P.Texte, S(16), y, C.Doux) end
            for _, it in ipairs(self.l or {}) do
                local en = it.en
                H.Texte(os.date("%d/%m %H:%M", en.d or 0), P.Petit, S(16), y + S(2), C.Doux)
                local x = S(130)
                if en.type == 3 then
                    for i, t in ipairs(it.ls) do H.Texte(t, P.Petit, x, y + (i - 1) * (LH.Petit + S(3)) + S(2), C.Gris) end
                else
                    local titre = en.type == 2 and ("PROCÈS-VERBAL D'AUDITION" .. (parPers[en.pers] and (" · " .. parPers[en.pers]) or "")) or "NOTE"
                    H.Texte(titre, P.Label, x, y + S(3), en.type == 2 and C.Ambre or C.BleuC)
                    H.Texte(H.Couper(en.a, P.Petit, w - x - H.Largeur(titre, P.Label) - S(40)), P.Petit, w - S(16), y + S(2), C.Doux, 255, 2)
                    for i, t in ipairs(it.ls) do H.Texte(t, P.Texte, x, y + LH.Gras + S(4) + (i - 1) * (LH.Texte + S(3)), C.Texte) end
                    H.Rect(x - S(10), y + S(2), S(2), it.h - S(14), en.type == 2 and C.Ambre or C.Bleu, 160)
                end
                y = y + it.h
            end
        end
        defil:AddItem(chrono)
    end

    ---------------------------------------------------------------- formulaire : dossier (nouveau ou modification)
    function p:Formulaire(d)
        droite:Clear()
        self.mode = "formulaire"
        local modif = d ~= nil
        local f = { type = d and d.type or 1, statut = d and d.statut or 1 }
        local cadre = vgui.Create("EditablePanel", droite)
        cadre:Dock(FILL)
        cadre.Paint = function(_, w, h)
            H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
            H.Texte(modif and ("Modifier " .. d.numero) or "Nouveau dossier", P.Moyen, S(20), S(18), C.Texte)
            H.Texte("TITRE", P.Label, S(20), S(58), C.Doux)
            H.Texte("TYPE D'AFFAIRE", P.Label, S(20), S(122), C.Doux)
            if modif then H.Texte("STATUT", P.Label, S(20), S(226), C.Doux) end
            H.Texte("ENQUÊTEURS", P.Label, S(20), modif and S(290) or S(226), C.Doux)
            H.Texte("RÉSUMÉ DES FAITS", P.Label, S(20), modif and S(354) or S(290), C.Doux)
        end
        local titre = U.Champ(cadre, "Ex. braquage de la bijouterie, rue de Rivoli")
        local types = choix(cadre, CP.Types, function() return f.type end, function(i) f.type = i end)
        local statuts
        if modif then
            local cs = {}
            for i, s in ipairs(CP.Statuts) do cs[i] = { fond = s.fond, texte = s.texte } end
            local noms = {}
            for i, s in ipairs(CP.Statuts) do noms[i] = s.nom end
            statuts = choix(cadre, noms, function() return f.statut end, function(i) f.statut = i end, cs)
        end
        local enq = U.Champ(cadre, "Noms des enquêteurs (ex. Lt Martin, BC Durand)")
        local resume = U.Champ(cadre, "Ce qui s'est passé, où, quand, ce qu'on sait…", true)
        if modif then titre:SetText(d.titre) enq:SetText(d.enqueteurs or "") resume:SetText(d.resume or "") end
        local ok = U.Bouton(cadre, modif and "Enregistrer" or "Ouvrir le dossier", "primaire", function()
            local t = string.Trim(titre:GetText())
            if t == "" then return H.Notifier("Donne un titre au dossier.", 1) end
            local M = CP.Max
            if modif then
                envoyer(3, function()
                    net.WriteUInt(d.id, 32) net.WriteString(string.sub(t, 1, M.Titre * 2)) net.WriteUInt(f.type, 4) net.WriteUInt(f.statut, 3)
                    net.WriteString(string.sub(resume:GetText(), 1, M.Resume * 2)) net.WriteString(string.sub(enq:GetText(), 1, M.Enqueteurs * 2))
                end)
            else
                envoyer(2, function()
                    net.WriteString(string.sub(t, 1, M.Titre * 2)) net.WriteUInt(f.type, 4) net.WriteString(string.sub(resume:GetText(), 1, M.Resume * 2))
                end)
            end
        end)
        local annuler = U.Bouton(cadre, "Annuler", "fantome", function() if modif then p:Dossier(d) else vide() end end)
        if not modif then enq:SetVisible(false) end
        cadre.PerformLayout = function(_, w, h)
            titre:SetPos(S(20), S(76)) titre:SetSize(w - S(40), S(36))
            types:SetPos(S(20), S(140)) types:SetSize(w - S(40), S(76))
            -- les types passent à la ligne si besoin
            local x, y = 0, 0
            for _, b in ipairs(types:GetChildren()) do
                if x > 0 and x + b:GetWide() > w - S(40) then x, y = 0, y + S(36) end
                b:SetPos(x, y) x = x + b:GetWide() + S(6)
            end
            local yE = S(244)
            if statuts then statuts:SetPos(S(20), S(244)) statuts:SetSize(w - S(40), S(32)) yE = S(308) end
            enq:SetPos(S(20), yE) enq:SetSize(w - S(40), S(36))
            local yR = modif and S(372) or S(308)
            resume:SetPos(S(20), yR) resume:SetSize(w - S(40), math.max(S(80), h - yR - S(80)))
            ok:SetPos(w - S(20) - S(190), h - S(62)) ok:SetSize(S(190), S(40))
            annuler:SetPos(w - S(20) - S(190) - S(10) - S(120), h - S(62)) annuler:SetSize(S(120), S(40))
        end
    end

    ---------------------------------------------------------------- formulaire : note ou PV d'audition
    function p:Entree(d, typ)
        droite:Clear()
        self.mode = "formulaire"
        local f = { pers = 0 }
        local cadre = vgui.Create("EditablePanel", droite)
        cadre:Dock(FILL)
        cadre.Paint = function(_, w, h)
            H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
            H.Texte((typ == 2 and "Procès-verbal d'audition · " or "Note d'enquête · ") .. d.numero, P.Moyen, S(20), S(18), C.Texte)
            if typ == 2 then
                H.Texte("PERSONNE ENTENDUE", P.Label, S(20), S(58), C.Doux)
                if #(d.personnes or {}) == 0 then H.Texte("Aucune personne liée : « Lier une personne » d'abord, ou audition sans nom.", P.Petit, S(20), S(78), C.Ambre) end
            end
            H.Texte(typ == 2 and "DÉCLARATIONS (questions, réponses)" or "TEXTE", P.Label, S(20), typ == 2 and S(126) or S(58), C.Doux)
        end
        local sel
        if typ == 2 and #(d.personnes or {}) > 0 then
            local noms = {}
            for i, x in ipairs(d.personnes) do noms[i] = x.nom end
            sel = choix(cadre, noms, function()
                for i, x in ipairs(d.personnes) do if x.id == f.pers then return i end end
                return 0
            end, function(i) f.pers = d.personnes[i].id end)
        end
        local texte = U.Champ(cadre, typ == 2 and "Q : Où étiez-vous hier vers 21 h ?\nR : …" or "Constatations, pistes, renseignements…", true)
        local ok = U.Bouton(cadre, "Ajouter au dossier", "primaire", function()
            local t = string.Trim(texte:GetText())
            if t == "" then return H.Notifier("Le texte est vide.", 1) end
            envoyer(4, function()
                net.WriteUInt(d.id, 32) net.WriteUInt(typ, 2) net.WriteUInt(f.pers, 32) net.WriteString(string.sub(t, 1, CP.Max.Note * 2))
            end)
        end)
        local annuler = U.Bouton(cadre, "Annuler", "fantome", function() p:Dossier(d) end)
        cadre.PerformLayout = function(_, w, h)
            local y = S(76)
            if sel then sel:SetPos(S(20), S(76)) sel:SetSize(w - S(40), S(40)) end
            if typ == 2 then y = S(144) end
            texte:SetPos(S(20), y) texte:SetSize(w - S(40), h - y - S(80))
            ok:SetPos(w - S(20) - S(190), h - S(62)) ok:SetSize(S(190), S(40))
            annuler:SetPos(w - S(20) - S(190) - S(10) - S(120), h - S(62)) annuler:SetSize(S(120), S(40))
        end
        texte:RequestFocus()
    end

    ---------------------------------------------------------------- formulaire : lier une personne
    function p:Lier(d)
        droite:Clear()
        self.mode = "formulaire"
        local f = { perso = 0, nomPerso = "", libre = false, role = 1 }
        self.lier = f
        local cadre = vgui.Create("EditablePanel", droite)
        cadre:Dock(FILL)
        cadre.Paint = function(_, w, h)
            H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
            H.Texte("Lier une personne · " .. d.numero, P.Moyen, S(20), S(18), C.Texte)
            H.Texte("PERSONNE", P.Label, S(20), S(58), C.Doux)
            if f.perso > 0 and not f.libre then H.Texte("Sélection : " .. f.nomPerso .. "  (#" .. f.perso .. ")", P.Gras, S(20), S(138), C.VertC) end
            H.Texte("RÔLE DANS L'AFFAIRE", P.Label, S(20), S(176), C.Doux)
            H.Texte("PRÉCISION (facultatif)", P.Label, S(20), S(244), C.Doux)
        end
        local rech = U.Champ(cadre, "Chercher la personne (nom ou prénom)…")
        local nomLibre = U.Champ(cadre, "Individu non identifié : description courte")
        nomLibre:SetVisible(false)
        local resultats = vgui.Create("EditablePanel", cadre)
        local bascule = U.Bouton(cadre, "Non identifié", "fantome", function(b)
            f.libre = not f.libre
            b.texte = f.libre and "Personne connue" or "Non identifié"
            rech:SetVisible(not f.libre) nomLibre:SetVisible(f.libre) resultats:SetVisible(not f.libre)
        end)
        rech.OnChange = function(s) s.attente = RealTime() + 0.45 end
        rech.Think = function(s)
            if s.attente and RealTime() > s.attente then
                s.attente = nil
                local t = string.Trim(s:GetText())
                if #t >= 2 then envoyer(7, function() net.WriteString(t) end) end
            end
        end
        self.MajRecherche = function(r)
            if not IsValid(resultats) then return end
            resultats:Clear()
            local bx = 0
            for i, x in ipairs(r.resultats or {}) do
                if i > 5 then break end
                local b = U.Bouton(resultats, x.nom, "neutre", function() f.perso, f.nomPerso = x.id, x.nom resultats:Clear() end)
                local bw = H.Largeur(x.nom, P.Bouton) + S(28)
                b:SetPos(bx, 0) b:SetSize(bw, S(30))
                bx = bx + bw + S(6)
            end
        end
        local cr = {}
        for i in ipairs(CP.Roles) do cr[i] = { fond = ROLE_COUL[i] or C.Bleu, texte = ROLE_TEXTE[i] or C.Blanc } end
        local roles = choix(cadre, CP.Roles, function() return f.role end, function(i) f.role = i end, cr)
        local prec = U.Champ(cadre, "Ex. conducteur du véhicule, a reconnu les faits, a vu le suspect s'enfuir…")
        local ok = U.Bouton(cadre, "Lier au dossier", "primaire", function()
            local persoId = f.libre and 0 or f.perso
            local nom = f.libre and string.Trim(nomLibre:GetText()) or ""
            if persoId == 0 and nom == "" then return H.Notifier("Choisis la personne, ou décris l'individu non identifié.", 1) end
            envoyer(5, function()
                net.WriteUInt(d.id, 32) net.WriteUInt(persoId, 32) net.WriteString(string.sub(nom, 1, CP.Max.Nom * 2)) net.WriteUInt(f.role, 3)
                net.WriteString(string.sub(prec:GetText(), 1, CP.Max.Precision * 2))
            end)
        end)
        local annuler = U.Bouton(cadre, "Annuler", "fantome", function() self.lier = nil p:Dossier(d) end)
        cadre.PerformLayout = function(_, w, h)
            rech:SetPos(S(20), S(76)) rech:SetSize(w - S(40) - S(170), S(36))
            nomLibre:SetPos(S(20), S(76)) nomLibre:SetSize(w - S(40) - S(170), S(36))
            bascule:SetPos(w - S(20) - S(160), S(76)) bascule:SetSize(S(160), S(36))
            resultats:SetPos(S(20), S(120)) resultats:SetSize(w - S(40), S(32))
            roles:SetPos(S(20), S(194)) roles:SetSize(w - S(40), S(32))
            prec:SetPos(S(20), S(262)) prec:SetSize(w - S(40), S(36))
            ok:SetPos(w - S(20) - S(190), h - S(62)) ok:SetSize(S(190), S(40))
            annuler:SetPos(w - S(20) - S(190) - S(10) - S(120), h - S(62)) annuler:SetSize(S(120), S(40))
        end
    end

    p.Maj = function(self, typ)
        if typ == "pj_liste" then remplir(T.donnees.pj_liste)
        elseif typ == "pj_dossier" then
            self.lier, self.MajRecherche = nil, nil
            self:Dossier(T.donnees.pj_dossier)
            if T.donnees.pj_liste then remplir(T.donnees.pj_liste) end
        elseif typ == "pj_recherche" and self.MajRecherche then self.MajRecherche(T.donnees.pj_recherche)
        elseif typ == "pj_maj" then
            recharger()
            -- dossier affiché modifié par un collègue : rechargé, sauf si un formulaire est ouvert
            local id = T.donnees.pj_maj and T.donnees.pj_maj.id or 0
            local aff = self.dossier
            if aff and id == aff.id and self.mode == "dossier" then envoyer(1, function() net.WriteUInt(id, 32) end) end
        end
    end

    vide()
    recharger()
    if T.pjOuvrir then
        local id = T.pjOuvrir
        T.pjOuvrir = nil
        timer.Simple(0.4, function() envoyer(1, function() net.WriteUInt(id, 32) end) end)
    end
end

T.Constructeurs.enquetes = pageEnquetes

for _, typ in ipairs({ "pj_liste", "pj_dossier", "pj_recherche", "pj_maj" }) do
    LPPolice.Recu[typ] = function(d)
        T.donnees[typ] = d
        if IsValid(T.panneau) and T.panneau.Maj and T.page == "enquetes" then T.panneau:Maj(typ) end
    end
end

