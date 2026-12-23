-- oink.industries
-- lua source: addons/kvn_inventaire/lua/kvn_inventaire/cl_coffre.lua















local I = KvnInv
local cfg = I.Config
local E = I.Etat
local ACT, OP, MSG = I.ACT_COFFRE, I.COFFRE, I.MSG
local COL = I.Couleurs
local S = I.S
local BITS = I.BITS_CASE

I.EtatCoffre = I.EtatCoffre or { cap = 15, n = 15, cases = {}, version = 0 }
local K = I.EtatCoffre

local AIDE_SAC = "Clique sur un objet pour le mettre au coffre"
local AIDE_COFFRE = "Clique sur un objet pour le reprendre"
local COLONNES = 5

local fenetre
local G = { sac = { n = 0, cases = {} }, coffre = { n = 0, cases = {} } }



local function contenu(nom, i)
    return (nom == "sac" and E.cases or K.cases)[i]
end

local function compte(nom)
    if nom == "sac" then return E.pleines or 0, E.cap or 0 end
    local p = 0
    for i = 1, K.n do if K.cases[i] then p = p + 1 end end
    return p, K.cap
end

local function demander(act, i, c, j)
    net.Start("kvn_inv_coffre")
    net.WriteUInt(act, 3)
    if act == ACT.DEPOSER or act == ACT.RETIRER then

        net.WriteUInt(i, BITS)
        net.WriteUInt(I.CodeGenre[c.t] or 4, 3)
        net.WriteUInt(math.Clamp(c.q or 1, 1, 255), 8)
        net.WriteString(c.n or "")
        net.WriteUInt(j or 0, BITS)
    elseif act == ACT.DEPLACER then
        net.WriteUInt(i, BITS)
        net.WriteUInt(j or 0, BITS)
    end
    net.SendToServer()
end


local function passer(nom, i, j)
    local c = contenu(nom, i)
    if not c then return end
    surface.PlaySound("garrysmod/ui_click.wav")
    demander(nom == "sac" and ACT.DEPOSER or ACT.RETIRER, i, c, j)
end



local function mesurer()
    I.Polices()
    local D = I.Dessin.D
    local function carte(g, n)
        g.n, g.rangs = n, math.max(1, math.ceil(n / COLONNES))
        g.case, g.ecart, g.padX = S(D.case), S(D.ecart), S(D.padX)
        g.grilleW = COLONNES * g.case + (COLONNES - 1) * g.ecart
        g.grilleH = g.rangs * g.case + (g.rangs - 1) * g.ecart
        g.w = g.grilleW + 2 * g.padX
        g.h = S(D.padHaut) + S(D.entete) + S(D.ecartV) + g.grilleH + S(D.ecartV) + S(D.pied) + S(D.padBas)
    end
    carte(G.sac, math.max(E.n, E.cap))
    carte(G.coffre, math.max(K.n, K.cap))
    local ecart = S(40)
    local x0 = math.floor((ScrW() - (G.sac.w + ecart + G.coffre.w)) / 2)
    local y0 = math.floor((ScrH() - math.max(G.sac.h, G.coffre.h)) / 2)
    local function poser(g, x)
        g.x, g.y = x, y0
        g.entete = g.y + S(D.padHaut)
        local gx, gy = g.x + g.padX, g.entete + S(D.entete) + S(D.ecartV)
        g.pied = gy + g.grilleH + S(D.ecartV)
        g.cases = {}
        for i = 1, g.n do
            local c, r = (i - 1) % COLONNES, math.floor((i - 1) / COLONNES)
            g.cases[i] = { x = gx + c * (g.case + g.ecart), y = gy + r * (g.case + g.ecart) }
        end
    end
    poser(G.sac, x0)
    poser(G.coffre, x0 + G.sac.w + ecart)

    local f = S(D.fermer)
    G.fermer = { x = G.coffre.x + G.coffre.w - G.coffre.padX - f, y = G.coffre.entete + math.floor((S(D.entete) - f) / 2), t = f }
end

local function caseSous(x, y)
    local dans = I.Dessin.dans
    for _, nom in ipairs({ "sac", "coffre" }) do
        local g = G[nom]
        for i = 1, g.n do
            local r = g.cases[i]
            if dans(x, y, r.x, r.y, g.case, g.case) then return nom, i end
        end
    end
end

