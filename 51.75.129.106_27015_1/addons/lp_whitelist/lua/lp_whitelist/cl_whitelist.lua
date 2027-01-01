-- oink.industries
-- lua source: addons/lp_whitelist/lua/lp_whitelist/cl_whitelist.lua
--[[-------------------------------------------------------------------------
    lp_whitelist : client
    - LP_MetierAutorise côté client : le F4 grise / ouvre les métiers WL selon MES listes.
    - Menu C « Whitelist » (seulement si je peux gérer au moins une liste) : fenêtre avec
      les listes gérables, leurs membres (retirer) et les joueurs connectés (ajouter).
---------------------------------------------------------------------------]]
local cfg = LPWL.Config
LPWL.Mes = LPWL.Mes or {}

net.Receive("LPWL.Mes", function()
    local t = {}
    for _ = 1, net.ReadUInt(4) do t[net.ReadString()] = true end
    LPWL.Mes = t
end)

hook.Add("LP_MetierAutorise", "LPWL.Verifier", function(ply, id)
    if ply ~= LocalPlayer() or not LPWL.ParId[id] then return end
    if cfg.SuperadminPartout and ply:IsSuperAdmin() then return true end
    return LPWL.Mes[id] == true
end)

local H = LPHud
if not H then return end
local C = H.Config.Couleurs
local S = H.S
local floor, min = math.floor, math.min
local AMBRE = C.Faim

local P, L = {}, {}
local function polices()
    P.Titre  = H.Police("WlTitre", 800, 18)
    P.Nom    = H.Police("WlNom", 700, 13)
    P.Texte  = H.Police("WlTexte", 600, 12)
    P.Petit  = H.Police("WlPetit", 600, 11)
    P.Bouton = H.Police("WlBouton", 700, 12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPWL", polices)

local membres = {}         -- n de liste → { { perso, nom, par, t } }
net.Receive("LPWL.Liste", function()
    local n = net.ReadUInt(3)
    local l = {}
    for i = 1, net.ReadUInt(8) do
        l[i] = { perso = net.ReadUInt(32), nom = net.ReadString(), par = net.ReadString(), t = net.ReadUInt(32) }
    end
    membres[n] = l
    hook.Run("LPWL_Liste", n)
end)

local function demander(n) net.Start("LPWL.Demande") net.WriteUInt(n, 3) net.SendToServer() end

local st = { liste = nil, onglet = "membres", recherche = "" }   -- gardé entre deux ouvertures
local fond

local function fermer() if IsValid(fond) then fond:Remove() end fond = nil end

local function bouton(parent, texte, actif, fn, danger)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Paint = function(self, w, h)
        local conf = self.confirmer
        local on = actif and actif()
        local fondB = conf and { 64, 34, 42 } or (on and C.Actif or (self:IsHovered() and C.Survol or C.Champ))
        H.Boite(0, 0, w, h, S(8), fondB)
        if on then H.Boite(S(8), h - S(3), w - S(16), S(2), S(1), AMBRE) end
        local t = conf and "Confirmer" or (isfunction(texte) and texte() or texte)
        H.Texte(t, P.Bouton, w / 2, (h - L.Bouton) / 2, (danger or conf) and C.Rouge or C.Texte, 255, 1)
    end
    b.DoClick = function(self)
        if danger and not self.confirmer then self.confirmer = true return end
        fn()
    end
    return b
end

-- 1.0.4 (30/12) : dans « Ajouter un joueur », le VRAI nom du personnage (rpname de DarkRP) et non le nom de lp_reconnaissance :
-- « Inconnu #1024 » ne disait pas qui on inscrivait. Le numéro reste affiché à côté, pour faire le lien avec ce qu'on voit en jeu.
local function nomReel(p)
    local n = H.DV(p, "rpname")
    if not isstring(n) or n == "" then n = p:Nick() end
    return isstring(n) and n or ""
end
local function numeroDe(p)
    local n = LPConn and LPConn.Numero and LPConn.Numero(p)
    if n == nil or n == false then return nil end
    n = string.gsub(tostring(n), "^#", "")
    return n ~= "" and n ~= "0" and n or nil
end

local construireContenu
function LPWL.Ouvrir(metierSeul)
    local listes = LPWL.ListesGerables(LocalPlayer(), metierSeul)
    if #listes == 0 then return H.Notifier("Tu ne gères aucune whitelist.", 1, 3) end
    fermer()
    if not st.liste or not LPWL.PeutGerer(LocalPlayer(), cfg.Listes[st.liste].id, metierSeul) then st.liste = listes[1].n end
    local W, Ht = min(S(760), ScrW() - S(40)), min(S(560), ScrH() - S(40))
    fond = vgui.Create("EditablePanel")
    fond:SetSize(ScrW(), ScrH())
    fond:MakePopup()
    fond.Paint = function(_, w, h) surface.SetDrawColor(6, 7, 9, 160) surface.DrawRect(0, 0, w, h) end
    fond.OnMousePressed = fermer
    fond.OnKeyCodePressed = function(_, k) if k == KEY_ESCAPE then fermer() end end
    fond.Think = function() if gui.IsGameUIVisible() then gui.HideGameUI() fermer() end end
    local cadre = vgui.Create("EditablePanel", fond)
    cadre:SetSize(W, Ht)
    cadre:Center()
    local cote = S(210)
    cadre.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(16), C.F4Fond, C.F4Bord)
        H.Rect(cote, 0, 1, h, C.F4Ligne)
        H.Texte(not metierSeul and LocalPlayer():IsSuperAdmin() and "Whitelist · STAFF" or "Whitelist", P.Titre, S(22), S(20), C.Texte)
        H.Texte("Métiers que tu peux gérer", P.Petit, S(22), S(20) + L.Titre + S(2), C.TexteDoux)
    end
    -- listes
    local y = S(20) + L.Titre + S(2) + L.Petit + S(18)
    for _, l in ipairs(listes) do
        local b = bouton(cadre, l.nom, function() return st.liste == l.n end, function()
            st.liste, st.onglet = l.n, "membres"
            demander(l.n)
            construireContenu()
        end)
        b:SetPos(S(14), y)
        b:SetSize(cote - S(28), S(36))
        y = y + S(42)
    end
    local f = bouton(cadre, "Fermer", nil, fermer)
    f:SetPos(S(14), Ht - S(14) - S(36))
    f:SetSize(cote - S(28), S(36))
    -- zone de droite
    local zone = vgui.Create("EditablePanel", cadre)
    zone:SetPos(cote + 1, 0)
    zone:SetSize(W - cote - 1, Ht)
    LPWL.zone = zone
    demander(st.liste)
    construireContenu()
