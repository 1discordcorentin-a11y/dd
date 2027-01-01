-- oink.industries
-- lua source: addons/lp_garage/lua/lp_garage/cl_vehicule.lua
--[[-------------------------------------------------------------------------
    lp_garage : clés et coffre (client)
    - Outil « Clés » en main, en visant un véhicule Glide : petit cadenas ouvert / fermé sous le viseur
      (clic gauche verrouiller, clic droit déverrouiller, R coffre).
    - R sur un véhicule : ouvre le coffre au lieu du menu d'animations de DarkRP.
    - 1.8.0 : derrière un véhicule à coffre, « Appuie sur R pour ouvrir le coffre » ; R l'ouvre, sans les clés.
    - Fenêtre du coffre : sac à dos ↔ coffre (clic = déplacer), doubles des clés pour le propriétaire.
    - 1.10.0 : « À côté du véhicule » : objets posés au sol derrière le véhicule (imprimante, sac de butin…), rangés
      directement dans le coffre ; les objets du coffre en ressortent posés au sol derrière le véhicule.
    Le serveur décide de tout ; ce fichier affiche et envoie des demandes.
---------------------------------------------------------------------------]]
local G = LPGarage
local H = LPHud
local U = G.UI
if not H or not U then return end
local S = H.S
local C, P, L = U.C, U.P, U.L
local cfg = G.Config
local OP = { DEPOSER = 1, PRENDRE = 2, FERMER = 3, PRETER = 4, REPRENDRE = 5, RANGER = 6 }
local fenetre   -- fenêtre du coffre ouverte

local function vehiculeDe(e)
    if not IsValid(e) then return nil end
    if e.IsGlideVehicle then return e end
    local p = e:GetParent()
    if IsValid(p) and p.IsGlideVehicle then return p end
end

local function vise()
    local moi = LocalPlayer()
    if not IsValid(moi) or moi:InVehicle() or not moi:Alive() then return nil end
    local w = moi:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= "keys" then return nil end
    local tr = moi:GetEyeTrace()
    local v = vehiculeDe(tr.Entity)
    if not v or tr.HitPos:DistToSqr(moi:EyePos()) > cfg.ClesDistance ^ 2 then return nil end
    return v
end

---------------------------------------------------------------- 1.8.0 : derrière un véhicule à coffre → « Appuie sur R pour ouvrir le coffre »
-- recherche légère 5 fois par seconde (véhicules à moins de 400 u), rien dans HUDPaint à part le dessin
local auCoffre, auCoffreObjet
function G.PointCoffreClient(v)
    local mn, mx = v:OBBMins(), v:OBBMaxs()
    return v:LocalToWorld(Vector(mn.x - 30, (mn.y + mx.y) / 2, mn.z + 15))
end
timer.Create("LPGarage.AuCoffre", 0.2, 0, function()
    auCoffre = nil
    local moi = LocalPlayer()
    if not IsValid(moi) or not moi:Alive() or moi:InVehicle() or IsValid(fenetre) then return end
    local meilleur, d0 = nil, math.huge
    for _, e in ipairs(ents.FindInSphere(moi:GetPos(), 400)) do
        if e.IsGlideVehicle and e:GetNW2Int("LPCoffre", 0) > 0 and G.AuCoffre(moi, e) then
            local d = moi:GetPos():DistToSqr(e:GetPos())
            if d < d0 then meilleur, d0 = e, d end
        end
    end
    auCoffre = meilleur
    -- 1.10.2 : objet visé (ou tenu devant soi) près de l'arrière, d'une classe admise → « R : ranger … »
    auCoffreObjet = nil
    if IsValid(meilleur) and LPInv then
        local e = moi:GetEyeTrace().Entity
        local c = IsValid(e) and e:GetClass()
        if c and not e.IsGlideVehicle and e:GetPos():DistToSqr(G.PointCoffreClient(meilleur)) <= (cfg.CoffreEntiteDistance + 20) ^ 2
            and ((LPInv.EntiteCoffreVehicule and LPInv.EntiteCoffreVehicule(c)) or (LPInv.ClasseAutorisee and LPInv.Config
                and LPInv.Config.ListeBlanche and LPInv.Config.ListeBlanche.Active and LPInv.ClasseAutorisee(c))) then
            auCoffreObjet = (LPInv.NomEntite and LPInv.NomEntite(c)) or "l'objet"
        end
    end
end)

