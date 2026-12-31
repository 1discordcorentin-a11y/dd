-- oink.industries
-- lua source: addons/lp_telephone/lua/lp_telephone/cl_urgences.lua
--[[-------------------------------------------------------------------------
    lp_telephone : urgences 17 / 18 (CLIENT) — v1.3
      Appelant : appli Urgences (envoi + mes signalements), écran de suivi en direct.
      Intervenants en service (police, pompiers) : onglet Centrale dans l'appli,
      alertes à l'écran, repère 3D vers le lieu pris en charge.
      La tablette police (lp_police, page « Appels 17 ») lit les mêmes données :
        LPTel.Centrale = { service, liste = { … }, agents = { { uid, nom } } }
        LPTel.CentraleAction(action, ecrire)   hook LPTel_Centrale(donnees)
---------------------------------------------------------------------------]]
local cfg = LPTel.Config
local CU = cfg.Urgences
local OP, URG, CEN = LPTel.OP, LPTel.URG, LPTel.CENTRALE
local UI = LPTel.UI
local E = UI.Ecrans
local H = LPHud
local U, C, F = UI.U, UI.C, UI.F
local floor, min, max, sin = math.floor, math.min, math.max, math.sin
local Sortie, Ressort, Melange = UI.Sortie, UI.Ressort, UI.Melange

LPTel.Centrale = LPTel.Centrale or { service = "", liste = {}, agents = {} }
LPTel.MesUrg = LPTel.MesUrg or {}      -- [id] = signalement vu par l'appelant (mises à jour du serveur)
LPTel.Suivis = LPTel.Suivis or {}      -- [id] = true : repère affiché (intervenant)

local ETATS = { [URG.ENVOYE] = "Envoyé", [URG.PRIS] = "Pris en charge", [URG.SUR_PLACE] = "Sur place", [URG.CLOS] = "Clos" }
local function svc(id) return (LPTel.ServiceUrgence(id)) or CU.Services[1] end
local function titreSvc(id) local s = svc(id) return s.nom .. " · " .. s.numero end

---------------------------------------------------------------- distance et direction (intervenants)
local POINTS = { "est", "nord-est", "nord", "nord-ouest", "ouest", "sud-ouest", "sud", "sud-est" }
function LPTel.Distance(x, y, z)
    local lp = LocalPlayer()
    if not IsValid(lp) or not x then return "" end
    local d = Vector(x, y, z) - lp:GetPos()
    local m = d:Length() * 0.01905
    local a = math.deg(math.atan2(d.y, d.x)) % 360
    local dir = POINTS[floor(((a + 22.5) % 360) / 45) + 1]
    if m < 15 then return "ici" end
    return (m >= 1000 and string.format("%.1f km", m / 1000) or (floor(m / 5 + 0.5) * 5 .. " m")) .. " · " .. dir
end

---------------------------------------------------------------- réseau
local function lireJSON()
    local n = net.ReadUInt(16)
    if n == 0 then return {} end
    local s = util.Decompress(net.ReadData(n) or "")
    return (s and util.JSONToTable(s)) or {}
end

function LPTel.CentraleAction(action, ecrire)
    net.Start("LPTel.Centrale")
        net.WriteUInt(action, 3)
        if ecrire then ecrire() end
    net.SendToServer()
end

-- alertes à l'écran (intervenants) : { titre, texte, couleur, t }
local alertes = {}

local function majAppelant(v)
    local ancien = LPTel.MesUrg[v.id]
    LPTel.MesUrg[v.id] = v
    hook.Run("LPTel_Urgence", v, ancien)
    if not ancien then return end
    -- notification si l'écran de suivi de ce signalement n'est pas affiché
    local c = UI.Courant()
    if UI.Ouvert() and IsValid(c) and c.nom == "suivi" and c.params.id == v.id then return end
    local texte
    local nf, af = #(v.fil or {}), #(ancien.fil or {})
    if nf > af and v.fil[nf].s then texte = v.fil[nf].n .. " : " .. v.fil[nf].t
    elseif v.etat ~= ancien.etat then
        if v.etat == URG.PRIS then texte = "Pris en charge par " .. v.agent
        elseif v.etat == URG.SUR_PLACE then texte = "Les secours sont sur place."
        elseif v.etat == URG.CLOS then texte = "Signalement clos · " .. (LPTel.MOTIF[v.motif] or "") end
    end
    if not texte then return end
    if UI.Ouvert() then
        UI.Ile({ titre = titreSvc(v.service), texte = texte, icone = svc(v.service).icone, couleur = svc(v.service).couleur, duree = 5,
            clic = function()
                local t = LPTel.Actuel()
                if t and not t.verrouille then UI.Aller("suivi", { id = v.id }) end
            end })
        UI.Son("Toucher")
    else
        LPTel.Info(titreSvc(v.service) .. " · " .. texte)
    end
end

