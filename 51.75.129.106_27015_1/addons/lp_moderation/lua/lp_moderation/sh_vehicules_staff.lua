-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/sh_vehicules_staff.lua
-- Menu G : LPHud vérifie aussi la portée et recalcule les actions côté serveur.
local function vehicule(ent)
    if not IsValid(ent) then return end
    if ent.IsGlideVehicle then return ent end
    local parent = ent:GetParent()
    if IsValid(parent) and parent.IsGlideVehicle then return parent end
end

local function ajouter(id, nom, icone, ordre, possible, action)
    LPHud.Actions.Ajouter("staff_vehicule_" .. id, {
        nom = nom, icone = icone, ordre = ordre, staff = true,
        cible = function(ent) return vehicule(ent) ~= nil end,
        disponible = function(ply, ent)
            if not LPMod.EnService(ply) or not LPMod.Peut(ply, LPMod.Acces.service) then return false end
            return possible(vehicule(ent))
        end,
        executer = function(ply, ent)
            local outil = LPMod.Outil
            if not outil or not outil.Autorise(ply) then return end
            local v = vehicule(ent)
            if not v or vehicule(outil.Vise(ply)) ~= v or not possible(v) then return end
            local message = action(ply, v)
            local plaque = v:GetNWString("ll_plate", "")
            local identite = v:GetClass() .. " #" .. v:EntIndex() .. " " .. plaque
            LPMod.Log("staff", ply, outil.Proprietaire(v), "[Véhicule] " .. nom .. " · " .. identite)
            if message then DarkRP.notify(ply, 0, 4, message) end
        end,
    })
end

ajouter("reparer", "Réparer le véhicule", "settings", 90, function(v)
    return not v.hasExploded and (CLIENT or isfunction(v.Repair))
end, function(_, v)
    v:Repair()
    for _, roue in pairs(v.wheels or {}) do
        if IsValid(roue) and roue.IsBlown and roue:IsBlown() and roue.Repair then roue:Repair() end
    end
    if v.UpdateHealthOutputs then v:UpdateHealthOutputs() end
    return "Véhicule réparé."
end)

ajouter("plein", "Faire le plein", "plus", 91, function(v)
    if not LPCarburant or v.hasExploded then return false end
    if CLIENT then return LPCarburant.Reservoir(v) > 0 end
    return v.LPCarb ~= nil and v.LPCarb.reservoir > 0 and isfunction(LPCarburant.Fixer)
end, function(_, v)
    LPCarburant.Fixer(v, v.LPCarb.reservoir)
    return "Plein effectué."
end)

local canal = "LPMod.FicheVehicule"
ajouter("infos", "Fiche du véhicule", "eye", 92, function() return true end, function(ply, v)
    local p = LPMod.Outil.Proprietaire(v)
    local fiche = v.LPGarage or v.LPService or {}
    local nom = IsValid(p) and p:Nick() or (fiche.sid and "Hors ligne" or "Non identifié")
    if IsValid(p) and fiche.perso and (not p.LPGarage or p.LPGarage.perso ~= fiche.perso) then
        nom = "Personnage hors ligne"
    end
    net.Start(canal)
    net.WriteEntity(v)
    net.WriteString(nom)
    net.WriteString(IsValid(p) and p:SteamID() or fiche.sid or "")
    net.WriteString(fiche.officielle or "")
    net.WriteBool(v.LPService ~= nil)
    net.Send(ply)
end)

if SERVER then
    util.AddNetworkString(canal)
    return
end

