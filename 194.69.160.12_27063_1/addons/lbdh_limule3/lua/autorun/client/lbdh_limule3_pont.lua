-- oink.industries
-- lua source: addons/lbdh_limule3/lua/autorun/client/lbdh_limule3_pont.lua
--[[ LBDH : pont LimuleLib v2 -> v3 (notifications, confirmations, saisies), SANS toucher aux deux libs.
     Se charge après lbdh_limule3.lua (« . » < « _ ») et partage sa table LBDH_Limule3 (M).

     Ce qui passe en v3 quand elle est prête chez le joueur (M.V3Pret, lu à CHAQUE appel) :
       - LimuleLib.AddNotification (réseau v2, LimuleLib.Notify client, notification.AddLegacy de DarkRP par
         l'override de la v2) -> pilules Limule.Notify (info en bleu, réussite en vert, erreur en rouge) ;
       - LimuleLib.UI.CreateQuery / CreateConfirmationMenu -> Limule.UI.Confirm (bouton or, rouge si danger) ;
       - LimuleLib.UI.CreateStringRequest -> fenêtre de saisie v3 (LBDH_V3_Saisie, sur la base LimuleUIDialog).
     Même signature que la v2, plus un dernier paramètre facultatif « opts » que la v2 ignore.

     Repli v2, sans redéployer : lbdh_v3_pont 0 (convar serveur répliquée) ; v3 absente ; polices v3 pas montées
     chez le joueur (pack de contenu absent) ; menu Caisses ouvert (il fait passer les notifications sous sa barre).

     API pour les portages : LBDH_Limule3.V3Pret(), .Confirmer(opts), .Saisir(opts). ]]--

LBDH_Limule3 = LBDH_Limule3 or {}
local M = LBDH_Limule3

-- Même convar que lbdh_limule3_sv.lua : créée des deux côtés pour que le client lise la valeur du serveur.
CreateConVar("lbdh_v3_pont", "1", FCVAR_REPLICATED, "LBDH : notifications et fenêtres LimuleLib v2 dessinées en v3 (0 = v2)")

-- === Prête ? ===================================================================
-- Polices v3 (pack Workshop) : sans elles, tout s'afficherait en police de secours. Vérifié une fois trouvé,
-- toutes les 10 s sinon (montage du pack en cours de partie).
local policesOk, policesVu = nil, -100
local function polices()
    if policesOk then return true end
    local now = RealTime()
    if policesOk == false and now - policesVu < 10 then return false end
    policesVu = now
    policesOk = file.Exists("resource/fonts/limule-manrope-medium.ttf", "GAME")
        and file.Exists("resource/fonts/limule-phosphor-fill.ttf", "GAME") or false
    return policesOk
end

function M.V3Pret()
    local cv = GetConVar("lbdh_v3_pont")
    if cv and not cv:GetBool() then return false end
    local L = Limule
    local UI = L and L.UI
    if not (UI and UI.Colors and UI.Colors.Surface1 and UI.S and UI.Font and UI.Confirm and UI.Box) then return false end
    if not (L.Notify and L.Notify.Show and L.Notify.Clear and L.Notify._Items) then return false end
    return polices()
end
local pret = M.V3Pret

-- === Notifications =============================================================
-- Types v2 (SUCCESS 0, ERROR 1, INFO 2, WARNING 3, LOADING 4, SAVED 5, GENERIC 6) -> v3 (1 info, 2 réussite,
-- 3 attention, 4 erreur, 5 en cours).
local V2V3 = { [0] = 2, [1] = 4, [2] = 1, [3] = 3, [4] = 5, [5] = 2, [6] = 1 }
M.V2V3 = V2V3

-- Durée v2 -> v3 : -1 = reste affichée (0 en v3) ; rien ou <= 0 = durée du type ; « en cours » sans durée :
-- 5 s comme la v2 (en v3 elle resterait jusqu'à Clear).
local function duree(d, kind)
    d = tonumber(d)
    if d == -1 then return 0 end
    if not d or d <= 0 or d ~= d then return kind == 5 and 5 or nil end
    return d
end
M.Duree = duree

local function decalageV2()
    local o = LimuleLib and LimuleLib.NotificationOffsetY
    if isfunction(o) then
        local ok, v = pcall(o)
        o = ok and v or 0
    end
    return tonumber(o) or 0
end

-- Show, sans son si demandé (la v2 : « silent », l'appelant joue déjà le sien). Show lit UI.Sound par la table.
local function rien() end
local function montrer(text, kind, dur, id, silent)
    local UI = Limule.UI
    if not silent then return Limule.Notify.Show(text, kind, dur, id) end
    local son = UI.Sound
    UI.Sound = rien
    local ok, err = pcall(Limule.Notify.Show, text, kind, dur, id)
    UI.Sound = son
    -- Relancée : le pcall de notifV3 passe alors à la v2, comme pour une notification avec son.
    if not ok then error(err, 0) end
end

--[[ La v2 renvoie le panneau de la notification ; deux addons le gardent : medic_quiz (IsValid, :Setup, :Remove)
     et les Caisses (SetDrawOnTop, SetMouseInputEnabled). Faux panneau : ces méthodes agissent sur la pilule
     (même id : mise à jour sur place), les autres ne font rien. ]]--
local PROXY = {}
local PROXY_MT = { __index = function(_, k) return PROXY[k] or rien end }

function PROXY:IsValid()
    local N = Limule and Limule.Notify
    if not (N and N._Items) then return false end
    for _, it in ipairs(N._Items()) do
        if it.id == self.id and not it.leaving then return true end
    end
    return false
end
function PROXY:Remove() if Limule and Limule.Notify then Limule.Notify.Clear(self.id) end end
function PROXY:Setup(text, t, d, silent)
    if not (Limule and Limule.Notify) then return end
    local kind = V2V3[tonumber(t) or 2] or 1
    montrer(tostring(text or ""), kind, duree(d, kind), self.id, silent)
end
M.ProxyNotif = PROXY

local function notifV3(text, notifType, duration, silent)
    local orig = M.addNotifOrig
    if not pret() or decalageV2() > 0 then
        if orig then return orig(text, notifType, duration, silent) end
        return
    end
    text = tostring(text == nil and "" or text)
    local kind = V2V3[tonumber(notifType) or 2] or 1
    -- Un id par texte : le même message en rafale (« Veuillez patienter… ») met à jour sa pilule au lieu d'en
    -- empiler une par appel, et ne rejoue pas le son.
    local id = "lbdh_v2:" .. text
    local ok, err = pcall(montrer, text, kind, duree(duration, kind), id, silent)
    if not ok then
        ErrorNoHalt("[lbdh_limule3] notification v3 : " .. tostring(err) .. "\n")
        if orig then return orig(text, notifType, duration, silent) end
        return
    end
    return setmetatable({ id = id }, PROXY_MT)
end

-- === Une seule fenêtre v3 à la fois =============================================
-- La précédente est fermée par son Close (onClose, donc son onCancel : c'est une annulation), sans son, puis
-- retirée tout de suite. UI.Confirm et UI.OpenDialog de la lib ne font qu'un Remove : on passe avant eux.
function M.FermerFenetre()
    local UI = Limule and Limule.UI
    local d = UI and UI.Dialog
    if not IsValid(d) then return end
    if isfunction(d.Close) and not d.closing and d.opts then
        local son = UI.Sound
        UI.Sound = rien
        local ok, err = pcall(d.Close, d)
        UI.Sound = son
        if not ok then ErrorNoHalt("[lbdh_limule3] fermeture fenêtre v3 : " .. tostring(err) .. "\n") end
    end
    if IsValid(d) then d:Remove() end
    if UI.Dialog == d then UI.Dialog = nil end
end

-- === Confirmations =============================================================
-- Case « J'ai compris » de la variante danger : même dessin que CONF:PaintGuard (cl_dialog.lua), texte en dur.
-- La lib le prend dans ses traductions (langue de GMod du joueur) : de l'anglais dans une fenêtre en français.
local GARDE = "J'ai compris, c'est définitif"
local function peindreGarde(dlg, p, w, h, texte)
    if not dlg.fonts then return true end
    local UI = Limule.UI
    local S, C = UI.S, UI.Colors
    local kind = dlg.kind or {}
    local k = C[kind.color or "Bad"] or C.Bad
    local hov = UI.Anim(p, "h", p:IsHovered() and 1 or 0, 18)
    local on = UI.Anim(p, "on", dlg.checked and 1 or 0, 18)
    local fill = UI.Mix(C.Surface1, k, 0.08 + 0.04 * hov + 0.02 * on)
    local border = UI.Mix(C.Line, k, 0.30 + 0.25 * on)
    UI.Box(0, 0, w, h, fill, border)
    local bs, bx = S(18), S(10)
    local by = math.Round((h - bs) / 2)
    if on > 0.5 then
        UI.Box(bx, by, bs, bs, k, nil, S(3))
        UI.DrawIcon("check", bx + bs / 2, by + bs / 2, 12, C[kind.on or "OnBad"] or C.Text, "bold")
    else
        UI.Box(bx, by, bs, bs, fill, hov > 0.5 and C.Text3 or C.Line2, S(3))
    end
    UI.TextMid(texte, dlg.fonts.guard, bx + bs + S(10), h / 2, dlg.checked and C.Text or C.Text2)
    return true
end

--[[ M.Confirmer(opts) : Limule.UI.Confirm (mêmes champs), avec les couleurs LBDH : bouton or pour info et attention
     (comme « Valider » de la saisie), rouge de la lib pour danger. Au premier plan devant les menus LBDH. ]]--
function M.Confirmer(opts)
    opts = opts or {}
    local UI = Limule.UI
    M.FermerFenetre()
    local dlg = UI.Confirm(opts)
    if IsValid(dlg) then
        local g = dlg.guard
        if IsValid(g) then
            local orig, texte = g.Paint, opts.garde or GARDE
            g.Paint = function(p, w, h)
                local ok, r = pcall(peindreGarde, dlg, p, w, h, texte)
                if ok then return r end
                g.Paint = orig -- le dessin de la lib reprend si le nôtre ne suit plus
                return orig and orig(p, w, h)
            end
        end
        if (opts.kind or "info") ~= "danger" and IsValid(dlg.ok) then
            local C = UI.Colors
            dlg.ok:SetColors(C.Accent, C.AccentHover, C.OnAccent)
        end
        dlg:SetZPos(32001)
    end
    return dlg
end

local function queryV3(title, text, confirmText, confirmFunc, cancelText, cancelFunc, opts)
    if not pret() then
        local orig = M.queryOrig
        return orig and orig(title, text, confirmText, confirmFunc, cancelText, cancelFunc)
    end
    opts = istable(opts) and opts or {}
    return M.Confirmer({
        kind = opts.kind or "info", guard = opts.guard, note = opts.note,
        title = tostring(title or ""), text = text and tostring(text) or nil,
        confirm = confirmText or "Confirmer", cancel = cancelText or "Annuler",
        onConfirm = confirmFunc, onCancel = cancelFunc,
    })
end

local function confMenuV3(title, text, confirmFunc, cancelFunc, opts)
    if not pret() then
        local orig = M.confMenuOrig
        return orig and orig(title, text, confirmFunc, cancelFunc)
    end
    opts = istable(opts) and opts or {}
    return M.Confirmer({
        kind = opts.kind or "warn", guard = opts.guard,
        title = tostring(title or ""), text = text and tostring(text) or nil,
        confirm = opts.confirm or "Valider", cancel = opts.cancel or "Annuler",
        onConfirm = confirmFunc, onCancel = cancelFunc,
    })
end

-- === Saisie ====================================================================
--[[ Fenêtre de saisie (écran 4 de la maquette avant/après) : pastille, titre, texte aligné à gauche, champ, aide,
     Annuler / Valider (or). M.Saisir({
         titre, texte, valeur,                 -- valeur de départ (toute sélectionnée)
         icone = "radio", kind = "info",       -- pastille (couleur du type : info, warn, danger)
         mono = true, numerique = true,        -- champ à chasse fixe, chiffres seulement
         unite = "MHz", aide = "Entrée pour valider", largeur = 400,
         verifier = function(texte) return true | false | "message" end,  -- faux : la fenêtre reste, bord rouge
         onConfirm = function(texte) end, onCancel = function() end,
         confirm = "Valider", cancel = "Annuler",
     })
     Échap, la croix ou Annuler : onCancel. Un clic sur le voile ne ferme pas (on ne perd pas ce qu'on a tapé). ]]--
local KIND_COL = { info = "Info", warn = "Warn", danger = "Bad" }
local SAISIE = {}

function SAISIE:Setup(opts)
    local UI = Limule.UI
    local S = UI.S
    self.opts = opts
    self:SetMouseInputEnabled(true)
    UI.Play(self, "open", 0.16)
    opts.onClose = function()
        if not self.confirmed and opts.onCancel then Limule.Try("saisie onCancel", opts.onCancel) end
    end

    local box = vgui.Create("EditablePanel", self)
    self.box = box
    box.Paint = function(_, w, h) self:PaintBox(w, h) end

    self.close = vgui.Create("LimuleUIIconButton", box)
    self.close:SetIcon("x", 16)
    self.close.DoClick = function() self:Close() end

    self.cancel = vgui.Create("LimuleUIButton", box)
    self.cancel:SetVariant("ghost")
    self.cancel:SetLabel(opts.cancel or "Annuler")
    self.cancel.DoClick = function() self:Close() end

    local C = UI.Colors
    self.ok = vgui.Create("LimuleUIButton", box)
    self.ok:SetLabel(opts.confirm or "Valider")
    self.ok:SetColors(C.Accent, C.AccentHover, C.OnAccent)
    self.ok.DoClick = function() self:Valider() end

    local champ = vgui.Create("LimuleUIEntry", box)
    self.champ = champ
    champ:SetTall(S(40))
    champ.noEnterSound = true
    local e = champ.entry
    if opts.mono then e:SetFont(UI.Font(16, 500, { mono = true })) end
    -- Chiffres, point et virgule. Pas SetNumeric : sa liste « 1234567890.- » bloque la virgule (touche directe
    -- en AZERTY). AllowInput qui renvoie true refuse le caractère.
    if opts.numerique then
        e.AllowInput = function(_, ch) return not string.find("0123456789.,", ch, 1, true) end
    end
    if opts.placeholder then champ:SetPlaceholder(opts.placeholder) end
    champ:SetValue(opts.valeur or "")
    self.uniteW = 0
    if opts.unite and opts.unite ~= "" then
        self.uniteW = UI.TextW(opts.unite, UI.Font(12, 600)) + S(8)
        champ.PaintOver = function(p, w, h)
            UI.TextMid(opts.unite, UI.Font(12, 600), w - S(12), h / 2, UI.Colors.Text3, TEXT_ALIGN_RIGHT)
        end
    end
    e:DockMargin(S(12), 0, S(12) + self.uniteW, 0)
    champ.OnChange = function()
        if self.erreur ~= nil then
            self.erreur = nil
            champ:SetError(false)
            self:InvalidateLayout()
        end
    end
    champ.OnEnter = function() self:Valider() end

    timer.Simple(0, function()
        if not (IsValid(self) and IsValid(e)) then return end
        e:RequestFocus()
        e:SelectAllText(true)
    end)
end

function SAISIE:Valider()
    if self.closing then return end
    local UI = Limule.UI
    local texte = self.champ:GetValue()
    local v = self.opts.verifier
    if v then
        local ok, res = pcall(v, texte)
        if not ok or res ~= true then
            self.erreur = isstring(res) and res or false
            self.champ:SetError(true)
            self:InvalidateLayout()
            UI.Sound("error")
            local e = self.champ.entry
            timer.Simple(0, function() if IsValid(e) then e:RequestFocus() end end)
            return
        end
    end
    -- Pas de son « enter » : Close joue déjà « close », comme la confirmation v3 de la lib.
    self.confirmed = true
    self:Close()
    if self.opts.onConfirm then Limule.Try("saisie onConfirm", self.opts.onConfirm, texte) end
end

-- Clic sur le voile : on refuse (la v2 faisait pareil), le champ garde le focus.
function SAISIE:OnMousePressed()
    Limule.UI.Sound("refused")
    if IsValid(self.champ) then self.champ:Focus() end
end

function SAISIE:Think()
    if not self.opts then return end
    local UI = Limule.UI
    local t = self.closing and (1 - UI.Progress(self, "close")) or UI.Progress(self, "open")
    if t ~= self.lastT then self.lastT = t self:SetAlpha(255 * t) end
end

function SAISIE:Measure(bw)
    local UI = Limule.UI
    local S = UI.S
    local o = self.opts
    self.fonts = self.fonts or { title = UI.Font(16, 700), text = UI.Font(13, 500), aide = UI.Font(12, 500) }
    local f = self.fonts
    local colX = S(20 + 40 + 14)
    local colW = bw - colX - S(36)
    self.colX = colX
    self.titleLines = UI.Wrap(o.titre or "", f.title, colW)
    self.textLines = (o.texte and o.texte ~= "") and UI.Wrap(o.texte, f.text, colW) or {}
    self.titleStep, self.textStep = UI.LineH(f.title) + S(1), S(20)
    local aide = self.erreur or o.aide
    self.aideLines = (aide and aide ~= "") and UI.Wrap(aide, f.aide, bw - colX - S(20)) or {}
    self.aideStep = S(16)

    local y = S(20) + #self.titleLines * self.titleStep
    if #self.textLines > 0 then y = y + S(6) + #self.textLines * self.textStep end
    self.champY = y + S(10)
    y = self.champY + self.champ:GetTall()
    self.aideY = y + S(8)
    if #self.aideLines > 0 then y = self.aideY + #self.aideLines * self.aideStep end
    return y + S(16) + self.ok:GetTall() + S(20)
end

function SAISIE:PerformLayout(w, h)
    if not (self.opts and self.ok and self.champ) then return end
    local S = Limule.UI.S
    local pad = S(20)
    local bw = math.min(S(self.opts.largeur or 400), w - S(64))
    local bh = self:Measure(bw)
    self.box:SetSize(bw, bh)
    self.box:SetPos(math.Round((w - bw) / 2), math.Round((h - bh) / 2))
    self.close:SetPos(bw - S(14) - self.close:GetWide(), S(12))
    self.champ:SetPos(self.colX, self.champY)
    self.champ:SetWide(bw - self.colX - pad)
    self.ok:SetPos(bw - pad - self.ok:GetWide(), bh - pad - self.ok:GetTall())
    self.cancel:SetPos(bw - pad - self.ok:GetWide() - S(8) - self.cancel:GetWide(), bh - pad - self.cancel:GetTall())
end

function SAISIE:PaintBox(w, h)
    local f = self.fonts
    if not f then return end
    local UI = Limule.UI
    local S, C = UI.S, UI.Colors
    local k = C[KIND_COL[self.opts.kind or "info"] or "Info"] or C.Info
    UI.Box(0, 0, w, h, C.Surface1, C.Line2)
    -- Lueur de la confirmation v3 (dégradé autour de la pastille), si la lib la fournit encore.
    if not self.noGlow then
        local conf = vgui.GetControlTable and vgui.GetControlTable("LimuleUIConfirm")
        if conf and conf.PaintGlow then
            if not pcall(conf.PaintGlow, self, w, h, k) then self.noGlow = true end
        else
            self.noGlow = true
        end
    end

    local cx = S(20 + 20)
    UI.Dot(cx, cx, S(40), UI.Mix(C.Surface1, k, 0.22))
    UI.DrawIcon(self.opts.icone or "pencil-simple", cx, cx, 21, k, "fill")

    local x, y = self.colX, S(20)
    for _, l in ipairs(self.titleLines) do
        draw.SimpleText(l, f.title, x, y, C.Text)
        y = y + self.titleStep
    end
    if #self.textLines > 0 then
        y = y + S(6)
        for _, l in ipairs(self.textLines) do
            draw.SimpleText(l, f.text, x, y, C.Text2)
            y = y + self.textStep
        end
    end
    y = self.aideY
    local col = self.erreur ~= nil and C.Bad or C.Text3
    for _, l in ipairs(self.aideLines) do
        draw.SimpleText(l, f.aide, x, y, col)
        y = y + self.aideStep
    end
end

vgui.Register("LBDH_V3_Saisie", SAISIE, "LimuleUIDialog")

-- Ouverture comme UI.OpenDialog (une seule fenêtre v3 à la fois, dans le menu v3 s'il est ouvert).
function M.Saisir(opts)
    opts = opts or {}
    local UI = Limule.UI
    M.FermerFenetre()
    local root = IsValid(UI.Menu) and not UI.Menu.closing and UI.Menu or nil
    local dlg = vgui.Create("LBDH_V3_Saisie", root)
    if root then
        dlg:SetSize(root:GetSize())
    else
        dlg:SetSize(ScrW(), ScrH())
        dlg:MakePopup()
    end
    dlg:SetZPos(32001)
    UI.Dialog = dlg
    UI.Sound("open")
    dlg:Setup(opts)
    return dlg
end

local function stringReqV3(title, text, defaultVal, confirmFunc, cancelFunc, opts)
    if not pret() then
        local orig = M.stringReqOrig
        return orig and orig(title, text, defaultVal, confirmFunc, cancelFunc)
    end
    local o = {}
    if istable(opts) then for k, v in pairs(opts) do o[k] = v end end
    o.titre = o.titre or tostring(title or "")
    o.texte = o.texte or (text and tostring(text) or nil)
    if o.valeur == nil then o.valeur = defaultVal end
    o.onConfirm = confirmFunc
    o.onCancel = cancelFunc
    if o.aide == nil then o.aide = "Entrée pour valider" end
    return M.Saisir(o)
end

-- === Pose des enveloppes ========================================================
-- Chaque fonction d'origine est gardée dans M ; on ne s'enveloppe jamais soi-même (rechargement à chaud de ce
-- fichier : l'ancienne enveloppe, M.*Fn, n'est pas prise pour l'origine).
local function envelopper(tbl, cle, nomOrig, nomFn, fn)
    if not tbl then return end
    local actuel = tbl[cle]
    if not isfunction(actuel) then return end
    if actuel ~= fn and actuel ~= M[nomFn] then M[nomOrig] = actuel end
    if not M[nomOrig] then return end
    M[nomFn] = fn
    tbl[cle] = fn
end

local function poser()
    if not LimuleLib then return end
    envelopper(LimuleLib, "AddNotification", "addNotifOrig", "addNotifFn", notifV3)
    envelopper(LimuleLib.UI, "CreateQuery", "queryOrig", "queryFn", queryV3)
    envelopper(LimuleLib.UI, "CreateConfirmationMenu", "confMenuOrig", "confMenuFn", confMenuV3)
    envelopper(LimuleLib.UI, "CreateStringRequest", "stringReqOrig", "stringReqFn", stringReqV3)
end

poser()
timer.Simple(0, poser)
hook.Add("InitPostEntity", "lbdh_limule3_pont", poser)
-- Rechargement à chaud de la v2 (cl_popups / cl_notifications réécrivent leurs fonctions) : on se repose.
hook.Add("OnReloaded", "lbdh_limule3_pont", function() timer.Simple(0, poser) end)
if Limule and Limule.OnGameReady then Limule.OnGameReady(poser) end