local function dansUneCarte(x, y)
    local dans = I.Dessin.dans
    return dans(x, y, G.sac.x, G.sac.y, G.sac.w, G.sac.h) or dans(x, y, G.coffre.x, G.coffre.y, G.coffre.w, G.coffre.h)
end



local PANEL = {}

function PANEL:Init()
    self.a0 = RealTime()
    self.mx, self.my = gui.MousePos()
    self.curseur = "arrow"
    self:SetCursor("arrow")
end

function PANEL:Survoler(x, y)
    self.mx, self.my = x, y
    self.surNom, self.surI = caseSous(x, y)
    local f = G.fermer
    self.surFermer = f and I.Dessin.dans(x, y, f.x, f.y, f.t, f.t)
    local main = self.surFermer or (self.surNom and contenu(self.surNom, self.surI))
    local curseur = self.glisse and "sizeall" or (main and "hand" or "arrow")
    if curseur ~= self.curseur then
        self.curseur = curseur
        self:SetCursor(curseur)
    end
end

function PANEL:OnCursorMoved(x, y)
    self:Survoler(x, y)
    local p = self.presse
    if p and not self.glisse and contenu(p.nom, p.i) and math.abs(x - p.x) + math.abs(y - p.y) > S(6) then
        self.glisse = p
        self:Survoler(x, y)
    end
end

function PANEL:OnMousePressed(code)
    local x, y = self:CursorPos()
    self:Survoler(x, y)
    if code == MOUSE_LEFT then
        if self.surFermer then
            I.FermerCoffre()
            return
        end
        if self.surNom and contenu(self.surNom, self.surI) then
            self.presse = { nom = self.surNom, i = self.surI, x = x, y = y }
            self:MouseCapture(true)
            return
        end
        if not dansUneCarte(x, y) then I.FermerCoffre() end
    elseif code == MOUSE_RIGHT and not dansUneCarte(x, y) then
        I.FermerCoffre()
    end
end

function PANEL:OnMouseReleased(code)
    if code ~= MOUSE_LEFT then return end
    self:MouseCapture(false)
    local x, y = self:CursorPos()
    local p, g = self.presse, self.glisse
    self.presse, self.glisse = nil, nil
    self:Survoler(x, y)
    local nom, j = self.surNom, self.surI
    if g then
        if not nom or (nom == g.nom and j == g.i) then return end
        if nom ~= g.nom then
            passer(g.nom, g.i, j)
        elseif nom == "coffre" then
            surface.PlaySound("garrysmod/ui_click.wav")
            K.cases[g.i], K.cases[j] = K.cases[j], K.cases[g.i]
            demander(ACT.DEPLACER, g.i, nil, j)
        else
            I.MessageCoffre("Les cases du sac se rangent depuis le sac.", MSG.INFO)
        end
        return
    end
    if p and nom == p.nom and j == p.i then passer(p.nom, p.i, 0) end
end

function PANEL:OnMouseWheeled()
    return true
end

function PANEL:Think()
    local ply = LocalPlayer()
    local ent = K.ent
    if not IsValid(ply) or not ply:Alive() or not IsValid(ent) then I.FermerCoffre() return end
    if gui.IsGameUIVisible() then
        gui.HideGameUI()
        I.FermerCoffre()
        return
    end
    local portee = ((cfg.Coffre and cfg.Coffre.PorteeGarder) or 240) - 8
    if ply:EyePos():DistToSqr(ent:WorldSpaceCenter()) > portee * portee then I.FermerCoffre() return end
    if math.max(E.n, E.cap) ~= G.sac.n or math.max(K.n, K.cap) ~= G.coffre.n then mesurer() end
end

function PANEL:Pied(nom)
    if nom == "coffre" then
        local m = self.msg
        if m then
            if RealTime() < m.fin then return m.texte, m.couleur end
            self.msg = nil
        end
    end
    local g = self.glisse
    if g then
        if self.surNom ~= nom then return "", COL.craie50 end
        if g.nom ~= nom then return nom == "coffre" and "Relâche pour le mettre ici" or "Relâche pour le reprendre ici", COL.or_ end
        return nom == "coffre" and "Relâche pour ranger" or "", COL.craie50
    end
    if nom == "coffre" and self.surFermer then return "Fermer le coffre", COL.craie50 end
    if self.surNom == nom then
        local c = contenu(nom, self.surI)
        if c then return c.q > 1 and (c.n .. "  " .. c.qte) or c.n, COL.craie70 end
    end
    return nom == "sac" and AIDE_SAC or AIDE_COFFRE, COL.craie50
