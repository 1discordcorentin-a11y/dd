-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/soins/30_ecran.lua
-- client/soins/30_ecran.lua : l'écran du médecin (fenêtre du kit LBDH_ENTR.UI). Trois colonnes :
--   gauche  : le corps (face / dos, bouton Retourner, zone survolée), blessures trouvées dessous ;
--   milieu  : ce que tu vois (état, position, ce que font tes mains), constantes mesurées, gestes (zone choisie) ;
--   droite  : fiche papier, journal (le plus récent en haut) sur le reste de la colonne.
-- Rien n'est calculé ici : tout vient du serveur (lbdh_entr.soins.ouvrir / .etat). Fermer l'écran (Échap, croix,
-- distance, mort) envoie le diagnostic tapé ; le débriefing est la fenêtre de la base, détachée de celle-ci.
local E = LBDH_ENTR
local B = E.Soins
local K = E.UI
local UI = Limule.UI
local S = UI.S
local P = B.CL
local A = E.A

local JOURNAL_MAX = 150
local COUL_JOURNAL = { [0] = "Text2", [1] = "AccentText", [2] = "Bad", [3] = "Ok" }
local ICONES_MESURE = { "heartbeat", "wind", "gauge", "eye", "thermometer", "lightning" }
local NOMS_MESURE = { "ui.m_pouls", "ui.m_fr", "ui.m_ta", "ui.m_consc", "ui.m_temp", "ui.m_doul" }
local UNITES_MESURE = { "ui.u_min", "ui.u_min", "ui.u_mmhg", nil, nil, "ui.u_10" }

-- === Gestes =========================================================================

local function envoyerAction(V, a)
    if not V.etat or V.attente then return end
    local zi = 0
    if a.cat == "zone" then
        local z = V.zone and B.ZoneIndex[V.zone]
        if not z then return end
        zi = z.index
    end
    V.attente = RealTime()
    A.Net.SendToServer("soins.action", { lit = V.lit, action = a.index, zone = zi })
    P.MajGestes()
end

-- Visibilité, libellé et état de chaque bouton de geste selon les masques reçus et la zone choisie.
function P.MajGestes()
    local V = P.V
    if not V or not V.etat or not V.boutons then return end
    local e = V.etat
    if V.attente and RealTime() - V.attente > 1 then V.attente = nil end
    local z = V.zone and B.ZoneIndex[V.zone]
    local libre = not e.enCours and not e.fiche.fin and not V.attente
    local zoneComp = false
    if z then
        for _, bl in ipairs(e.trouvees) do if bl.zone == z.id and bl.comp then zoneComp = true end end
    end
    for _, a in ipairs(B.Actions) do
        local b = V.boutons[a.id]
        if IsValid(b) then
            local masque
            if a.cat == "zone" then masque = z and e.masquesZone[z.index] or 0
            elseif a.cat == "exam" then masque = e.masqueExam
            else masque = e.masqueSoins end
            local ok = bit.band(masque or 0, bit.lshift(1, a.rang - 1)) ~= 0
            local permis = not e.compression or B.PendantCompression[a.id]
            if a.cat == "zone" then
                b:SetVisible(z ~= nil and (ok or a.id == "couper" or a.id == "examiner"))
            end
            if a.id == "comprimer" then
                local lib = P.L(zoneComp and "action.relacher" or "action.comprimer")
                if b.label ~= lib then b:SetLabel(lib) end
                b:SetVariant(zoneComp and "primary" or "secondary")
            end
            b:SetEnabled(ok and libre and permis and true or false)
        end
    end
    if IsValid(V.indiceZone) and V.zoneAffichee ~= (z ~= nil) then
        V.zoneAffichee = z ~= nil
        V.indiceZone:SetVisible(z == nil)
        V.fluxZone:SetVisible(z ~= nil)
        UI.Bubble(V.fluxZone)
    end
    for _, f in pairs(V.flux or {}) do
        if IsValid(f) then f:InvalidateLayout() end
    end