end

local function ligneJoueur(parent, w, texte, sous, action, fn, danger)
    local r = vgui.Create("DPanel", parent)
    r:SetSize(w, S(46))
    r.Paint = function(_, rw, rh)
        H.Boite(0, 0, rw, rh, S(10), C.Carte)
        H.Texte(H.Couper(texte, P.Nom, rw - S(150)), P.Nom, S(14), S(7), C.Texte)
        H.Texte(H.Couper(sous, P.Petit, rw - S(150)), P.Petit, S(14), S(7) + L.Nom + S(1), C.TexteDoux)
    end
    local b = bouton(r, action, nil, fn, danger)
    b:SetSize(S(110), S(30))
    b:SetPos(w - S(110) - S(8), S(8))
    return r
end

construireContenu = function()
    local zone = LPWL.zone
    if not IsValid(zone) then return end
    zone:Clear()
    local zw, zh = zone:GetSize()
    local pad = S(22)
    local l = cfg.Listes[st.liste]
    zone.Paint = function()
        H.Texte(l.nom, P.Titre, pad, S(20), C.Texte)
        local m = membres[st.liste]
        H.Texte((m and (#m .. " personnage" .. (#m > 1 and "s" or "")) or "chargement…") .. " · métier « " .. l.metier .. " »", P.Petit, pad, S(20) + L.Titre + S(2), C.TexteDoux)
    end
    local oy = S(20) + L.Titre + S(2) + L.Petit + S(14)
    local ow = floor((zw - pad * 2 - S(8)) / 2)
    local o1 = bouton(zone, "Membres", function() return st.onglet == "membres" end, function() st.onglet = "membres" construireContenu() end)
    o1:SetPos(pad, oy) o1:SetSize(ow, S(32))
    local o2 = bouton(zone, "Ajouter un joueur", function() return st.onglet == "ajouter" end, function() st.onglet = "ajouter" construireContenu() end)
    o2:SetPos(pad + ow + S(8), oy) o2:SetSize(ow, S(32))
    local sy = oy + S(32) + S(14)
    local scroll = vgui.Create("DScrollPanel", zone)
    scroll:SetPos(pad, sy)
    scroll:SetSize(zw - pad * 2, zh - sy - S(16))
    local vb = scroll:GetVBar()
    vb:SetWide(S(6)) vb:SetHideButtons(true) vb.Paint = function() end
    vb.btnGrip.Paint = H.Poignee
    local lw = zw - pad * 2 - S(10)
    local y = 0
    if st.onglet == "membres" then
        local m = membres[st.liste] or {}
        if #m == 0 then
            local v = vgui.Create("DPanel", scroll)
            v:SetSize(lw, S(60))
            v.Paint = function(_, w) H.Texte(membres[st.liste] and "Personne dans cette whitelist." or "Chargement…", P.Texte, w / 2, S(20), C.TexteGris, 255, 1) end
        end
        for _, r in ipairs(m) do
            local date = r.t > 0 and os.date("%d/%m/%Y", r.t) or ""
            local row = ligneJoueur(scroll, lw, r.nom ~= "" and r.nom or ("Personnage #" .. r.perso), "Ajouté par " .. (r.par ~= "" and r.par or "?") .. (date ~= "" and (" · " .. date) or ""),
                "Retirer", function()
                    net.Start("LPWL.Action") net.WriteUInt(2, 2) net.WriteUInt(st.liste, 3) net.WriteUInt(r.perso, 32) net.SendToServer()
                end, true)
            row:SetPos(0, y)
            y = y + S(52)
        end
    else
        -- recherche : nom du personnage, numéro (« 1024 »), nom vu en jeu (« Inconnu #1024 ») ou nom Steam
        scroll:SetPos(pad, sy + S(36) + S(10))
        scroll:SetSize(zw - pad * 2, zh - sy - S(36) - S(10) - S(16))
        local champ = vgui.Create("DTextEntry", zone)
        champ:SetPos(pad, sy)
        champ:SetSize(zw - pad * 2, S(36))
        champ:SetFont(P.Texte)
        champ:SetValue(st.recherche)
        champ:SetUpdateOnType(true)
        champ.Paint = function(self, w, h)
            H.Boite(0, 0, w, h, S(8), C.Champ)
            if self:GetValue() == "" and not self:HasFocus() then H.Texte("Rechercher un joueur (nom, numéro ou nom Steam)…", P.Texte, S(10), (h - L.Texte) / 2, C.TexteDoux) end
            self:DrawTextEntryText(Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(AMBRE[1], AMBRE[2], AMBRE[3]), Color(C.Texte[1], C.Texte[2], C.Texte[3]))
        end
        local remplir
        champ.OnValueChange = function(_, v) st.recherche = v or "" remplir() end
        remplir = function()
            scroll:Clear()
            local q = string.lower(string.Trim(st.recherche))
            local joueurs = {}
            for _, p in ipairs(player.GetAll()) do
                if not p:IsBot() then
                    local steam = p.SteamName and p:SteamName() or p:Nick()
                    local nom, num = nomReel(p), numeroDe(p)
                    if q == "" or string.find(string.lower(nom), q, 1, true) or string.find(string.lower(H.NomVisible(p)), q, 1, true)
                        or string.find(string.lower(steam), q, 1, true) or (num and string.find(num, q, 1, true)) then
                        joueurs[#joueurs + 1] = { p = p, nom = nom ~= "" and nom or steam, num = num, steam = steam }
                    end
                end
            end
            table.sort(joueurs, function(a, b) return string.lower(a.nom) < string.lower(b.nom) end)
            local yy = 0
            for _, j in ipairs(joueurs) do
                local p = j.p
                local job = p.getDarkRPVar and p:getDarkRPVar("job") or team.GetName(p:Team())
                local row = ligneJoueur(scroll, lw, j.nom, (j.num and ("n° " .. j.num .. " · ") or "") .. tostring(job or "") .. " · Steam : " .. j.steam, "Ajouter", function()
                    if not IsValid(p) then return end
                    net.Start("LPWL.Action") net.WriteUInt(1, 2) net.WriteUInt(st.liste, 3) net.WriteEntity(p) net.SendToServer()
                end)
                row:SetPos(0, yy)
                yy = yy + S(52)
            end
            if #joueurs == 0 then
                local v = vgui.Create("DPanel", scroll)
                v:SetSize(lw, S(60))
                v.Paint = function(_, w) H.Texte("Aucun joueur trouvé.", P.Texte, w / 2, S(20), C.TexteGris, 255, 1) end
            end
        end
        remplir()
    end
end

hook.Add("LPWL_Liste", "LPWL.Fenetre", function(n) if IsValid(fond) and n == st.liste and st.onglet == "membres" then construireContenu() end end)

-- menu C
hook.Add("LPHud_MenuC", "LPWL.Menu", function(items)
    if #LPWL.ListesGerables(LocalPlayer(), true) > 0 then
        items[#items + 1] = { label = "Whitelist", icone = "users", fn = function() LPWL.Ouvrir(true) end }
    end
    if LocalPlayer():IsSuperAdmin() then
        items[#items + 1] = { staff = true, label = "Toutes les whitelists", icone = "users", fn = function() LPWL.Ouvrir() end }
    end
end)
concommand.Add("lp_wl", function() LPWL.Ouvrir() end)