net.Receive("LPTel.Urg", function()
    local typ = net.ReadUInt(2)
    local d = lireJSON()
    if typ == 1 then return majAppelant(d) end
    if typ ~= 2 then return end
    d.liste, d.agents = d.liste or {}, d.agents or {}
    LPTel.Centrale = d
    local ids = {}
    for _, s in ipairs(d.liste) do ids[s.id] = true end
    for id in pairs(LPTel.Suivis) do if not ids[id] then LPTel.Suivis[id] = nil end end
    if (d.nouveau or 0) > 0 then
        for _, s in ipairs(d.liste) do
            if s.id == d.nouveau then
                local sv = svc(s.service)
                alertes[#alertes + 1] = { titre = "Appel " .. sv.numero .. " · " .. s.categorie, texte = s.texte, couleur = sv.couleur,
                    lieu = { s.x, s.y, s.z }, t = RealTime(), aide = s.service == "police" and "Tablette police → Appels 17" or "Téléphone → Urgences → Centrale" }
                surface.PlaySound("buttons/blip1.wav")
                timer.Simple(0.18, function() surface.PlaySound("buttons/blip1.wav") end)
            end
        end
        while #alertes > 3 do table.remove(alertes, 1) end
    end
    hook.Run("LPTel_Centrale", d)
end)

---------------------------------------------------------------- alertes et repères (HUD)
local function moi() local lp = LocalPlayer() return IsValid(lp) and lp:UserID() or -1 end