end

-- === Blessures trouvées =============================================================

local ICONE_TYPE = function(Ty)
    if Ty and Ty.brulure then return "fire" end
    if Ty and Ty.gelure then return "snowflake" end
    return "drop"
end

function P.MajBlessures()
    local V = P.V
    if not V or not V.etat or not IsValid(V.listeBl) then return end
    local sig = ""
    for _, bl in ipairs(V.etat.trouvees) do sig = sig .. bl.zone .. bl.cle .. bl.soins .. "|" end
    if sig == V.sigBl then return end
    V.sigBl = sig
    V.listeBl:Clear()
    if #V.etat.trouvees == 0 then
        local t = P.Texte(V.listeBl, 15, 500, "Text3")
        t:Dock(TOP)
        t:SetTexte(P.L("ui.aucune_trouvee"))
        return
    end
    for _, bl in ipairs(V.etat.trouvees) do
        local pile = P.Pile(V.listeBl, 3)
        pile:Dock(TOP)
        pile:DockMargin(0, 0, S(10), S(12))
        local z = P.Texte(pile, 15, 700, "AccentText")
        z.icone, z.couleurIcone = ICONE_TYPE(bl.T), P.CouleurType(bl.T)
        z:SetTexte(K.T(B.ZoneIndex[bl.zone].nom))
        local vu = P.Texte(pile, 15, 500, "Text")
        vu:SetTexte(K.T(bl.T.vu))
        if bl.soins ~= "" then
            local so = P.Texte(pile, 15, 600, "Ok")
            so:SetTexte(bl.soins)
        end
    end
end

-- === Journal ========================================================================
-- Ligne : heure (grise) puis texte replié, couleur selon la classe (0 normal, 1 titre, 2 grave, 3 bien).
local LIGNE = {}
function LIGNE:Init() self:SetMouseInputEnabled(false) end
function LIGNE:PerformLayout(w)
    local font = K.Font(15, self.c == 1 and 700 or 500)
    if self._w == w and self._font == font then return end
    self._w, self._font = w, font
    self.decal = S(50)
    self.lignes = UI.Wrap(self.t, font, math.max(w - self.decal - S(10), S(40)))
    local h = #self.lignes * UI.LineH(font) + S(8)
    if self:GetTall() ~= h then self:SetTall(h) UI.Bubble(self) end
end
function LIGNE:Paint(w, h)
    if not self.lignes then return end
    local C = UI.Colors
    local lh = UI.LineH(self._font)
    draw.SimpleText(self.h, K.Font(15, 600), 0, 0, C.Text3)
    local col = C[COUL_JOURNAL[self.c] or "Text2"] or C.Text2
    for i, l in ipairs(self.lignes) do draw.SimpleText(l, self._font, self.decal, (i - 1) * lh, col) end
end
vgui.Register("LBDH_ENTR_SoinsLigne", LIGNE, "Panel")