end



local function dessinerCases(self, nom, dy)
    local Dd = I.Dessin
    local D, P = Dd.D, Dd.P
    local g = G[nom]
    local taille, rayon, bord = g.case, S(D.rayonCase), S(2)
    local marge = S(D.marge)
    local icone = taille - 2 * marge
    local glisse = self.glisse
    for i = 1, g.n do
        local r = g.cases[i]
        local x, y = r.x, r.y + dy
        local c = contenu(nom, i)
        local survol = self.surNom == nom and self.surI == i
        local deplace = glisse and glisse.nom == nom and glisse.i == i
        if not c or deplace then
            if survol and glisse and not deplace then
                Dd.boite(rayon, x, y, taille, taille, P.caseVideSurvol, COL.lagonClair, bord)
            else
                draw.RoundedBox(rayon, x, y, taille, taille, P.caseVide)
            end
            if c then Dd.icone(c, x + marge, y + marge, icone, 70) end
        else
            if survol then
                y = y - S(2)
                Dd.boite(rayon, x, y, taille, taille, P.case, glisse and COL.lagonClair or P.bordSurvol, bord)
            else
                draw.RoundedBox(rayon, x, y, taille, taille, P.case)
            end
            Dd.icone(c, x + marge, y + marge, icone)
            if c.q > 1 then
                draw.SimpleText(c.qte, "KvnInv_T14", x + taille - S(9), y + taille - S(6), COL.encre, 2, 4)
                draw.SimpleText(c.qte, "KvnInv_T14", x + taille - S(9), y + taille - S(8), COL.or_, 2, 4)
            end
        end
    end
end

local function dessinerCarte(self, nom, dy)
    local Dd = I.Dessin
    local D, P = Dd.D, Dd.P
    local g = G[nom]
    local x, y, w, h = g.x, g.y + dy, g.w, g.h
    for k = 1, 4 do
        local e = S(6) * k
        draw.RoundedBox(S(D.rayon) + e, x - e, y - e + S(18), w + 2 * e, h + 2 * e, P.ombre)
    end
    Dd.boite(S(D.rayon), x, y, w, h, P.fond, P.bord, S(2))


    local hx, hy = x + g.padX, g.entete + dy
    local lt = S(D.logo)
    local ly = hy + math.floor((S(D.entete) - lt) / 2)
    local milieu = hy + math.floor(S(D.entete) / 2)
    draw.RoundedBox(math.floor(lt / 2) + S(2), hx - S(2), ly - S(2), lt + S(4), lt + S(4), nom == "coffre" and COL.or_ or COL.lagon)
    if Dd.logo:IsError() then
        draw.RoundedBox(math.floor(lt / 2), hx, ly, lt, lt, COL.encre)
        draw.SimpleText("K", "KvnInv_T17", hx + lt / 2, ly + lt / 2, COL.craie, 1, 1)
    else
        surface.SetMaterial(Dd.logo)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(hx, ly, lt, lt)
    end
    draw.SimpleText(nom == "coffre" and "Ton coffre" or "Ton sac", "KvnInv_T22", hx + lt + S(10), milieu, COL.craie, 0, 1)

    local droite = x + w - g.padX
    if nom == "coffre" then
        local f = G.fermer
        local fy = f.y + dy
        draw.RoundedBox(math.floor(f.t / 2), f.x, fy, f.t, f.t, self.surFermer and P.fermerSurvol or P.fermer)
        draw.SimpleText("×", "KvnInv_G20", f.x + f.t / 2, fy + f.t / 2 - S(1), self.surFermer and COL.craie or COL.craie70, 1, 1)
        droite = f.x - S(12)
    end
    local pleines, cap = compte(nom)
    local total = " / " .. cap
    surface.SetFont("KvnInv_T17")
    local tw = surface.GetTextSize(total)
    draw.SimpleText(total, "KvnInv_T17", droite, milieu, COL.craie42, 2, 1)
    draw.SimpleText(tostring(pleines), "KvnInv_T17", droite - tw, milieu, COL.craie, 2, 1)

    dessinerCases(self, nom, dy)

    local texte, couleur = self:Pied(nom)
    texte = Dd.couper(texte, "KvnInv_M12", w - 2 * g.padX)
    draw.SimpleText(texte, "KvnInv_M12", x + w / 2, g.pied + dy + math.floor(S(D.pied) / 2), couleur, 1, 1)