local H, S, C = LPHud, LPHud.S, LPHud.Config.Couleurs
local fenetre
net.Receive(canal, function()
    local v = net.ReadEntity()
    local nom, sid, officielle = net.ReadString(), net.ReadString(), net.ReadString()
    local service = net.ReadBool()
    if not IsValid(v) or not v.IsGlideVehicle or not LPMod.EnService(LocalPlayer()) then return end
    if IsValid(fenetre) then fenetre:Remove() end
    local plaque = v:GetNWString("ll_plate", "")
    local modele = LPGarage and LPGarage.NomVehicule(v:GetClass()) or v.PrintName or v:GetClass()
    local titre = LPMod.Police("VehTitre", 800, 19)
    local texte = LPMod.Police("VehInfo", 600, 13)
    local petit = LPMod.Police("VehLabel", 700, 11)
    local f = vgui.Create("DFrame")
    fenetre = f
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetSize(S(440), S(410))
    f:Center()
    f:MakePopup()
    f.OnKeyCodePressed = function(self, key)
        if key == KEY_ESCAPE or key == KEY_G then self:Close() end
    end
    local function ligne(label, valeur, y, couleur)
        H.Texte(label, petit, S(30), S(y), C.TexteGris)
        H.Texte(H.Couper(valeur, texte, S(235)), texte, S(410), S(y-1), couleur or C.Texte, 255, 2)
    end
    local function jauge(label, ratio, valeur, y)
        local r = math.Clamp(ratio, 0, 1)
        local couleur = r < 0.25 and {235,95,95} or r < 0.55 and C.Faim or C.Vert
        H.Texte(label, petit, S(22), S(y), C.TexteGris)
        H.Boite(S(130), S(y+4), S(168), S(7), S(3), C.Bord)
        if r > 0 then H.Boite(S(130), S(y+4), math.max(1,S(168*r)), S(7), S(3), couleur) end
        H.Texte(valeur or math.Round(r*100) .. " %", texte, S(418), S(y-1), C.Texte, 255, 2)
    end
    f.Paint = function(self, w, h)
        if not IsValid(v) or not LPMod.EnService(LocalPlayer()) then self:Close() return end
        H.BoiteBord(0,0,w,h,S(16),C.Fond,C.Bord)
        H.Texte(service and "STAFF  /  VÉHICULE DE SERVICE" or "STAFF  /  VÉHICULE", petit,S(22),S(18),H.VioletStaff)
        H.Texte(H.Couper(modele,titre,S(265)),titre,S(22),S(41),C.Texte)
        H.Texte(H.Couper(plaque ~= "" and plaque or "Sans plaque",texte,S(122)),texte,S(418),S(46),C.Texte,255,2)
        H.Boite(S(16),S(82),S(408),S(138),S(10),C.Carte)
        ligne(service and "Affecté à" or "Propriétaire", nom, 96)
        ligne("SteamID", sid ~= "" and sid or "Inconnu", 127)
        local conducteur = v.GetDriver and v:GetDriver()
        ligne("Conducteur", IsValid(conducteur) and conducteur:Nick() or "Aucun", 158)
        ligne("Plaque officielle", officielle ~= "" and officielle or "Non renseignée", 189,
            officielle ~= "" and officielle ~= plaque and C.Faim or nil)
        local d = LPDep and LPDep.Diagnostic(v)
        if d then
            jauge("Carrosserie",d.carrosserie,nil,238)
            jauge("Moteur",d.moteur,d.feu and "En feu" or nil,269)
            if d.pneus > 0 then jauge("Pneus intacts",1-d.creves/d.pneus,(d.pneus-d.creves).." / "..d.pneus,331) end
        end
        local capacite = LPCarburant and LPCarburant.Reservoir(v) or 0
        local litres = LPCarburant and LPCarburant.Litres(v) or -1
        if capacite > 0 and litres >= 0 then
            jauge("Carburant",litres/capacite,math.Round(litres).." / "..math.Round(capacite).." L",300)
        else
            ligne("Carburant","Non renseigné",300)
        end
    end
    local function bouton(x, y, largeur, label, valeur)
        local b = vgui.Create("DButton",f)
        b:SetText("")
        b:SetPos(S(x),S(y))
        b:SetSize(S(largeur),S(32))
        b.Paint = function(self,w,h)
            H.Boite(0,0,w,h,S(8),self:IsHovered() and C.Actif or C.Carte)
            H.Texte(self.copie and self.copie > RealTime() and "Copié !" or label,petit,w/2,(h-H.Hauteur(petit))/2,C.Texte,255,1)
        end
        b.DoClick = function(self)
            if not valeur then f:Close() return end
            SetClipboardText(valeur)
            self.copie = RealTime()+1.2
        end
    end
    bouton(392,9,32,"×")
    if plaque ~= "" then bouton(16,362,198,"Copier la plaque",plaque) end
    if sid ~= "" then bouton(226,362,198,"Copier le SteamID",sid) end
end)