hook.Add("HUDPaint", "LPTel.Urgences", function()
    -- alertes en haut à droite, 9 s
    local t = RealTime()
    local y = U(110)
    local disposition = #alertes > 0 and LPHud and LPHud.Disposition
    if disposition then disposition.Debut("urgences", ScrW()-U(348), y, U(330), #alertes*U(88), 1, 0) end
    for i = #alertes, 1, -1 do
        local a = alertes[i]
        local age = t - a.t
        if age > 9 then table.remove(alertes, i)
        else
            local e = Ressort(age / 0.45) * (1 - Sortie((age - 8.6) / 0.4))
            local w, h = U(330), U(78)
            local x = ScrW() - w - U(18) + U(40) * (1 - e)
            UI.Ombre(x, y, w, h, U(18), 0.5 * e, U(4))
            UI.Boite(x, y, w, h, U(18), { 11, 20, 40 }, 235 * e)
            UI.Boite(x + U(4), y + U(18), U(6), h - 2 * U(18), U(3), a.couleur, 255 * e)
            local pulse = 0.6 + 0.4 * sin(t * 8)
            UI.Boite(x + U(22), y + U(18), U(10), U(10), U(5), a.couleur, 255 * e * pulse)
            UI.TexteV(UI.Couper(a.titre, F.Nom, w - U(150)), F.Nom, x + U(40), y + U(23), C.Texte, 255 * e)
            UI.TexteV(LPTel.Distance(a.lieu[1], a.lieu[2], a.lieu[3]), F.PetitG, x + w - U(16), y + U(23), a.couleur, 255 * e, 2)
            UI.TexteV(UI.Couper(a.texte, F.Petit, w - U(40)), F.Petit, x + U(22), y + U(46), { 210, 216, 228 }, 255 * e)
            UI.TexteV(a.aide, F.Micro, x + U(22), y + U(64), C.Gris, 255 * e)
            y = y + h + U(10)
        end
    end
    if disposition then disposition.Fin() end
    -- repères vers les signalements suivis ou pris en charge par moi
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    for _, s in ipairs(LPTel.Centrale.liste or {}) do
        local aMoi = s.agentUid == moi() or (s.patrouille ~= "" and s.patrouille ~= nil and LPTel.Centrale.maPatrouille == s.patrouille)
        if (aMoi and s.etat == URG.PRIS) or LPTel.Suivis[s.id] then
            local pos = Vector(s.x, s.y, s.z + 50)
            local sc = pos:ToScreen()
            local sv = svc(s.service)
            local px, py = sc.x, sc.y
            local bord = U(40)
            if not sc.visible then px, py = ScrW() - px, ScrH() - py end
            px, py = math.Clamp(px, bord, ScrW() - bord), math.Clamp(py, bord, ScrH() - bord)
            local r = U(13) + U(2) * sin(t * 5)
            UI.Boite(px - r - U(4), py - r - U(4), (r + U(4)) * 2, (r + U(4)) * 2, r + U(4), sv.couleur, 70)
            UI.Boite(px - r, py - r, r * 2, r * 2, r, sv.couleur)
            UI.Ico(sv.icone, px, py, 13, C.Blanc)
            local m = floor(lp:GetPos():Distance(Vector(s.x, s.y, s.z)) * 0.01905)
            UI.TexteV(sv.numero .. " · " .. s.categorie .. " · " .. m .. " m", F.PetitG, px, py + r + U(14), C.Texte, 255, 1)
        end
    end
end)

---------------------------------------------------------------- composants
local function bulleHauteur(texte, larg)
    local lignes = UI.Lignes(texte, F.Texte, larg, 30)
    return lignes, #lignes * UI.Haut(F.Texte) + U(30)
end

-- fil de messages (appelant = à droite, service = à gauche) dans une liste défilante
local function remplirFil(liste, fil, pourService)
    liste:Clear()
    liste.n = 0
    local lw = liste:GetWide() - U(10)
    for i, m in ipairs(fil or {}) do
        local deMoi = (m.s and pourService) or (not m.s and not pourService)
        local maxW = floor(lw * 0.76)
        local lignes, bh = bulleHauteur(m.t, maxW - U(28))
        local larg = 0
        for _, l in ipairs(lignes) do larg = max(larg, UI.Larg(l, F.Texte)) end
        local bw = max(larg, UI.Larg(m.s and m.n or "Appelant", F.Micro)) + U(28)
        local p = vgui.Create("DPanel")
        p:SetTall(bh + U(8))
        p:Dock(TOP)
        p.t0 = RealTime() + min(i, 8) * 0.03
        p.Paint = function(self, w)
            local e = Sortie((RealTime() - self.t0) / 0.35)
            if e <= 0 then return end
            local x = deMoi and (w - bw - U(6)) or U(6)
            UI.Boite(x, 0, bw, bh, U(18), deMoi and Melange(C.Bleu, C.BleuF, 0.35) or C.BulleAutre, 255 * e)
            UI.TexteV(m.s and m.n or (pourService and "Appelant" or "Toi"), F.Micro, x + U(14), U(14), m.s and { 255, 170, 172 } or { 200, 214, 250 }, 255 * e)
            local ty = U(24)
            for _, l in ipairs(lignes) do UI.Texte(l, F.Texte, x + U(14), ty, C.Texte, 255 * e) ty = ty + UI.Haut(F.Texte) end
        end
        liste:AddItem(p)
    end
    timer.Simple(0, function()
        if not IsValid(liste) then return end
        liste:InvalidateLayout(true)
        liste:GetVBar():SetScroll(liste:GetCanvas():GetTall())
    end)
end

-- frise Envoyé → Pris en charge → Sur place
local function frise(pnl, x, y, w, s, a)
    local etapes = {
        { "Envoyé", os.date("%H:%M", s.cree or os.time()) .. " · message et position transmis" },
        { "Pris en charge", (s.pris and s.agent ~= "") and s.agent or "En attente d'un intervenant" },
        { "Sur place", s.surPlace and os.date("%H:%M", s.surPlace) or "Quand l'intervenant arrive" },
    }
    local fait = { true, s.pris ~= nil, s.surPlace ~= nil }
    local actif = s.etat ~= URG.CLOS and (s.surPlace and 3 or (s.pris and 2 or 1)) or 0
    for i, et in ipairs(etapes) do
        local cy = y + (i - 1) * U(48)
        local c = fait[i] and C.Vert or { 72, 72, 76 }
        if i < 3 then UI.Boite(x + U(5), cy + U(10), U(2), U(38), 0, fait[i + 1] and C.Vert or { 58, 58, 62 }, a) end
        if i == actif then
            local o = (RealTime() * 0.8) % 1
            UI.Boite(x + U(6) - U(6) - U(8) * o, cy - U(8) * o, U(12) + U(16) * o, U(12) + U(16) * o, U(14), C.Vert, 120 * (1 - o) * a / 255)
        end
        UI.Boite(x, cy, U(12), U(12), U(6), c, a)
        UI.TexteV(et[1], F.Nom, x + U(24), cy + U(5), fait[i] and C.Texte or C.Gris, a)
        UI.TexteV(UI.Couper(et[2], F.Petit, w - U(30)), F.Petit, x + U(24), cy + U(24), C.Gris, a)
    end
end

---------------------------------------------------------------- appli Urgences (appelant)
local function chargerMes(p)
    LPTel.Action(OP.URGENCES, nil, function(ok, _, d)
        if not ok or not IsValid(p) then return end
        for _, v in ipairs(d.liste or {}) do LPTel.MesUrg[v.id] = v end
        p.intervenant = d.intervenant ~= "" and d.intervenant or nil
        if IsValid(p.btnCentrale) then p.btnCentrale:SetVisible(p.intervenant ~= nil) end
        E.urgences.RemplirMes(p)
    end)
end

E.urgences = {
    Construire = function(p, params)
        local w, h = p:GetWide(), p:GetTall()
        p.idx = params.idx or 1
        p.puce = nil
        local y = UI.Entete(p, nil, "Urgences")
        -- accès Centrale (intervenants en service)
        p.btnCentrale = UI.Rond(p, "siren", C.Rouge, function() UI.Aller("centrale") end, "Centrale (intervenants)", 36)
        p.btnCentrale:SetPos(w - U(18) - U(36), U(54))
        p.btnCentrale:SetVisible(LPTel.ServiceDe(LocalPlayer()) ~= nil)

        local seg = vgui.Create("DPanel", p)
        seg:SetPos(U(18), y - U(10))
        seg:SetSize(w - U(36), U(48))
        seg.x0 = p.idx - 1
        seg.Paint = function(self, sw, sh)
            self.x0 = H.Lisser(self.x0, p.idx - 1, 14)
            UI.Boite(0, 0, sw, sh, U(16), C.Carte)
            local n = #CU.Services
            local bw = (sw - U(10)) / n
            UI.Brillant(U(5) + bw * self.x0, U(5), bw, sh - U(10), U(12), svc(CU.Services[p.idx].id).couleur)
            for i, s in ipairs(CU.Services) do
                local c = p.idx == i and C.Blanc or C.Gris
                if n <= 2 then
                    UI.TexteV(s.nom .. " · " .. s.numero, F.Bouton, U(5) + bw * (i - 0.5), sh / 2, c, 255, 1)
                else   -- 1.5.0 : trois services (dépannage) → nom puis numéro en dessous
                    UI.TexteV(s.nom, F.Bouton, U(5) + bw * (i - 0.5), sh / 2 - U(7), c, 255, 1)
                    UI.TexteV(s.numero, F.Micro, U(5) + bw * (i - 0.5), sh / 2 + U(10), c, 200, 1)
                end
            end
        end
        for i = 1, #CU.Services do
            local b = vgui.Create("DButton", seg)
            b:SetText("")
            b:SetPos(U(5) + (i - 1) * (seg:GetWide() - U(10)) / #CU.Services, 0)
            b:SetSize((seg:GetWide() - U(10)) / #CU.Services, seg:GetTall())
            b.Paint = function() end
            b.DoClick = function()
                if p.idx == i then return end
                UI.Son("Toucher")
                p.idx, p.puce = i, nil
                p.params.idx = i
                E.urgences.Puces(p)
            end
        end
        p.zonePuces = vgui.Create("DPanel", p)
        p.zonePuces:SetPos(U(18), y + U(48))
        p.zonePuces:SetSize(w - U(36), U(72))
        p.zonePuces.Paint = function() end
        E.urgences.Puces(p)

        local lab = vgui.Create("DPanel", p)
        lab:SetPos(U(24), y + U(124))
        lab:SetSize(w - U(48), U(18))
        lab.Paint = function(self, lw, lh) UI.TexteV("DÉCRIS LA SITUATION", F.Micro, 0, lh / 2, C.Gris) end
        local champ = UI.Champ(p, "Ce qui se passe, où, qui…", CU.MaxTexte)
        champ:SetMultiline(true)
        champ:SetPos(U(18), y + U(146))
        champ:SetSize(w - U(36), U(96))
        champ:SetTextInset(U(16), U(10))
        p.champ = champ

        local pos = vgui.Create("DPanel", p)
        pos:SetPos(U(18), y + U(252))
        pos:SetSize(w - U(36), U(52))
        pos.Paint = function(self, pw, ph)
            UI.Boite(0, 0, pw, ph, U(16), C.Carte)
            UI.Ico("map", U(26), ph / 2, 20, C.BleuC)
            UI.TexteV("Ta position actuelle", F.Nom, U(48), ph / 2 - U(9), C.Texte)
            UI.TexteV("envoyée avec le message", F.Petit, U(48), ph / 2 + U(10), C.Gris)
        end

        local envoyer = UI.Bouton(p, function() return "Envoyer au " .. CU.Services[p.idx].numero end, "danger", function(self)
            local texte = string.Trim(champ:GetText())
            if texte == "" then return UI.Bandeau("Décris la situation.", "erreur") end
            local idx, puce = p.idx, p.puce or "Autre"
            self.actif = false
            LPTel.Action(OP.URGENCE, function() net.WriteUInt(idx, 2) net.WriteString(puce) net.WriteString(texte) end, function(ok, message, v)
                if IsValid(self) then self.actif = true end
                if not ok then return UI.Bandeau(message ~= "" and message or "Envoi impossible.", "erreur") end
                LPTel.MesUrg[v.id] = v
                UI.Son("Envoi")
                if message ~= "" then UI.Bandeau(message) end
                if IsValid(champ) then champ:SetText("") end
                UI.Aller("suivi", { id = v.id })
            end)
        end, "send")
        envoyer:SetPos(U(18), y + U(314))
        local largeur = floor((w - U(46)) / 2)
        envoyer:SetSize(largeur, U(50))
        local appeler = UI.Bouton(p, function() return "Appeler le " .. CU.Services[p.idx].numero end, "succes", function()
            UI.Composer(CU.Services[p.idx].numero)
        end, "phone")
        appeler:SetPos(U(28) + largeur, y + U(314))
        appeler:SetSize(largeur, U(50))
        envoyer.Paint = function(self, bw, bh)
            -- bouton à la couleur du service choisi
            local c = svc(CU.Services[p.idx].id).couleur
            local s = UI.Pression(self)
            UI.Echelle(self, bw / 2, bh / 2, s, function()
                UI.Brillant(0, 0, bw, bh, bh / 2, Melange(c, C.Blanc, self:IsHovered() and 0.08 or 0), self.actif and 255 or 120)
                UI.Ico("send", bw / 2 - UI.Larg("Envoyer au 17", F.Bouton) / 2 - U(6), bh / 2, 18, C.Blanc)
                UI.TexteV("Envoyer au " .. CU.Services[p.idx].numero, F.Bouton, bw / 2 + U(10), bh / 2, C.Blanc, 255, 1)
            end)
        end

        local lab2 = vgui.Create("DPanel", p)
        lab2:SetPos(U(24), y + U(378))
        lab2:SetSize(w - U(48), U(18))
        lab2.Paint = function(self, lw, lh) UI.TexteV("MES SIGNALEMENTS", F.Micro, 0, lh / 2, C.Gris) end
        p.liste = UI.Defiler(p, U(10), y + U(400), w - U(20), h - y - U(400) - U(30))
        E.urgences.RemplirMes(p)
        chargerMes(p)
    end,
    Puces = function(p)
        local z = p.zonePuces
        z:Clear()
        local x, y = 0, 0
        for _, nom in ipairs(CU.Services[p.idx].puces) do
            local bw = UI.Larg(nom, F.PetitG) + U(26)
            if x + bw > z:GetWide() then x, y = 0, y + U(38) end
            local b = vgui.Create("DButton", z)
            b:SetText("")
            b:SetPos(x, y)
            b:SetSize(bw, U(32))
            b.v = 0
            b.Paint = function(self, cw, ch)
                local choisi = p.puce == nom
                self.v = H.Lisser(self.v, choisi and 1 or (self:IsHovered() and 0.3 or 0), 14)
                local c = svc(CU.Services[p.idx].id).couleur
                UI.Boite(0, 0, cw, ch, ch / 2, Melange({ 27, 41, 66 }, c, self.v))
                UI.TexteV(nom, F.PetitG, cw / 2, ch / 2, choisi and C.Blanc or { 201, 209, 222 }, 255, 1)
            end
            b.DoClick = function() UI.Son("Toucher") p.puce = (p.puce == nom) and nil or nom end
            x = x + bw + U(6)
        end
    end,
    RemplirMes = function(p)
        p.liste:Clear()
        p.liste.n = 0
        local l = {}
        for _, v in pairs(LPTel.MesUrg) do l[#l + 1] = v end
        table.sort(l, function(a, b) return a.id > b.id end)
        for _, v in ipairs(l) do
            UI.Ligne(p.liste, U(58), function(self, lw, lh)
                local ouvert = v.etat ~= URG.CLOS
                local c = ouvert and (v.etat == URG.ENVOYE and C.Ambre or C.Vert) or C.Doux
                UI.Boite(U(14), lh / 2 - U(5), U(10), U(10), U(5), c)
                UI.TexteV(titreSvc(v.service) .. " · " .. os.date("%H:%M", v.cree), F.Nom, U(36), lh / 2 - U(10), C.Texte)
                local sous = ouvert and (v.etat == URG.ENVOYE and ("En attente · " .. v.categorie) or (ETATS[v.etat] .. (v.agent ~= "" and (" · " .. v.agent) or "")))
                    or ("Clos · " .. (LPTel.MOTIF[v.motif] or ""))
                UI.TexteV(UI.Couper(sous, F.Petit, lw - U(70)), F.Petit, U(36), lh / 2 + U(11), C.Gris)
                UI.Ico("right", lw - U(16), lh / 2, 14, C.Doux)
            end, function() UI.Aller("suivi", { id = v.id }) end)
        end
        if #l == 0 then
            UI.Ligne(p.liste, U(40), function(self, lw, lh) UI.TexteV("Aucun signalement", F.Petit, U(14), lh / 2, C.Doux) end)
        end
    end,
    Urgence = function(p) E.urgences.RemplirMes(p) end,
}

---------------------------------------------------------------- suivi d'un signalement (appelant)
E.suivi = {
    Construire = function(p, params)
        local w, h = p:GetWide(), p:GetTall()
        UI.Entete(p, "Urgences", nil)
        local s = LPTel.MesUrg[params.id]
        if not s then return end
        local sv = svc(s.service)
        local ent = vgui.Create("DPanel", p)
        ent:SetPos(U(18), U(96))
        ent:SetSize(w - U(36), U(56))
        ent:SetMouseInputEnabled(false)
        ent.Paint = function(self, ew, eh)
            local v = LPTel.MesUrg[params.id] or s
            UI.Brillant(0, U(4), U(48), U(48), U(14), sv.couleur)
            UI.Ico(sv.icone, U(24), U(28), 22, C.Blanc)
            UI.TexteV(titreSvc(v.service), F.Moyen, U(62), U(18), C.Texte)
            UI.TexteV("Signalement de " .. os.date("%H:%M", v.cree) .. " · " .. v.categorie, F.Petit, U(62), U(40), C.Gris)
        end
        local carte = vgui.Create("DPanel", p)
        carte:SetPos(U(18), U(164))
        carte:SetSize(w - U(36), U(156))
        carte:SetMouseInputEnabled(false)
        carte.t0 = RealTime()
        carte.Paint = function(self, cw, chh)
            local v = LPTel.MesUrg[params.id] or s
            local e = Sortie((RealTime() - self.t0) / 0.4)
            UI.Boite(0, 0, cw, chh, U(18), C.Carte, 255 * e)
            if v.etat == URG.CLOS then
                UI.Ico("check", U(30), chh / 2 - U(14), 26, C.Gris, 255 * e)
                UI.TexteV("Signalement clos", F.Moyen, U(54), chh / 2 - U(14), C.Texte, 255 * e)
                UI.TexteV(LPTel.MOTIF[v.motif] or "", F.Texte, U(54), chh / 2 + U(12), C.Gris, 255 * e)
                if v.agent ~= "" then UI.TexteV(UI.Couper(v.agent, F.Petit, cw - U(70)), F.Petit, U(54), chh / 2 + U(36), C.Doux, 255 * e) end
            else
                frise(self, U(20), U(18), cw - U(30), v, 255 * e)
            end
        end
        local bas = U(74)
        p.liste = UI.Defiler(p, U(10), U(332), w - U(20), h - U(332) - bas - U(10))
        -- premier message = la description envoyée
        local function fil()
            local v = LPTel.MesUrg[params.id] or s
            local f = { { s = false, t = v.texte } }
            for _, m in ipairs(v.fil or {}) do f[#f + 1] = m end
            return f
        end
        remplirFil(p.liste, fil(), false)
        p.fil = fil

        local barre = vgui.Create("DPanel", p)
        barre:SetPos(0, h - bas - U(8))
        barre:SetSize(w, bas + U(8))
        barre.Paint = function(self, bw, bh) UI.Verre(self, -U(10), 0, bw + U(20), bh + U(10), 0, { 19, 30, 54 }, 200, 8) end
        local champ
        local function envoyer()
            local txt = string.Trim(champ:GetText())
            if txt == "" then return end
            champ:SetText("")
            LPTel.Action(OP.URGENCE_MESSAGE, function() net.WriteUInt(params.id, 32) net.WriteString(txt) end, function(ok, message, v)
                if not ok then
                    if IsValid(champ) and champ:GetText() == "" then champ:SetText(txt) end
                    if message ~= "" then UI.Bandeau(message, "erreur") end
                    return
                end
                UI.Son("Envoi")
                LPTel.MesUrg[v.id] = v
                if IsValid(p) then remplirFil(p.liste, p.fil(), false) end
            end)
        end
        local sr = svc(s.service)
        champ = UI.Champ(barre, (sr and sr.repondre) or (s.service == "police" and "Répondre à la police…" or "Répondre aux secours…"), CU.MaxTexte, envoyer)
        champ:SetPos(U(14), U(10))
        champ:SetSize(w - U(28) - U(52), U(42))
        local env = UI.Rond(barre, "send", sv.couleur, envoyer, "Envoyer", 42)
        env:SetPos(w - U(14) - U(42), U(10))
        p.barre = barre
        barre:SetVisible(s.etat ~= URG.CLOS)
    end,
    Urgence = function(p, v)
        if v.id ~= p.params.id or not p.fil then return end
        remplirFil(p.liste, p.fil(), false)
        if IsValid(p.barre) then p.barre:SetVisible(v.etat ~= URG.CLOS) end
        UI.Son("Toucher")
    end,
}

hook.Add("LPTel_Urgence", "LPTel.Ecrans", function(v)
    local c = UI.Courant()
    if UI.Ouvert() and IsValid(c) and c.def and c.def.Urgence then c.def.Urgence(c, v) end
end)

---------------------------------------------------------------- centrale (intervenants en service, dans le téléphone)
local function signalement(id)
    for _, s in ipairs(LPTel.Centrale.liste or {}) do if s.id == id then return s end end
end
LPTel.SignalementCentrale = signalement

E.centrale = {
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        local mon = LPTel.ServiceDe(LocalPlayer())
        local sv = svc(mon or "police")
        local y = UI.Entete(p, "Urgences", function() return "Centrale " .. sv.numero end)
        if mon then
            local agent = LocalPlayer()
            local ligne = vgui.Create("DPanel", p)
            ligne:SetPos(U(18), y)
            ligne:SetSize(w - U(36), U(62))
            local bouton = UI.Interrupteur(ligne, not agent:GetNW2Bool("LPTel.PauseService"), function(actif)
                LPTel.Action(OP.DISPO_SERVICE, function()
                    net.WriteString(mon)
                    net.WriteBool(actif)
                end, function(ok, message)
                    if not ok then UI.Bandeau(message ~= "" and message or "Modification impossible.", "erreur") end
                end)
            end)
            bouton:SetPos(ligne:GetWide() - U(66), U(15))
            bouton.Think = function(self)
                self.etat = not agent:GetNW2Bool("LPTel.PauseService")
                self:SetEnabled(LPTel.ServiceDe(agent) == mon)
            end
            ligne.Paint = function(_, lw, lh)
                UI.Boite(0, 0, lw, lh, U(16), C.Carte)
                UI.TexteV("Appels vocaux du " .. sv.numero, F.Nom, U(16), U(20), C.Texte)
                UI.TexteV(bouton.etat and "Réception activée" or "Réception en pause", F.Petit, U(16), U(42), bouton.etat and C.Vert or C.Gris)
            end
            y = y + U(72)
        end
        p.liste = UI.Defiler(p, U(10), y, w - U(20), h - y - U(30))
        p.vide = vgui.Create("DPanel", p)
        p.vide:SetPos(0, y + U(100))
        p.vide:SetSize(w, U(80))
        p.vide:SetMouseInputEnabled(false)
        p.vide.Paint = function(self, vw)
            if #(LPTel.Centrale.liste or {}) > 0 then return end
            UI.TexteV(mon and "Aucun signalement en cours" or "Réservé aux intervenants en service", F.Moyen, vw / 2, U(20), C.Texte, 255, 1)
            UI.TexteV("Les nouveaux appels " .. sv.numero .. " apparaissent ici", F.Petit, vw / 2, U(46), C.Gris, 255, 1)
        end
        E.centrale.Remplir(p)
        LPTel.CentraleAction(CEN.LISTE)
    end,
    Remplir = function(p)
        p.liste:Clear()
        p.liste.n = 0
        for _, s in ipairs(LPTel.Centrale.liste or {}) do
            local sv = svc(s.service)
            UI.Ligne(p.liste, U(76), function(self, lw, lh)
                local c = s.etat == URG.ENVOYE and C.Rouge or (s.etat == URG.PRIS and C.Ambre or C.Vert)
                if s.etat == URG.ENVOYE then
                    local o = (RealTime() * 0.9) % 1
                    UI.Boite(U(20) - U(8) * o, lh / 2 - U(6) - U(8) * o, U(12) + U(16) * o, U(12) + U(16) * o, U(14), c, 140 * (1 - o))
                end
                UI.Boite(U(20), lh / 2 - U(6), U(12), U(12), U(6), c)
                UI.TexteV(sv.numero .. " · " .. s.categorie, F.Nom, U(44), lh / 2 - U(20), C.Texte)
                UI.TexteV(os.date("%H:%M", s.cree), F.Petit, lw - U(16), lh / 2 - U(20), C.Gris, 255, 2)
                UI.TexteV(UI.Couper(s.texte, F.Petit, lw - U(60)), F.Petit, U(44), lh / 2 + U(1), { 210, 216, 228 })
                local etat = s.etat == URG.ENVOYE and "À prendre" or (ETATS[s.etat] .. " · " .. s.agent)
                UI.TexteV(UI.Couper(LPTel.Distance(s.x, s.y, s.z) .. " · " .. etat, F.Petit, lw - U(60)), F.Petit, U(44), lh / 2 + U(21), C.Gris)
                UI.Boite(U(44), lh - 1, lw - U(44), 1, 0, C.Ligne)
            end, function() UI.Aller("intervention", { id = s.id }) end)
        end
    end,
    Centrale = function(p) E.centrale.Remplir(p) end,
}

E.intervention = {
    Construire = function(p, params)
        local w, h = p:GetWide(), p:GetTall()
        UI.Entete(p, "Centrale", nil)
        local s0 = signalement(params.id)
        if not s0 then return end
        local sv = svc(s0.service)
        local carte = vgui.Create("DPanel", p)
        carte:SetPos(U(18), U(96))
        carte:SetSize(w - U(36), U(150))
        carte:SetMouseInputEnabled(false)
        carte.Paint = function(self, cw, chh)
            local s = signalement(params.id) or s0
            UI.Boite(0, 0, cw, chh, U(18), C.Carte)
            UI.Brillant(U(16), U(16), U(40), U(40), U(12), sv.couleur)
            UI.Ico(sv.icone, U(36), U(36), 20, C.Blanc)
            UI.TexteV(sv.numero .. " · " .. s.categorie, F.Moyen, U(70), U(26), C.Texte)
            UI.TexteV(os.date("%H:%M", s.cree) .. " · " .. LPTel.Formater(s.numero), F.Petit, U(70), U(48), C.Gris)
            local lignes = UI.Lignes(s.texte, F.Texte, cw - U(32), 2)
            for i, l in ipairs(lignes) do UI.Texte(l, F.Texte, U(16), U(70) + (i - 1) * UI.Haut(F.Texte), { 226, 230, 238 }) end
            UI.TexteV(LPTel.Distance(s.x, s.y, s.z), F.PetitG, U(16), chh - U(18), C.BleuC)
            local etat = ETATS[s.etat] .. (s.agent ~= "" and (" · " .. s.agent) or "")
            UI.TexteV(UI.Couper(etat, F.Petit, cw * 0.6), F.Petit, cw - U(16), chh - U(18), s.etat == URG.ENVOYE and C.Rouge or C.Vert, 255, 2)
        end
        local bw = floor((w - U(36) - U(16)) / 3)
        local prendre = UI.Bouton(p, "Prendre", "succes", function()
            LPTel.CentraleAction(CEN.PRENDRE, function() net.WriteUInt(params.id, 32) end)
        end, "check")
        prendre:SetPos(U(18), U(256))
        prendre:SetSize(bw, U(44))
        local suivre = UI.Bouton(p, function() return LPTel.Suivis[params.id] and "Repère actif" or "Repère" end, "neutre", function()
            LPTel.Suivis[params.id] = not LPTel.Suivis[params.id] or nil
        end, "nav")
        suivre:SetPos(U(18) + bw + U(8), U(256))
        suivre:SetSize(bw, U(44))
        local clore = UI.Bouton(p, "Clôturer", "danger", function()
            p.motifs:SetVisible(not p.motifs:IsVisible())
        end, "x")
        clore:SetPos(U(18) + (bw + U(8)) * 2, U(256))
        clore:SetSize(bw, U(44))
        p.prendre = prendre
        -- choix du motif de clôture
        local motifs = vgui.Create("DPanel", p)
        motifs:SetPos(U(18), U(306))
        motifs:SetSize(w - U(36), U(44))
        motifs.Paint = function() end
        motifs:SetVisible(false)
        for i = 1, 3 do
            local b = UI.Bouton(motifs, LPTel.MOTIF[i], i == 2 and "danger" or "neutre", function()
                LPTel.CentraleAction(CEN.CLORE, function() net.WriteUInt(params.id, 32) net.WriteUInt(i, 2) end)
                UI.Retour()
            end)
            b:SetPos((i - 1) * (bw + U(8)), 0)
            b:SetSize(bw, U(40))
        end
        p.motifs = motifs

        local bas = U(74)
        p.liste = UI.Defiler(p, U(10), U(358), w - U(20), h - U(358) - bas - U(10))
        remplirFil(p.liste, s0.fil, true)
        p.nbFil = #(s0.fil or {})
        local barre = vgui.Create("DPanel", p)
        barre:SetPos(0, h - bas - U(8))
        barre:SetSize(w, bas + U(8))
        barre.Paint = function(self, bw2, bh) UI.Verre(self, -U(10), 0, bw2 + U(20), bh + U(10), 0, { 19, 30, 54 }, 200, 8) end
        local champ
        local function envoyer()
            local txt = string.Trim(champ:GetText())
            if txt == "" then return end
            champ:SetText("")
            LPTel.CentraleAction(CEN.MESSAGE, function() net.WriteUInt(params.id, 32) net.WriteString(txt) end)
            UI.Son("Envoi")
        end
        champ = UI.Champ(barre, "Répondre à l'appelant…", CU.MaxTexte, envoyer)
        champ:SetPos(U(14), U(10))
        champ:SetSize(w - U(28) - U(52), U(42))
        local env = UI.Rond(barre, "send", sv.couleur, envoyer, "Envoyer", 42)
        env:SetPos(w - U(14) - U(42), U(10))
        E.intervention.Boutons(p)
    end,
    Boutons = function(p)
        local s = signalement(p.params.id)
        local d = LPTel.Centrale.droits or { prendre = true }
        local deja = s ~= nil and (s.agentUid == moi() or (s.patrouille ~= "" and s.patrouille == LPTel.Centrale.maPatrouille))
        if IsValid(p.prendre) then p.prendre.actif = s ~= nil and d.prendre ~= false and not deja end
    end,
    Centrale = function(p)
        local s = signalement(p.params.id)
        if not s then
            UI.Bandeau("Ce signalement est clos.")
            return UI.Retour()
        end
        if #(s.fil or {}) ~= p.nbFil then
            p.nbFil = #(s.fil or {})
            remplirFil(p.liste, s.fil, true)
        end
        E.intervention.Boutons(p)
    end,
}

hook.Add("LPTel_Centrale", "LPTel.Ecrans", function(d)
    local c = UI.Courant()
    if UI.Ouvert() and IsValid(c) and c.def and c.def.Centrale then c.def.Centrale(c, d) end
end)

-- badge de l'appli : signalements à prendre (intervenants)
function LPTel.BadgeUrgences()
    local n = 0
    for _, s in ipairs(LPTel.Centrale.liste or {}) do if s.etat == URG.ENVOYE then n = n + 1 end end
    return n
end

