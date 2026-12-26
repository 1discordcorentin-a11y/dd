-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/client/panels/closet_ui/cl_main_panel.lua
--[[----------------------------------------------------------------------------
    LBDH : fenêtre de l'armoire, « les points sur le soldat » (choix du 25/10, G v2).
    Plein écran, le jeu flouté et sombre.
    Gauche : mes tenues (enregistrées, réglementaires), enregistrer.
    Centre : le soldat en grand, des points accrochés à ses pièces (casque, écusson,
             ceinturon…) ; cadrages et poses en bas.
    Droite : les options du point ouvert, en vignettes de la pièce seule.

    La tenue affichée au centre est l'aperçu (vignette survolée) s'il y en a un,
    sinon la tenue en cours. Les messages réseau vers le serveur sont ceux
    d'origine (SetBodygroup, SetSkin…), espacés de 0,3 s : le serveur ignore
    deux messages du même type trop rapprochés.
------------------------------------------------------------------------------]]
-- rechargement à chaud : ce panneau peut être relu avant cl_style.lua / cl_noms.lua
if not LDT_Closetter.Arm then include("ldt_closetter/client/cl_style.lua") end
if not LDT_Closetter.InfoGroupe then include("ldt_closetter/client/cl_noms.lua") end
if not LDT_Closetter.Pieces then include("ldt_closetter/client/cl_pieces.lua") end
local A = LDT_Closetter.Arm
local S, C = A.S, A.C

local PANEL = {}

function PANEL:Init()
    self:SetDraggable(false)
    self:SetTitle("")
    self:DockPadding(0, 0, 0, 0)
    self:ShowCloseButton(false)
    self:SetSize(ScrW(), ScrH())
    self:SetPos(0, 0)
    self.ouverture = SysTime()
    self:SetAlpha(0)
end

function PANEL:SetData(closetID, globalPresets, ply)
    self.closetID = closetID
    self.globalPresets = globalPresets
    self.ply = ply
    self.job = ply:getJobTable() or {}

    self.tenue = self:LireJoueur()
    self.tenueInitiale = table.Copy(self.tenue)
    self.apercu = nil
    self.pointOuvert = nil
    self.envois = {}
    self.prochainEnvoi = {}

    self:Classer()
    self:Fermer()
    self.left = self:Add("LDT_Closetter_Tenues_Panel")
    self.right = self:Add("LDT_Closetter_Options_Panel")
    self.center = self:Add("LDT_Closetter_Center_Panel")
    self.closeBtn:MoveToFront()
    A.Son("ouvrir")
end

-- Ajouts de tenue (insignes, addon lbdh_ajouts_tenue) : facultatifs, lus à l'appel
local function Ajouts() return LBDH_Ajouts and LBDH_Ajouts.Armoire end

-- Tenue portée par le joueur en ce moment : { modele, skin, bg = { [id] = valeur }, aj = ajouts ou nil }
function PANEL:LireJoueur()
    local t = { modele = self.ply:GetModel(), skin = self.ply:GetSkin(), bg = {} }
    for _, g in ipairs(self.ply:GetBodyGroups()) do t.bg[g.id] = self.ply:GetBodygroup(g.id) end
    local AJ = Ajouts()
    if AJ then t.aj = AJ.ChoixBruts(self.ply) end
    return t
end

function PANEL:TenueCourante()
    return { modele = self.tenue.modele, skin = self.tenue.skin, bg = table.Copy(self.tenue.bg), aj = self.tenue.aj and table.Copy(self.tenue.aj) }
end

function PANEL:TenueAffichee()
    return self.apercu or self.tenue
end

-- Aperçu : `essai(tenue)` modifie une copie de la tenue en cours ; nil = fin de l'aperçu.
function PANEL:Apercevoir(essai)
    if not essai then
        self.apercu = nil
        return
    end
    local t = self:TenueCourante()
    essai(t)
    self.apercu = t
end

-- Modèle client des vignettes (un seul, rhabillé avant chaque rendu)
function PANEL:Modele()
    if not IsValid(self.vigEnt) then
        self.vigEnt = ClientsideModel(self.tenue.modele, RENDERGROUP_OPAQUE)
        if not IsValid(self.vigEnt) then return end
        self.vigEnt:SetNoDraw(true)
        local seq = self.vigEnt:LookupSequence("idle_all_01")
        if seq and seq > 0 then self.vigEnt:ResetSequence(seq) self.vigEnt:SetCycle(0.1) end
    end
    return self.vigEnt
