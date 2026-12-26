-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/client/panels/closet_ui/clone_from_users_panels/cl_clone_panel.lua
--[[----------------------------------------------------------------------------
    LBDH : fenêtre « Copier la tenue d'un camarade » de l'armoire, dans le style de
    l'armoire (07/11 : elle était restée en Roboto / Oswald, coins en escalier,
    bouton rouge). S'ouvre tout de suite avec « Fermer » et « Recherche des
    camarades… », se remplit à la réponse du serveur (SetData, appelé par
    cl_core.lua), et propose « Réessayer » si rien n'arrive en 3 s.
------------------------------------------------------------------------------]]
if not LDT_Closetter.Arm then include("ldt_closetter/client/cl_style.lua") end
local A = LDT_Closetter.Arm
local S, C = A.S, A.C
local BASE = baseclass.Get("DFrame")

local ATTENTE = 3 -- secondes sans réponse avant « Réessayer »

-- Texte de la langue de l'addon, ou le texte français
local function L(cle, defaut)
    local t = LDT_Closetter.GetLanguage and LDT_Closetter.GetLanguage(cle)
    return (isstring(t) and t ~= "" and t ~= cle) and t or defaut
end

local PANEL = {}

function PANEL:Init()
    self:SetDraggable(false)
    self:SetTitle("")
    self:DockPadding(S(28), S(24), S(28), S(24))
    self:ShowCloseButton(false)
    self:SetSize(S(520), S(440))
    self.ouverture = SysTime()
    self.debut = SysTime()
    self.etat = "attente"

    local titre = L("CloneBodygroupsTitle", "Copier la tenue d'un camarade")
    self.titre = self:Add("DPanel")
    self.titre:Dock(TOP)
    self.titre:SetTall(S(58))
    self.titre.Paint = function(_, w, h)
        -- titre long (« Copier la tenue d'un camarade ») : police réduite plutôt que coupé
        local f = "LBDHArm_Titre"
        surface.SetFont(f)
        if surface.GetTextSize(titre) > w then f = "LBDHArm_TitreP" end
        A.Texte(A.Couper(titre, f, w), f, 0, f == "LBDHArm_Titre" and 0 or S(4), C.texte)
        A.Texte("Un camarade du même poste, sur le serveur.", "LBDHArm_Petit", 0, S(34), C.dim)
    end

    self.liste = A.Defilement(self)
    self.liste:Dock(FILL)
    self.liste:DockMargin(0, S(14), 0, S(14))

    self.boutons = self:Add("DPanel")
    self.boutons:Dock(BOTTOM)
    self.boutons:SetTall(S(46))
    self.boutons.Paint = nil
    self.fermer = self.boutons:Add("LDT_Closetter_Bouton")
    self.fermer:SetDonnees(nil, L("CloseBtnText", "Fermer"), false, function() self:Fermer() end)
    self.relancer = self.boutons:Add("LDT_Closetter_Bouton")
    self.relancer:SetDonnees(A.G.retour, "Réessayer", true, function() self:Demander() end)
    self.boutons.PerformLayout = function(me, w, h)
        -- « Fermer » seul, ou « Fermer » et « Réessayer » côte à côte
        if self.relancer:IsVisible() then
            local bw = math.floor((w - S(10)) / 2)
            self.fermer:SetPos(0, 0) self.fermer:SetSize(bw, h)
            self.relancer:SetPos(w - bw, 0) self.relancer:SetSize(bw, h)
        else
            self.fermer:SetPos(0, 0) self.fermer:SetSize(w, h)
        end
    end
    self:Etat("attente")
end

-- Demande au serveur les camarades du même poste (le serveur ignore deux demandes à moins de 0,25 s : d'où l'attente)
function PANEL:Demander()
    self.data = nil
    self.debut = SysTime()
    self:Etat("attente")
    net.Start("LDT_Closetter.GetJobUsers")
    net.SendToServer()
end

-- Réponse du serveur : la liste des SteamID64 du même poste
function PANEL:SetData(data)
    self.data = data or {}
    self:Etat(#self.data == 0 and "vide" or "liste")
end

-- Carte de message (recherche, pas de réponse, personne)
local function Message(parent, texte, sous)
    local p = parent:Add("DPanel")
    p:Dock(TOP)
    p:SetTall(S(104))
    p.Paint = function(me, w, h)
        if A.V3 then A.Contour(me, 0, 0, w, h, S(10), C.panel, C.ligne, 1) else A.Arrondi(me, 0, 0, w, h, S(8), C.panel) end
        A.Texte(A.Couper(texte, "LBDHArm_Txt", w - S(28)), "LBDHArm_Txt", w / 2, h / 2 - S(13), C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        A.Texte(A.Couper(sous, "LBDHArm_Petit", w - S(28)), "LBDHArm_Petit", w / 2, h / 2 + S(13), C.mute, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return p
end

-- attente : recherche en cours ; muet : pas de réponse ; vide : personne ; liste : une ligne par camarade
function PANEL:Etat(etat)
    self.etat = etat
    local sc = self.liste
    sc:Clear()
    self.relancer:SetVisible(etat == "muet")
    self.boutons:InvalidateLayout()
    if etat == "attente" then
        Message(sc, "Recherche des camarades…", "Un instant.")
        return
    end
    if etat == "muet" then
        Message(sc, "Pas de réponse du serveur.", "Réessaie dans un instant.")
        return
    end
    if etat == "vide" then
        Message(sc, L("NoUsersFoundText", "Aucun camarade trouvé"), "Personne d'autre n'occupe ton poste en ce moment.")
        return
    end
    for _, sid in ipairs(self.data or {}) do
        -- le nom RP du joueur s'il est là (plus le nom Steam demandé à chaque image), sinon son SteamID
        local p = player.GetBySteamID64(sid)
        local nom = IsValid(p) and p:Nick() or sid
        local ligne = sc:Add("DPanel")
        ligne:Dock(TOP)
        ligne:DockMargin(0, 0, 0, S(8))
        ligne:SetTall(S(60))
        local copier = ligne:Add("LDT_Closetter_Bouton")
        copier:SetDonnees(A.G.copie, L("CloneBtnText", "Copier"), true, function() self:Copier(sid) end)
        ligne.PerformLayout = function(me, w, h)
            copier:SetSize(S(124), h - S(20))
            copier:SetPos(w - S(124) - S(10), S(10))
        end
        ligne.Paint = function(me, w, h)
            local survol = me:IsHovered() or me:IsChildHovered()
            if A.V3 then
                A.Contour(me, 0, 0, w, h, S(10), survol and C.panel2 or C.panel, C.ligne, 1)
            else
                A.Arrondi(me, 0, 0, w, h, S(8), survol and C.panel2 or C.panel)
            end
            A.Texte(A.G.personne, "LBDHArm_Fa", S(18), h / 2, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            A.Texte(A.Couper(nom, "LBDHArm_TxtG", w - S(48) - S(150)), "LBDHArm_TxtG", S(48), h / 2, C.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
end

-- Copie la tenue de ce camarade (l'armoire se reconstruit à la réponse du serveur, LDT_Closetter.ModelChanged)
function PANEL:Copier(sid)
    local m = LDT_Closetter.closetMainPanel
    if IsValid(m) and m.closetID then
        net.Start("LDT_Closetter.CloneBodygroups")
            net.WriteInt(m.closetID, 9)
            net.WriteString(sid)
        net.SendToServer()
    end
    self:Fermer()
end

function PANEL:Fermer()
    self:Close()
end

-- l'armoire reprend la souris quelle que soit la façon dont la fenêtre se ferme (Fermer, Échap, armoire fermée)
function PANEL:OnRemove()
    local m = LDT_Closetter.closetMainPanel
    if IsValid(m) then m:SetMouseInputEnabled(true) end
end

function PANEL:Think()
    if BASE and BASE.Think then BASE.Think(self) end
    if self.etat == "attente" and SysTime() - self.debut > ATTENTE then self:Etat("muet") end
end

function PANEL:Paint(w, h)
    Derma_DrawBackgroundBlur(self, self.ouverture)
    A.Arrondi(self, 0, 0, w, h, S(14), C.boite)
end

vgui.Register("LDT_Closetter_Clone_From_Users", PANEL, "DFrame")

