-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/cl_casier.lua
--[[-------------------------------------------------------------------------
    lp_moderation : casier administratif (client)
    - Section « Casier administratif » dans la fiche d'un joueur (F6) :
      compteurs, Avertir, Ajouter une note, dernières entrées.
    - Page « Casiers » du panneau : entrées récentes, recherche (nom, SteamID,
      motif, staff), casier complet d'un joueur même hors ligne (ex. banni).
    - Les responsables peuvent retirer une entrée (elle reste visible, barrée).
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local cfg = LPMod.Config
local A   = LPMod.Acces
local C   = H.Config.Couleurs
local S   = H.S
local T   = LPMod.Tickets
local M   = LPMod.Panneau
local floor, max, min = math.floor, math.max, math.min

local K = LPMod.Casier or {}
LPMod.Casier = K
K.par = K.par or {}          -- sid64 → { lignes, t }
K.demandes = K.demandes or {}

local P, L = {}, {}
local function polices()
    P.Section = LPMod.Police("CsSection", 700, 12)
    P.Nom     = LPMod.Police("CsNom", 700, 13)
    P.Texte   = LPMod.Police("CsTexte", 500, 12)
    P.Petit   = LPMod.Police("CsPetit", 600, 11)
    P.Badge   = LPMod.Police("CsBadge", 700, 10)
    P.Bouton  = LPMod.Police("CsBouton", 700, 12)
    P.Chiffre = LPMod.Police("CsChiffre", 800, 15)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPMod.Casier", polices)

local function moi() return LocalPlayer() end
local function peut(a) return IsValid(moi()) and LPMod.Peut(moi(), a) end
local function bouton(parent) local b = vgui.Create("DButton", parent) b:SetText("") b:SetCursor("hand") return b end
local TYPES = cfg.Casier.Types

---------------------------------------------------------------- réseau
function K.Demander(sid, force)
    if not sid or sid == "" then return end
    if not force and (K.demandes[sid] or 0) > RealTime() then return end
    K.demandes[sid] = RealTime() + 8
    net.Start("LPMod.Casier") net.WriteUInt(1, 2) net.WriteString(sid) net.SendToServer()
end
function K.Recents(recherche)
    net.Start("LPMod.Casier") net.WriteUInt(2, 2) net.WriteString(recherche or "") net.SendToServer()
end

net.Receive("LPMod.Casier", function()
    local mode, cle = net.ReadUInt(2), net.ReadString()
    local lignes = {}
    for i = 1, net.ReadUInt(7) do
        lignes[i] = { id = net.ReadUInt(32), t = net.ReadUInt(32), type = net.ReadString(), motif = net.ReadString(),
            duree = net.ReadInt(32), staff = net.ReadString(), sid = net.ReadString(), joueur = net.ReadString(),
            retire = net.ReadBool(), retirePar = net.ReadString() }
    end
    if mode == 1 then
        K.par[cle] = { lignes = lignes, t = RealTime() }
        if M.SidChoisi() == cle and M.reconstruireFiche and M.PageActuelle() == "joueurs" then
            local sc = IsValid(M.ficheScroll) and M.ficheScroll:GetVBar():GetScroll() or 0
            M.reconstruireFiche()
            if IsValid(M.ficheScroll) then M.ficheScroll:GetVBar():SetScroll(sc) end
        end
    elseif mode == 2 then
        K.recents = { cle = cle, lignes = lignes }
    elseif mode == 3 then
        K.AfficherMien(lignes)
        return
    end
    if K.remplir then K.remplir() end
end)

---------------------------------------------------------------- fenêtres
function K.Ajouter(sid, nom, typ)        -- typ : "avert" ou "note"
    local avert = typ == "avert"
    local w, h = S(460), S(250)
    local voile, f = T.Fenetre(w, h)
    f.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(14), C.F4Fond, C.F4Bord)
        H.Texte((avert and "Avertir " or "Note interne · ") .. H.Couper(nom ~= "" and nom or sid, P.Nom, pw - S(180)), P.Nom, S(20), S(18), C.Texte)
        H.Texte(avert and "Le joueur verra le motif (tout de suite, ou à sa prochaine connexion)."
            or "Visible uniquement par le staff. Le joueur n'est pas prévenu.", P.Petit, S(20), S(18) + L.Nom + S(6), C.TexteGris)
    end
    local zt = T.ZoneTexte(f, w - S(40), S(90), avert and "Motif de l'avertissement…" or "Note…", 255, true)
    zt:SetPos(S(20), S(18) + L.Nom + S(6) + L.Petit + S(12))
    zt.saisie:RequestFocus()
    local bw = (w - S(50)) / 2
    local an = T.PetitBouton(f, "Annuler", nil, nil, function() voile:Remove() end)
    an:SetSize(bw, S(38)) an:SetPos(S(20), h - S(18) - S(38))
    local ok = T.PetitBouton(f, avert and "Avertir" or "Ajouter la note", avert and "warning" or "file", avert and { 150, 104, 40 } or C.Bouton, function()
        local m = string.Trim(zt.saisie:GetValue() or "")
        if #m < 3 then H.Notifier(avert and "Le motif est obligatoire." or "La note est vide.", 1) return end
        net.Start("LPMod.CasierAjouter")
            net.WriteString(sid) net.WriteString(nom or "") net.WriteUInt(avert and 1 or 2, 2) net.WriteString(m)
        net.SendToServer()
        voile:Remove()
    end)
    ok:SetSize(bw, S(38)) ok:SetPos(S(30) + bw, h - S(18) - S(38))
end

local function retirer(l)
    local voile, f = T.Fenetre(S(420), S(160))
    f.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(14), C.F4Fond, C.F4Bord)
        H.Texte("Retirer cette entrée du casier ?", P.Nom, S(20), S(18), C.Texte)
        H.Texte("Elle restera visible, barrée, avec ton nom.", P.Petit, S(20), S(18) + L.Nom + S(6), C.TexteGris)
    end
    local an = T.PetitBouton(f, "Annuler", nil, nil, function() voile:Remove() end)
    an:SetSize(S(185), S(38)) an:SetPos(S(20), S(160) - S(18) - S(38))
    local ok = T.PetitBouton(f, "Retirer", "cross", C.Rouge, function()
        net.Start("LPMod.CasierRetirer") net.WriteUInt(l.id, 32) net.SendToServer()
        voile:Remove()
    end)
    ok:SetSize(S(185), S(38)) ok:SetPos(S(215), S(160) - S(18) - S(38))
