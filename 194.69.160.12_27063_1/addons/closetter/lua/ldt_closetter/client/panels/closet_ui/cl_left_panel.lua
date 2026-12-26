-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/client/panels/closet_ui/cl_left_panel.lua
--[[----------------------------------------------------------------------------
    LBDH : colonne de gauche de l'armoire, « Mes tenues ».
    En haut le titre, le poste et le nom. Puis les tenues enregistrées sur ce PC
    et les tenues réglementaires du poste, chacune avec le soldat en vignette,
    « Portée » ou « Mettre », et une corbeille. En bas : enregistrer la tenue,
    la fixer comme réglementaire (staff), copier un camarade, remettre la tenue
    d'avant.
------------------------------------------------------------------------------]]
-- rechargement à chaud : ce panneau peut être relu avant cl_style.lua / cl_noms.lua
if not LDT_Closetter.Arm then include("ldt_closetter/client/cl_style.lua") end
if not LDT_Closetter.InfoGroupe then include("ldt_closetter/client/cl_noms.lua") end
local A = LDT_Closetter.Arm
local S, C = A.S, A.C

-- Carte d'une tenue : vignette du soldat, état, origine, corbeille ; survol = aperçu
local CARTE = {}
-- compacte : petit portrait, nom sur une ligne, corbeille en icône dans le coin
function CARTE:Init() self:SetText("") self:SetCursor("hand") self:SetTall(S(80)) self:Dock(TOP) self:DockMargin(0, 0, 0, S(8)) end
-- d = { armoire, nom, sous, tenue (ou nil), mettre = fn, supprimer = fn ou nil }
function CARTE:SetDonnees(d)
    self.d = d
    self.sigTenue = nil
    if d.supprimer then
        self.corbeille = self:Add("DButton")
        self.corbeille:SetText("")
        self.corbeille:SetCursor("hand")
        self.corbeille:SetTooltip("Supprimer cette tenue")
        self.corbeille.Paint = function(me, w, h)
            A.Texte(A.G.poubelle, "LBDHArm_FaP", w / 2, h / 2, me:IsHovered() and C.rouge or C.mute, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        self.corbeille.DoClick = d.supprimer
    end
end
function CARTE:PerformLayout(w, h)
    if IsValid(self.corbeille) then self.corbeille:SetPos(w - S(36), S(8)) self.corbeille:SetSize(S(28), S(28)) end
end
-- la corbeille n'apparaît qu'au survol de la carte
function CARTE:Think()
    if IsValid(self.corbeille) then self.corbeille:SetVisible(self:IsHovered() or self.corbeille:IsHovered()) end
end
-- Vrai si cette tenue est celle que porte le soldat en ce moment
function CARTE:Portee()
    local d = self.d
    local t, c = d.tenue, d.armoire.tenue
    if not t or string.lower(t.modele or "") ~= string.lower(c.modele or "") or (t.skin or 0) ~= (c.skin or 0) then return false end
    for id, v in pairs(c.bg) do if (t.bg[id] or 0) ~= v then return false end end
    return true
end
function CARTE:Paint(w, h)
    local d = self.d
    if not d then return end
    local rogne = A.Rognage(self)
    if rogne == "hors" then return end
    local survol = self:IsHovered()
    local portee = self:Portee()
    local vw = S(68)
    -- toute la carte sur un fond discret, la vignette à gauche ; la tenue portée est surlignée
    -- v3 : la vignette reste dans le contour (liseré or de 2 px de la tenue portée), même rayon que la carte
    local e = A.V3 and (portee and S(2) or 1) or 0
    local vra = A.V3 and (S(10) - e) or S(8)
    if A.V3 then
        -- piste C (06/11) : carte contourée, la tenue portée en or ; fond opaque (le contour est dessous : un fond
        -- translucide ne faisait que le teinter)
        A.Contour(self, 0, 0, w, h, S(12), portee and C.tuileOr or (survol and C.panel2 or A.Mix(C.ligne, C.bandeau, 0.88)), portee and C.or_ or C.ligne, e)
    else
        A.Arrondi(self, 0, 0, w, h, S(10), portee and Color(210, 160, 50, 26) or (survol and Color(255, 255, 255, 18) or Color(255, 255, 255, 9)))
    end
    -- vignette : portrait (tête et épaules), coins arrondis par masque
    local vx, vy, vww, vh = e, e, vw - e, h - e * 2
    A.Arrondi(self, vx, vy, vww, vh, vra, portee and C.tuileOr or (survol and C.panel2 or C.tuile))
    local ent = d.armoire:Modele()
    A.MasqueArrondi(self, vx, vy, vww, vh, vra)
    if IsValid(ent) then
        -- rendu une fois par tenue dans le cache des vignettes (07/11 : le soldat était rendu, et changeait parfois
        -- deux fois de modèle, à chaque image et pour chaque carte)
        if d.tenue and not self.sigTenue then self.sigTenue = A.Signature(d.tenue) end
        local cle = "carte|" .. (d.tenue and self.sigTenue or A.SignatureArmoire(d.armoire)) .. "|" .. (vww - 2) .. "x" .. (vh - 2)
        A.VignetteCache(self, cle, vx + 1, vy + 1, vww - 2, vh - 2, function(fp, sx, sy, sw, sh)
            local t = d.tenue or d.armoire.tenue
            A.Habiller(ent, t)
            local cible, hauteur = A.Cadrage(ent, "portrait")
            A.Rendu(fp, ent, sx, sy, sw, sh, cible + Vector(0, 0, -4), hauteur + 9, 30, 22, 4, nil)
            local m0 = d.armoire.tenue.modele
            if m0 and ent:GetModel() ~= m0 then ent:SetModel(m0) end
        end)
        A.ReRognage(rogne)
    end
    A.FinMasque()
    if portee then
        A.Arrondi(self, S(5), S(5), S(20), S(20), S(10), C.or_)
        A.Texte(A.G.check, "LBDHArm_FaP", S(15), S(15), C.surOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    -- à droite : le nom sur une ligne, l'origine dessous, l'état en bas à droite
    local tx = vw + S(14)
    A.Texte(A.Couper(d.nom or "", "LBDHArm_TxtG", w - tx - (d.supprimer and S(44) or S(12))), "LBDHArm_TxtG", tx, S(12), portee and C.orClair or C.texte)
    A.Texte(A.Couper(d.sous or "", "LBDHArm_Mini", w - tx - S(90)), "LBDHArm_Mini", tx, h - S(14), C.mute, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    if portee then
        A.Texte("Portée", "LBDHArm_Etiq", w - S(14), h - S(14), C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    else
        -- « Mettre » en petite pilule dorée au survol
        local lib = LDT_Closetter.GetLanguage("LoadBtnText")
        surface.SetFont("LBDHArm_Etiq")
        local tw = surface.GetTextSize(lib) + S(24)
        A.Arrondi(self, w - S(10) - tw, h - S(36), tw, S(26), S(13), survol and C.or_ or C.verre2)
        A.Texte(lib, "LBDHArm_Etiq", w - S(10) - tw / 2, h - S(23), survol and C.surOr or C.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    A.FinRognage(rogne)
end
function CARTE:DoClick() if self.d and self.d.mettre then self.d.mettre() end end
function CARTE:OnCursorEntered()
    A.Son("survol")
    local d = self.d
    if d and d.tenue and d.tenue.modele == d.armoire.tenue.modele then
        local t = d.tenue
        d.armoire:Apercevoir(function(x) x.skin = t.skin x.bg = table.Copy(t.bg) end)
    end
end
function CARTE:OnCursorExited() if self.d then self.d.armoire:Apercevoir(nil) end end
vgui.Register("LDT_Closetter_Carte_Tenue", CARTE, "DButton")

-- Bouton texte discret (remettre la tenue d'avant, copier un camarade)
local LIEN = {}
function LIEN:Init() self:SetText("") self:SetCursor("hand") self:SetTall(S(36)) end
function LIEN:SetDonnees(glyphe, libelle, clic) self.g, self.l, self.clic = glyphe, libelle, clic end
function LIEN:Paint(w, h)
    local col = self:IsHovered() and C.texte or C.dim
    A.Texte(self.g, "LBDHArm_FaP", 0, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    A.Texte(self.l, "LBDHArm_Txt", S(24), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
function LIEN:DoClick() if self.clic then A.Son("clic") self.clic() end end
vgui.Register("LDT_Closetter_Lien", LIEN, "DButton")

-- Poste sous lequel les tenues de ce PC sont rangées. Sans métier DarkRP (partie solo), getJobTable rend une
-- table vide : la tenue partait sous « nil » et n'apparaissait jamais dans « Mes tenues ». On prend alors l'équipe.
local function Poste(par)
    if par.job and par.job.name and par.job.name ~= "" then return par.job.name end
    return IsValid(par.ply) and team.GetName(par.ply:Team()) or "Sans poste"
end

-- Nom affiché du poste : sans le symbole de camp (✪ / ✠, absents de Manrope) ni « · Niveau 75 » (même règle que
-- P.NomPoste du concessionnaire), coupé au « · » : grade, régiment (ou nil). Poste() garde le nom brut : c'est la
-- clé de rangement des tenues.
local function NomPoste(par)
    local s = Poste(par)
    for _, pre in ipairs({ "✪", "✠" }) do if string.sub(s, 1, #pre) == pre then s = string.sub(s, #pre + 1) end end
    s = string.gsub(string.Trim(s), "%s*·%s*Niveau%s*[%d%-]+$", "")
    local grade, regiment = string.match(s, "^(.-)%s*·%s*(.+)$")
    if grade and grade ~= "" then return grade, regiment end
    return s, nil
end

local PANEL = {}

function PANEL:Init()
    self:Dock(LEFT)
    self:SetWide(S(430))
    self:DockMargin(S(60), S(30), 0, S(30))
    self:DockPadding(0, 0, S(30), 0)
    self.parent = self:GetParent()
    self:Body()
end

function PANEL:Body()
    local par = self.parent
    local estAdmin = LDT_Closetter.Config.AdminRanks[LDT_Closetter.GetPlayerGroup(par.ply)]

    -- en-tête : ARMOIRE, poste et nom ; avec la v3 (piste C du 06/11), un bandeau doré arrondi : la tenue portée
    -- et « Enregistrer cette tenue » dedans
    self.entete = self:Add("DPanel")
    self.entete:Dock(TOP)
    self.entete:SetTall(S(124))
    if A.V3 then
        self.entete:SetTall(S(178))
        self.entete:DockMargin(0, 0, 0, S(18))
        local UI = A.V3
        local ent = self.entete
        ent.Paint = function(me, w, h)
            -- dégradé en maillage lissé (07/11 : rogné au pochoir, ses coins sortaient en escalier)
            A.ArrondiDegrade(me, 0, 0, w, h, S(14), UI.Mix(C.bandeau, C.or_, 0.10), UI.Mix(C.panel2, C.or_, 0.30))
            -- étiquette « Armoire » : badge opaque (l'or translucide sortait trop doré, texte or peu lisible dessus)
            surface.SetFont("LBDHArm_Mini")
            local bw = surface.GetTextSize("Armoire") + S(20)
            A.Arrondi(me, S(18), S(16), bw, S(24), S(12), UI.Mix(C.bandeau, C.or_, 0.24))
            A.Texte("Armoire", "LBDHArm_Mini", S(18) + bw / 2, S(28), C.orClair, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            -- le grade en titre, « Régiment · Pseudo » dessous (nom du métier nettoyé : plus de ✠ / ✪ ni de niveau)
            local grade, regiment = NomPoste(par)
            local place = w - S(36)
            local f = "LBDHArm_Titre"
            surface.SetFont(f)
            if surface.GetTextSize(grade) > place then f = "LBDHArm_TitreP" end
            A.Texte(A.Couper(grade, f, place), f, S(18), f == "LBDHArm_Titre" and S(50) or S(55), C.texte)
            local sous = {}
            if regiment then sous[#sous + 1] = regiment end
            if IsValid(par.ply) then sous[#sous + 1] = par.ply:Nick() end
            A.Texte(A.Couper(table.concat(sous, " · "), "LBDHArm_Petit", place), "LBDHArm_Petit", S(18), S(84), C.dim)
        end
        local enr = ent:Add("LDT_Closetter_Bouton")
        enr:SetDonnees(A.G.save, "Enregistrer cette tenue", true, function() self:Enregistrer(false) end)
        ent.PerformLayout = function(me, w, h) enr:SetPos(S(18), h - S(18) - S(42)) enr:SetSize(w - S(36), S(42)) end
    end
    if not A.V3 then self.entete.Paint = function(_, w, h)
        A.Espace("ARMOIRE", "LBDHArm_Grand", 0, 0, C.texte, S(7))
        A.Rect(S(2), S(50), S(34), S(2), C.or_)
        local parts = {}
        if par.job and par.job.name and par.job.name ~= "" then parts[#parts + 1] = par.job.name end
        if IsValid(par.ply) then parts[#parts + 1] = par.ply:Nick() end
        A.Texte(A.Couper(table.concat(parts, "  ·  "), "LBDHArm_Txt", w), "LBDHArm_Txt", S(2), S(64), C.dim)
    end end
    self.section = self:Add("DPanel")
    self.section:Dock(TOP)
    self.section:DockMargin(0, 0, 0, S(16))
    self.section:SetTall(S(20))
    self.section.Paint = function(_, w, h)
        if A.V3 then
            -- en-tête de la lib : titre en gras, nombre en gris
            surface.SetFont("LBDHArm_Section")
            local tw = surface.GetTextSize("Mes tenues")
            A.Texte("Mes tenues", "LBDHArm_Section", 0, h / 2, C.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            A.Texte(tostring(self.nbTenues or 0), "LBDHArm_Petit", tw + S(10), h / 2, C.mute, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return
        end
        A.Espace("MES TENUES", "LBDHArm_Section", 0, h / 2, C.or_, S(3), TEXT_ALIGN_CENTER)
    end
    if A.V3 then self.section:SetTall(S(26)) end

    -- la liste des tenues, puis juste dessous : enregistrer, réglementaire (staff), copier, remettre
    -- (30/10 : les boutons collés en bas laissaient un grand vide sous la liste)
    self.scroll = A.Defilement(self)
    self.scroll:Dock(TOP)
    self.bas = self:Add("DPanel")
    self.bas:Dock(TOP)
    self.bas:DockMargin(0, S(14), 0, 0)
    self.bas.Paint = nil
    -- quatre boutons de même taille, le premier en doré
    -- avec la v3, « Enregistrer cette tenue » est dans le bandeau doré
    local boutons = A.V3 and {} or { { A.G.save, "Enregistrer cette tenue", true, function() self:Enregistrer(false) end } }
    if estAdmin then boutons[#boutons + 1] = { A.G.etoile, "Fixer comme tenue réglementaire", false, function() self:Enregistrer(true) end } end
    if LDT_Closetter.Config.EnableCloning then
        boutons[#boutons + 1] = { A.G.copie, "Copier la tenue d'un camarade", false, function()
            -- une seule fenêtre (07/11 : un double clic en laissait une vide, impossible à fermer) ; elle s'ouvre
            -- tout de suite avec « Fermer » et « Recherche des camarades… », puis se remplit à la réponse
            local pop = self.cloneFromUsersPopUp
            if IsValid(pop) then
                pop:MakePopup()
                if pop.etat == "muet" then pop:Demander() end
                return
            end
            par:SetMouseInputEnabled(false)
            pop = vgui.Create("LDT_Closetter_Clone_From_Users")
            self.cloneFromUsersPopUp = pop
            pop:Center()
            pop:MakePopup()
            pop:Demander()
        end }
    end
    boutons[#boutons + 1] = { A.G.retour, "Remettre la tenue d'avant", false, function() par:Annuler() end }
    local tall = 0
    for i, b in ipairs(boutons) do
        local btn = self.bas:Add("LDT_Closetter_Bouton")
        btn:Dock(TOP)
        btn:DockMargin(0, i > 1 and S(8) or 0, 0, 0)
        local bh = A.V3 and S(40) or S(46)
        btn:SetTall(bh)
        btn:SetDonnees(b[1], b[2], b[3], b[4])
        tall = tall + bh + (i > 1 and S(8) or 0)
    end
    self.bas:SetTall(tall)
    self:Remplir()
end

-- hauteur de la liste : son contenu, au plus la place qui reste au-dessus des boutons
function PANEL:PerformLayout(w, h)
    if not IsValid(self.scroll) or not IsValid(self.bas) then return end
    -- marge sous le bandeau doré comprise (v3) : sans elle, à partir de 8 tenues le dernier bouton sortait de 18 px
    local _, _, _, margeEntete = self.entete:GetDockMargin()
    local dispo = h - self.entete:GetTall() - (margeEntete or 0) - self.section:GetTall() - S(16) - self.bas:GetTall() - S(14)
    local voulu = math.Clamp(self.contenuTall or S(104), S(104), math.max(dispo, S(104)))
    if self.scroll:GetTall() ~= voulu then self.scroll:SetTall(voulu) end
end

function PANEL:Remplir()
    local par = self.parent
    local sc = self.scroll
    sc:Clear()
    local estAdmin = LDT_Closetter.Config.AdminRanks[LDT_Closetter.GetPlayerGroup(par.ply)]
    local n = 0
    for _, v in ipairs(LDT_Closetter.Presets or {}) do
        if v.JobName ~= Poste(par) then continue end
        n = n + 1
        local bg = {}
        for id, val in pairs(v.Bodygroups or {}) do bg[tonumber(id)] = tonumber(val) end
        local carte = sc:Add("LDT_Closetter_Carte_Tenue")
        carte:SetDonnees({
            armoire = par, nom = v.PresetName, sous = "Enregistrée sur ce PC",
            tenue = { modele = v.ModelName, skin = tonumber(v.SkinID) or 0, bg = bg },
            mettre = function()
                LDT_Closetter.LoadPreset(v.PresetID, par.closetID, par.ply)
                par:Apercevoir(nil)
                A.Son("tenue")
                par:RelireBientot()
            end,
            supprimer = function()
                LDT_Closetter.RemovePreset(v.PresetID, function() if IsValid(self) then self:Remplir() end end)
            end,
        })
    end
    for _, v in ipairs(par.globalPresets or {}) do
        n = n + 1
        local carte = sc:Add("LDT_Closetter_Carte_Tenue")
        carte:SetDonnees({
            armoire = par, nom = v.PresetName, sous = "Fixée par le commandement",
            mettre = function()
                net.Start("LDT_Closetter.LoadGlobalPreset")
                    net.WriteUInt(v.PresetID, 22)
                    net.WriteInt(par.closetID, 9)
                    net.WriteEntity(par.ply)
                net.SendToServer()
                A.Son("tenue")
                par:RelireBientot()
            end,
            supprimer = estAdmin and function()
                net.Start("LDT_Closetter.RemoveGlobalPreset")
                    net.WriteUInt(v.PresetID, 22)
                net.SendToServer()
            end or nil,
        })
    end
    self.contenuTall = n * S(88)
    self.nbTenues = n
    self:InvalidateLayout()
    if n == 0 then
        self.contenuTall = S(104)
        local vide = sc:Add("DPanel")
        vide:Dock(TOP)
        vide:SetTall(S(104))
        vide.Paint = function(me, w, h)
            if A.V3 then A.Contour(me, 0, 0, w, h, S(10), C.panel, C.ligne, 1) else A.Arrondi(me, 0, 0, w, h, S(8), C.verre) end
            A.Texte("Aucune tenue enregistrée.", "LBDHArm_Txt", w / 2, h / 2 - S(13), C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            A.Texte("Compose-la sur le soldat, puis « Enregistrer cette tenue ».", "LBDHArm_Petit", w / 2, h / 2 + S(13), C.mute, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

-- Demande un nom puis enregistre la tenue (sur ce PC, ou pour tout le poste si `reglementaire`)
function PANEL:Enregistrer(reglementaire)
    local par = self.parent
    par:SetMouseInputEnabled(false)
    self.presetPopUp = vgui.Create("LDT_Closetter_Popup_New_Preset")
    self.presetPopUp:Center()
    self.presetPopUp:MakePopup()
    self.presetPopUp:Show()
    self.presetPopUp:SetCallback(function(presetName)
        A.Son("enregistrer")
        local t = par:TenueCourante()
        if reglementaire then
            local ids = table.GetKeys(t.bg)
            net.Start("LDT_Closetter.SaveGlobalPreset")
                net.WriteString(presetName)
                net.WriteString(t.modele)
                net.WriteUInt(t.skin, 6)
                net.WriteUInt(#ids, 8)
                for _, id in ipairs(ids) do
                    net.WriteUInt(id, 8)
                    net.WriteUInt(t.bg[id], 6)
                end
            net.SendToServer()
        else
            LDT_Closetter.SaveNewPreset(Poste(par), presetName, t.modele, t.skin, t.bg, function()
                if IsValid(self) then self:Remplir() end
            end)
        end
    end)
end

function PANEL:Paint(w, h) end

vgui.Register("LDT_Closetter_Tenues_Panel", PANEL, "DPanel")