local aide = 0
hook.Add("HUDPaint", "LPGarage.AideCoffre", function()
    aide = H.Lisser(aide, IsValid(auCoffre) and 1 or 0, 10)
    if aide < 0.02 then return end
    local texte = auCoffreObjet and ("Appuie sur R pour ranger « " .. auCoffreObjet .. " » dans le coffre") or "Appuie sur R pour ouvrir le coffre"
    local tw = H.Largeur(texte, P.Texte)
    local touche = S(26)
    local w, h = tw + touche + S(34), S(40)
    local x, y = (ScrW() - w) / 2, ScrH() * 0.62
    H.Boite(x, y, w, h, S(10), C.Marine, 215 * aide)
    H.Boite(x + S(10), y + (h - touche) / 2, touche, touche, S(6), C.Or, 255 * aide)
    H.Texte("R", P.Gras, x + S(10) + touche / 2, y + (h - L.Gras) / 2, C.Marine, 255 * aide, 1)
    H.Texte(texte, P.Texte, x + S(24) + touche, y + (h - L.Texte) / 2, C.Ivoire, 255 * aide)
end)

---------------------------------------------------------------- R : coffre (derrière le véhicule, ou clés en main en visant)
hook.Add("PlayerBindPress", "LPGarage.Coffre", function(ply, bind, presse)
    if not presse or not string.find(bind, "+reload", 1, true) then return end
    local v = IsValid(auCoffre) and auCoffre or vise()
    if not v then return end
    net.Start("LPGarage.Vehicule")
    net.WriteEntity(v)
    net.SendToServer()
    return true
end)

---------------------------------------------------------------- cadenas discret (décision du 23/10 : pas de bandeau)
-- petit cadenas sous le viseur, ouvert ou fermé, seulement clés en main en visant un véhicule
local fondu, dernier = 0, nil
hook.Add("HUDPaint", "LPGarage.Cles", function()
    local v = vise()
    if v then dernier = v end
    fondu = H.Lisser(fondu, v and 1 or 0, 12)
    if fondu < 0.02 or not IsValid(dernier) then return end
    local ferme = dernier.GetIsLocked and dernier:GetIsLocked() or false
    local cx, cy = ScrW() / 2, ScrH() / 2 + S(34)
    H.Rond(cx, cy, S(13), C.Marine, 170 * fondu)
    H.Icone(ferme and "lock" or "unlock", cx, cy, S(13), ferme and C.Rouge or C.Ivoire, 235 * fondu)
end)

---------------------------------------------------------------- fenêtre du coffre
local function fermer(prevenir)
    if IsValid(fenetre) then fenetre:Remove() end
    fenetre = nil
    if prevenir then
        net.Start("LPGarage.CoffreOp") net.WriteUInt(OP.FERMER, 3) net.SendToServer()
    end
end

local function op(o, ecrire)
    net.Start("LPGarage.CoffreOp")
    net.WriteUInt(o, 3)
    if ecrire then ecrire() end
    net.SendToServer()
end

local function nomObjet(it)
    if it.nomAffiche then return it.nomAffiche end                       -- 1.10.0 : objet posé à côté
    local n = (LPInv and LPInv.NomObjet) and LPInv.NomObjet(it) or it.o
    if it.lib and it.lib ~= "" then n = n .. " · " .. it.lib end        -- 1.10.0 : libellé (argent stocké…)
    return n .. (it.n > 1 and (" ×" .. it.n) or "")
end
local function iconeObjet(it, cx, cy, t, c, a, panneau)
    -- 1.10.7 : aperçu 3D du modèle (lp_inventaire ≥ 1.9.0), sinon icône à plat
    if panneau and LPInv and LPInv.Apercu3D and LPInv.Apercu3D(it, cx - S(17), cy - S(17), S(34), S(34), a, panneau) then return end
    local d = LPInv and LPInv.Def and LPInv.Def(it)
    if LPInv and LPInv.Icone then LPInv.Icone(d and d.icone or "boite", cx, cy, t, c, a) end
end

-- ligne cliquable (objet) : texte d'action à droite
local function ligneObjet(parent, it, action, fn)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:Dock(TOP)
    b:DockMargin(0, 0, 0, S(6))
    b:SetTall(S(42))
    function b:Paint(bw, bh)
        local s = self:IsHovered()
        H.Boite(0, 0, bw, bh, S(10), s and C.Bord or C.Carte, 255)
        iconeObjet(it, S(22), bh / 2, S(16), C.Ivoire, 255, self)
        H.Texte(H.Couper(nomObjet(it), P.Texte, bw - S(120)), P.Texte, S(42), (bh - L.Texte) / 2, C.Ivoire, 255)
        H.Texte(action, P.Petit, bw - S(12), (bh - L.Petit) / 2, s and C.Or or C.Doux, 255, 2)
        if LPInv and LPInv.EstIllegal and LPInv.EstIllegal(it) then H.Boite(S(10), bh - S(4), S(24), S(2), S(1), C.Rouge, 255) end
        return true
    end
    b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") fn() end
    return b