end

function PANEL:OnRemove()
    -- les petites fenêtres (nom de la tenue, copie d'un camarade) n'ont pas de parent : elles partent avec l'armoire
    -- (07/11 : la fenêtre de copie restait à l'écran, impossible à fermer)
    local L = self.left
    if IsValid(L) then
        if IsValid(L.presetPopUp) then L.presetPopUp:Remove() end
        if IsValid(L.cloneFromUsersPopUp) then L.cloneFromUsersPopUp:Remove() end
    end
    if IsValid(self.vigEnt) then self.vigEnt:Remove() end
    -- maillages des vignettes de pièces (10/11) : rendus à la mémoire avec l'armoire
    local PZm = LDT_Closetter.Pieces
    if PZm and PZm.ViderMaillages then PZm.ViderMaillages() end
    A.Son("fermer")
    local AJ = Ajouts()
    if AJ then AJ.Liberer(self) end
end

-- Les bodygroups du modèle que le poste permet de changer, classés une fois pour toutes,
-- plus les modèles et les variantes (skins) du poste.
function PANEL:Classer()
    local ply = self.ply
    local ent = self:Modele()
    self.groupes = {}
    self.casqueId, self.casqueVide, self.coiffeId, self.coiffeVide = nil, nil, nil, nil
    for _, g in ipairs(IsValid(ent) and ent:GetBodyGroups() or ply:GetBodyGroups()) do
        if g.num <= 1 then continue end
        local permis = {}
        for v = 0, g.num - 1 do
            if LDT_Closetter.ValidateBodygroupChange(ply, g.id, v) then permis[#permis + 1] = v end
        end
        if #permis <= 1 then continue end
        local info = LDT_Closetter.InfoGroupe(g.name)
        local noms = LDT_Closetter.NomsPieces(g.submodels, g.num)
        if string.find(info.libelle, "^Grade") then
            table.sort(permis, function(a, b)
                local pa, pb = LDT_Closetter.PoidsGrade(noms[a]), LDT_Closetter.PoidsGrade(noms[b])
                if pa ~= pb then return pa < pb end
                return a < b
            end)
        end
        local avecSans, avec = LDT_Closetter.EstAvecOuSans(g.submodels, g.num)
        local vide
        for v = 0, g.num - 1 do if noms[v] == "Aucun" then vide = v end end
        if avecSans then vide = 1 - avec end
        -- « Sans » en dernier
        if vide then
            table.RemoveByValue(permis, vide)
            permis[#permis + 1] = vide
        end
        -- nom affiché : un groupe « Casque » qui contient autre chose que des casques (calots, bonnets,
        -- casquettes) devient « Coiffure »
        local affiche = info.libelle
        if affiche == "Casque" then
            local autre = false
            for v0 = 0, g.num - 1 do
                local n = string.lower(noms[v0] or "")
                if n ~= "aucun" and not string.find(n, "casque", 1, true) and not string.find(n, "jugulaire", 1, true) then autre = true end
            end
            if autre then affiche = "Coiffure" end
        end
        -- 03/12 : « baudrier » = étui d'épaule du manteau US, mais vrai baudrier sur le manteau d'officier allemand
        if affiche == "Étui d'épaule" and table.HasValue(noms, "Baudrier") then affiche = "Baudrier" end
        self.groupes[#self.groupes + 1] = { g = g, info = info, noms = noms, permis = permis, avecSans = avecSans, avec = avec, vide = vide, nom = affiche }
        if vide and info.libelle == "Casque" then self.casqueId, self.casqueVide = g.id, vide end
        if vide and info.libelle == "Coiffure" then self.coiffeId, self.coiffeVide = g.id, vide end
    end
    table.sort(self.groupes, function(a, b)
        if a.info.ordre ~= b.info.ordre then return a.info.ordre < b.info.ordre end
        return a.g.id < b.g.id
    end)
    -- les décorations (médailles, croix, agrafes, insignes : ordre 60) vont ensemble sous un seul point, une
    -- vignette par pièce, sinon une tenue de cérémonie ou d'officier allemand fait vingt points. Il faut une
    -- valeur « sans » pour pouvoir l'enlever ; avec / sans : la pièce est la valeur « avec »
    self.decorations = {}
    local reste = {}
    for _, gr in ipairs(self.groupes) do
        if gr.info.ordre >= 60 and gr.vide then
            if gr.avecSans then gr.vide = 1 - gr.avec end
            self.decorations[#self.decorations + 1] = gr
        else
            reste[#reste + 1] = gr
        end
    end
    self.groupes = reste
    -- ajouts de tenue (lbdh_ajouts_tenue) : ils peuvent reprendre un groupe dans un de leurs points (grade de la
    -- vareuse et grade de la chemise / veste longue sous un seul point « Grade »)
    local AJ = LBDH_Ajouts and LBDH_Ajouts.Armoire
    if AJ and AJ.Absorber then self.groupes = AJ.Absorber(self, self.groupes, IsValid(ent) and ent:GetModel() or ply:GetModel()) end

    local modeles = self.job.model
    if isstring(modeles) then modeles = { modeles } end
    self.modeles = (istable(modeles) and #modeles > 1) and modeles or nil
    self.skins = {}
    local nbSkins = IsValid(ent) and ent:SkinCount() or 1
    for s = 0, nbSkins - 1 do
        if LDT_Closetter.ValidateSkinChange(ply, s) then self.skins[#self.skins + 1] = s end
    end
end

-- casque et coiffure ne se portent pas ensemble : en choisir un enlève l'autre.
-- Les deux changements partent dans un seul message.
function PANEL:Choisir(gr, v)
    local id = gr.g.id
    local casqueId, casqueVide, coiffeId, coiffeVide = self.casqueId, self.casqueVide, self.coiffeId, self.coiffeVide
    if gr.info.libelle == "Coiffure" and casqueId and v ~= coiffeVide and self.tenue.bg[casqueId] ~= casqueVide then
        self:RandomizeBodygroups({ [casqueId] = casqueVide, [id] = v })
    elseif gr.info.libelle == "Casque" and coiffeId and v ~= casqueVide and self.tenue.bg[coiffeId] ~= coiffeVide then
        self:RandomizeBodygroups({ [coiffeId] = coiffeVide, [id] = v })
    else
        self:SetNewBodygroup(id, v)
    end
end

-- Essai d'une pièce sur une tenue (vignettes et aperçu) ; une coiffure se montre sans casque
function PANEL:Essai(gr, v)
    local casqueId, casqueVide, coiffeId, coiffeVide = self.casqueId, self.casqueVide, self.coiffeId, self.coiffeVide
    return function(t)
        t.bg[gr.g.id] = v
        if gr.info.libelle == "Coiffure" and casqueId and v ~= coiffeVide then t.bg[casqueId] = casqueVide end
        if gr.info.libelle == "Casque" and coiffeId and v ~= casqueVide then t.bg[coiffeId] = coiffeVide end
    end
end

-- Un point du soldat cliqué : ses options à droite (le même point referme)
function PANEL:Ouvrir(point)
    if self.pointOuvert == point then
        self.pointOuvert = nil
        if IsValid(self.right) then self.right:Cacher() end
        A.Son("retour")
        return
    end
    A.Son("page")
    self.pointOuvert = point
    self.apercu = nil
    if IsValid(self.right) then self.right:Montrer(point) end
end

-- Relit la tenue sur le joueur (après une tenue chargée côté serveur)
function PANEL:RelireBientot()
    timer.Simple(0.35, function()
        if not IsValid(self) or not IsValid(self.ply) then return end
        self.tenue = self:LireJoueur()
        if IsValid(self.center) then self.center:Appliquer() end
    end)
end

function PANEL:Fermer()
    self.closeBtn = self:Add("DButton")
    -- v3 : bouton rond graphite contouré, comme les boutons ronds des autres menus v3 (Caisses)
    self.closeBtn:SetSize(A.V3 and S(44) or S(52), A.V3 and S(44) or S(52))
    self.closeBtn:SetText("")
    self.closeBtn:SetCursor("hand")
    self.closeBtn.Paint = function(me, w, h)
        -- bouton rond discret
        if A.V3 then
            A.Contour(me, 0, 0, w, h, h / 2, me:IsHovered() and C.survol or C.panel, C.ligne, 1)
        else
            A.Arrondi(me, 0, 0, w, h, h / 2, me:IsHovered() and C.verre2 or C.verre)
        end
        A.Texte(A.G.x, "LBDHArm_Fa", w / 2, h / 2, me:IsHovered() and C.texte or C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    self.closeBtn.DoClick = function() self:Remove() end
end

-- Après un changement de modèle venu du serveur (point « Modèle », tenue d'un camarade, tenue d'un autre modèle) :
-- on prend le nouveau modèle tout de suite, puis on relit le joueur quand ses bodygroups sont arrivés
function PANEL:Reconstruire(modele)
    modele = modele or self.ply:GetModel()
    if modele ~= self.tenue.modele then self.tenue = { modele = modele, skin = 0, bg = {} } end
    self.apercu = nil
    self:Refaire()
    timer.Simple(0.35, function()
        if not IsValid(self) or not IsValid(self.ply) then return end
        self.tenue = self:LireJoueur()
        self:Refaire()
    end)
end
PANEL.RightPanel = PANEL.Reconstruire

function PANEL:Refaire()
    if IsValid(self.vigEnt) and self.vigEnt:GetModel() ~= self.tenue.modele then self.vigEnt:SetModel(self.tenue.modele) end
    self.pointOuvert = nil
    self:Classer()
    if IsValid(self.right) then self.right:Cacher() end
    if IsValid(self.left) then self.left:Remplir() end
    if IsValid(self.center) then self.center:Appliquer() self.center:Points() end
end

function PANEL:PerformLayout(w, h)
    -- même centre quelle que soit la taille du bouton (52 px, 44 px en v3)
    if IsValid(self.closeBtn) then
        local b = self.closeBtn:GetWide()
        self.closeBtn:SetPos(w - S(48) - b / 2, S(56) - b / 2)
    end
end

-- Envoie `fn` tout de suite, ou dès que le serveur acceptera un message de ce type
-- (0,25 s entre deux du même type). Un envoi en attente est remplacé par le dernier.
function PANEL:Envoyer(type, fn)
    local t = CurTime()
    local libre = self.prochainEnvoi[type] or 0
    if t >= libre then
        self.prochainEnvoi[type] = t + 0.3
        fn()
        return
    end
    self.envois[type] = fn
    timer.Create("LDT_Closetter_envoi_" .. type, libre - t + 0.02, 1, function()
        if not IsValid(self) then return end
        local f = self.envois[type]
        self.envois[type] = nil
        if f then self:Envoyer(type, f) end
    end)
end

function PANEL:RandomizeBodygroups(newBodygroups)
    local count = 0
    for k, v in pairs(newBodygroups) do
        count = count + 1
        self.tenue.bg[k] = v
    end
    self.apercu = nil
    if IsValid(self.center) then self.center:Appliquer() end
    A.Son()
    local bg = table.Copy(newBodygroups)
    self:Envoyer("groupes", function()
        net.Start("LDT_Closetter.RandomizeBodygroups")
            net.WriteInt(self.closetID, 9)
            net.WriteUInt(count, 6)
            for k, v in pairs(bg) do
                net.WriteUInt(k, 6)
                net.WriteUInt(v, 6)
            end
            net.WriteEntity(self.ply)
        net.SendToServer()
    end)
end

function PANEL:SetNewBodygroup(id, value)
    self.tenue.bg[id] = value
    self.apercu = nil
    if IsValid(self.center) then self.center:Appliquer() end
    A.Son()
    -- plusieurs clics rapides : le dernier état de chaque groupe part ensemble
    self.attente = self.attente or {}
    self.attente[id] = value
    self:Envoyer("groupe", function()
        local lot = self.attente or {}
        self.attente = {}
        local n = table.Count(lot)
        if n == 0 then return end
        if n == 1 then
            local k, v = next(lot)
            net.Start("LDT_Closetter.SetBodygroup")
                net.WriteInt(self.closetID, 9)
                net.WriteUInt(k, 6)
                net.WriteUInt(v, 6)
                net.WriteEntity(self.ply)
            net.SendToServer()
        else
            net.Start("LDT_Closetter.RandomizeBodygroups")
                net.WriteInt(self.closetID, 9)
                net.WriteUInt(n, 6)
                for k, v in pairs(lot) do
                    net.WriteUInt(k, 6)
                    net.WriteUInt(v, 6)
                end
                net.WriteEntity(self.ply)
            net.SendToServer()
        end
    end)
end

function PANEL:SetNewModel(model)
    self.apercu = nil
    self:Envoyer("modele", function()
        net.Start("LDT_Closetter.SetModel")
            net.WriteInt(self.closetID, 9)
            net.WriteString(model)
            net.WriteEntity(self.ply)
        net.SendToServer()
    end)
end

function PANEL:SetNewSkin(skinID)
    self.tenue.skin = skinID
    self.apercu = nil
    if IsValid(self.center) then self.center:Appliquer() end
    A.Son()
    self:Envoyer("skin", function()
        net.Start("LDT_Closetter.SetSkin")
            net.WriteInt(self.closetID, 9)
            net.WriteUInt(self.tenue.skin, 6)
            net.WriteEntity(self.ply)
        net.SendToServer()
    end)
end

-- Remet la tenue qu'avait le joueur à l'ouverture de l'armoire
function PANEL:Annuler()
    local t = self.tenueInitiale
    local AJ = Ajouts()
    if AJ and t.aj and t.modele == self.tenue.modele then
        self.tenue.aj = table.Copy(t.aj)
        AJ.Envoyer(self)
    end
    if t.modele ~= self.tenue.modele then
        self:SetNewModel(t.modele)
        timer.Simple(0.5, function()
            if not IsValid(self) then return end
            self:SetNewSkin(t.skin)
            self:RandomizeBodygroups(t.bg)
        end)
        return
    end
    self:SetNewSkin(t.skin)
    self:RandomizeBodygroups(t.bg)
end

function PANEL:AddNewGlobalPreset(presetName, presetID)
    table.insert(self.globalPresets, { PresetID = presetID, PresetName = presetName })
    if IsValid(self.left) then self.left:Remplir() end
end

function PANEL:RemoveGlobalPreset(presetID)
    for k, v in ipairs(self.globalPresets) do
        if v.PresetID == presetID then
            table.remove(self.globalPresets, k)
            break
        end
    end
    if IsValid(self.left) then self.left:Remplir() end
end

function PANEL:Think()
    local a = math.Clamp((SysTime() - self.ouverture) / 0.22, 0, 1)
    self:SetAlpha(255 * a)
    -- Échap : ferme la petite fenêtre ouverte (nom de la tenue, copie d'un camarade), sinon la boîte d'options, sinon
    -- l'armoire ; jamais le menu du jeu (07/11 : la fenêtre de copie n'était pas vue, Échap fermait l'armoire dessous)
    local echap = input.IsKeyDown(KEY_ESCAPE)
    if echap and not self.echapTenu then
        local L = self.left
        local nom = IsValid(L) and IsValid(L.presetPopUp) and L.presetPopUp:IsVisible() and L.presetPopUp
        local copie = IsValid(L) and IsValid(L.cloneFromUsersPopUp) and L.cloneFromUsersPopUp:IsVisible() and L.cloneFromUsersPopUp
        gui.HideGameUI()
        if nom then
            nom:Fermer()
        elseif copie then
            copie:Fermer()
        elseif self.pointOuvert then
            self:Ouvrir(self.pointOuvert)
        else
            self:Remove()
        end
    end
    self.echapTenu = echap
end

-- 16/12 : après les vignettes visibles, la préparation en tâche de fond de toutes les autres (cl_style.lua)
function PANEL:PaintOver(w, h)
    A.Prechauffer(self)
end

local GRAD_G, GRAD_DR = Material("vgui/gradient-l"), Material("vgui/gradient-r")
function PANEL:Paint(w, h)
    -- le fond « toile » couvre tout l'écran : le flou du jeu derrière (trois passes sur tout l'écran à
    -- chaque image) ne se voyait pas et coûtait cher ; gardé pour les autres fonds
    local center = self.center
    if not (IsValid(center) and center.Fond and center:Fond() == "toile") then
        Derma_DrawBackgroundBlur(self, self.ouverture)
    end
    A.Rect(0, 0, w, h, C.voile)
    -- la scène (fond + soldat) sur tout l'écran, puis les colonnes par-dessus sur un dégradé sombre
    if IsValid(self.center) then self.center:Scene(w, h) end
    -- dégradés latéraux larges et doux (30/10 : plus de bande sombre nette en bas à gauche)
    surface.SetMaterial(GRAD_G) surface.SetDrawColor(8, 8, 10, 150) surface.DrawTexturedRect(0, 0, S(720), h)
    surface.SetMaterial(GRAD_G) surface.SetDrawColor(8, 8, 10, 120) surface.DrawTexturedRect(0, 0, S(480), h)
    surface.SetMaterial(GRAD_DR) surface.SetDrawColor(8, 8, 10, self.pointOuvert and 150 or 90) surface.DrawTexturedRect(w - S(720), 0, S(720), h)
    surface.SetMaterial(GRAD_DR) surface.SetDrawColor(8, 8, 10, self.pointOuvert and 120 or 50) surface.DrawTexturedRect(w - S(480), 0, S(480), h)
end

vgui.Register("LDT_Closetter_Frame", PANEL, "DFrame")

