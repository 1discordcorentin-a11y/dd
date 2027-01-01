-- oink.industries
-- lua source: addons/lp_tenues/lua/lp_tenues/cl_tenues.lua
--[[-------------------------------------------------------------------------
    lp_tenues : fenêtre « Changer de vêtements » en jeu (client, style lp_hud)
    Ouverture : menu C « Changer de vêtements » ou la commande lp_tenues.
---------------------------------------------------------------------------]]
local H = LPHud
local cfg = LPTenues.Config

local function ouvrir()
    if not H then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    local job = ply.getJobTable and ply:getJobTable()
    local metier = LPTenues.TypeDuMetier and LPTenues.TypeDuMetier(ply)
    -- 1.4.2 : métier sans armoire (mairie) → choix du modèle et de la tenue dans la fenêtre du vestiaire
    if metier and LPTenues.Armoires[metier].sansArmoire and LPTenues.OuvrirSansArmoire then return LPTenues.OuvrirSansArmoire(metier) end
    if GAMEMODE and not metier and ply:Team() ~= GAMEMODE.DefaultTeam and not (job and job.modelePersonnage) then
        if H.Notifier then H.Notifier("Pas de changement de tenue pour ce métier.", 1) end
        return
    end
    if IsValid(LPTenues.Fenetre) then LPTenues.Fenetre:Remove() end
    local C, S = H.Config.Couleurs, H.S
    local P = {
        Titre = H.Police("TnTitre", 800, 20), Texte = H.Police("TnTexte", 600, 14),
        Petit = H.Police("TnPetit", 600, 13), Bouton = H.Police("TnBouton", 700, 14),
    }

    local W, Ht = math.min(S(880), ScrW() - S(40)), math.min(S(600), ScrH() - S(40))
    local voile = vgui.Create("EditablePanel")
    voile:SetSize(ScrW(), ScrH())
    voile:MakePopup()
    voile:SetAlpha(0) voile:AlphaTo(255, 0.12, 0)
    voile.Paint = function(_, w, h) surface.SetDrawColor(6, 7, 9, 150) surface.DrawRect(0, 0, w, h) end
    voile.OnMousePressed = function() voile:Remove() end
    voile.Think = function()
        if input.IsKeyDown(KEY_ESCAPE) then if gui.IsGameUIVisible() then gui.HideGameUI() end voile:Remove() end
    end
    LPTenues.Fenetre = voile

    local f = vgui.Create("EditablePanel", voile)
    f:SetSize(W, Ht) f:Center()
    f.OnMousePressed = function() end
    local pad = S(26)
    f.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(16), C.F4Fond, C.F4Bord)
        H.Texte("Changer de vêtements", P.Titre, pad, S(22), C.Texte)
        H.Texte(metier and ("Tenue de service · " .. (LPTenues.Armoires[metier].sousTitre or "") .. " · le modèle se change au vestiaire") or "Gratuit · enregistré sur ton personnage", P.Petit, pad, S(22) + H.Hauteur(P.Titre) + S(4), C.TexteGris)
        H.Boite(pad, S(86), W * 0.42, Ht - S(86) - pad, S(14), C.Apercu)
    end

    -- aperçu 3D (glisser pour tourner)
    local apercu = vgui.Create("DModelPanel", f)
    apercu:SetPos(pad, S(86)) apercu:SetSize(W * 0.42, Ht - S(86) - pad)
    apercu:SetModel(ply:GetModel())
    apercu:SetFOV(30)
    apercu:SetCamPos(Vector(150, 0, 44))
    apercu:SetLookAt(Vector(0, 0, 38))
    apercu:SetAmbientLight(Color(70, 75, 90))
    apercu:SetDirectionalLight(BOX_FRONT, Color(255, 245, 230))
    apercu:SetDirectionalLight(BOX_TOP, Color(140, 150, 180))
    apercu:SetCursor("sizewe")
    apercu.lacet = 20
    apercu.LayoutEntity = function(self, ent)
        if self.glisse then
            local mx = gui.MouseX()
            self.lacet = self.lacet + (mx - (self.dernierX or mx)) * 0.6
            self.dernierX = mx
        end
        ent:SetAngles(Angle(0, self.lacet, 0))
        self:RunAnimation()
    end
    apercu.OnMousePressed = function(self, code) if code == MOUSE_LEFT then self.glisse = true self.dernierX = gui.MouseX() self:MouseCapture(true) end end
    apercu.OnMouseReleased = function(self) self.glisse = false self:MouseCapture(false) end
    apercu.PostDrawModel = function(_, e) LPTenues.DessinerExtras(e) end      -- 1.6.0 : accessoires des modèles composés
    local ent = apercu:GetEntity()
    if IsValid(ent) then
        local seq = ent:LookupSequence("idle_all_01")
        if not seq or seq < 0 then seq = ent:SelectWeightedSequence(ACT_HL2MP_IDLE) end
        if seq and seq >= 0 then ent:ResetSequence(seq) end
    end

    -- valeurs actuelles du joueur
    local groupes = LPTenues.LireGroupes(ply)      -- 1.6.0 : bodygroups, ou choix d'un modèle composé

    local ex = pad + W * 0.42 + S(20)
    local ed = LPTenues.Editeur(f, {
        entite = function() return apercu:GetEntity() end,
        skin = ply:GetSkin(), groupes = groupes, S = S,
        style = { police = P.Texte, policePetite = P.Petit, texte = C.Texte, texteDim = C.TexteGris,
            carte = C.Carte, carteSurvol = C.Survol, accent = C.Bouton, accentTexte = C.BoutonTexte },
    })
    ed:SetPos(ex, S(86)) ed:SetSize(W - ex - pad + S(8), Ht - S(86) - pad - S(44) - S(14))

    local function bouton(label, clair, x, w, fn)
        local b = vgui.Create("DButton", f)
        b:SetText("")
        b:SetPos(x, Ht - pad - S(44)) b:SetSize(w, S(44))
        b.Paint = function(self, bw, bh)
            local fond = clair and C.Bouton or (self:IsHovered() and C.Actif or C.Champ)
            if clair and self:IsHovered() then fond = { 255, 255, 255 } end
            H.Boite(0, 0, bw, bh, bh / 2, fond)
            H.Texte(label, P.Bouton, bw / 2, (bh - H.Hauteur(P.Bouton)) / 2, clair and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = fn
    end
    local bw = (W - ex - pad - S(10)) / 2
    bouton("Annuler", false, ex, bw, function() voile:Remove() end)
    bouton("Enregistrer", true, ex + bw + S(10), bw, function()
        local skin, t = ed:Valeurs()
        local liste = {}
        for id, val in pairs(t) do if #liste < 31 then liste[#liste + 1] = { id, val } end end
        net.Start("LPTenues.Changer")
            net.WriteUInt(math.Clamp(skin, 0, 63), 6)
            net.WriteUInt(#liste, 5)
            for _, p in ipairs(liste) do net.WriteUInt(math.Clamp(p[1], 0, 63), 6) net.WriteUInt(math.Clamp(p[2], 0, 255), 8) end
        net.SendToServer()
        voile:Remove()
    end)
end
LPTenues.Ouvrir = ouvrir
concommand.Add("lp_tenues", ouvrir)

-- menu C : l'entrée « Changer de vêtements » de lp_hud ouvre cette fenêtre
hook.Add("LPHud_MenuC", "LPTenues", function(items)
    local fn = function()
        if H and H.MenuC and H.MenuC.Fermer then H.MenuC.Fermer() end
        ouvrir()
    end
    for _, it in ipairs(items) do
        if it.label == "Changer de vêtements" then it.fn = fn return end
    end
    items[#items + 1] = { label = "Changer de vêtements", icone = "shirt", fn = fn }
end)