end

local function colonne(parent, x, y, w, h)
    local sp = vgui.Create("DScrollPanel", parent)
    sp:SetPos(x, y)
    sp:SetSize(w, h)
    local vbar = sp:GetVBar()
    vbar:SetWide(S(5))
    function vbar:Paint() end
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    function vbar.btnGrip:Paint(bw, bh) H.Boite(0, 0, bw, bh, S(3), C.Bord, 255) end
    return sp
end

local D   -- dernier état reçu
local function construire()
    if not D then return fermer(false) end
    local ancienne = IsValid(fenetre) and fenetre
    local x0, y0
    if ancienne then x0, y0 = ancienne:GetPos() end
    if ancienne then ancienne:Remove() end
    local w = S(720)
    local hListe = S(300)
    local hDoubles = D.proprio and S(120) or 0
    local hProches = #D.proches > 0 and (S(22) + L.Gras + S(8) + math.min(#D.proches, 3) * S(48)) or 0   -- 1.10.0
    local h = S(88) + L.Gras + S(10) + hListe + hProches + hDoubles + S(24)
    local p = vgui.Create("EditablePanel")
    fenetre = p
    p:SetSize(w, h)
    if x0 then p:SetPos(x0, y0) else p:Center() end
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.t0 = ancienne and 0 or RealTime()
    function p:Think()
        if input.IsKeyDown(KEY_ESCAPE) then fermer(true) gui.HideGameUI() return end
        local moi, v = LocalPlayer(), Entity(D.ent)
        if not IsValid(moi) or not moi:Alive() or not IsValid(v) or moi:GetPos():DistToSqr(v:WorldSpaceCenter()) > (cfg.CoffreDistance + 30) ^ 2 then
            fermer(true)
        end
    end
    local colW = (w - S(48) - S(16)) / 2
    local yCol = S(88) + L.Gras + S(10)
    function p:Paint(pw, ph)
        local k = U.Sortie((RealTime() - self.t0) / 0.2)
        local a = 255 * k
        H.BoiteBord(0, 0, pw, ph, S(18), C.Marine, C.Bord, 245 * k)
        H.Rond(S(38), S(38), S(17), C.Carte, a)
        H.Icone("box", S(38), S(38), S(17), C.Or, a)
        H.Texte("Coffre · " .. D.nom, P.Titre, S(66), S(17), C.Ivoire, a)
        H.Texte((D.ferme and "Verrouillé" or "Déverrouillé") .. " · " .. #D.items .. " / " .. D.cap .. " emplacements", P.Sous, S(66), S(17) + L.Titre + S(2), C.Gris, a)
        H.Rect(S(24), S(72), pw - S(48), 1, C.Bord, a)
        H.Texte("Ton sac à dos", P.Gras, S(24), S(88), C.Ivoire, a)
        H.Texte("Coffre", P.Gras, S(24) + colW + S(16), S(88), C.Ivoire, a)
        local inv = LPInv and LPInv.C
        if not (inv and inv.charge) then H.Texte("Sac à dos indisponible", P.Petit, S(24), yCol + S(8), C.Doux, a) end
        if #D.items == 0 then H.Texte("Le coffre est vide.", P.Petit, S(24) + colW + S(16), yCol + S(8), C.Doux, a) end
        if #D.proches > 0 then                                           -- 1.10.0
            local yp = yCol + hListe + S(12)
            H.Rect(S(24), yp, pw - S(48), 1, C.Bord, a)
            H.Texte("À côté du véhicule", P.Gras, S(24), yp + S(10), C.Ivoire, a)
            H.Texte("Objets posés au sol derrière le véhicule", P.Petit, pw - S(24), yp + S(10) + (L.Gras - L.Petit) / 2, C.Doux, a, 2)
        end
        if D.proprio then
            local yd = yCol + hListe + hProches + S(12)
            H.Rect(S(24), yd, pw - S(48), 1, C.Bord, a)
            H.Texte("Doubles des clés", P.Gras, S(24), yd + S(10), C.Ivoire, a)
            if #D.doubles == 0 then H.Texte("Aucun double prêté.", P.Petit, S(24), yd + S(16) + L.Gras, C.Doux, a) end
        end
    end
    -- croix
    local x = vgui.Create("DButton", p)
    x:SetText("")
    x:SetSize(S(30), S(30))
    x:SetPos(w - S(54), S(22))
    function x:Paint(bw, bh)
        H.Boite(0, 0, bw, bh, S(8), self:IsHovered() and C.Bord or C.Carte, 255)
        H.Icone("cross", bw / 2, bh / 2, S(14), C.Ivoire, 255)
        return true
    end
    x.DoClick = function() surface.PlaySound("ui/buttonclick.wav") fermer(true) end

    -- sac à dos → coffre
    local gauche = colonne(p, S(24), yCol, colW, hListe)
    local inv = LPInv and LPInv.C
    if inv and inv.charge then
        for k = 1, inv.visibles or 0 do
            local it = inv.cases[k]
            if it then ligneObjet(gauche, it, "Déposer →", function() op(OP.DEPOSER, function() net.WriteUInt(k, 3) end) end) end
        end
    end
    -- coffre → sac à dos
    local droite = colonne(p, S(24) + colW + S(16), yCol, colW, hListe)
    for i, it in ipairs(D.items) do
        -- 1.10.0 : un objet (entité) ressort posé au sol derrière le véhicule
        ligneObjet(droite, it, it.o == "entite" and "Sortir ↓" or "← Prendre", function() op(OP.PRENDRE, function() net.WriteUInt(i, 5) end) end)
    end

    -- 1.10.0 : objets posés à côté du véhicule → coffre
    if #D.proches > 0 then
        local yp = yCol + hListe + S(12) + S(10) + L.Gras + S(8)
        local liste = colonne(p, S(24), yp, w - S(48), hProches - (S(22) + L.Gras + S(8)) + S(6))
        for _, o in ipairs(D.proches) do
            local it = { o = "entite", c = o.c, n = 1, nomAffiche = o.nom }
            ligneObjet(liste, it, "Ranger dans le coffre ↑", function() op(OP.RANGER, function() net.WriteUInt(o.idx, 16) end) end)
        end
    end

    -- doubles (propriétaire)
    if D.proprio then
        local yd = yCol + hListe + hProches + S(12) + S(10) + L.Gras + S(8)
        local xx = S(24)
        for i, nom in ipairs(D.doubles) do
            local b = U.Bouton(p, nom .. "  ×", false, function() op(OP.REPRENDRE, function() net.WriteUInt(i, 8) end) end)
            local bw = math.min(S(180), H.Largeur(nom, P.Bouton) + S(44))
            b:SetPos(xx, yd) b:SetSize(bw, S(30))
            b:SetTooltip("Reprendre le double")
            xx = xx + bw + S(8)
            if xx > w - S(220) then break end
        end
        local preter = U.Bouton(p, "Prêter un double", true, function(self)
            local m = vgui.Create("DMenu")
            local moi = LocalPlayer()
            local n = 0
            for _, pl in ipairs(player.GetAll()) do
                if pl ~= moi and pl:GetPos():DistToSqr(moi:GetPos()) <= cfg.DoubleDistance ^ 2 then
                    n = n + 1
                    m:AddOption(H.NomVisible and H.NomVisible(pl) or pl:Nick(), function()
                        op(OP.PRETER, function() net.WriteEntity(pl) end)
                    end)
                end
            end
            if n == 0 then m:AddOption("Personne à proximité"):SetEnabled(false) end
            m:Open()
        end)
        preter:SetPos(w - S(24) - S(180), yd)
        preter:SetSize(S(180), S(30))
    end
end

net.Receive("LPGarage.Coffre", function()
    local idx = net.ReadUInt(16)
    if idx == 0 then D = nil return fermer(false) end
    local d = { ent = idx, items = {}, doubles = {}, proches = {} }
    d.nom = net.ReadString()
    d.cap = net.ReadUInt(5)
    d.ferme = net.ReadBool()
    d.proprio = net.ReadBool()
    for i = 1, net.ReadUInt(5) do
        local it = { o = net.ReadString(), n = net.ReadUInt(16) }
        local c = net.ReadString()
        if c ~= "" then it.c = c end
        it.lib = net.ReadString()                                       -- 1.10.0
        d.items[i] = it
    end
    for i = 1, net.ReadUInt(4) do d.doubles[i] = net.ReadString() end
    for i = 1, net.ReadUInt(4) do                                       -- 1.10.0 : objets à côté du véhicule
        d.proches[i] = { idx = net.ReadUInt(16), c = net.ReadString(), nom = net.ReadString() }
    end
    D = d
    construire()
end)

-- le sac à dos change (dépôt, prise) : la colonne de gauche suit
hook.Add("LPInv_Etat", "LPGarage.Coffre", function()
    if IsValid(fenetre) and D then construire() end
end)