local function ajouterLigneJournal(V, l)
    if not IsValid(V.journalPanel) then return end
    local p = vgui.Create("LBDH_ENTR_SoinsLigne", V.journalPanel)
    p.h, p.c, p.t = B.HHMM(l.h), l.c, l.t
    p:Dock(TOP)
    V.nbLignes = (V.nbLignes or 0) + 1
    p:SetZPos(-V.nbLignes)   -- le plus récent en haut
    V.panneauxJournal = V.panneauxJournal or {}
    local liste = V.panneauxJournal
    liste[#liste + 1] = p
    if #liste > JOURNAL_MAX then
        local vieux = table.remove(liste, 1)
        if IsValid(vieux) then vieux:Remove() end
    end
end

-- === Constantes =====================================================================

local function peindreConstantes(V, w, h)
    local C = UI.Colors
    local e = V.etat
    local gap = S(10)
    local cw, ch = (w - 2 * gap) / 3, (h - gap) / 2
    for i = 1, 6 do
        local x = ((i - 1) % 3) * (cw + gap)
        local y = math.floor((i - 1) / 3) * (ch + gap)
        K.Cadre(x, y, cw, ch, S(10), C.Surface2)
        UI.DrawIcon(ICONES_MESURE[i], x + S(22), y + S(22), 16, C.Text3)
        K.TexteMid(P.L(NOMS_MESURE[i]), 15, 600, x + S(38), y + S(22), C.Text2)
        local m = e and e.mesures[i]
        if not m then
            K.Texte("—", 25, 700, x + S(14), y + S(38), C.Text3)
            K.TexteMid(P.L("ui.non_mesure"), 15, 500, x + cw - S(14), y + S(22), C.Text3, TEXT_ALIGN_RIGHT)
        else
            local vieux = m.age > 10
            local numerique = tonumber(m.v) ~= nil
            local fv = K.Font(numerique and 27 or 19, 700)
            local vy = y + ch - S(14) - UI.LineH(fv)
            local tw = draw.SimpleText(m.v, fv, x + S(14), vy, vieux and C.Text3 or C.Text)
            local u = UNITES_MESURE[i]
            if u and numerique then
                K.Texte(P.L(u), 15, 500, x + S(14) + tw + S(6), vy + UI.LineH(fv) - UI.LineH(K.Font(15, 500)) - S(3), C.Text3)
            end
            local age = m.age < 1 and P.L("ui.instant") or P.L("ui.il_y_a", { n = m.age })
            K.TexteMid(age, 15, vieux and 700 or 500, x + cw - S(14), y + S(22), vieux and C.Warn or C.Text3, TEXT_ALIGN_RIGHT)
        end
    end
end

-- === Ce que font tes mains (geste en cours, compression, fin) ============================

local function peindreActivite(V, pnl, w, h)
    local C = UI.Colors
    local e = V.etat
    K.Cadre(0, 0, w, h, S(10), UI.Mix(C.Surface1, C.Surface2, 0.6))
    local cy = h / 2
    if not e then return end
    if e.fiche.fin then
        UI.DrawIcon("check-circle", S(22), cy, 18, C.Text3, "fill")
        K.TexteMid(P.L("ui.fini"), 15, 600, S(42), cy, C.Text2)
    elseif e.enCours then
        local t = UI.Anim(pnl, "p", e.prog, 6)
        UI.DrawIcon("hourglass", S(22), cy, 18, C.Accent, "bold")
        local lib = P.L("ui.en_cours", { geste = e.enCours })
        local fl = K.Font(15, 700)
        local lw = math.min(UI.TextW(lib, fl), w * 0.45)
        UI.TextMidFit(pnl, lib, fl, S(42), cy, lw, C.AccentText)
        K.Barre(S(42) + lw + S(14), cy - S(4), w - (S(42) + lw + S(14)) - S(16), S(8), t)
    elseif e.compression then
        UI.DrawIcon("hand-palm", S(22), cy, 18, C.Accent, "fill")
        UI.TextMidFit(pnl, P.L("ui.compression"), K.Font(15, 600), S(42), cy, w - S(58), C.AccentText)
    else
        UI.DrawIcon("hand-palm", S(22), cy, 18, C.Text3)
        UI.TextMidFit(pnl, P.L("ui.libre"), K.Font(15, 500), S(42), cy, w - S(58), C.Text3)
    end
end

-- === Construction ===================================================================

local function ligneEtatComplement(V)
    local e = V.etat
    if not e then return "" end
    local t = P.L("ui.position", { pos = K.T(B.NomPosition(e.position)) })
    if e.couverture then t = t .. " · " .. P.L("ui.sous_couverture") end
    if e.perfusion then t = t .. " · " .. P.L("ui.perfusion") end
    return t
end

function P.Remplir(V, corps)
    V.boutons = {}
    V.sigBl = nil
    V.zoneAffichee = nil
    V.panneauxJournal = {}
    V.nbLignes = 0

    -- fermeture à la distance / lit disparu (la mort ferme déjà la fenêtre)
    corps.Think = function(s)
        if (s._prochain or 0) > CurTime() then return end
        s._prochain = CurTime() + 0.5
        local lp = LocalPlayer()
        if not IsValid(V.lit) or not IsValid(lp) or lp:GetPos():Distance(V.lit:GetPos()) > B.Config.Portee + 40 then
            if IsValid(V.fen) then V.fen:Fermer() end
        end
    end

    local gauche = vgui.Create("Panel", corps)
    gauche:Dock(LEFT)
    gauche:SetWide(S(330))
    local droite = vgui.Create("Panel", corps)
    droite:Dock(RIGHT)
    droite:SetWide(S(440))
    droite:DockMargin(S(18), 0, 0, 0)
    local milieu = vgui.Create("LimuleUIScroll", corps)
    milieu:Dock(FILL)
    milieu:DockMargin(S(18), 0, 0, 0)

    -- GAUCHE : blessures trouvées en bas (créées d'abord : docké BOTTOM avant le FILL), le corps au-dessus
    local cb = P.Carte(gauche, function() return P.L("ui.trouvees") end, "bandaids", false)
    cb:Dock(BOTTOM)
    cb:SetTall(S(250))
    cb:DockMargin(0, S(14), 0, 0)
    V.listeBl = vgui.Create("LimuleUIScroll", cb)
    V.listeBl:Dock(FILL)

    local cc = P.Carte(gauche, function()
        return P.L("ui.corps") .. " · " .. P.L((V.etat and not V.etat.face) and "ui.dos" or "ui.face")
    end, "person", false)
    cc:Dock(FILL)
    local ret = K.Bouton(cc, P.L("ui.retourner"), function() envoyerAction(V, B.ActionIndex.retourner) end,
        { petit = true, icone = "arrows-clockwise" })
    cc.droite = ret
    V.boutons.retourner = ret
    local info = P.Texte(cc, 15, 600, "Text2")
    info:Dock(BOTTOM)
    info:DockMargin(0, S(12), 0, 0)
    info.Think = function(s) s:SetTexte(P.InfoZone()) end
    V.corps = vgui.Create("LBDH_ENTR_SoinsCorps", cc)
    V.corps:Dock(FILL)

    -- MILIEU : ce que tu vois, constantes, gestes
    local cv = P.Carte(milieu, function() return P.L("ui.vois") end, "eye")
    cv:Dock(TOP)
    cv:DockMargin(0, 0, S(8), S(14))
    local tEtat = P.Texte(cv, 19, 500, "Text")
    tEtat.Think = function(s) s:SetTexte(V.etat and V.etat.texte or "") end
    local tPos = P.Texte(cv, 15, 500, "Text2")
    tPos.Think = function(s) s:SetTexte(ligneEtatComplement(V)) end
    local act = vgui.Create("Panel", cv)
    act:SetTall(S(44))
    act.ecartAvant = 4
    act.Paint = function(s, w, h) peindreActivite(V, s, w, h) end

    local ck = P.Carte(milieu, function() return P.L("ui.constantes") end, "heartbeat")
    ck:Dock(TOP)
    ck:DockMargin(0, 0, S(8), S(14))
    local grille = vgui.Create("Panel", ck)
    grille:SetTall(S(184))
    grille.Paint = function(_, w, h) peindreConstantes(V, w, h) end

    local cg = P.Carte(milieu, function() return P.L("ui.gestes") end, "first-aid-kit")
    cg:Dock(TOP)
    cg:DockMargin(0, 0, S(8), S(4))
    cg.droite = P.Pastille(cg, function()
        local z = V.zone and B.ZoneIndex[V.zone]
        return z and K.T(z.nom) or ""
    end, "crosshair", true, 15)
    cg.droite:SetTall(S(28))
    cg.Think = function(s)
        if (s._prochain or 0) > RealTime() then return end
        s._prochain = RealTime() + 0.25
        if V.attente then P.MajGestes() end
    end
    V.indiceZone = P.Texte(cg, 15, 500, "Text3")
    V.indiceZone:SetTexte(P.L("ui.zone_aucune"))
    V.indiceZone.icone = "cursor-click"
    V.fluxZone = P.Flux(cg)
    local iExam = P.Intertitre(cg, function() return P.L("ui.examen") end)
    iExam.ecartAvant = 8
    local fExam = P.Flux(cg)
    local iSoins = P.Intertitre(cg, function() return P.L("ui.soins") end)
    iSoins.ecartAvant = 8
    local fSoins = P.Flux(cg)
    local parCat = { zone = V.fluxZone, exam = fExam, soins = fSoins }
    V.flux = parCat
    for _, a in ipairs(B.Actions) do
        if a.id ~= "retourner" then
            local b = K.Bouton(parCat[a.cat], K.T(B.NomAction(a, V.faction)), function() envoyerAction(V, a) end,
                { petit = true, variant = a.dang and "danger" or "secondary" })
            V.boutons[a.id] = b
        end
    end

    -- DROITE : la fiche (hauteur selon son contenu), puis le journal sur tout le reste de la colonne.
    -- Placement à la main : la fiche fait ~580 px en 1080p (~600 côté allemand), le journal garde ~250 px.
    local fiche = vgui.Create("LBDH_ENTR_SoinsFiche", droite)
    V.fiche = fiche

    local cj = P.Carte(droite, function() return P.L("ui.journal") end, "notebook", false)
    V.carteJournal = cj
    V.journalPanel = vgui.Create("LimuleUIScroll", cj)
    V.journalPanel:Dock(FILL)
    for _, l in ipairs(V.journal) do ajouterLigneJournal(V, l) end

    droite.PerformLayout = function(_, w, h)
        fiche:SetPos(0, 0)
        if fiche:GetWide() ~= w then fiche:SetWide(w) end
        fiche:InvalidateLayout(true)
        local y = fiche:GetTall() + S(14)
        cj:SetPos(0, y)
        cj:SetSize(w, math.max(h - y, S(120)))
    end

    P.MajGestes()
    P.MajBlessures()
end

-- Heure du blessé, dans l'en-tête de la fenêtre (à gauche de la croix).
local function horloge(V, fen)
    local h = P.Pastille(fen.boite, function() return V.etat and B.HHMM(V.etat.heure) or "" end, "clock", false, 19)
    h:SetTall(S(34))
    h.LimuleTip = P.L("ui.heure_aide")
    fen.boite.PerformLayout = function(b, w)
        h:SetPos(w - S(18) - S(34) - S(14) - h:GetWide(), math.Round((S(76) - h:GetTall()) / 2))
    end
end

function P.OuvrirEcran(info)
    local ancien = P.V
    if ancien and IsValid(ancien.fen) then
        ancien.sansQuitter = ancien.lit == info.lit   -- même lit rouvert : ne pas signaler une fermeture
        ancien.fen:Fermer(true)
    end
    local V = {
        lit = info.lit, faction = B.CampDe(info.faction), nom = info.nom, unite = info.unite,
        arrivee = info.arrivee, ficheAvant = info.ficheAvant, niveau = info.niveau, diag = info.diag,
        journal = {}, recu = 0, zone = nil, dispoChoisie = nil, dispoServeur = nil,
    }
    P.V = V
    local sous = P.L(V.ficheAvant and "ui.sous_titre" or "ui.sous_titre_sans", { unite = V.unite, h = B.HHMM(V.arrivee) })
    local fen = K.Fenetre({
        titre = V.nom,
        sousTitre = sous .. " · " .. P.L("ui.niveau_t", { niv = K.T(B.NomNiveau(V.niveau)) }),
        icone = "first-aid",
        largeur = 1600, hauteur = 960,
        onClose = function() P.QuandFerme(V) end,
        rebuild = function(corps)
            if IsValid(V.diagEntry) then V.diag = V.diagEntry:GetValue() end
            corps:Clear()
            P.Remplir(V, corps)
        end,
    })
    V.fen = fen
    horloge(V, fen)
    P.Remplir(V, fen:Corps())
end

-- Écran fermé (Échap, croix, distance, mort, autre fenêtre) : le diagnostic tapé part au serveur.
function P.QuandFerme(V)
    if P.V == V then P.V = nil end
    if V.sansQuitter or V.fermeParServeur or not IsValid(V.lit) then return end
    local diag = IsValid(V.diagEntry) and V.diagEntry:GetValue() or V.diag or ""
    A.Net.SendToServer("soins.quitter", { lit = V.lit, diag = E.CoupeOctets(diag, 400) })
end

-- === Réception ======================================================================

A.Net.Receive("soins.ouvrir", function(d) P.OuvrirEcran(d) end)

A.Net.Receive("soins.etat", function(d)
    local V = P.V
    if not V or V.lit ~= d.lit or not IsValid(V.fen) then return end
    local e = {
        heure = d.heure, texte = d.texte, conscience = d.conscience, mesures = {}, trouvees = {},
        masquesZone = d.masquesZone, masqueExam = d.masqueExam, masqueSoins = d.masqueSoins,
        compression = d.compression, enCours = d.enCours, prog = d.prog / 255, face = d.face, coupe = {},
        position = B.Positions[d.position] or "plat", couverture = d.couverture, perfusion = d.perfusion,
        fiche = d.fiche,
    }
    for _, m in ipairs(d.mesures) do e.mesures[m.k] = m end
    for _, t in ipairs(d.trouvees) do
        local zd, cle = B.Zones[t.zone], B.TypesOrdre[t.type]
        if zd and cle then
            e.trouvees[#e.trouvees + 1] = { zone = zd.id, cle = cle, T = B.Types[cle], garrot = t.garrot, comp = t.comp, soins = t.soins }
        end
    end
    for _, z in ipairs(B.Zones) do e.coupe[z.id] = bit.band(d.coupe, bit.lshift(1, z.index - 1)) ~= 0 end

    local ancien = V.etat
    V.etat = e
    if ancien and ancien.face ~= e.face then V.zone = nil end
    if V.zone and not P.FormesVisibles()[V.zone] then V.zone = nil end
    if e.fiche.dispo ~= V.dispoServeur then
        V.dispoServeur = e.fiche.dispo
        if e.fiche.dispo > 0 then V.dispoChoisie = e.fiche.dispo end
    end
    V.attente = nil

    -- journal en différentiel : seules les lignes au-delà de ce qui est déjà affiché (une réouverture refait un V neuf)
    local grave = false
    for i, l in ipairs(d.journal) do
        if d.journalDe + i > V.recu then
            V.journal[#V.journal + 1] = l
            if #V.journal > JOURNAL_MAX then table.remove(V.journal, 1) end
            ajouterLigneJournal(V, l)
            if l.c == 2 and ancien then grave = true end
        end
    end
    V.recu = math.max(V.recu, d.journalDe + #d.journal)
    if grave then K.Son("alerte") end
    if ancien and ancien.enCours and not e.enCours and not grave then K.Son("indice") end

    P.MajGestes()
    P.MajBlessures()
end)

A.Net.Receive("soins.fermer", function(d)
    local V = P.V
    if V and V.lit == d.lit and IsValid(V.fen) then
        V.fermeParServeur = true
        V.fen:Fermer()
    end
end)

-- Rechargement à chaud : l'écran ouvert (anciennes classes) est refermé proprement.
if P.V and IsValid(P.V.fen) then P.V.fen:Fermer(true) end