end

---------------------------------------------------------------- une entrée
-- renvoie la hauteur utilisée
local function ligne(parent, x, y, w, l, avecJoueur, auClic)
    local ty = TYPES[l.type] or { l.type, C.TexteGris }
    local motif = l.motif ~= "" and l.motif or (l.type == "unban" and "Bannissement levé" or "Sans motif")
    local lignes = H.Lignes(motif, P.Texte, w - S(28) - S(90), 2)
    local h = S(10) + L.Nom + S(6) + #lignes * (L.Texte + S(3)) + S(8)
    local r = vgui.Create("DPanel", parent)
    r:SetPos(x, y) r:SetSize(w, h)
    if avecJoueur then
        local nom = H.Couper(l.joueur ~= "" and l.joueur or l.sid, P.Nom, w * 0.3)
        M.LienJoueur(r, S(14) + H.Largeur(ty[1], P.Badge) + S(14) + S(10), S(10), H.Largeur(nom, P.Nom), L.Nom, l.sid, l.joueur)
    end
    local a = l.retire and 120 or 255
    r.Paint = function(self, pw, ph)
        H.Boite(0, 0, pw, ph, S(10), (auClic and self:IsHovered()) and C.Actif or C.Carte)
        H.Boite(0, S(8), S(3), ph - S(16), S(2), ty[2], a)
        local bw = H.Largeur(ty[1], P.Badge) + S(14)
        H.Boite(S(14), S(10) + (L.Nom - S(20)) / 2, bw, S(20), S(10), ty[2], a)
        H.Texte(ty[1], P.Badge, S(14) + bw / 2, S(10) + (L.Nom - L.Badge) / 2, { 255, 255, 255 }, a, 1)
        local tx = S(14) + bw + S(10)
        if avecJoueur then
            tx = tx + H.Texte(H.Couper(l.joueur ~= "" and l.joueur or l.sid, P.Nom, pw * 0.3), P.Nom, tx, S(10), C.Texte, a) + S(10)
        end
        local info = os.date("%d/%m/%Y %H:%M", l.t) .. "  ·  " .. (l.staff ~= "" and l.staff or "staff")
        if l.type == "ban" and l.duree >= 0 then info = info .. "  ·  " .. LPMod.DureeTexte(l.duree) end
        H.Texte(info, P.Petit, tx, S(10) + (L.Nom - L.Petit) / 2, C.TexteDoux, a)
        local ly = S(10) + L.Nom + S(6)
        for _, li in ipairs(lignes) do
            local lw = H.Texte(li, P.Texte, S(14), ly, l.retire and C.TexteDoux or C.Texte)
            if l.retire then H.Rect(S(14), ly + L.Texte / 2, lw, 1, C.TexteDoux) end
            ly = ly + L.Texte + S(3)
        end
        if l.retire then
            H.Texte("retiré" .. (l.retirePar ~= "" and (" par " .. l.retirePar) or ""), P.Petit, pw - S(14), S(10) + (L.Nom - L.Petit) / 2, C.TexteDoux, 255, 2)
        end
    end
    if auClic then r:SetCursor("hand") r.OnMousePressed = function() auClic(l) end end
    if not l.retire and peut(A.casier_retirer) and l.sid ~= moi():SteamID64() then
        local b = bouton(r)
        b:SetSize(S(74), S(26)) b:SetPos(w - S(14) - S(74), h - S(8) - S(26))
        b.Paint = function(self, pw, ph)
            H.Boite(0, 0, pw, ph, ph / 2, self:IsHovered() and { 90, 40, 48 } or C.Champ)
            H.Texte("Retirer", P.Petit, pw / 2, (ph - L.Petit) / 2, self:IsHovered() and C.Texte or C.TexteGris, 255, 1)
        end
        b.DoClick = function() retirer(l) end
    end
    return h
