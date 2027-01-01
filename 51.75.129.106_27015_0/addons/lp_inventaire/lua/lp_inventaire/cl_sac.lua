-- oink.industries
-- lua source: addons/lp_inventaire/lua/lp_inventaire/cl_sac.lua
--[[-------------------------------------------------------------------------
    lp_inventaire : affichage du sac à dos (client)
    - Sac à dos en main : petit aperçu des emplacements au-dessus de la capsule + rappel des touches.
    - Clic droit : fenêtre du sac (sortir, ranger ce qu'on porte, déplacer, poser, diviser).
    - Sac au sol (mort) : fenêtre de fouille.
    - Étiquettes 3D des objets au sol.
    Style lp_hud (bleu nuit opaque, Manrope, LP Icones). Rien n'est dessiné quand le sac n'est pas en main.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local cfg = LPInv.Config
local OP = LPInv.OP
local Inv = LPInv.C
local HC = H.Config
local C = HC.Couleurs
local S = H.S
local floor, max, min = math.floor, math.max, math.min
local AMBRE = C.Or

---------------------------------------------------------------- polices et icônes
local P, L = {}, {}
local function polices()
    P.Num    = H.Police("InvNum", 700, 10)
    P.Qte    = H.Police("InvQte", 800, 11)
    P.Nom    = H.Police("InvNom", 700, 13)
    P.Info   = H.Police("InvInfo", 600, 13)
    P.Aide   = H.Police("InvAide", 600, 12)
    P.Titre  = H.Police("InvTitre", 800, 15)
    P.Sous   = H.Police("InvSous", 600, 11)
    P.Bouton = H.Police("InvBouton", 700, 13)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()

local GLYPHES = {
    cible = 57516, cable = 58595, boite = 57641, cadenas = 57611, sortir = 57830,
    utiliser = 57830, diviser = 58432, poser = 58453, sac = 58056, ranger = 58453, detruire = 57742,
    armor = 57688,
}
local car, polIco = {}, {}
for k, v in pairs(GLYPHES) do car[k] = utf8.char(v) end
local function icone(nom, cx, cy, taille, c, a)
    local g = car[nom] or car.boite
    taille = max(6, floor(taille + 0.5))
    if not polIco[taille] then
        surface.CreateFont("LPInv.Ico" .. taille, { font = HC.PoliceIcones or "LP Icones", size = taille, weight = 400, extended = true, antialias = true })
        polIco[taille] = "LPInv.Ico" .. taille
    end
    surface.SetFont(polIco[taille])
    local w, h = surface.GetTextSize(g)
    surface.SetTextColor(c[1], c[2], c[3], a or 255)
    surface.SetTextPos(floor(cx - w / 2 + 0.5), floor(cy - h / 2 + 0.5))
    surface.DrawText(g)
end
LPInv.Icone = icone
local function iconeObjet(it) local d = LPInv.Def(it) return d and d.icone or "boite" end

local function hautCapsule() return ScrH() - S(HC.Capsule.Marge or 28) - S(44) end

---------------------------------------------------------------- une case
local function dessinerCase(k, x, y, t, survol, a, numero, panneau)
    local it = Inv.cases[k]
    local verrou = k > Inv.ouvertes
    a = (a or 255) * (verrou and 0.5 or 1)
    H.BoiteBord(x, y, t, t, S(10), survol and C.Survol or C.Carte, survol and AMBRE or C.Bord, a)
    if numero then H.Texte(tostring(k), P.Num, x + S(6), y + S(3), C.TexteDoux, a) end
    if verrou then icone("cadenas", x + t - S(10), y + S(10), S(10), C.TexteDoux, a) end
    if not it then return end
    local def = LPInv.Def(it)
    local kev, kmax = LPInv.KevlarObjet(it)
    -- gilet : icône à la couleur du gilet (éclaircie pour rester lisible) + jauge de kevlar restant
    local ci = def and def.couleur and { 90 + def.couleur[1] * 0.65, 90 + def.couleur[2] * 0.65, 90 + def.couleur[3] * 0.65 } or C.Texte
    -- 1.9.0 : aperçu 3D du modèle (gilets : icône à leur couleur, plus lisible)
    local m3d = not (def and def.couleur) and LPInv.Apercu3D
        and LPInv.Apercu3D(it, x + S(4), y + S(4), t - S(8), t - S(8) - (kev and S(5) or 0), a, panneau)
    if not m3d then icone(iconeObjet(it), x + t / 2, y + t / 2 - (kev and S(3) or 0), S(21), ci, a) end
    if kev then
        local bw = t - S(18)
        H.Boite(x + S(9), y + t - S(9), bw, S(3), S(1), C.Champ, a)
        H.Boite(x + S(9), y + t - S(9), math.max(S(2), bw * kev / kmax), S(3), S(1), C.Texte, a)
    end
    if it.n > 1 then H.Texte(tostring(it.n), P.Qte, x + t - S(6), y + t - S(3) - L.Qte, C.Texte, a, 2) end
    if LPInv.EstIllegal(it) then H.Boite(x + S(9), y + t - S(3), t - S(18), S(2), S(1), C.Rouge, a) end
end

local function pilule(texte, info, cx, y, a)
    local tw = H.Largeur(texte, P.Nom)
    local iw = info and H.Largeur(" · " .. info, P.Info) or 0
    local h = S(28)
    local w = tw + iw + S(28)
    local x = floor(cx - w / 2)
    H.BoiteBord(x, y, w, h, h / 2, C.Fond, C.Bord, a)
    H.Texte(texte, P.Nom, x + S(14), y + (h - L.Nom) / 2, C.Texte, a)
    if info then H.Texte(" · " .. info, P.Info, x + S(14) + tw, y + (h - L.Info) / 2, C.TexteGris, a) end
    return h
end

---------------------------------------------------------------- aperçu (sac à dos en main)
local fenetre, voileSac
function LPInv.DessinerApercu()
    if IsValid(fenetre) or not Inv.charge then return end
    local t, gap = S(40), S(5)
    local n = Inv.visibles
    local w = n * t + (n - 1) * gap
    local x0 = floor(ScrW() / 2 - w / 2)
    local y = hautCapsule() - S(10) - t
    for k = 1, n do dessinerCase(k, x0 + (k - 1) * (t + gap), y, t, false, 255, false) end
    local h = pilule("Sac à dos " .. LPInv.Occupe() .. "/" .. Inv.ouvertes, "clic gauche : ranger ce que tu vises · clic droit : ouvrir", ScrW() / 2, y - S(8) - S(28), 255)
    LPHud.DecalageAlerte = t + S(10) + h + S(8)
end

hook.Add("HUDPaint", "LPInv.Apercu", function()
    local ply = LocalPlayer()
    local w = IsValid(ply) and ply:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == cfg.Sac and ply:Alive() and not IsValid(fenetre) then
        LPInv.DessinerApercu()
    else
        LPHud.DecalageAlerte = 0
    end
end)

---------------------------------------------------------------- fenêtre du sac à dos
local menu
local function fermerMenu() if IsValid(menu) then menu:Remove() end menu = nil end
function LPInv.FermerSacADos()
    fermerMenu()
    if IsValid(voileSac) then voileSac:Remove() end     -- la fenêtre est un enfant du voile
    fenetre, voileSac = nil, nil
end
function LPInv.SacADosOuvert() return IsValid(fenetre) end

-- danger : ligne rouge qui demande un 2e clic de confirmation (Détruire)
local function ligneMenu(parent, y, w, ico, texte, fn, danger)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetPos(S(6), y)
    b:SetSize(w - S(12), S(32))
    b.Paint = function(self, bw, bh)
        local conf = self.confirmer
        if conf then H.Boite(0, 0, bw, bh, S(8), { 64, 34, 42 })
        elseif self:IsHovered() then H.Boite(0, 0, bw, bh, S(8), C.Actif) end
        local c = danger and C.Rouge or C.Texte
        icone(ico, S(16), bh / 2, S(14), danger and C.Rouge or C.TexteGris)
        H.Texte(conf and "Confirmer : détruire" or texte, P.Bouton, S(34), (bh - L.Bouton) / 2, c)
    end
    b.DoClick = function(self)
        if danger and not self.confirmer then self.confirmer = true return end
        fermerMenu() fn()
    end
    return y + S(34)
end

local function ouvrirMenu(k, ax, ay)
    fermerMenu()
    local it = Inv.cases[k]
    if not it or not IsValid(fenetre) then return end
    local def = LPInv.Def(it)
    local lignes = {}
    if LPInv.Swep(it) and not def.inconnu then lignes[#lignes + 1] = { "sortir", "Prendre en main", function() LPInv.Action(OP.SORTIR, k) end } end
    if def.utiliser then lignes[#lignes + 1] = { "utiliser", def.libelleUtiliser or "Utiliser", function() LPInv.Action(OP.UTILISER, k) end } end
    if it.n > 1 then lignes[#lignes + 1] = { "diviser", "Diviser la pile", function() LPInv.Action(OP.DIVISER, k) end } end
    if not def.inconnu then lignes[#lignes + 1] = { "poser", "Poser au sol", function() LPInv.Action(OP.POSER, k) end } end
    lignes[#lignes + 1] = { "detruire", "Détruire", function() LPInv.Action(OP.DETRUIRE, k) end, true }
    local w = S(210)
    local titreH = S(10) + L.Titre + S(2) + L.Sous + S(10)
    local h = titreH + S(4) + #lignes * S(34) + S(6)
    menu = vgui.Create("DPanel", fenetre:GetParent())
    menu:SetSize(w, h)
    menu:SetPos(math.Clamp(ax - w / 2, S(10), ScrW() - w - S(10)), math.Clamp(ay - h - S(8), S(10), ScrH() - h - S(10)))
    local nom = LPInv.NomObjet(it) .. (it.n > 1 and (" ×" .. it.n) or "")
    local sous = it.o == "arme" and (it.d and it.d.serie and ("N° " .. it.d.serie) or "Arme") or (def.description or "")
    if it.o == "entite" and it.d and it.d.serie then sous = it.d.serie end      -- 1.7.3 : libellé (ex. « 2 500 g · 100 % »)
    local kev, kmax = LPInv.KevlarObjet(it)
    if kev then sous = "Kevlar " .. kev .. " / " .. kmax end
    menu.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(12), C.Fond, C.Bord)
        H.Texte(H.Couper(nom, P.Titre, pw - S(24)), P.Titre, S(14), S(10), C.Texte)
        H.Texte(H.Couper(sous, P.Sous, pw - S(24)), P.Sous, S(14), S(10) + L.Titre + S(2), C.TexteGris)
        H.Rect(S(10), titreH, pw - S(20), 1, C.Separateur)
    end
    local y = titreH + S(4)
    for _, l in ipairs(lignes) do y = ligneMenu(menu, y, w, l[1], l[2], l[3], l[4]) end
end

local function nomArme(w)
    local n = w:GetPrintName()
    if string.sub(n, 1, 1) == "#" then n = language.GetPhrase(string.sub(n, 2)) end
    return n
end

function LPInv.OuvrirSacADos()
    if not Inv.charge then return end
    if IsValid(fenetre) then return LPInv.FermerSacADos() end
    local voile = vgui.Create("EditablePanel")
    voileSac = voile
    voile:SetSize(ScrW(), ScrH())
    voile:MakePopup()
    voile:SetKeyboardInputEnabled(false)
    voile.Paint = function() end
    voile.OnMousePressed = function() if IsValid(menu) then fermerMenu() else LPInv.FermerSacADos() end end
    voile.OnRemove = function() fermerMenu() end

    local pad, t, gap = S(16), S(56), S(8)
    local etat = { drag = nil }
    local f = vgui.Create("EditablePanel", voile)
    fenetre = f
    local function construire()
        f:Clear()
        local n = Inv.visibles
        local W = max(S(380), pad * 2 + n * t + (n - 1) * gap)
        local rangeables = LPInv.Rangeables()
        local gilet = LPInv.GiletPorte(LocalPlayer())
        if gilet then table.insert(rangeables, 1, { LPGilet = gilet }) end
        -- puces « Sur toi » (2 par ligne)
        local puceH, puceW = S(34), floor((W - pad * 2 - gap) / 2)
        local lignesPuces = max(1, math.ceil(#rangeables / 2))
        local yCases = S(48)
        local yAide = yCases + t + S(10)
        local ySurToi = yAide + L.Aide + S(16)
        local yPuces = ySurToi + L.Aide + S(8)
        local Ht = yPuces + lignesPuces * (puceH + S(6)) + S(6) + S(36) + pad
        f:SetSize(W, Ht)
        f:SetPos(ScrW() / 2 - W / 2, hautCapsule() - S(12) - Ht)
        local x0 = floor(W / 2 - (n * t + (n - 1) * gap) / 2)
        local function caseSous(mx, my)
            if my < yCases or my > yCases + t then return nil end
            for k = 1, n do
                local x = x0 + (k - 1) * (t + gap)
                if mx >= x and mx <= x + t then return k end
            end
        end
        f.Paint = function(self, w, h)
            H.BoiteBord(0, 0, w, h, S(14), C.Fond, C.Bord)
            icone("sac", pad + S(8), S(24), S(16), C.TexteGris)
            H.Texte("Sac à dos", P.Titre, pad + S(24), S(24) - L.Titre / 2, C.Texte)
            H.Texte(LPInv.Occupe() .. " / " .. Inv.ouvertes, P.Sous, w - pad, S(24) - L.Sous / 2, C.TexteGris, 255, 2)
            local mx, my = self:CursorPos()
            local survol = caseSous(mx, my)
            for k = 1, n do
                local x = x0 + (k - 1) * (t + gap)
                if etat.drag ~= k then dessinerCase(k, x, yCases, t, survol == k, 255, true, self) else H.BoiteBord(x, yCases, t, t, S(10), C.Champ, C.Bord) end
            end
            local it = survol and Inv.cases[survol]
            local aide = "Clic pour équiper  ·  Clic droit pour les options  ·  Glisser pour déplacer"
            if it then
                aide = LPInv.NomObjet(it) .. (it.n > 1 and (" ×" .. it.n) or "")
                if it.o == "arme" and it.d and it.d.serie then aide = aide .. " · n° " .. it.d.serie end
                if it.o == "entite" and it.d and it.d.serie then aide = aide .. " · " .. it.d.serie end
                local kev, kmax = LPInv.KevlarObjet(it)
                if kev then aide = aide .. " · kevlar " .. kev .. " / " .. kmax .. " · clic : enfiler" end
                if survol > Inv.ouvertes then aide = aide .. " · emplacement VIP verrouillé" end
            end
            H.Texte(H.Couper(aide, P.Aide, w - pad * 2), P.Aide, w / 2, yAide, it and C.Texte or C.TexteDoux, 255, 1)
            H.Rect(pad, ySurToi - S(8), w - pad * 2, 1, C.Separateur)
            H.Texte("SUR TOI", P.Sous, pad, ySurToi, C.TexteDoux)
            if #rangeables == 0 then H.Texte("Les armes de métier et l’équipement restent sur toi.", P.Aide, pad, yPuces + S(8), C.TexteDoux) end
            if etat.drag and Inv.cases[etat.drag] then
                H.Boite(mx - t / 2, my - t / 2, t, t, S(10), AMBRE, 220)
                H.Boite(mx - t / 2 + S(2), my - t / 2 + S(2), t - S(4), t - S(4), S(8), C.Actif, 235)
                if not (LPInv.Apercu3D and LPInv.Apercu3D(Inv.cases[etat.drag], mx - t / 2 + S(4), my - t / 2 + S(4), t - S(8), t - S(8), 255, self)) then
                    icone(iconeObjet(Inv.cases[etat.drag]), mx, my, S(21), C.Texte)
                end
            end
        end
        f.OnMousePressed = function(self, code)
            local mx, my = self:CursorPos()
            local k = caseSous(mx, my)
            if IsValid(menu) then fermerMenu() end
            if not k or not Inv.cases[k] then return end
            if code == MOUSE_RIGHT then
                local sx, sy = self:LocalToScreen(x0 + (k - 1) * (t + gap) + t / 2, yCases)
                return ouvrirMenu(k, sx, sy)
            end
            if code == MOUSE_LEFT then etat.drag, etat.dx, etat.dy = k, mx, my end
        end
        f.OnMouseReleased = function(self, code)
            if code ~= MOUSE_LEFT or not etat.drag then return end
            local a = etat.drag
            etat.drag = nil
            local mx, my = self:CursorPos()
            local b = caseSous(mx, my)
            local bouge = math.abs(mx - etat.dx) + math.abs(my - etat.dy) > S(6)
            local itA = Inv.cases[a]
            local defA = itA and LPInv.Def(itA)
            if not bouge and b == a then
                -- simple clic : prendre en main ; objet sans version « en main » mais utilisable (gilet) : l'utiliser
                if defA and not LPInv.Swep(itA) and defA.utiliser then LPInv.Action(OP.UTILISER, a)
                else LPInv.Action(OP.SORTIR, a) end
            elseif b and b ~= a then LPInv.Action(OP.DEPLACER, a, b) end
        end
        for i, w in ipairs(rangeables) do
            local b = vgui.Create("DButton", f)
            b:SetText("")
            b:SetPos(pad + ((i - 1) % 2) * (puceW + gap), yPuces + floor((i - 1) / 2) * (puceH + S(6)))
            b:SetSize(puceW, puceH)
            local nom, ico, classe, teinte
            if w.LPGilet then
                -- gilet porté : son nom + kevlar restant (mis à jour en direct)
                local g = w.LPGilet
                nom = function() return "Gilet · " .. math.max(0, LocalPlayer():Armor()) end
                ico, classe = "armor", "!gilet"
                teinte = { 90 + g.couleur[1] * 0.65, 90 + g.couleur[2] * 0.65, 90 + g.couleur[3] * 0.65 }
            else
                nom = nomArme(w)
                classe = w:GetClass()
                local id = LPInv.RangeableSac(LocalPlayer(), classe)
                ico = id == "arme" and "cible" or (LPInv.Objets[id] and LPInv.Objets[id].icone or "boite")
            end
            b.Paint = function(self, bw, bh)
                H.Boite(0, 0, bw, bh, S(9), self:IsHovered() and C.Actif or C.Champ)
                icone(ico, S(18), bh / 2, S(14), teinte or C.Texte)
                H.Texte(H.Couper(isfunction(nom) and nom() or nom, P.Bouton, bw - S(90)), P.Bouton, S(34), (bh - L.Bouton) / 2, C.Texte)
                H.Texte("Ranger", P.Aide, bw - S(12), (bh - L.Aide) / 2, self:IsHovered() and AMBRE or C.TexteGris, 255, 2)
            end
            b.DoClick = function()
                if w.LPGilet then LPInv.Action(OP.RANGER, "!gilet")
                elseif IsValid(w) then LPInv.Action(OP.RANGER, classe) end
            end
        end
        local fb = vgui.Create("DButton", f)
        fb:SetText("")
        fb:SetSize(W - pad * 2, S(34))
        fb:SetPos(pad, Ht - pad - S(34))
        fb.Paint = function(self, bw, bh)
            H.Boite(0, 0, bw, bh, bh / 2, self:IsHovered() and C.ActifBord or C.Champ)
            H.Texte("Fermer", P.Bouton, bw / 2, (bh - L.Bouton) / 2, C.Texte, 255, 1)
        end
        fb.DoClick = function() LPInv.FermerSacADos() end
        f.LPArmes = #rangeables
    end
    construire()
    f.Think = function(self)
        local ply = LocalPlayer()
        if gui.IsGameUIVisible() then gui.HideGameUI() return LPInv.FermerSacADos() end
        if not ply:Alive() or ply:InVehicle() then return LPInv.FermerSacADos() end
        -- armes portées changées (rangée / sortie) : on refait la liste
        if #LPInv.Rangeables() + (LPInv.GiletPorte(ply) and 1 or 0) ~= self.LPArmes then construire() end
    end
    f.LPReconstruire = construire
end
hook.Add("LPInv_Etat", "LPInv.SacADos", function()
    fermerMenu()
    if IsValid(fenetre) and fenetre.LPReconstruire then fenetre.LPReconstruire() end
end)
hook.Add("LPHud_Echelle", "LPInv.SacADos", function() polices() LPInv.FermerSacADos() end)

---------------------------------------------------------------- sac au sol (mort)
local sacSol
local function fermerSacSol(envoyer)
    if IsValid(sacSol) then sacSol:Remove() end
    sacSol = nil
    if envoyer then LPInv.Action(OP.SAC_FERMER) end
end

hook.Add("LPInv_Sac", "LPInv.SacSol", function()
    local d = Inv.sac
    if not d then return fermerSacSol(false) end
    fermerSacSol(false)
    local w = S(320)
    local ligneH = S(40)
    local titreH = S(46)
    local h = titreH + #d.items * (ligneH + S(4)) + S(48)
    sacSol = vgui.Create("EditablePanel")
    sacSol:SetSize(w, h)
    sacSol:SetPos(ScrW() / 2 - w / 2, hautCapsule() - S(16) - h)
    sacSol:MakePopup()
    sacSol:SetKeyboardInputEnabled(false)
    sacSol.Paint = function(_, pw)
        H.BoiteBord(0, 0, pw, h, S(14), C.Fond, C.Bord)
        icone("sac", S(24), S(24), S(16), C.TexteGris)
        H.Texte("Sac à dos (au sol)", P.Titre, S(42), S(24) - L.Titre / 2, C.Texte)
        H.Texte(#d.items .. " objet" .. (#d.items > 1 and "s" or ""), P.Sous, pw - S(16), S(24) - L.Sous / 2, C.TexteGris, 255, 2)
    end
    sacSol.Think = function()
        local e = Entity(d.ent)
        local ply = LocalPlayer()
        if not IsValid(e) or not ply:Alive() or ply:GetPos():DistToSqr(e:GetPos()) > (cfg.SacDistance + 20) ^ 2 or gui.IsGameUIVisible() then
            if gui.IsGameUIVisible() then gui.HideGameUI() end
            fermerSacSol(true)
        end
    end
    for i, it in ipairs(d.items) do
        local b = vgui.Create("DButton", sacSol)
        b:SetText("")
        b:SetPos(S(10), titreH + (i - 1) * (ligneH + S(4)))
        b:SetSize(w - S(20), ligneH)
        b.Paint = function(self, bw, bh)
            H.Boite(0, 0, bw, bh, S(9), self:IsHovered() and C.Actif or C.Champ)
            icone(iconeObjet(it), S(20), bh / 2, S(16), C.Texte)
            local nom = LPInv.NomObjet(it) .. (it.n > 1 and (" ×" .. it.n) or "")
            H.Texte(H.Couper(nom, P.Bouton, bw - S(110)), P.Bouton, S(40), (bh - L.Bouton) / 2, C.Texte)
            H.Texte("Prendre", P.Aide, bw - S(12), (bh - L.Aide) / 2, self:IsHovered() and AMBRE or C.TexteGris, 255, 2)
            if LPInv.EstIllegal(it) then H.Boite(S(8), bh - S(3), S(24), S(2), S(1), C.Rouge) end
        end
        b.DoClick = function()
            net.Start("LPInv.Action") net.WriteUInt(OP.SAC_PRENDRE, 4) net.WriteUInt(i, 4) net.SendToServer()
        end
    end
    local f = vgui.Create("DButton", sacSol)
    f:SetText("")
    f:SetSize(w - S(20), S(34))
    f:SetPos(S(10), h - S(42))
    f.Paint = function(self, bw, bh)
        H.Boite(0, 0, bw, bh, bh / 2, self:IsHovered() and C.ActifBord or C.Champ)
        H.Texte("Fermer", P.Bouton, bw / 2, (bh - L.Bouton) / 2, C.Texte, 255, 1)
    end
    f.DoClick = function() fermerSacSol(true) end
end)

---------------------------------------------------------------- étiquettes 3D (objets au sol, sacs)
surface.CreateFont("LPInv.Etiq", { font = (HC.Polices and HC.Polices[800]) or "Roboto", size = 34, weight = 800, extended = true, antialias = true })
surface.CreateFont("LPInv.EtiqSous", { font = (HC.Polices and HC.Polices[600]) or "Roboto", size = 24, weight = 600, extended = true, antialias = true })
local cFond, cTexte, cGris = Color(C.Fond[1], C.Fond[2], C.Fond[3], 235), Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(C.TexteGris[1], C.TexteGris[2], C.TexteGris[3])
function LPInv.DessinerEtiquette(e, titre, sous)
    local _, mx = e:GetRenderBounds()
    local pos = e:GetPos() + Vector(0, 0, max(8, mx.z) + 8)
    local ang = Angle(0, EyeAngles().y - 90, 90)
    cam.Start3D2D(pos, ang, 0.06)
        surface.SetFont("LPInv.Etiq")
        local tw = surface.GetTextSize(titre)
        surface.SetFont("LPInv.EtiqSous")
        local sw = surface.GetTextSize(sous)
        local w, h = max(tw, sw) + 48, 92
        draw.RoundedBox(20, -w / 2, -h, w, h, cFond)
        draw.SimpleText(titre, "LPInv.Etiq", 0, -h + 12, cTexte, TEXT_ALIGN_CENTER)
        draw.SimpleText(sous, "LPInv.EtiqSous", 0, -h + 52, cGris, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

