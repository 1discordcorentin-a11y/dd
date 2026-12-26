-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/55_frame.lua
--[[ Fenêtre du menu (LBDH_F4Frame) : plein écran, une pile d'écrans et le dock de la lib en bas (maquette du 08/11,
     barre 2 : Retour à gauche, onglets au centre soulignés de l'accent, « Échap ou F4 pour fermer » à droite).

     Écrans : camps -> régiments -> postes d'un régiment ; onglets Civil, Événement, Entités, Caisses, Staff.
     Chaque écran est un panneau qui couvre toute la fenêtre ; il entre en montant de 22 px pendant que l'ancien
     s'efface vers le haut (réglage « Transitions »). Un écran qui peint sa propre photo (opaque = true) dispense la
     fenêtre de flouter le jeu dessous.

     Le hook LBDH.F4.Ecran(fenêtre, écran, classe, options) est gardé : le guide des nouveaux (lbdh_accueil) le suit. ]]--

local F4 = LBDH.F4
local UI = Limule.UI
local S = function(v) return UI.S(v) end

local FRAME = {}

-- Nom de la touche qui ouvre le menu (F4 sauf si le joueur l'a déplacée).
function F4.OpenKeyName()
    local bound = input.LookupBinding and input.LookupBinding("gm_showspare2")
    if isstring(bound) and bound ~= "" then return string.upper(bound) end
    return "F4"
end

function FRAME:Init()
    self:SetPos(0, 0)
    self:SetSize(ScrW(), ScrH())
    self:MakePopup()
    self:SetKeyboardInputEnabled(true)

    self.history = {}
    self.leaving = {}

    local open = F4.AnimTime(0.25)
    if open > 0 then
        self.openT0, self.openDur = RealTime(), open
        self:SetAlpha(0)
    end

    self.content = vgui.Create("Panel", self)
    self.content:SetPos(0, 0)
    self.content:SetSize(self:GetWide(), self:GetTall())

    self.dock = vgui.Create("LimuleUIDock", self)
    self.dock:SetKeys({ "esc", F4.OpenKeyName() })
    -- « Échap ou F4 pour fermer » se clique aussi.
    self.dock:SetClose(function() self:CloseMenu() end)
    self.dock.OnTab = function(_, id) self:OpenTab(id) end
    -- Repères du guide des nouveaux (lbdh_accueil/cl_f4.lua) : le bouton « Retour » et la hauteur gardée en bas.
    self.backButton = self.dock.back
    F4.DockReserve = S(96)
    self:BuildTabs()

    self:OpenSides({ first = true })
end

-- Onglets : Événement pour tous pendant un événement (toujours pour le staff et les animateurs), Caisses si
-- l'addon lbdh_caisses est là, Staff pour la permission lbdh.f4.staff.
function FRAME:BuildTabs()
    local dock = self.dock
    dock:ClearTabs()
    dock:AddTab("sides", "Camps", "flag")
    dock:AddTab("civil", "Civil", "user")
    if F4.ShowEventTab() then dock:AddTab("event", "Événement", "calendar-star") end
    dock:AddTab("entities", "Entités", "package")
    if LBDH_Caisses then dock:AddTab("caisses", "Caisses", "archive-box") end
    if F4.IsStaff() then dock:AddTab("staff", "Staff", "shield-star", { badge = "STAFF" }) end
end

function FRAME:PerformLayout(w, h)
    self.content:SetSize(w, h)
    for _, screen in ipairs(self.content:GetChildren()) do
        if screen:GetWide() ~= w or screen:GetTall() ~= h then screen:SetSize(w, h) end
    end
end

-- === Pile d'écrans ==================================================================================================

--[[ opts = { tab = onglet actif, notabs = true (onglets du dock masqués), first = true (ouverture du menu),
     instant = true (le nouvel écran est là tout de suite, sans monter), cut = true (l'ancien part tout de suite :
     le nouveau reprend exactement son image), fadeOld = secondes (l'ancien reste devant et s'efface sur place). } ]]--
function FRAME:SetScreen(className, setup, opts)
    opts = opts or {}
    local old = self.screen

    local screen = vgui.Create(className, self.content)
    screen:SetPos(0, 0)
    screen:SetSize(self:GetWide(), self:GetTall())
    screen.frame = self
    if setup then setup(screen) end

    self.screen = screen
    self.dock:SetActive(opts.tab, not opts.first)
    self.dock:SetTabsVisible(not opts.notabs)
    self.dock:SetBack(#self.history > 0 and function() self:Back() end or nil)

    hook.Run("LBDH.F4.Ecran", self, screen, className, opts)

    local dur = opts.first and 0 or F4.AnimTime(0.26)

    if IsValid(old) then
        local leave = opts.fadeOld and F4.AnimTime(opts.fadeOld) or dur * 0.8
        if opts.cut or leave <= 0 then
            old:Remove()
        else
            old:SetMouseInputEnabled(false)
            old.leaveT0, old.leaveDur = RealTime(), leave
            old.leaveSlide = not opts.fadeOld
            if opts.fadeOld then old:SetZPos(10) end
            self.leaving[#self.leaving + 1] = old
        end
    end

    if dur > 0 and not opts.instant then
        screen.enterT0, screen.enterDur = RealTime(), dur
        screen.enterSlide = F4.FullMotion() and S(22) or 0
        screen:SetAlpha(0)
        screen:SetPos(0, screen.enterSlide)
    end

    return screen
end

function FRAME:Push(restore)
    self.history[#self.history + 1] = restore
end

-- Les fonctions d'ouverture empilent l'écran quitté, sauf quand elles sont rappelées par un retour : sans quoi
-- la pile grossirait à chaque aller-retour.
function FRAME:Back()
    local restore = table.remove(self.history)
    if restore then restore() else self:OpenSides() end
end

function FRAME:OpenTab(id)
    if id == "caisses" then
        F4.Close()
        RunConsoleCommand("lbdh_caisses")
        return
    end
    self.history = {}
    if id == "sides" then self:OpenSides()
    elseif id == "entities" then self:OpenEntities()
    else self:OpenJobs({ mode = id }) end
end

function FRAME:OpenSides(opts)
    opts = opts or {}
    self.history = {}
    return self:SetScreen("LBDH_F4Sides", function(s) s:Setup(self) end, { tab = "sides", first = opts.first })
end

-- opts : photo (fond repris du camp), titleFrom (titre du camp qui vole jusqu'en haut), fromBack. Venu du camp
-- agrandi (titleFrom), l'écran prend sa place d'un coup : il commence par la même photo floutée.
function FRAME:OpenRegiments(sideID, opts)
    opts = opts or {}
    if not opts.fromBack then
        self:Push(function() self:OpenSides() end)
    end
    local seamless = opts.titleFrom ~= nil
    return self:SetScreen("LBDH_F4Regiments", function(s) s:Setup(self, sideID, opts) end,
        { tab = "sides", cut = seamless, instant = seamless })
end

-- params : { mode = "regiment" | "civil" | "event" | "staff", side, regiment }. opts.expanded : la carte du
-- régiment vient de s'agrandir en plein écran ; l'écran des postes apparaît dessous pendant qu'elle s'efface.
function FRAME:OpenJobs(params, opts)
    opts = opts or {}
    if params.mode == "regiment" and not opts.fromBack then
        local sideID = params.side
        self:Push(function() self:OpenRegiments(sideID, { fromBack = true }) end)
    end
    return self:SetScreen("LBDH_F4Jobs", function(s) s:Setup(self, params) end, {
        tab = params.mode == "regiment" and "sides" or params.mode,
        notabs = params.mode == "regiment",
        instant = opts.expanded, fadeOld = opts.expanded and 0.32 or nil,
    })
end

function FRAME:OpenEntities()
    self.history = {}
    return self:SetScreen("LBDH_F4Entities", function(s) s:Setup(self) end, { tab = "entities" })
end

-- === Mouvements =====================================================================================================

function FRAME:Think()
    local now = RealTime()

    if self.closing then
        local k = F4.Step(self.closeT0, self.closeDur, 0, UI.Ease.linear)
        self:SetAlpha(255 * (1 - k))
        if k >= 1 then self:Remove() end
        return
    end

    if self.openT0 then
        local k = F4.Step(self.openT0, self.openDur, 0, UI.Ease.linear)
        self:SetAlpha(255 * k)
        if k >= 1 then self.openT0 = nil end
    end

    local screen = self.screen
    if IsValid(screen) and screen.enterT0 then
        local k = F4.Step(screen.enterT0, screen.enterDur)
        screen:SetAlpha(255 * k)
        screen:SetPos(0, math.Round(screen.enterSlide * (1 - k)))
        if k >= 1 then screen.enterT0 = nil end
    end

    for i = #self.leaving, 1, -1 do
        local old = self.leaving[i]
        if not IsValid(old) then
            table.remove(self.leaving, i)
        else
            local k = math.Clamp((now - old.leaveT0) / old.leaveDur, 0, 1)
            old:SetAlpha(255 * (1 - k))
            if old.leaveSlide and F4.FullMotion() then old:SetPos(0, -math.Round(S(18) * UI.Ease.out(k))) end
            if k >= 1 then
                old:Remove()
                table.remove(self.leaving, i)
            end
        end
    end
end

-- === Fond ===========================================================================================================

-- Le jeu flouté sous les écrans qui n'ont pas leur propre photo (fond vide dans les réglages, image absente).
function FRAME:Paint(w, h)
    local screen = self.screen
    if IsValid(screen) and screen.opaque and not screen.enterT0 and #self.leaving == 0 then return end
    if F4.Config.Blur then UI.DrawBlur(self, 4) end
    surface.SetDrawColor(8, 9, 10, F4.Config.Blur and 150 or 225)
    surface.DrawRect(0, 0, w, h)
end

-- === Fermeture ======================================================================================================

function FRAME:CloseMenu()
    if self.closing then return end
    self.closing = true
    F4.PlayClose()
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    hook.Run("LBDH.F4.Closing", self)

    local dur = F4.AnimTime(0.2)
    if dur <= 0 then
        self:Remove()
        return
    end
    self.closeT0, self.closeDur = RealTime(), dur
end

-- Nom de l'ancien menu (DFrame:Close), pour les addons qui ferment le F4 eux-mêmes.
FRAME.Close = FRAME.CloseMenu

function FRAME:OnRemove()
    if F4.Frame == self then F4.Frame = nil end
end

-- La touche qui ouvre le menu le referme ; on lit la vraie touche plutôt que de supposer F4.
function FRAME:OnKeyCodePressed(key)
    if key == KEY_ESCAPE then
        self:CloseMenu()
        return
    end
    local bound = input.LookupBinding and input.LookupBinding("gm_showspare2")
    local code = bound and input.KeyNameToNumber and input.KeyNameToNumber(bound)
    if code and key == code then self:CloseMenu() end
end

vgui.Register("LBDH_F4Frame", FRAME, "EditablePanel")

