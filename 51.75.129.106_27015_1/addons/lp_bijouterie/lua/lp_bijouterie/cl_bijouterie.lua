-- oink.industries
-- lua source: addons/lp_bijouterie/lua/lp_bijouterie/cl_bijouterie.lua
--[[-------------------------------------------------------------------------
    lp_bijouterie : client
    - fenêtre du receleur (style Liberty Paris) : valeur du sac, part demandée, chances indicatives → LPBij.Vendre ;
    - contenu du sac (arme de l'addon) : panneau léger, sans le flou d'écran de l'addon (3 passes par image).
---------------------------------------------------------------------------]]
local B = LPBij
local cfg = B.Config
-- 1.0.2 : lp_bijouterie se charge AVANT lp_hud (ordre alphabétique) : LPHud est lu au moment de l'usage, pas au
-- chargement (sinon fenêtre du receleur et panneau du sac ne s'affichaient jamais)
local H

local function argent(n)
    if H and H.Argent then return H.Argent(n) end
    return tostring(math.floor(n)) .. " €"
end

local MARINE, CARTE, BORD, IVOIRE, OR, GRIS, ROUGE, VERT
local function couleurs()
    local C = (H and H.Config and H.Config.Couleurs) or {}
    MARINE  = C.Marine or { 11, 20, 40 }
    CARTE   = C.MarineCarte or { 19, 30, 54 }
    BORD    = C.MarineBord or { 34, 48, 77 }
    IVOIRE  = C.Ivoire or { 243, 239, 227 }
    OR      = C.Or or { 198, 163, 94 }
    GRIS    = C.TexteMarine or { 155, 164, 185 }
    ROUGE   = C.Rouge or { 229, 72, 77 }
    VERT    = C.Vert or { 70, 190, 110 }
end
couleurs()

local P, LH = {}, {}
local function polices()
    if not H then return end
    P.Titre = H.Police("LPBijTitre", 800, 20)
    P.Texte = H.Police("LPBijTexte", 600, 14)
    P.Gras  = H.Police("LPBijGras", 700, 15)
    P.Petit = H.Police("LPBijPetit", 600, 12)
    P.Prix  = H.Police("LPBijPrix", 800, 26)
    for k, v in pairs(P) do LH[k] = H.Hauteur(v) end
end
-- prêt quand LPHud existe (rappelé à l'ouverture si besoin)
local function hud()
    if H then return true end
    if not LPHud or not LPHud.Police then return false end
    H = LPHud
    couleurs()
    polices()
    return true
end
hud()
hook.Add("LPHud_Echelle", "LPBij.Polices", polices)

-- chance indicative d'acceptation (même table que le serveur)
local function chance(part)
    for seuil, c in SortedPairs(AdvancedRobbery and AdvancedRobbery.NPCChances or {}) do
        if part <= seuil then return c end
    end
    return 0
end

---------------------------------------------------------------- fenêtre du receleur
local fenetre
local function ouvrir(pnj)
    if not hud() or not IsValid(pnj) then return end
    if IsValid(fenetre) then fenetre:Remove() end
    local valeur = B.Valeur(LocalPlayer().ListJewelry)
    local S = H.S
    local W, Hh = S(420), S(300)
    local p = vgui.Create("EditablePanel")
    fenetre = p
    p:SetSize(W, Hh)
    p:Center()
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.Part = 50
    function p:Think()
        if not IsValid(pnj) or input.IsKeyDown(KEY_ESCAPE) or LocalPlayer():GetPos():DistToSqr(pnj:GetPos()) > (cfg.Distance + 60) ^ 2 then
            self:Remove()
        end
    end
    function p:Paint(w, h)
        H.BoiteBord(0, 0, w, h, S(16), MARINE, BORD, 250)
        H.Texte("Receleur", P.Titre, S(22), S(18), IVOIRE, 255)
        H.Texte(valeur > 0 and "Valeur estimée du sac" or "Ton sac est vide.", P.Petit, S(22), S(18) + LH.Titre + S(2), GRIS, 255)
        H.Texte(argent(valeur), P.Prix, w - S(22), S(18), OR, 255, TEXT_ALIGN_RIGHT)
        local y = S(100)
        H.Texte("Ta part : " .. self.Part .. " %", P.Gras, S(22), y, IVOIRE, 255)
        H.Texte(argent(math.floor(valeur * self.Part / 100)), P.Gras, w - S(22), y, IVOIRE, 255, TEXT_ALIGN_RIGHT)
        local c = chance(self.Part)
        local t = c >= 0.95 and "Il acceptera" or (c >= 0.6 and "Il hésitera" or (c > 0 and "Il refusera sûrement" or "Il refusera"))
        H.Texte(t, P.Petit, S(22), y + LH.Gras + S(4), c >= 0.6 and VERT or ROUGE, 255)
        H.Texte("3 refus et il s'en va.", P.Petit, w - S(22), y + LH.Gras + S(4), GRIS, 255, TEXT_ALIGN_RIGHT)
    end
    -- curseur de la part
    local cur = vgui.Create("DPanel", p)
    cur:SetPos(S(22), S(160))
    cur:SetSize(W - S(44), S(30))
    cur:SetCursor("hand")
    local function regler(x)
        local v = math.Clamp(x / cur:GetWide(), 0, 1)
        p.Part = math.Clamp(math.floor((cfg.PartMin + v * (cfg.PartMax - cfg.PartMin)) / 5 + 0.5) * 5, cfg.PartMin, cfg.PartMax)
    end
    function cur:OnMousePressed() self.Glisse = true regler(self:CursorPos()) end
    function cur:OnMouseReleased() self.Glisse = false end
    function cur:Think() if self.Glisse then if not input.IsMouseDown(MOUSE_LEFT) then self.Glisse = false else regler(self:CursorPos()) end end end
    function cur:Paint(w, h)
        local f = (p.Part - cfg.PartMin) / (cfg.PartMax - cfg.PartMin)
        H.Boite(0, h / 2 - S(3), w, S(6), S(3), BORD, 255)
        H.Boite(0, h / 2 - S(3), w * f, S(6), S(3), OR, 255)
        H.Rond(w * f, h / 2, S(9), IVOIRE, 255)
    end
    -- boutons
    local function bouton(texte, x, w, principal, clic)
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(x, Hh - S(70))
        b:SetSize(w, S(44))
        function b:Paint(bw, bh)
            H.Boite(0, 0, bw, bh, S(12), principal and (self:IsHovered() and { 255, 255, 255 } or IVOIRE) or (self:IsHovered() and BORD or CARTE), 255)
            H.Texte(texte, P.Gras, bw / 2, (bh - LH.Gras) / 2, principal and MARINE or IVOIRE, 255, TEXT_ALIGN_CENTER)
        end
        b.DoClick = clic
    end
    local bw = (W - S(44) - S(10)) / 2
    bouton("Partir", S(22), bw, false, function() p:Remove() end)
    bouton("Proposer", S(22) + bw + S(10), bw, true, function()
        if valeur <= 0 then return end
        net.Start("LPBij.Vendre")
        net.WriteUInt(p.Part, 7)
        net.WriteEntity(pnj)
        net.SendToServer()
        timer.Simple(0.6, function()
            if IsValid(p) and B.Valeur(LocalPlayer().ListJewelry) <= 0 then p:Remove() end
        end)
    end)
end
net.Receive("LPBij.Menu", function() ouvrir(net.ReadEntity()) end)

---------------------------------------------------------------- contenu du sac (remplace le panneau flouté de l'addon)
local function sacHUD(self)
    if not hud() then return end
    local l = LocalPlayer().ListJewelry
    local valeur, kg = B.Valeur(l)
    local S = H.S
    local lignes = {}
    for modele, e in pairs(istable(l) and istable(l.jewelry) and l.jewelry or {}) do
        local b = cfg.Bijoux[modele]
        if b then lignes[#lignes + 1] = b.nom .. " × " .. (e.number or 0) end
    end
    local w = S(250)
    local h = S(58) + #lignes * (LH.Petit + S(3))
    local x, y = S(24), ScrH() / 2 - h / 2
    H.BoiteBord(x, y, w, h, S(14), MARINE, BORD, 230)
    H.Texte("Sac · " .. kg .. " / " .. math.floor(self.GetBagWeight and self:GetBagWeight() or 30) .. " kg", P.Gras, x + S(16), y + S(12), IVOIRE, 255)
    H.Texte(argent(valeur), P.Gras, x + w - S(16), y + S(12), OR, 255, TEXT_ALIGN_RIGHT)
    for i, t in ipairs(lignes) do
        H.Texte(t, P.Petit, x + S(16), y + S(16) + LH.Gras + S(6) + (i - 1) * (LH.Petit + S(3)), GRIS, 255)
    end
    if #lignes == 0 then H.Texte("Vide · casse une vitrine", P.Petit, x + S(16), y + S(16) + LH.Gras + S(6), GRIS, 255) end
end

---------------------------------------------------------------- 1.0.1 : action « maintiens E » de l'addon
-- Erreur de l'addon : son cercle de progression (surface.DrawPoly) plante en fin d'action quand l'arc devient trop
-- court (« table must contain at least three vertices »), à chaque image. Après la fin, l'action repartait aussi en
-- boucle tant que E restait enfoncé (un message réseau par image). Remplacé : barre de progression simple, l'action
-- se déclenche une seule fois, il faut relâcher E pour recommencer.
local function patcherInteraction(I)
    if not istable(I) or I.LPBijPatch then return end
    I.LPBijPatch = true
    function I:HUDPaint()
        if not IsValid(self.Entity) then self:Delete() return end
        if not self.Action or not self:ShouldDraw() then self.ActionIsRunning = false return end
        if input.IsKeyDown(self.Action.Key) then
            if self.LPBijFini then return end
            if not self.ActionIsRunning then self.ActionStartAt = CurTime() self.ActionIsRunning = true end
            if CurTime() - self.ActionStartAt >= self.Action.Duration then
                self.ActionIsRunning = false
                self.LPBijFini = true
                self:OnActionFinished(LocalPlayer())
                return
            end
        else
            self.ActionIsRunning = false
            self.LPBijFini = false
        end
        self:DrawHint()
        self:DrawAction()
    end
    function I:DrawAction()
        if not self.ActionIsRunning then return end
        local o = isfunction(self.Position) and self.Position() or self.Entity:GetPos():ToScreen()
        local f = math.Clamp((CurTime() - self.ActionStartAt) / self.Action.Duration, 0, 1)
        local w, h = ScreenScale(70), math.max(6, ScreenScale(2.5))
        local x, y = o.x - w / 2, o.y
        draw.RoundedBox(h / 2, x - 3, y - 3, w + 6, h + 6, Color(MARINE[1], MARINE[2], MARINE[3], 220))
        draw.RoundedBox(h / 2, x, y, w, h, Color(BORD[1], BORD[2], BORD[3], 255))
        if f > 0 then draw.RoundedBox(h / 2, x, y, math.max(h, w * f), h, Color(OR[1], OR[2], OR[3], 255)) end
    end
end

local function installerInteraction()
    local A = AdvancedRobbery and AdvancedRobbery.Interaction
    local mt = A and getmetatable(A)
    if not mt or not mt.__call or mt.LPBij then return end
    mt.LPBij = true
    local creer = mt.__call
    mt.__call = function(...)
        local obj = creer(...)
        patcherInteraction(getmetatable(obj))
        return obj
    end
end

-- 1.0.10 (30/12) : erreur de l'outil de placement « advrobbery » de l'addon (non modifié) :
--   stools/advrobbery.lua:269: bad argument #1 to 'pairs' (table expected, got nil)
-- L'outil ne crée sa liste d'aperçus (Weapon.ToolPreview) que pour les rangs de AdvancedRobbery.AdminUserGroups, mais son
-- Think crée l'aperçu vert (Weapon.EntPreview) pour tout le monde. Un membre du staff d'un autre rang qui sélectionne
-- l'outil puis range son toolgun fait donc parcourir une liste absente : erreur, et l'aperçu vert reste affiché chez lui.
-- Ici : la liste est créée vide juste avant Holster et OnRemove, qui retirent alors l'aperçu normalement.
-- Les droits de l'outil ne changent pas (le serveur de l'addon refuse toujours les autres rangs).
local function protegerOutil(outil)
    if not istable(outil) then return false end
    for _, nom in ipairs({ "Holster", "OnRemove" }) do
        local origine = outil[nom]
        if isfunction(origine) and not outil["LPBij_" .. nom] then
            outil["LPBij_" .. nom] = origine
            outil[nom] = function(self, ...)
                local arme = self.Weapon
                if arme and arme.ToolPreview == nil then arme.ToolPreview = {} end
                return origine(self, ...)
            end
        end
    end
    return true
end

function B.ProtegerOutil()
    local toolgun = weapons.GetStored("gmod_tool")
    local fait = protegerOutil(toolgun and toolgun.Tool and toolgun.Tool.advrobbery)   -- modèle copié dans chaque toolgun créé ensuite
    local lp = LocalPlayer()
    if IsValid(lp) then                                                                -- toolgun déjà en main (fichier relu en jeu)
        local arme = lp:GetWeapon("gmod_tool")
        if IsValid(arme) and istable(arme.Tool) then protegerOutil(arme.Tool.advrobbery) end
    end
    return fait
end

hook.Add("Initialize", "LPBij.Client", function()
    installerInteraction()
    hud()
    timer.Simple(0, function()
        B.ProtegerOutil()
        local w = weapons.GetStored("advancedrobbery_robbery_bag")
        if w then w.DrawHUD = sacHUD w.PrintName = "Sac de braqueur" end
        local m = weapons.GetStored("jewelry_robbery_hammer")
        if m then m.PrintName = "Marteau" end
        local t = weapons.GetStored("advancedrobbery_cellphone")
        if t then t.PrintName = "Téléphone (ancien)" end
    end)
end)