end

function PANEL:Paint(w, h)
    local a = math.min(1, (RealTime() - self.a0) / 0.16)
    local e = 1 - (1 - a) ^ 3
    surface.SetAlphaMultiplier(e)
    I.Dessin.decor(w, h)
    local dy = math.floor((1 - e) * S(16))
    dessinerCarte(self, "sac", dy)
    dessinerCarte(self, "coffre", dy)

    local g = self.glisse
    local c = g and contenu(g.nom, g.i)
    if c then
        local D = I.Dessin.D
        local t = S(D.case - 2 * D.marge + 6)
        I.Dessin.icone(c, self.mx - t / 2, self.my - t / 2, t, 240)
        if c.q > 1 then
            draw.SimpleText(c.qte, "KvnInv_T14", self.mx + t / 2 - S(4), self.my + t / 2 + S(2), COL.encre, 2, 4)
            draw.SimpleText(c.qte, "KvnInv_T14", self.mx + t / 2 - S(4), self.my + t / 2, COL.or_, 2, 4)
        end
    end
    surface.SetAlphaMultiplier(1)
    return true
end

function PANEL:OnRemove()
    hook.Remove("RenderScreenspaceEffects", "KvnInv_FlouCoffre")
end

vgui.Register("KvnInvCoffre", PANEL, "EditablePanel")



function I.CoffreOuvert()
    return IsValid(fenetre)
end

local function ouvrir()
    if IsValid(fenetre) then mesurer() return end
    if I.PanneauOuvert and I.PanneauOuvert() then I.Fermer() end
    mesurer()
    I.Dessin.flouAllumer("KvnInv_FlouCoffre")
    fenetre = vgui.Create("KvnInvCoffre")
    fenetre:SetPos(0, 0)
    fenetre:SetSize(ScrW(), ScrH())
    fenetre:MakePopup()
    fenetre:SetKeyboardInputEnabled(false)
    fenetre:Survoler(fenetre:CursorPos())
    surface.PlaySound("garrysmod/ui_return.wav")

    local Menus = KAVEN and KAVEN.Menus
    if Menus then
        if isfunction(Menus.Enregistrer) then
            Menus.Enregistrer("coffre", function() return IsValid(fenetre) end, function() I.FermerCoffre() end)
        end
        if isfunction(Menus.FermerAutres) then Menus.FermerAutres("coffre") end
    end
end

function I.FermerCoffre()
    hook.Remove("RenderScreenspaceEffects", "KvnInv_FlouCoffre")
    local etait = IsValid(fenetre)
    if etait then fenetre:Remove() end
    fenetre = nil
    if etait then

        net.Start("kvn_inv_coffre")
        net.WriteUInt(ACT.FERMER, 3)
        net.SendToServer()
    end
end


function I.MessageCoffre(texte, genre)
    if not IsValid(fenetre) then return false end
    local couleur = genre == MSG.ERREUR and COL.corailClair or (genre == MSG.OK and COL.lagonClair or COL.craie70)
    fenetre.msg = { texte = texte, couleur = couleur, fin = RealTime() + 2.6 }
    return true
end



net.Receive("kvn_inv_coffre", function()
    local op = net.ReadUInt(2)
    if op == OP.OUVRIR then
        local ouvrirFenetre = net.ReadBool()
        K.ent = net.ReadEntity()
        K.cap = net.ReadUInt(BITS)
        K.n = net.ReadUInt(BITS)
        local cases = {}
        for i = 1, K.n do cases[i] = I.LireCase() end
        K.cases = cases
        K.version = K.version + 1
        if ouvrirFenetre then ouvrir() elseif IsValid(fenetre) then mesurer() end
    elseif op == OP.CASES then
        K.cap = net.ReadUInt(BITS)
        K.n = net.ReadUInt(BITS)
        local a = net.ReadUInt(BITS)
        K.cases[a] = I.LireCase()
        local b = net.ReadUInt(BITS)
        if b > 0 then K.cases[b] = I.LireCase() end
        for i = K.n + 1, 64 do K.cases[i] = nil end
        K.version = K.version + 1
    elseif op == OP.FERMER then
        I.FermerCoffre()
    end
end)


function I.FenetreCoffre() return fenetre end
I.GeometrieCoffre = G


hook.Add("OnScreenSizeChanged", "KvnInv_Coffre", function()
    if IsValid(fenetre) then I.FermerCoffre() end
end)