end

local function compter(lignes)
    local n = { avert = 0, kick = 0, ban = 0, note = 0 }
    for _, l in ipairs(lignes or {}) do if not l.retire and n[l.type] then n[l.type] = n[l.type] + 1 end end
    return n
end

-- compteurs + boutons ; renvoie la hauteur
local function entete(parent, x, y, w, sid, nom, lignes, estMoi, actionBan)
    local n = compter(lignes)
    local r = vgui.Create("DPanel", parent)
    r:SetPos(x, y) r:SetSize(w, S(56))
    local cases = { { "Avertissements", n.avert, TYPES.avert[2] }, { "Expulsions", n.kick, TYPES.kick[2] },
        { "Bannissements", n.ban, TYPES.ban[2] }, { "Notes", n.note, TYPES.note[2] } }
    local largeur = 0
    for _, c in ipairs(cases) do
        c.largeur = max(S(96), H.Largeur(c[1], P.Petit) + S(28))
        largeur = largeur + c.largeur + S(8)
    end
    r.Paint = function(_, pw, ph)
        local cx = 0
        for _, c in ipairs(cases) do
            local cw = c.largeur
            H.Boite(cx, 0, cw, S(56), S(10), C.Carte)
            H.Texte(tostring(lignes and c[2] or "…"), P.Chiffre, cx + S(14), S(9), c[2] > 0 and c[3] or C.TexteGris)
            H.Texte(c[1], P.Petit, cx + S(14), S(9) + L.Chiffre + S(3), C.TexteDoux)
            cx = cx + cw + S(8)
        end
    end
    -- boutons à droite
    local bx, boutons = w, {}
    local function ajouterBouton(label, icone, couleur, fn)
        local b = T.PetitBouton(r, label, icone, couleur, fn)
        boutons[#boutons + 1] = b
        bx = bx - b:GetWide()
        b:SetPos(bx, (S(56) - b:GetTall()) / 2)
        bx = bx - S(6)
    end
    if not estMoi then
        if peut(A.casier) then ajouterBouton("Note", "file", nil, function() K.Ajouter(sid, nom, "note") end) end
        if actionBan then
            ajouterBouton(actionBan.nom, actionBan.icone, actionBan.couleur, actionBan.clic)
        end
        if peut(A.avertir) then ajouterBouton("Avertir", "warning", { 150, 104, 40 }, function() K.Ajouter(sid, nom, "avert") end) end
    end
    if #boutons > 0 and bx + S(6) < largeur then
        for _, b in ipairs(boutons) do b:SetY(S(64)) end
        r:SetTall(S(64) + boutons[1]:GetTall())
    end
    return r:GetTall()
end

---------------------------------------------------------------- section de la fiche
function K.Section(f, pad, y, cw, p, absent, actionBan)
    if not absent and not IsValid(p) then return y end
    local sid = absent and absent.sid or p:SteamID64() or ""
    local nom = absent and absent.nom or (LPMod.NomLog and LPMod.NomLog(p) or p:Nick())
    local d = K.par[sid]
    K.Demander(sid)
    local s = vgui.Create("DPanel", f)
    s:SetPos(pad, y) s:SetSize(cw, S(28))
    s.Paint = function(_, pw)
        H.Texte("Casier administratif", P.Section, 0, S(8), C.TexteGris)
        H.Rect(0, S(27), pw, 1, C.F4Ligne)
    end
    y = y + S(36)
    y = y + entete(f, pad, y, cw, sid, nom, d and d.lignes, sid == moi():SteamID64(), actionBan) + S(8)
    if not d then
        local v = vgui.Create("DPanel", f) v:SetPos(pad, y) v:SetSize(cw, S(30))
        v.Paint = function() H.Texte("Chargement…", P.Texte, 0, S(6), C.TexteDoux) end
        return y + S(30) + S(14)
    end
    if #d.lignes == 0 then
        local v = vgui.Create("DPanel", f) v:SetPos(pad, y) v:SetSize(cw, S(30))
        v.Paint = function() H.Texte("Casier vierge.", P.Texte, 0, S(6), C.TexteDoux) end
        return y + S(30) + S(14)
    end
    local nb = cfg.Casier.DansFiche or 6
    for i = 1, min(nb, #d.lignes) do
        y = y + ligne(f, pad, y, cw, d.lignes[i], false) + S(6)
    end
    if #d.lignes > nb then
        local b = bouton(f)
        b:SetPos(pad, y) b:SetSize(cw, S(30))
        b.Paint = function(self, pw, ph)
            H.Texte("Voir tout le casier (" .. #d.lignes .. " entrées)", P.Petit, pw / 2, (ph - L.Petit) / 2, self:IsHovered() and C.Texte or C.TexteGris, 255, 1)
        end
        b.DoClick = function() K.vue = { sid = sid, nom = nom } M.Page("casiers") end
        y = y + S(30)
    end
    return y + S(14)
end

---------------------------------------------------------------- page « Casiers »
local function page(zone)
    local zw, zh = zone:GetSize()
    local pad = S(26)
    local y = S(16)
    zone.Paint = nil
    if K.vue then
        local v = K.vue
        local retour = T.PetitBouton(zone, "Tous les casiers", "left", nil, function() K.vue = nil M.Page("casiers") end)
        retour:SetPos(pad, y)
        local copier = T.PetitBouton(zone, "Copier SteamID", nil, nil, function()
            SetClipboardText(util.SteamIDFrom64(v.sid)) H.Notifier("SteamID copié.", 4, 2)
        end)
        copier:SetPos(zw - pad - copier:GetWide(), y)
        local tx = pad + retour:GetWide() + S(14)
        M.LienJoueur(zone, tx, y, math.min(zw * 0.45, zw - pad - copier:GetWide() - tx), S(32), v.sid, v.nom)
        local haut = y
        zone.Paint = function()
            local d = K.par[v.sid]
            local nom = v.nom
            if (not nom or nom == "") and d and d.lignes[1] then nom = d.lignes[1].joueur end
            H.Texte(H.Couper(nom ~= "" and nom or "Joueur", P.Nom, zw * 0.45), P.Nom, tx, haut + (S(32) - L.Nom) / 2 - S(7), C.Texte)
            H.Texte(util.SteamIDFrom64(v.sid) .. (IsValid(player.GetBySteamID64(v.sid)) and "  ·  connecté" or "  ·  hors ligne"),
                P.Petit, tx, haut + (S(32) - L.Nom) / 2 - S(7) + L.Nom + S(2), C.TexteDoux)
        end
        y = y + S(32) + S(16)
    else
        local champ = M.ChampTexte(zone, S(380), S(36), "Nom, SteamID, motif ou staff…", nil)
        champ:SetPos(pad, y)
        champ.saisie:SetText(K.recherche or "")
        champ.saisie:SetUpdateOnType(false)
        champ.saisie.OnEnter = function(self)
            local q = string.Trim(self:GetValue() or "")
            K.recherche, K.recents = q, nil
            -- un SteamID exact ouvre directement le casier du joueur
            local sid = string.find(q, "^STEAM_%d:%d:%d+$") and util.SteamIDTo64(q) or (string.find(q, "^7656119%d+$") and q)
            if sid then K.vue = { sid = sid, nom = "" } K.Demander(sid, true) M.Page("casiers") return end
            K.remplir() K.Recents(q)
        end
        local rb = T.PetitBouton(zone, "Rechercher", "search", nil, function() champ.saisie:OnEnter() end)
        rb:SetPos(pad + S(380) + S(8), y + (S(36) - rb:GetTall()) / 2)
        local act = T.PetitBouton(zone, "Actualiser", nil, nil, function() K.recents = nil K.remplir() K.Recents(K.recherche) end)
        act:SetPos(zw - pad - act:GetWide(), y + (S(36) - act:GetTall()) / 2)
        y = y + S(36) + S(14)
    end

    local liste = vgui.Create("DScrollPanel", zone)
    liste:SetPos(pad, y) liste:SetSize(zw - pad * 2 + S(8), zh - y - S(14))
    M.Defilement(liste)
    local lw = liste:GetWide() - S(20)

    function K.remplir()
        if not IsValid(liste) then K.remplir = nil return end
        liste:Clear()
        local yy = 0
        local function message(t)
            local m = vgui.Create("DPanel", liste) m:SetPos(0, yy) m:SetSize(lw, S(50))
            m.Paint = function(_, w) H.Texte(t, P.Texte, w / 2, S(16), C.TexteGris, 255, 1) end
        end
        if K.vue then
            local v = K.vue
            local d = K.par[v.sid]
            local nom = v.nom ~= "" and v.nom or (d and d.lignes[1] and d.lignes[1].joueur) or ""
            yy = yy + entete(liste, 0, yy, lw, v.sid, nom, d and d.lignes, v.sid == moi():SteamID64()) + S(10)
            if not d then return message("Chargement…") end
            if #d.lignes == 0 then return message("Casier vierge.") end
            for _, l in ipairs(d.lignes) do yy = yy + ligne(liste, 0, yy, lw, l, false) + S(6) end
        else
            if not K.recents then return message("Chargement…") end
            if #K.recents.lignes == 0 then return message(K.recents.cle ~= "" and "Aucune entrée ne correspond." or "Aucun casier pour l'instant.") end
            for _, l in ipairs(K.recents.lignes) do
                yy = yy + ligne(liste, 0, yy, lw, l, true, function(e)
                    K.vue = { sid = e.sid, nom = e.joueur } K.Demander(e.sid, true) M.Page("casiers")
                end) + S(6)
            end
        end
    end
    K.remplir()
    if K.vue then K.Demander(K.vue.sid, true) elseif not K.recents then K.Recents(K.recherche) end
end

M.PagesExtra = M.PagesExtra or {}
local def = { id = "casiers", titre = "Casiers", icone = "file", acces = A.casier, construire = page }
local present = false
for i, pe in ipairs(M.PagesExtra) do if pe.id == def.id then M.PagesExtra[i] = def present = true end end
if not present then M.PagesExtra[#M.PagesExtra + 1] = def end

---------------------------------------------------------------- TAB : avertir
hook.Add("LPHud_TabOptions", "LPMod.Casier", function(cible, opts)
    if not IsValid(cible) or cible == moi() or not peut(A.avertir) then return end
    opts[#opts + 1] = { staff = true, "Avertir", "warning", function()
        if H.Tab and H.Tab.Fermer then H.Tab.Fermer() end
        K.Ajouter(cible:SteamID64(), LPMod.NomLog and LPMod.NomLog(cible) or cible:Nick(), "avert")
    end }
end)

---------------------------------------------------------------- joueurs : « Mon casier » (menu C)
-- Lecture seule : avertissements, expulsions, bannissements (les notes internes ne sont jamais envoyées).
function K.OuvrirMien()
    net.Start("LPMod.Casier") net.WriteUInt(3, 2) net.WriteString("") net.SendToServer()
end

function K.AfficherMien(lignes)
    if IsValid(K.fenetreMien) then K.fenetreMien:Remove() end
    local w, h = S(620), min(S(620), ScrH() - S(80))
    local voile, f = T.Fenetre(w, h)
    K.fenetreMien = voile
    local pad = S(24)
    f.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(16), C.F4Fond, C.F4Bord)
        H.Texte("Mes sanctions", P.Chiffre, pad, S(22), C.Texte)
        H.Texte("Les 120 dernières entrées de ton casier. Les sanctions retirées sont barrées.", P.Petit, pad, S(22) + L.Chiffre + S(6), C.TexteGris)
        -- compteurs
        local n = compter(lignes)
        local cx, cy = pad, S(22) + L.Chiffre + S(6) + L.Petit + S(16)
        for _, c in ipairs({ { "Avertissements", n.avert, TYPES.avert[2] }, { "Expulsions", n.kick, TYPES.kick[2] }, { "Bannissements", n.ban, TYPES.ban[2] } }) do
            local cw = (pw - pad * 2 - S(16)) / 3
            H.Boite(cx, cy, cw, S(56), S(10), C.Carte)
            H.Texte(tostring(c[2]), P.Chiffre, cx + S(14), cy + S(9), c[2] > 0 and c[3] or C.TexteGris)
            H.Texte(c[1], P.Petit, cx + S(14), cy + S(9) + L.Chiffre + S(3), C.TexteDoux)
            cx = cx + cw + S(8)
        end
    end
    local haut = S(22) + L.Chiffre + S(6) + L.Petit + S(16) + S(56) + S(16)
    local liste = vgui.Create("DScrollPanel", f)
    liste:SetPos(pad, haut) liste:SetSize(w - pad * 2 + S(8), h - haut - S(18) - S(40) - S(14))
    M.Defilement(liste)
    local lw = liste:GetWide() - S(20)
    local fe = T.PetitBouton(f, "Fermer", nil, nil, function() voile:Remove() end)
    fe:SetSize(w - pad * 2, S(40)) fe:SetPos(pad, h - S(18) - S(40))
    if #lignes == 0 then
        local m = vgui.Create("DPanel", liste)
        m:SetSize(lw, S(60))
        m.Paint = function(_, mw) H.Texte("Ton casier est vierge. Continue comme ça !", P.Texte, mw / 2, S(20), C.TexteGris, 255, 1) end
        return
    end
    local yy = 0
    for _, l in ipairs(lignes) do yy = yy + ligne(liste, 0, yy, lw, l, false) + S(6) end
end

hook.Add("LPHud_MenuC", "LPMod.Casier", function(items)
    local item = { label = "Mes sanctions", icone = "file", fn = function()
        if H.MenuC and H.MenuC.Fermer then H.MenuC.Fermer() end
        K.OuvrirMien()
    end }
    -- placé juste avant « Boutique » (sinon à la fin)
    local pos = #items + 1
    for i, it in ipairs(items) do if it.label == "Boutique" then pos = i break end end
    table.insert(items, pos, item)
end)

