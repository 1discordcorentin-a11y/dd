-- oink.industries
-- lua source: addons/lp_pourboires/lua/entities/lp_pourboires/cl_init.lua
include("shared.lua")

local nuit, carte, bord = Color(11,20,40), Color(19,30,54), Color(34,48,77)
local orMat, clair, ivoire, doux = Color(198,163,94), Color(243,239,227), Color(243,239,227), Color(155,164,185)
for nom, taille in pairs({Titre = 28, Texte = 18, Petit = 15, Montant = 24, Logo = 50}) do
    local poids = nom == "Texte" and 500 or 800
    local police = LPHud and LPHud.Config.Polices[poids] or "Roboto"
    surface.CreateFont("Pot." .. nom, {font = police, size = taille, weight = poids, extended = true})
end

local function texte(s, police, x, y, couleur, align)
    draw.SimpleText(s, "Pot." .. police, x, y, couleur, align or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

-- Même géométrie pour l'objet posé et son aperçu dans le F4.
local pieces = {
    {Vector(-5.8,-5.8,-5.5), Vector(5.8,5.8,4.6), carte},
    {Vector(-5.85,-5.85,-5.9), Vector(5.85,5.85,-5.45), orMat},
    {Vector(-6,-6,4.55), Vector(6,6,4.85), orMat},
    {Vector(-6,-6,4.85), Vector(6,6,5.9), nuit},
    {Vector(-0.57,-3.3,5.91), Vector(0.57,3.3,5.98), orMat},
    {Vector(-0.33,-3,5.99), Vector(0.33,3,6.04), Color(3,5,10)}
}
local faces = {}
for i = 0, 3 do
    local a = Angle(0, i * 90, 0)
    faces[i + 1] = {a:Forward() * 5.84, Angle(0, a.y + 90, 90)}
end

function ENT.DessinerPot(ent, apercu)
    local pos, ang = ent:GetPos(), ent:GetAngles()
    render.SetColorMaterial()
    for _, p in ipairs(pieces) do render.DrawBox(pos, ang, p[1], p[2], p[3]) end
    if not apercu and EyePos():DistToSqr(pos) > 400 ^ 2 then return end
    for _, face in ipairs(faces) do
        local origine, rotation = LocalToWorld(face[1], face[2], pos, ang)
        if apercu or rotation:Up():Dot(EyePos() - origine) > 0 then
            cam.Start3D2D(origine, rotation, 0.045)
                texte("LP", "Logo", 0, -26, orMat, TEXT_ALIGN_CENTER)
                surface.SetDrawColor(orMat)
                surface.DrawRect(-24, 6, 48, 2)
                texte("POURBOIRES", "Montant", 0, 36, ivoire, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
    end
end

function ENT:Draw()
    self.DessinerPot(self)
end

local dessinerPot = ENT.DessinerPot
function ENT.DessinerApercuF4(_, ent)
    dessinerPot(ent, true)
    return false
end

local function court(nom, largeur)
    surface.SetFont("Pot.Texte")
    if surface.GetTextSize(nom) <= largeur then return nom end
    while #nom > 0 and surface.GetTextSize(nom .. "…") > largeur do
        nom = nom:gsub(".[\128-\191]*$", "")
    end
    return nom .. "…"
end

local function bouton(parent, x, y, w, h, label, action)
    local b = vgui.Create("DButton", parent)
    b:SetPos(x, y)
    b:SetSize(w, h)
    b:SetText("")
    b.DoClick = action
    b.Paint = function(self, largeur, hauteur)
        local actif = self:IsEnabled()
        local couleur = self.principal and actif and (self:IsHovered() and clair or orMat)
        draw.RoundedBox(9, 0, 0, largeur, hauteur, couleur or (actif and self:IsHovered() and bord or carte))
        if self.choisi then draw.RoundedBox(2, 14, hauteur - 4, largeur - 28, 3, orMat) end
        texte(self.label or label, "Texte", largeur/2, hauteur/2, couleur and nuit or (actif and ivoire or doux), TEXT_ALIGN_CENTER)
    end
    return b
end

local function formulaire(f, pot)
    local saisie = vgui.Create("DTextEntry", f)
    saisie:SetPos(28, 218)
    saisie:SetSize(304, 48)
    saisie:SetFont("Pot.Montant")
    saisie:SetTextColor(ivoire)
    saisie:SetCursorColor(orMat)
    saisie:SetUpdateOnType(true)
    saisie.AllowInput = function(_, c) return not c:match("^%d$") end
    saisie.Paint = function(self, w, h)
        draw.RoundedBox(9, 0, 0, w, h, self:HasFocus() and orMat or bord)
        draw.RoundedBox(8, 1, 1, w-2, h-2, carte)
        if self:GetText() == "" and not self:HasFocus() then texte("Autre montant", "Texte", 14, h/2, doux) end
        self:DrawTextEntryText(ivoire, bord, orMat)
    end
    local function montant()
        local s = saisie:GetText()
        return #s <= 5 and s:match("^%d+$") and tonumber(s) or 0
    end
    local choix = {}
    for i, valeur in ipairs({5, 10, 20, 50}) do
        local n = valeur
        local b = bouton(f, 28 + (i-1)*94, 164, 86, 42, n .. " €", function()
            saisie:SetText(tostring(n))
            saisie:KillFocus()
        end)
        choix[n] = b
    end
    local valider = bouton(f, 28, 306, 368, 50, "Donner", function()
        local n = montant()
        if n < 1 or n > pot.Plafond or not LocalPlayer():canAfford(n) then return end
        net.Start("LP.Pot.Donner")
        net.WriteEntity(pot)
        net.WriteUInt(n, 16)
        net.SendToServer()
        f:Close()
    end)
    valider.principal = true
    local alerte = Color(255,145,151)
    valider:SetEnabled(false)
    valider.Think = function(self)
        if not IsValid(pot) then return end
        local n = montant()
        local valide = n >= 1 and n <= pot.Plafond
        local possible = valide and LocalPlayer():canAfford(n)
        self:SetEnabled(possible)
        self.label = possible and ("Donner " .. DarkRP.formatMoney(n)) or "Donner"
        local vide = saisie:GetText() == ""
        f.teinte = (possible or vide) and doux or alerte
        if possible then
            f.aide = "Le versement est immédiat."
        elseif valide then
            f.aide = "Solde insuffisant. Choisis un montant plus bas."
        else
            f.aide = "Choisis un montant de 1 € à " .. DarkRP.formatMoney(pot.Plafond) .. "."
        end
        for v, b in pairs(choix) do b.choisi = v == n end
    end
end

local function historique(f)
    f.total = DarkRP.formatMoney(net.ReadDouble())
    local liste = vgui.Create("DScrollPanel", f)
    if LPHud and LPHud.StyliserListe then LPHud.StyliserListe(liste) end
    liste:SetPos(28, 164)
    liste:SetSize(368, 192)
    local nb = net.ReadUInt(4)
    f.vide = nb == 0
    for i = 1, nb do
        local nom, somme = court(net.ReadString(), 226), DarkRP.formatMoney(net.ReadUInt(16))
        local ligne = liste:Add("DPanel")
        ligne:Dock(TOP)
        ligne:DockMargin(0, 0, 0, 6)
        ligne:SetTall(42)
        ligne.Paint = function(_, w, h)
            draw.RoundedBox(8, 0, 0, w, h, carte)
            texte(nom, "Texte", 12, h/2, ivoire)
            texte("+ " .. somme, "Texte", w-12, h/2, orMat, TEXT_ALIGN_RIGHT)
        end
    end
end

local fenetre
net.Receive("LP.Pot.Ouvrir", function()
    local pot, chef = net.ReadEntity(), net.ReadEntity()
    if not IsValid(pot) or not IsValid(chef) then return end
    if IsValid(fenetre) then fenetre:Remove() end
    local proprio = chef == LocalPlayer()
    local nom = court(chef:Nick(), 350)
    local fin = CurTime() + 59
    local f = vgui.Create("DFrame")
    fenetre = f
    f:SetSize(424, 384)
    f:Center()
    f:SetTitle("")
    f:SetDraggable(false)
    f:ShowCloseButton(false)
    f:SetBackgroundBlur(true)
    f:MakePopup()
    f.Paint = function(self, w, h)
        draw.RoundedBox(18, 0, 0, w, h, bord)
        draw.RoundedBox(17, 1, 1, w-2, h-2, nuit)
        texte("LIBERTY PARIS   /   POURBOIRES", "Petit", 28, 33, orMat)
        texte(proprio and "Mes pourboires" or "Laisser un pourboire", "Titre", 28, 72, ivoire)
        texte(proprio and "Total reçu" or nom, "Texte", 28, 104, doux)
        if proprio then
            texte(self.total, "Montant", w-28, 104, clair, TEXT_ALIGN_RIGHT)
            texte("DERNIERS DONS", "Petit", 28, 142, doux)
            if self.vide then texte("Aucun pourboire pour le moment.", "Texte", w/2, 246, doux, TEXT_ALIGN_CENTER) end
        else
            texte("MONTANT", "Petit", 28, 142, doux)
            texte("€", "Montant", 364, 242, orMat, TEXT_ALIGN_CENTER)
            texte(self.aide or "", "Petit", 28, 285, self.teinte or doux)
        end
    end
    local penser = f.Think
    f.Think = function(self)
        if not IsValid(pot) or not IsValid(chef) or not LocalPlayer():Alive() or CurTime() >= fin
            or EyePos():DistToSqr(pot:GetPos()) > pot.Portee ^ 2 or input.IsKeyDown(KEY_ESCAPE) then
            self:Close()
            return
        end
        penser(self)
    end
    bouton(f, 360, 18, 36, 34, "×", function() f:Close() end):SetTooltip("Fermer (Échap)")
    if proprio then historique(f) else formulaire(f, pot) end
end)

