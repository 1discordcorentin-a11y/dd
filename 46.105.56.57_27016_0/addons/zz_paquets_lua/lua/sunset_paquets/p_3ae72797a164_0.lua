-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_3ae72797a164.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_iphone/lua/","sunseteasy_iphone/cl_phone_lua_apps.lua",[=[
--[[
    SunsetEasyRP - iPhone
    Telephone Lua (clients 32 bits), suite : Store, Printers, Securite,
    Famille, Gouvernement, Police

    Memes donnees que la page HTML (LuaSP.store, .printers, .security,
    .family, .fammsg, .gov, .police, .policefile), memes actions (Bridge).
    Les ecrans qui se rafraichissent tout seuls dans la page le font ici
    par ctx.fcTick (cl_phone_lua.lua), seulement tant qu'ils sont ouverts.

    Non repris (en version 64 bits uniquement) : l'apercu plein ecran d'un
    fond du Store (il chargerait l'image web entiere en memoire).
]]--

local K = SunsetPhone.LuaKit
if not K or not K.AddCard then return end

local LP, S, SP, SCREENS, Bridge = K.LP, K.S, K.SP, K.SCREENS, K.Bridge
local COL, U, FNT, R, FontH, Circle = K.COL, K.U, K.FNT, K.R, K.FontH, K.Circle
local AddSpace, AddText, AddSection, AddList, AddListText, AddRow = K.AddSpace, K.AddText, K.AddSection, K.AddList, K.AddListText, K.AddRow
local AddButton, AddEmpty = K.AddButton, K.AddEmpty
local Header, Tabs, Scroll, MakeEntry, NoPaint, Trim = K.Header, K.Tabs, K.Scroll, K.MakeEntry, K.NoPaint, K.Trim
local Money, Ago, AddChips, AddFields, AddChatBar, AddBubble, AddCard, AddStats = K.Money, K.Ago, K.AddChips, K.AddFields, K.AddChatBar, K.AddBubble, K.AddCard, K.AddStats

local COL_ALARM = Color(214, 48, 38)
local COL_WARN = Color(232, 110, 30)
local COL_CALM = Color(38, 108, 222)
local COL_FAM = Color(124, 58, 237)
local COL_POL = Color(52, 76, 196)
local COL_GOLD = Color(255, 194, 75)

-- Duree longue, lisible : 2 j 4 h, 3 h 20 min, 45 s
local function LongDur(iSec)
    iSec = math.max(0, math.floor(tonumber(iSec) or 0))
    local d, h, m, s = math.floor(iSec / 86400), math.floor(iSec % 86400 / 3600), math.floor(iSec % 3600 / 60), iSec % 60
    if d > 0 then return d .. " j" .. (h > 0 and (" " .. h .. " h") or "") end
    if h > 0 then return h .. " h" .. (m > 0 and (" " .. m .. " min") or "") end
    if m > 0 then return m .. " min" .. (s > 0 and (" " .. s .. " s") or "") end
    return s .. " s"
end

local function Plural(n, sWord, sPlural) return n .. " " .. ((n > 1) and (sPlural or (sWord .. "s")) or sWord) end

-- =====================================================================
-- Store (Suncoins)

S.st = S.st or { list = nil, coins = 0, admin = false, ready = true, loaded = false, refetched = false,
    form = { id = 0, type = "wall", name = "", file = "", price = "100", secs = "" }, wanted = "06 " }
local ST = S.st

local function StoreLoad() Bridge.Store() end

local fcBaseStore = SP.store
function SP.store(d)
    if not istable(d) then return end
    if d.error then LP.Alert({ title = "Achat impossible", text = tostring(d.error), cancel = false }) end
    if d.bought then LP.Alert({ title = "C'est fait", text = tostring(d.bought), cancel = false }) end
    if istable(d.list) then ST.list = d.list end
    if isnumber(d.coins) then ST.coins = d.coins end
    ST.admin = d.admin == true
    ST.ready = d.ready ~= false
    if d.number and d.number ~= "" then S.me.number = tostring(d.number) end
    ST.loaded = true
    -- le catalogue sert aussi aux fonds d'ecran (cl_phone_lua.lua)
    if fcBaseStore then fcBaseStore(d) end
    -- reconstruction : l'ecran Boutique contient un champ (il ne se remplit pas seul)
    if S.app == "store" then LP.Render(true) end
end

local function StByType(sType)
    local tOut = {}
    for _, it in ipairs(ST.list or {}) do if it.type == sType then tOut[#tOut + 1] = it end end
    return tOut
end

local function StPrice(p)
    p = tonumber(p) or 0
    return p > 0 and (p .. " Suncoin" .. (p > 1 and "s" or "")) or "Gratuit"
end

-- Saisie d'un numero a choisir : prefixe fixe, chiffres groupes par deux
local function TypeNumPrefix(s)
    local sPrefix = tostring(SunsetPhone.Config.NumberPrefix or "06")
    local sDigits = tostring(s or ""):gsub("%D", "")
    local iLen = K.NumLen()
    if #sDigits > iLen and sDigits:sub(1, #sPrefix * 2) == sPrefix .. sPrefix then sDigits = sDigits:sub(#sPrefix + 1) end
    if sDigits:sub(1, #sPrefix) == sPrefix then sDigits = sDigits:sub(#sPrefix + 1)
    elseif sDigits:sub(1, 1) == "0" then sDigits = sDigits:sub(2) end
    return K.FmtNum(sPrefix .. sDigits:sub(1, iLen - #sPrefix))
end

local function Buy(it, sArg)
    LP.Alert({ title = "Acheter ?", text = tostring(it.name) .. " pour " .. StPrice(it.price) .. ".", ok = "Acheter", cb = function()
        Bridge.StoreBuy(tostring(it.id), sArg or "")
    end })
end

local function FillShop(v)
    AddSpace(v, U.p2)
    AddCard(v, { bg = Color(150, 104, 20), icon = "coin", top = "Vos Suncoins", title = tostring(ST.coins), sub = "Monnaie de la boutique du serveur, pas l'argent du jeu." })
    if not ST.ready then AddText(v, "La boutique Suncoins ne répond pas. Les achats sont indisponibles.", FNT.M8, COL.Red, TEXT_ALIGN_LEFT, 0, U.p6, U.p2) end

    local tNums = StByType("number")
    if #tNums > 0 then
        local it = tNums[1]
        AddSection(v, "Mon numéro")
        AddText(v, "Choisissez vous-même votre numéro : " .. K.NumLen() .. " chiffres, il ne doit pas être déjà pris. " .. StPrice(it.price) .. ".", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p5, U.p2)
        local tEntries = AddFields(v, { { label = "Numéro", placeholder = "06 12 34 56 78", max = K.NumLen() + 4, value = ST.wanted } })
        local vNum = tEntries[1]
        vNum.OnChange = function(self, sValue)
            if self.bFormatting then return end
            local sFmt = TypeNumPrefix(sValue)
            ST.wanted = sFmt
            if sFmt ~= sValue then
                self.bFormatting = true
                self.vEntry:SetText(sFmt)
                self.vEntry:SetCaretPos(#sFmt)
                self.bFormatting = false
            end
        end
        AddSpace(v, U.p5)
        AddButton(v, "Acheter ce numéro", "blue", function()
            local sNum = K.CleanNum(ST.wanted)
            if #sNum ~= K.NumLen() then
                LP.Alert({ title = "Numéro incomplet", text = "Il faut " .. K.NumLen() .. " chiffres.", cancel = false })
                return
            end
            LP.Alert({ title = "Acheter ce numéro ?", text = K.FmtNum(sNum) .. " pour " .. StPrice(it.price) .. ".", ok = "Acheter", cb = function()
                Bridge.StoreBuy(tostring(it.id), sNum)
            end })
        end)
    end

    local tCerts = StByType("cert")
    if #tCerts > 0 then
        AddSection(v, "Certification")
        local vList = AddList(v)
        for _, it in ipairs(tCerts) do
            AddRow(vList, { mat = K.AppIconById(it.file == "snap" and "snap" or "x"), title = it.name, sub = StPrice(it.price),
                right = it.owned and "Obtenu" or nil, rightCol = COL.Green,
                action = (not it.owned) and "Acheter" or nil, onAction = function() Buy(it) end })
        end
    end

    AddSection(v, "Fonds d'écran")
    local tWalls = StByType("wall")
    if #tWalls == 0 then AddText(v, "Aucun fond d'écran en vente.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, 0, U.p2) end
    if #tWalls > 0 then
        local vList = AddList(v)
        for _, it in ipairs(tWalls) do
            AddRow(vList, { icon = "image", iconBg = COL.Indigo, title = it.name, sub = StPrice(it.price),
                right = it.owned and "Obtenu" or nil, rightCol = COL.Green,
                action = (not it.owned) and "Acheter" or nil, onAction = function() Buy(it) end })
        end
    end

    AddSection(v, "Sonneries")
    local tRings = StByType("ring")
    if #tRings == 0 then AddText(v, "Aucune sonnerie en vente.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, 0, U.p2) end
    if #tRings > 0 then
        local vList = AddList(v)
        for _, it in ipairs(tRings) do
            local sFile = it.file
            AddRow(vList, { icon = "soundon", iconBg = COL.Blue, title = it.name, sub = StPrice(it.price) .. " · appuyer pour écouter",
                right = it.owned and "Obtenu" or nil, rightCol = COL.Green,
                action = (not it.owned) and "Acheter" or nil, onAction = function() Buy(it) end,
                onClick = function() Bridge.PlayRing(sFile or "") end })
        end
    end
    AddSpace(v, U.p10)
end

local function FillMine(v)
    local tSet = SunsetPhone.Settings
    local tCerts, tWalls, tRings = {}, {}, {}
    for _, it in ipairs(ST.list or {}) do
        if it.owned then
            if it.type == "cert" then tCerts[#tCerts + 1] = it
            elseif it.type == "wall" then tWalls[#tWalls + 1] = it
            elseif it.type == "ring" then tRings[#tRings + 1] = it end
        end
    end
    if #tCerts + #tWalls + #tRings == 0 then AddEmpty(v, "coin", "Aucun achat", "Ce que vous achetez apparaît ici.") return end
    if #tCerts > 0 then
        AddSection(v, "Certification")
        local vList = AddList(v)
        for _, it in ipairs(tCerts) do
            AddRow(vList, { mat = K.AppIconById(it.file == "snap" and "snap" or "x"), title = it.name, sub = "Visible sur votre profil", right = "Active", rightCol = COL.Green })
        end
    end
    if #tWalls > 0 then
        AddSection(v, "Fonds d'écran")
        local vList = AddList(v)
        for _, it in ipairs(tWalls) do
            local sId = "s" .. tostring(it.id)
            local bOn = tSet.wallpaper == sId
            AddRow(vList, { icon = "image", iconBg = COL.Indigo, title = it.name, right = bOn and "Actif" or nil, rightCol = COL.Green,
                action = (not bOn) and "Utiliser" or nil, onAction = function() K.SaveSettings({ wallpaper = sId }, true) end })
        end
    end
    if #tRings > 0 then
        AddSection(v, "Sonneries")
        local vList = AddList(v)
        local bDefault = (tSet.ringtone or "") == ""
        AddRow(vList, { icon = "soundon", iconBg = COL.Grey2, title = "Sonnerie d'origine", right = bDefault and "Active" or nil, rightCol = COL.Green,
            action = (not bDefault) and "Utiliser" or nil, onAction = function() K.SaveSettings({ ringtone = "", ringsecs = 0 }, true) end,
            onClick = function() Bridge.PlayRing("") end })
        for _, it in ipairs(tRings) do
            local sFile, iSecs = tostring(it.file or ""), tonumber(it.secs) or 0
            local bOn = tSet.ringtone == sFile
            AddRow(vList, { icon = "soundon", iconBg = COL.Blue, title = it.name, sub = "Appuyer pour écouter", right = bOn and "Active" or nil, rightCol = COL.Green,
                action = (not bOn) and "Utiliser" or nil, onAction = function() K.SaveSettings({ ringtone = sFile, ringsecs = iSecs }, true) end,
                onClick = function() Bridge.PlayRing(sFile) end })
        end
    end
    AddSpace(v, U.p10)
end

local ST_KIND = { number = "Numéro", wall = "Fond", ring = "Sonnerie", cert = "Certif" }

local function FillAdmin(v)
    local f = ST.form
    AddText(v, "Réservé aux superadmins. Un fond accepte un fichier de materials/sunseteasy_iphone/wallpapers/ ou un lien d'image (un lien Discord est recopié sur le salon du téléphone). Une sonnerie doit être un fichier déjà présent dans sound/, chemin compris.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p6, U.p2)
    AddSection(v, f.id > 0 and "Modifier l'article" or "Nouvel article")
    if f.id == 0 then
        AddChips(v, { { id = "wall", name = "Fond d'écran" }, { id = "ring", name = "Sonnerie" } }, f.type, function(sId)
            f.type = sId
            LP.Render(true)
        end)
    end
    local tFields = {
        { label = "Nom", placeholder = "Nom de l'article", max = 32, value = f.name, onChange = function(s) f.name = s end },
        { label = "Fichier", placeholder = f.type == "ring" and "sunseteasy_iphone/ring2.wav" or "fond.jpg ou lien", max = 512, value = f.file, onChange = function(s) f.file = s end },
        { label = "Prix", placeholder = "100", max = 7, value = f.price, digits = true, onChange = function(s) f.price = s end },
    }
    if f.type == "ring" then
        tFields[#tFields + 1] = { label = "Durée (s)", placeholder = "3", max = 3, value = f.secs, digits = true, onChange = function(s) f.secs = s end }
    end
    AddFields(v, tFields)
    AddSpace(v, U.p7)
    AddButton(v, f.id > 0 and "Enregistrer" or "Ajouter l'article", "blue", function()
        if Trim(f.name) == "" then LP.Alert({ title = "Nom manquant", text = "Donnez un nom à l'article.", cancel = false }) return end
        local sWhat = f.id > 0 and "edit" or "add"
        Bridge.StoreAdmin(sWhat, tostring(f.id), f.type, f.name, f.file, tostring(tonumber(f.price) or 0), tostring(tonumber(f.secs) or 0))
        if sWhat == "add" then ST.form = { id = 0, type = f.type, name = "", file = "", price = "100", secs = "" } end
    end)
    if f.id > 0 then
        AddSpace(v, U.p5)
        AddButton(v, "Annuler la modification", "grey", function()
            ST.form = { id = 0, type = "wall", name = "", file = "", price = "100", secs = "" }
            LP.Render(true)
        end)
        if f.type == "wall" or f.type == "ring" then
            local iId = f.id
            AddSpace(v, U.p5)
            AddButton(v, "Retirer cet article", "red", function()
                LP.Alert({ title = "Retirer cet article ?", text = "Il disparaît du catalogue et des achats des joueurs.", ok = "Retirer", danger = true, cb = function()
                    Bridge.StoreAdmin("del", tostring(iId), "", "", "", "0", "0")
                    ST.form = { id = 0, type = "wall", name = "", file = "", price = "100", secs = "" }
                end })
            end)
        end
    end
    AddSection(v, "Catalogue (" .. #(ST.list or {}) .. ")")
    local vList = AddList(v)
    for _, it in ipairs(ST.list or {}) do
        AddRow(vList, { title = it.name, sub = (ST_KIND[it.type] or tostring(it.type)) .. " · " .. tostring(it.price) .. " · " .. tostring(it.file or ""):gsub("%?.*$", ""),
            action = "Modifier", onAction = function()
                ST.form = { id = it.id, type = it.type, name = tostring(it.name or ""), file = tostring(it.file or ""), price = tostring(it.price or ""), secs = tostring(it.secs or "") }
                LP.Render(true)
            end })
    end
    AddSpace(v, U.p10)
end

SCREENS.store = function(ctx)
    local sTab = S.tab.store or "shop"
    if sTab == "admin" and not ST.admin then sTab = "shop" end
    local tTabs = { { id = "shop", name = "Boutique", icon = "coin" }, { id = "mine", name = "Mes achats", icon = "tag" } }
    if ST.admin then tTabs[#tTabs + 1] = { id = "admin", name = "Gérer", icon = "settings" } end

    -- le solde est relu a chaque ouverture (la boutique Suncoins charge parfois apres nous)
    if not ST.refetched then
        ST.refetched = true
        StoreLoad()
    end
    local sTitle = (sTab == "mine") and "Mes achats" or ((sTab == "admin") and "Gérer" or "Store")
    Header(ctx, sTitle, { icon = "refresh", onAction = StoreLoad })
    Tabs(ctx, tTabs, sTab)
    if sTab ~= "mine" then ctx.bNoRefill = true end
    Scroll(ctx, function(v)
        if not ST.loaded then AddEmpty(v, nil, "Chargement de la boutique...") return end
        if sTab == "mine" then FillMine(v) elseif sTab == "admin" then FillAdmin(v) else FillShop(v) end
    end)
end

-- Le solde peut changer entre deux ouvertures
local fcBaseClose = LP.OnClose
function LP.OnClose()
    ST.refetched = false
    fcBaseClose()
end

-- =====================================================================
-- Printers

S.pr = S.pr or { list = {}, total = "", loaded = false }

function SP.printers(d)
    if not istable(d) then return end
    S.pr.list = istable(d.list) and d.list or {}
    S.pr.total = tostring(d.totalStr or "")
    S.pr.loaded = true
    if S.app == "printers" then LP.Render() end
end

local PR_STATE = {
    printing = { "En marche", COL.Green }, full = { "Pleine", COL.Orange }, empty = { "Plus d'encre", COL.Orange },
    broken = { "Hors service", COL.Red }, exploding = { "Surchauffe", COL.Red },
}

local function PaintBar(x, y, w, h, f, cFill)
    draw.RoundedBox(math.floor(h / 2), x, y, w, h, COL.Card2)
    local fw = math.floor(w * math.Clamp(f, 0, 1))
    if fw > 0 then draw.RoundedBox(math.floor(h / 2), x, y, math.max(fw, h), h, cFill) end
end

local function PaintPrinter(self, w, h)
    draw.RoundedBox(U.listR, 0, 0, w, h, COL.Card)
    local x, y = U.p9, U.p8
    Circle(x + R(0.3), y + FontH("S1") / 2, R(0.3), self.cState)
    draw.SimpleText(self.sName, FNT.S1, x + R(0.9), y, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(self.sMoney, FNT.B15, w - U.p9, y - U.p1, COL.Green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    y = y + FontH("B15") + U.p2
    local bw, bh = w - U.p9 * 2, R(0.4)
    if self.fFill then
        PaintBar(x, y, bw, bh, self.fFill, COL.Green)
        y = y + bh + U.p2
        draw.SimpleText(self.sFill, FNT.M7, x, y, COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(self.sMax, FNT.M7, x + bw, y, COL.Grey, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        y = y + FontH("M7") + U.p4
    end
    draw.SimpleText(self.sState, FNT.M8, x, y, self.cState, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    y = y + FontH("M8") + U.p2
    PaintBar(x, y, bw, bh, self.fWear, self.fWear <= 0.25 and COL.Red or COL.Blue)
    y = y + bh + U.p2
    draw.SimpleText(self.sWear, FNT.M7, x, y, COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    if self.sInk then draw.SimpleText(self.sInk, FNT.M7, x + bw, y, COL.Grey, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP) end
end

local function AddPrinter(v, p)
    local tState = PR_STATE[p.state] or PR_STATE.printing
    local pnl = v:Add("DPanel")
    pnl:Dock(TOP)
    pnl:DockMargin(0, 0, 0, U.p6)
    pnl:SetMouseInputEnabled(false)
    local iMax = tonumber(p.max) or 0
    pnl.cState = tState[2]
    pnl.sName = SunsetUI.Ellipsis(tostring(p.name or ""), FNT.S1, math.floor(U.contentW * 0.5))
    pnl.sMoney = tostring(p.moneyStr or Money(p.money))
    if iMax > 0 then
        pnl.fFill = (tonumber(p.money) or 0) / iMax
        pnl.sFill = math.Round(math.min(1, pnl.fFill) * 100) .. " % plein"
        pnl.sMax = tostring(p.maxStr or Money(iMax))
    end
    local iWear = math.Clamp(tonumber(p.dura) or 0, 0, 100)
    pnl.fWear = iWear / 100
    pnl.sWear = "État " .. iWear .. " %"
    pnl.sState = tState[1] .. " · " .. tostring(tonumber(p.dist) or 0) .. " m"
    if (tonumber(p.maxInk) or 0) > 0 then pnl.sInk = "Encre " .. tostring(p.ink) .. "/" .. tostring(p.maxInk) end
    local iH = U.p8 * 2 + FontH("B15") + U.p2 + FontH("M8") + U.p2 + R(0.4) + U.p2 + FontH("M7")
    if pnl.fFill then iH = iH + R(0.4) + U.p2 + FontH("M7") + U.p4 end
    pnl:SetTall(iH)
    pnl.Paint = PaintPrinter
end

SCREENS.printers = function(ctx)
    Header(ctx, "Printers", { icon = "refresh", onAction = function() Bridge.Printers() end })
    -- mise a jour automatique tant que l'ecran est affiche
    ctx.fTickEvery = tonumber(SunsetPhone.Config.PrinterRefresh) or 4
    ctx.fcTick = function() Bridge.Printers() end
    Scroll(ctx, function(v)
        if not S.pr.loaded then AddEmpty(v, nil, "Recherche de vos imprimantes...") return end
        if #S.pr.list == 0 then AddEmpty(v, "box", "Pas de printer", "Vous n'en possédez aucun pour le moment.") return end
        AddSpace(v, U.p2)
        AddCard(v, { bg = Color(28, 120, 70), icon = "dollar", top = "Total accumulé", title = S.pr.total })
        for _, p in ipairs(S.pr.list) do AddPrinter(v, p) end
        AddText(v, "Mise à jour automatique. Les montants sont ceux stockés dans chaque imprimante.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p4, U.p10, U.p2)
    end)
end

-- =====================================================================
-- Securite du domicile

S.sc = S.sc or { list = {}, log = {}, alarm = 0, loaded = false }

function SP.security(d)
    if not istable(d) then return end
    S.sc.list = istable(d.list) and d.list or {}
    S.sc.log = istable(d.log) and d.log or {}
    S.sc.alarm = tonumber(d.alarm) or 0
    S.sc.loaded = true
    if S.app == "security" then LP.Render() end
end

local SC_LOG = { start = "Cracker posé", done = "Porte forcée", fail = "Tentative échouée", abort = "Cracker retiré" }

SCREENS.security = function(ctx)
    Header(ctx, "Sécurité", { icon = "refresh", onAction = function() Bridge.Security() end })
    ctx.fTickEvery = 5
    ctx.fcTick = function() Bridge.Security() end
    Scroll(ctx, function(v)
        local SC = S.sc
        if not SC.loaded then AddEmpty(v, nil, "Contrôle de vos accès...") return end
        if #SC.list == 0 then AddEmpty(v, "shield", "Aucun keypad", "Posez un keypad chez vous pour surveiller vos portes.") return end
        AddSpace(v, U.p2)
        local iForced = 0
        for _, k in ipairs(SC.list) do if k.hacked then iForced = iForced + 1 end end
        if SC.alarm > 0 then
            AddCard(v, { bg = COL_ALARM, icon = "alert", title = "Effraction en cours", sub = Plural(SC.alarm, "keypad") .. " sous attaque · rentrez vite" })
        elseif iForced > 0 then
            AddCard(v, { bg = COL_WARN, icon = "unlock", title = "Porte laissée ouverte", sub = Plural(iForced, "keypad") .. " cracké" .. (iForced > 1 and "s" or "") .. " · à réinitialiser" })
        else
            AddCard(v, { bg = COL_CALM, icon = "shieldok", title = "Domicile sécurisé", sub = Plural(#SC.list, "keypad") .. " surveillé" .. (#SC.list > 1 and "s" or "") })
        end
        AddSection(v, "Mes accès")
        local vList = AddList(v)
        for _, k in ipairs(SC.list) do
            local sTag, cTag, cIco = "Fermé", COL.Grey, COL.Blue
            if k.cracking then sTag, cTag, cIco = "Attaque", COL.Red, COL.Red
            elseif k.hacked then sTag, cTag, cIco = "Ouvert", COL.Orange, COL.Orange
            elseif k.safe then sTag, cTag = "Blindé", COL.Green end
            local iShield = tonumber(k.shield) or 0
            AddRow(vList, { icon = "lock", iconBg = cIco, title = k.name, sub = tostring(k.auth or "") .. " · " .. tostring(k.dist or 0) .. " m" .. (iShield > 0 and (" · blindage " .. iShield) or ""),
                right = sTag, rightCol = cTag })
        end
        AddSection(v, "Dernières tentatives")
        vList = AddList(v)
        if #SC.log == 0 then AddListText(vList, "Aucune tentative enregistrée.") end
        for _, l in ipairs(SC.log) do
            AddRow(vList, { title = l.who, sub = (SC_LOG[l.state] or SC_LOG.fail) .. ((l.name and l.name ~= "") and (" · " .. tostring(l.name)) or ""), right = "il y a " .. Ago(l.time) })
        end
        AddText(v, "Vous êtes prévenu dès qu'un cracker est posé sur une de vos portes, même téléphone rangé.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, U.p10, U.p2)
    end)
end

-- =====================================================================
-- Famille

S.fa = S.fa or { data = nil, loaded = false, chat = {}, unread = 0, mySteam = nil, draft = "" }
local FA = S.fa

function SP.family(d)
    if not istable(d) then return end
    local bFirst = not FA.loaded
    FA.data = d.none and nil or d
    FA.chat = istable(d.chat) and d.chat or {}
    FA.mySteam = d.mySteam or FA.mySteam
    FA.loaded = true
    if S.app == "family" then LP.Render(bFirst) end
end

function SP.fammsg(d)
    if not istable(d) then return end
    FA.chat[#FA.chat + 1] = d
    while #FA.chat > 60 do table.remove(FA.chat, 1) end
    if S.app == "family" and (S.tab.family or "members") == "chat" then
        LP.Render()
    else
        FA.unread = (FA.unread or 0) + 1
    end
end

local FAM_TABS = {
    { id = "members", name = "Famille", icon = "users" },
    { id = "chat", name = "Chat", icon = "msg", badge = function() return (FA.unread or 0) > 0 and tostring(FA.unread) or nil end },
    { id = "terr", name = "Territoires", icon = "flag" },
}

SCREENS.family = function(ctx)
    if not FA.loaded then
        Header(ctx, "Famille")
        Bridge.Family()
        Scroll(ctx, function(v) AddEmpty(v, nil, "Chargement...") end)
        return
    end
    local f = FA.data
    if not f then
        Header(ctx, "Famille", { icon = "refresh", onAction = function() Bridge.Family() end })
        Scroll(ctx, function(v) AddEmpty(v, "users", "Aucune famille", "Rejoignez ou créez une famille en jeu pour la suivre ici.") end)
        return
    end
    local sTab = S.tab.family or "members"
    local fcRefresh = function() Bridge.Family() end

    if sTab == "chat" then
        FA.unread = 0
        Header(ctx, tostring(f.name or "Famille"), { icon = "refresh", onAction = fcRefresh })
        Tabs(ctx, FAM_TABS, sTab)
        local vEntry
        if f.canChat then
            vEntry = AddChatBar(ctx, { placeholder = "Message à la famille", max = 300, draft = FA.draft, above = true,
                onChange = function(s) FA.draft = s end,
                onSend = function(sText) Bridge.FamChat(sText) end })
        end
        ctx.bStickBottom = true
        Scroll(ctx, function(v)
            AddSpace(v, U.p6)
            if #FA.chat == 0 then AddEmpty(v, nil, "Aucun message.", "Lancez la discussion avec votre famille.", R(2)) end
            for _, m in ipairs(FA.chat) do
                local bMine = m.id ~= nil and FA.mySteam ~= nil and m.id == FA.mySteam
                AddBubble(v, { text = m.text, mine = bMine, time = m.time, who = (not bMine) and tostring(m.who or "?") or nil, bg = bMine and COL_FAM or nil })
            end
            if not f.canChat then AddText(v, "Votre rang ne vous autorise pas à écrire dans le chat.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p6, U.p6, U.p6) end
            AddSpace(v, U.p8)
        end)
        ctx.vScroll.iWait = 2
        ctx.vScroll.bToBottom = true
        if vEntry then K.FocusLater(vEntry) end
        return
    end

    if sTab == "terr" then
        Header(ctx, "Territoires", { icon = "refresh", onAction = fcRefresh })
        Tabs(ctx, FAM_TABS, sTab)
        Scroll(ctx, function(v)
            local t = istable(f.territories) and f.territories or {}
            if #t == 0 then AddEmpty(v, "flag", "Aucun territoire", "Capturez une zone en groupe pour la voir ici.") return end
            AddText(v, "Vous êtes prévenu dès qu'une autre famille entre sur un de vos territoires.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
            local vList = AddList(v)
            for _, z in ipairs(t) do
                AddRow(vList, { icon = "flag", iconBg = COL_FAM, title = z.name, sub = (tonumber(z.since) or 0) > 0 and ("Tenu depuis " .. Ago(z.since)) or "Sous contrôle" })
            end
            AddSpace(v, U.p10)
        end)
        return
    end

    Header(ctx, "Famille", { icon = "refresh", onAction = fcRefresh })
    Tabs(ctx, FAM_TABS, sTab)
    Scroll(ctx, function(v)
        local iExp, iMax = tonumber(f.exp) or 0, tonumber(f.expMax) or 0
        local tMembers = istable(f.members) and f.members or {}
        local iOnline = 0
        for _, m in ipairs(tMembers) do if m.online then iOnline = iOnline + 1 end end
        AddSpace(v, U.p2)
        AddCard(v, { bg = COL_FAM, top = "Niveau " .. tostring(f.level or 0), title = tostring(f.name or ""), bar = iMax > 0 and (iExp / iMax) or 1,
            left = iExp .. " XP", right = iMax > 0 and (iMax .. " XP") or "niveau max" })
        AddStats(v, "Coffre", Money(f.money), "Membres", #tMembers .. " / " .. tostring(f.max or "?"))
        AddSection(v, "Membres · " .. iOnline .. " en ligne")
        local vList = AddList(v)
        for _, m in ipairs(tMembers) do
            local sSub
            if m.online then
                if f.web then sSub = (m.job and m.job ~= "") and tostring(m.job) or "En jeu"
                else sSub = tostring(m.job or "") .. ((tonumber(m.dist) or 0) > 0 and (" · " .. m.dist .. " m") or " · ici") end
            else
                sSub = "Hors ligne"
            end
            if m.me then sSub = "Vous · " .. sSub end
            AddRow(vList, { dot = m.online and COL.Green or COL.Grey2, avatar = m.name, avatarCol = m.online and COL_FAM or nil, title = m.name, sub = sSub,
                right = m.role, rightCol = m.owner and COL_GOLD or COL.Grey })
        end
        AddText(v, "La gestion de la famille reste dans le menu en jeu. Seul le chat est utilisable ici.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, U.p10, U.p2)
    end)
end

-- =====================================================================
-- Gouvernement (mairie, lois, taxes, election)

S.gv = S.gv or { data = nil, loaded = false }

function SP.gov(d)
    if not istable(d) then return end
    if d.error then LP.Alert({ title = "Élection", text = tostring(d.error), cancel = false }) return end
    S.gv.data = d
    S.gv.loaded = true
    if S.app == "gov" then LP.Render() end
end

local GOV_TABS = { { id = "city", name = "Mairie", icon = "landmark" }, { id = "laws", name = "Lois", icon = "book" }, { id = "tax", name = "Taxes", icon = "coin" } }

local function FillMairie(v, g)
    AddSpace(v, U.p2)
    if g.curfew then
        AddCard(v, { bg = COL_ALARM, icon = "alert", title = "Couvre-feu en vigueur", sub = "La ville est fermée. Restez chez vous." })
    else
        AddCard(v, { bg = COL_CALM, icon = "shieldok", title = "Ville ouverte", sub = "Aucun couvre-feu en ce moment." })
    end
    local vList = AddList(v)
    if istable(g.mayor) then
        AddRow(vList, { avatar = g.mayor.name, avatarCol = COL_GOLD, title = g.mayor.name, sub = "Maire · " .. tostring(g.mayor.job or "") .. " · " .. tostring(g.mayor.dist or 0) .. " m" })
    else
        AddRow(vList, { avatar = "?", title = "Pas de maire", sub = "Le siège est vacant." })
    end
    AddSpace(v, U.p8)
    if g.news and g.news ~= "" then
        AddSection(v, "Annonce de la mairie")
        local vNews = AddList(v)
        AddListText(vNews, tostring(g.news))
        AddSpace(v, U.p8)
    end
    local iWarrant = tonumber(g.warrant) or 0
    if iWarrant ~= 0 then
        AddCard(v, { bg = COL_WARN, icon = "shield", title = "Mandat de perquisition",
            sub = iWarrant > 0 and ("La police peut fouiller chez vous encore " .. math.ceil(iWarrant / 60) .. " min.") or "La police peut fouiller chez vous." })
    end
    if (tonumber(g.maxFunds) or 0) > 0 or (tonumber(g.funds) or 0) > 0 then
        AddStats(v, "Caisse de la ville", Money(g.funds), "Plafond", (tonumber(g.maxFunds) or 0) > 0 and Money(g.maxFunds) or "-")
    end

    local e = g.election
    if istable(e) then
        AddSection(v, "Élection")
        local tCands = istable(e.candidates) and e.candidates or {}
        local vEl = AddList(v)
        for i, c in ipairs(tCands) do
            local iIdx = c.idx
            AddRow(vEl, { glyph = "user", title = i .. ". " .. tostring(c.name) .. (c.me and " (vous)" or ""),
                right = e.running and (tostring(c.votes or 0) .. " voix") or "inscrit",
                action = (e.running and e.canVote and not c.me) and "Voter" or nil,
                onAction = function()
                    LP.Alert({ title = "Voter", text = "Un seul vote par élection, sans retour possible. Confirmer ?", ok = "Voter", cb = function() Bridge.GovVote(tostring(iIdx)) end })
                end })
        end
        local iMin = tonumber(e.min) or 0
        local iMiss = math.max(0, iMin - #tCands)
        local sLine
        if e.running then
            if #tCands == 0 then sLine = "Scrutin ouvert, aucun candidat."
            elseif e.voted then sLine = "Votre voix est enregistrée."
            elseif not e.canVote then sLine = "Les candidats ne votent pas." end
        elseif e.soon then sLine = "Le scrutin s'ouvre dans un instant."
        elseif e.canRun then sLine = nil
        elseif e.entered then sLine = "Vous êtes inscrit. " .. Plural(iMiss, "candidat") .. " de plus pour ouvrir le vote."
        elseif e.mayorBlocks then sLine = "Un maire est en place : pas d'élection."
        elseif (tonumber(e.wait) or 0) > 0 then sLine = "Prochaine élection dans " .. math.ceil(e.wait / 60) .. " min."
        elseif e.full then sLine = "Liste des candidats complète."
        else sLine = "Aucune élection en cours." end
        if sLine then AddListText(vEl, sLine) end
        if not e.running and not e.soon and e.canRun then
            AddSpace(v, U.p6)
            local iCost = tonumber(e.cost) or 0
            AddButton(v, istable(g.mayor) and "Me présenter contre le maire" or "Me présenter comme maire", "blue", function()
                LP.Alert({ title = "Se présenter", text = (iCost > 0 and ("L'inscription coûte " .. Money(iCost) .. ". ") or "") .. "Vous serez candidat à la mairie, visible de tous. Confirmer ?",
                    ok = "Me présenter", cb = function() Bridge.GovRun() end })
            end)
            AddText(v, (iCost > 0 and ("Frais d'inscription : " .. Money(iCost) .. ". ") or "") .. "Le vote s'ouvre dès que " .. iMin .. " candidats sont inscrits" .. (#tCands > 0 and (", il en manque " .. iMiss) or "") .. ".",
                FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p5, 0, U.p2)
        end
    end
    AddText(v, "Mise à jour automatique. Vous êtes prévenu dès qu'un couvre-feu commence ou se termine.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, U.p10, U.p2)
end

SCREENS.gov = function(ctx)
    local sTab = S.tab.gov or "city"
    local fcLoad = function() Bridge.Gov() end
    ctx.fTickEvery = 6
    ctx.fcTick = fcLoad
    local sTitle = (sTab == "laws") and "Lois" or ((sTab == "tax") and "Taxes" or "Mairie")
    Header(ctx, sTitle, { icon = "refresh", onAction = fcLoad })
    Tabs(ctx, GOV_TABS, sTab)
    if not S.gv.loaded then fcLoad() end
    Scroll(ctx, function(v)
        local g = S.gv.data
        if not S.gv.loaded or not g then AddEmpty(v, nil, "Contact avec la mairie...") return end
        if sTab == "laws" then
            local tLaws = istable(g.laws) and g.laws or {}
            if #tLaws == 0 then AddEmpty(v, "book", "Aucune loi affichée", "Le maire n'en a encore publié aucune.") return end
            AddText(v, Plural(#tLaws, "loi") .. " en vigueur. Les ignorer est un motif d'arrestation.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
            local vList = AddList(v)
            for i, sLaw in ipairs(tLaws) do AddListText(vList, i .. ". " .. tostring(sLaw)) end
            AddSpace(v, U.p10)
        elseif sTab == "tax" then
            local tTax = istable(g.taxes) and g.taxes or {}
            if #tTax == 0 then AddEmpty(v, "coin", "Aucune taxe", "La mairie ne prélève rien pour le moment.") return end
            AddText(v, "Part du salaire prélevée par la mairie. Votre métier est en bleu.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
            local vList = AddList(v)
            for _, t in ipairs(tTax) do
                AddRow(vList, { title = t.job, titleCol = t.mine and COL.Blue or nil, right = tostring(t.tax or 0) .. " %", rightCol = t.mine and COL.Blue or COL.White })
            end
            AddSpace(v, U.p10)
        else
            FillMairie(v, g)
        end
    end)
end

-- =====================================================================
-- Police (reservee a la police : le serveur refuse de toute facon)

S.pl = S.pl or { data = nil, file = nil, loaded = false, q = "" }
local PL = S.pl

function SP.police(d)
    if not istable(d) then return end
    local bFirst = not PL.loaded
    PL.data = d
    PL.loaded = true
    if S.app == "police" then LP.Render(bFirst) end
end

function SP.policefile(d)
    if not istable(d) then return end
    if d.error then LP.Alert({ title = "Fiche introuvable", text = tostring(d.error), cancel = false }) return end
    PL.file = d
    if S.app == "police" then LP.Render() end
end

local POL_TABS = { { id = "grade", name = "Grade", icon = "award" }, { id = "file", name = "Fichier", icon = "search" }, { id = "service", name = "Service", icon = "megaphone" } }

local function FillGrade(v, g)
    if not istable(g) then AddEmpty(v, "award", "Aucun grade", "Votre métier n'a pas d'échelle de grades.") return end
    AddSpace(v, U.p2)
    local fPct = 1
    local iFrom, iTo = tonumber(g.segFrom) or 0, tonumber(g.segTo) or 0
    if not g.top and iTo > iFrom then fPct = math.Clamp(((tonumber(g.played) or 0) - iFrom) / (iTo - iFrom), 0, 1) end
    local sLeft = g.top and "Grade le plus élevé" or (g.blocked and "Promotion sur décision" or ("Encore " .. LongDur(g.left)))
    AddCard(v, { bg = COL_POL, top = "Grade " .. tostring(g.rank) .. " sur " .. tostring(g.max), title = tostring(g.name or ""),
        sub = (g.prefix and g.prefix ~= "") and ("Préfixe " .. tostring(g.prefix)) or nil, bar = fPct, left = sLeft, right = LongDur(g.played) .. " de service" })
    AddStats(v, "Prime de grade", Money(g.bonus), "Droits", (g.canWant and "Recherche" or "-") .. (g.canWarr and " · Mandat" or ""))
    AddSection(v, "Échelle des grades")
    local vList = AddList(v)
    for _, r in ipairs(istable(g.ladder) and g.ladder or {}) do
        AddRow(vList, { title = tostring(r.n) .. ". " .. tostring(r.name), titleCol = r.current and COL.Blue or (r.reached and COL.Grey or nil),
            sub = (tonumber(r.req) or 0) > 0 and (LongDur(r.req) .. " de service") or "Grade de départ",
            right = r.current and "Actuel" or (r.reached and "Atteint" or nil), rightCol = r.current and COL.Blue or COL.Green })
    end
    AddSpace(v, U.p10)
end

local function FillService(v, d)
    local tWanted, tJailed, tBail, tOff = d.wanted or {}, d.jailed or {}, d.bail or {}, d.officers or {}
    if #tWanted > 0 then
        AddSection(v, "Recherchés · " .. #tWanted)
        local vList = AddList(v)
        for _, w in ipairs(tWanted) do AddRow(vList, { icon = "shield", iconBg = COL.Red, title = w.name, sub = w.reason }) end
    end
    if #tJailed > 0 then
        AddSection(v, "En cellule · " .. #tJailed)
        local vList = AddList(v)
        for _, j in ipairs(tJailed) do AddRow(vList, { icon = "lock", iconBg = COL.Grey2, title = j.name, sub = "Sortie dans " .. LongDur(j.left) }) end
    end
    if #tBail > 0 then
        AddSection(v, "Cautions en attente")
        local vList = AddList(v)
        for _, b in ipairs(tBail) do AddRow(vList, { icon = "coin", iconBg = COL.Orange, title = b.name, sub = (b.motif and b.motif ~= "") and tostring(b.motif) or "Sans motif", right = Money(b.price) }) end
    end
    AddSection(v, "En service · " .. #tOff)
    local vList = AddList(v)
    for _, o in ipairs(tOff) do
        AddRow(vList, { avatar = o.name, avatarCol = o.me and COL_POL or nil, title = tostring(o.name) .. (o.me and " (vous)" or ""),
            sub = tostring((o.rank and o.rank ~= "") and o.rank or (o.job or "")) .. " · " .. tostring(o.dist or 0) .. " m" })
    end
    if d.plate and d.plate ~= "" then AddText(v, "Votre plaque : " .. tostring(d.plate), FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, 0, U.p2) end
    AddSpace(v, U.p10)
end

local function FillPeople(v, d)
    local sQ = string.lower(PL.q or "")
    local tPeople = {}
    for _, p in ipairs(d.people or {}) do
        if sQ == "" or string.find(string.lower(tostring(p.name or "")), sQ, 1, true) then tPeople[#tPeople + 1] = p end
    end
    if #tPeople == 0 then AddEmpty(v, nil, "Personne ne correspond.", nil, R(2)) return end
    AddText(v, Plural(#tPeople, "personne") .. " en ville. Touchez un nom pour ouvrir sa fiche.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p8, U.p2)
    local vList = AddList(v)
    for _, p in ipairs(tPeople) do
        local sId = tostring(p.id)
        AddRow(vList, { avatar = p.name, title = p.name, sub = p.job, chev = true, onClick = function()
            PL.file = nil
            S.sub = { name = "plfile", param = sId }
            Bridge.PoliceFile(sId)
            LP.Render()
        end })
    end
    AddSpace(v, U.p10)
end

local function FillFile(v)
    local f = PL.file
    if not f then AddEmpty(v, nil, "Chargement de la fiche...") return end
    AddSpace(v, U.p2)
    local tTags = {}
    if f.wanted and f.wanted ~= "" then tTags[#tTags + 1] = "Recherché" end
    if (tonumber(f.jail) or 0) > 0 then tTags[#tTags + 1] = "En cellule " .. LongDur(f.jail) end
    if f.cuffed then tTags[#tTags + 1] = "Menotté" end
    if (tonumber(f.fine) or 0) > 0 then tTags[#tTags + 1] = "Amende " .. Money(f.fine) end
    local bAlert = #tTags > 0
    if not bAlert then tTags[1] = "Rien à signaler" end
    AddCard(v, { bg = bAlert and COL_ALARM or COL_POL, icon = "user", title = tostring(f.name or ""),
        sub = tostring((f.rank and f.rank ~= "") and f.rank or (f.job or "")) .. ((f.plate and f.plate ~= "") and (" · plaque " .. tostring(f.plate)) or "") })
    AddText(v, table.concat(tTags, " · "), FNT.S1, bAlert and COL.Red or COL.Blue, TEXT_ALIGN_LEFT, 0, U.p6, U.p2)
    if f.wanted and f.wanted ~= "" then
        AddSection(v, "Motif de recherche")
        local vW = AddList(v)
        AddListText(vW, tostring(f.wanted))
    end
    local tRec, tRep = istable(f.record) and f.record or {}, istable(f.reports) and f.reports or {}
    AddSection(v, "Casier judiciaire · " .. #tRec)
    local vList = AddList(v)
    if #tRec == 0 then AddListText(vList, "Casier vierge.") end
    for _, r in ipairs(tRec) do AddRow(vList, { title = r.motif, sub = r.date }) end
    AddSection(v, "Rapports · " .. #tRep)
    vList = AddList(v)
    if #tRep == 0 then AddListText(vList, "Aucun rapport.") end
    for _, r in ipairs(tRep) do AddListText(vList, tostring(r.text) .. "\n" .. tostring(r.police) .. " · " .. tostring(r.date)) end
    AddText(v, "Consultation enregistrée dans les journaux du serveur.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, U.p10, U.p2)
end

SCREENS.police = function(ctx)
    local fcLoad = function() Bridge.Police() end
    if S.sub and S.sub.name == "plfile" then
        Header(ctx, "Fiche", { back = "Fichier" })
        Scroll(ctx, FillFile)
        return
    end
    local sTab = S.tab.police or "grade"
    if not PL.loaded then
        Header(ctx, "Police")
        fcLoad()
        Scroll(ctx, function(v) AddEmpty(v, nil, "Connexion au commissariat...") end)
        return
    end
    local d = PL.data or {}
    if d.denied then
        Header(ctx, "Police")
        Scroll(ctx, function(v) AddEmpty(v, "lock", "Accès refusé", "Réservé à la police.") end)
        return
    end
    -- pas de rafraichissement pendant la lecture d'une fiche
    ctx.fTickEvery = 8
    ctx.fcTick = fcLoad
    local sTitle = (sTab == "file") and "Fichier" or ((sTab == "service") and "Service" or "Mon grade")
    Header(ctx, sTitle, { icon = "refresh", onAction = fcLoad })
    if sTab == "file" then
        local vBar = ctx.vApp:Add("DPanel")
        vBar:Dock(TOP)
        vBar:SetTall(R(3.4))
        vBar:DockPadding(U.p10, U.p2, U.p10, U.p8)
        vBar.Paint = NoPaint
        local vQ = MakeEntry(vBar, { placeholder = "Rechercher une personne", max = 32, value = PL.q, icon = "search", bg = COL.Card })
        vQ:Dock(FILL)
        vQ.OnChange = function(_, sValue)
            PL.q = sValue
            LP.Refill()
        end
    end
    Tabs(ctx, POL_TABS, sTab)
    Scroll(ctx, function(v)
        local dd = PL.data or {}
        if sTab == "file" then FillPeople(v, dd)
        elseif sTab == "service" then FillService(v, dd)
        else FillGrade(v, dd.grade) end
    end)
end
]=])
A("addons/sunseteasy_iphone/lua/","sunseteasy_iphone/cl_phone_lua_games.lua",[=[
--[[
    SunsetEasyRP - iPhone
    Telephone Lua (clients 32 bits), suite : l'app Jeux

    Cinq jeux courts, tout en local (meme regles que la page HTML) : 2048,
    Demineur, Snake, Morpion contre le telephone (minimax), Memory. Rien ne
    part au serveur ; les records sont ranges dans les reglages du telephone
    (settings.scores, meme chemin SaveSettings que la page).

    Les plateaux se dessinent directement depuis l'etat (S.gm) : un coup ne
    reconstruit aucun panneau. Commandes : boutons flechees a l'ecran et
    glisser sur la grille du 2048 (le clavier reste au jeu, comme ailleurs
    dans le telephone Lua). Clic droit = drapeau au Demineur.
]]--

local K = SunsetPhone.LuaKit
if not K or not K.AddCard then return end

local LP, S, SCREENS = K.LP, K.S, K.SCREENS
local COL, U, FNT, R, FontH, Circle = K.COL, K.U, K.FNT, K.R, K.FontH, K.Circle
local AddSpace, AddText, AddList, AddRow, AddButton = K.AddSpace, K.AddText, K.AddList, K.AddRow, K.AddButton
local Header, Scroll, NoPaint = K.Header, K.Scroll, K.NoPaint

-- Textes des nombres, crees une seule fois (rien d'alloue dans les Paint)
local tNum = setmetatable({}, { __index = function(t, k)
    local s = tostring(k)
    t[k] = s
    return s
end })

local GAMES = {
    { id = "2048",    name = "2048",     sub = "Fusionnez les tuiles", color = Color(232, 163, 61),  icon = "grid",      best = "score" },
    { id = "mines",   name = "Démineur", sub = "8 par 8, 10 mines",    color = Color(77, 141, 246),  icon = "crosshair", best = "time" },
    { id = "snake",   name = "Snake",    sub = "Mangez, grandissez",   color = Color(29, 156, 74),   icon = "activity",  best = "score" },
    { id = "morpion", name = "Morpion",  sub = "Contre le téléphone",  color = Color(176, 108, 245), icon = "x",         best = "wins" },
    { id = "memory",  name = "Memory",   sub = "Retrouvez les paires", color = Color(255, 107, 107), icon = "star",      best = "moves" },
}
local GM_LABEL = {
    ["2048"] = { "Score", "Record" }, mines = { "Mines", "Record" }, snake = { "Score", "Record" },
    morpion = { "Victoires", "Vous" }, memory = { "Coups", "Record" },
}

local COL_TILE = {
    [0] = Color(58, 58, 62), [2] = Color(238, 228, 218), [4] = Color(237, 224, 200), [8] = Color(242, 177, 121),
    [16] = Color(245, 149, 99), [32] = Color(246, 124, 95), [64] = Color(246, 94, 59), [128] = Color(237, 207, 114),
    [256] = Color(237, 204, 97), [512] = Color(237, 200, 80), [1024] = Color(237, 197, 63), [2048] = Color(237, 194, 46),
}
local COL_TILE_BIG = Color(60, 58, 50)
local COL_TILE_DARK = Color(119, 110, 101)
local COL_WIN = Color(48, 209, 88, 70)
local COL_MEM_DONE = Color(30, 90, 50)
local COL_SNAKE_HEAD = Color(120, 230, 140)
local COL_MINE_N = {
    Color(80, 150, 255), Color(60, 200, 110), Color(255, 90, 80), Color(170, 110, 255),
    Color(255, 160, 50), Color(60, 210, 210), Color(230, 230, 230), Color(150, 150, 150),
}
local MEM_ICONS = { "heart", "award", "box", "tag", "flag", "shield", "users", "lock" }

-- ---------------------------------------------------------------------
-- Records

local function Scores()
    local t = SunsetPhone.Settings.scores
    return istable(t) and t or {}
end

local function Best(sId) return tonumber(Scores()[sId]) or 0 end

local function Record(sId, iValue, bLowerIsBetter)
    local tScores = table.Copy(Scores())
    local iCur = tonumber(tScores[sId]) or 0
    if iCur == 0 or (bLowerIsBetter and iValue < iCur) or (not bLowerIsBetter and iValue > iCur) then
        tScores[sId] = iValue
        K.SaveSettings({ scores = tScores })
    end
end

local function BestLabel(g)
    local v = Best(g.id)
    if v == 0 then return nil end
    if g.best == "time" then return "Record " .. v .. " s" end
    if g.best == "moves" then return "Record " .. v .. " coups" end
    if g.best == "wins" then return v .. " victoire" .. (v > 1 and "s" or "") end
    return "Record " .. v
end

-- Textes de la barre du jeu (recalcules apres chaque coup, jamais dans un Paint)
local function Say(sMsg, sKind)
    local gm = S.gm
    gm.sMsg = sMsg or ""
    gm.cMsg = (sKind == "win") and COL.Green or ((sKind == "lose") and COL.Red or COL.Grey)
end

local function Stats(v1, v2)
    S.gm.sS1 = tostring(v1)
    S.gm.sS2 = tostring(v2)
end

-- ---------------------------------------------------------------------
-- 2048

local G2 = {}

function G2.Add()
    local b, tFree = S.gm.b, {}
    for i = 1, 16 do if b[i] == 0 then tFree[#tFree + 1] = i end end
    if #tFree == 0 then return end
    b[tFree[math.random(#tFree)]] = (math.random() < 0.9) and 2 or 4
end

function G2.Stuck()
    local b = S.gm.b
    for i = 0, 15 do
        local v = b[i + 1]
        if v == 0 then return false end
        local r, c = math.floor(i / 4), i % 4
        if c < 3 and v == b[i + 2] then return false end
        if r < 3 and v == b[i + 5] then return false end
    end
    return true
end

function G2.Refresh()
    Stats(S.gm.score, Best("2048"))
    if S.gm.over then Say("Perdu ! Touchez Rejouer.", "lose") else Say("") end
end

function G2.New()
    S.gm = { game = "2048", b = {}, score = 0, over = false }
    for i = 1, 16 do S.gm.b[i] = 0 end
    G2.Add()
    G2.Add()
    G2.Refresh()
end

-- iDir : 0 haut, 1 droite, 2 bas, 3 gauche
function G2.Move(iDir)
    local gm = S.gm
    if gm.over then return end
    local b, bMoved = gm.b, false
    for k = 0, 3 do
        local tCells = {}
        for j = 0, 3 do
            local r, c
            if iDir == 3 then r, c = k, j
            elseif iDir == 1 then r, c = k, 3 - j
            elseif iDir == 0 then r, c = j, k
            else r, c = 3 - j, k end
            tCells[#tCells + 1] = r * 4 + c + 1
        end
        local tVals = {}
        for a = 1, 4 do if b[tCells[a]] ~= 0 then tVals[#tVals + 1] = b[tCells[a]] end end
        local tOut, v = {}, 1
        while v <= #tVals do
            if tVals[v] == tVals[v + 1] then
                tOut[#tOut + 1] = tVals[v] * 2
                gm.score = gm.score + tVals[v] * 2
                v = v + 2
            else
                tOut[#tOut + 1] = tVals[v]
                v = v + 1
            end
        end
        for o = 1, 4 do
            local iNew = tOut[o] or 0
            if b[tCells[o]] ~= iNew then bMoved = true end
            b[tCells[o]] = iNew
        end
    end
    if bMoved then G2.Add() end
    if G2.Stuck() then
        gm.over = true
        Record("2048", gm.score, false)
    end
    G2.Refresh()
end

function G2.Paint(self, w, h)
    local gm = S.gm
    local iGap = U.p5
    local iSize = math.min(w, h)
    local iCell = math.floor((iSize - iGap * 5) / 4)
    local x0, y0 = math.floor((w - iSize) / 2), 0
    draw.RoundedBox(U.p8, x0, y0, iSize, iSize, COL.Card)
    for i = 0, 15 do
        local v = gm.b[i + 1]
        local x = x0 + iGap + (i % 4) * (iCell + iGap)
        local y = y0 + iGap + math.floor(i / 4) * (iCell + iGap)
        draw.RoundedBox(U.p5, x, y, iCell, iCell, COL_TILE[v] or COL_TILE_BIG)
        if v > 0 then
            local sFont = (v < 100) and FNT.M2 or FNT.B12
            draw.SimpleText(tNum[v], sFont, x + iCell / 2, y + iCell / 2, (v <= 4) and COL_TILE_DARK or COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

-- glisser du doigt (de la souris) sur la grille
function G2.Press(self)
    self.iSX, self.iSY = self:CursorPos()
end

function G2.Release(self)
    if not self.iSX then return end
    local x, y = self:CursorPos()
    local dx, dy = x - self.iSX, y - self.iSY
    self.iSX = nil
    if math.abs(dx) < 18 and math.abs(dy) < 18 then return end
    G2.Move(math.abs(dx) > math.abs(dy) and (dx > 0 and 1 or 3) or (dy > 0 and 2 or 0))
end

-- ---------------------------------------------------------------------
-- Demineur

local MN = { W = 8, N = 10 }

function MN.Refresh()
    local gm = S.gm
    Stats(gm.left, Best("mines") > 0 and (Best("mines") .. " s") or "-")
    if gm.over then Say(gm.win and "Gagné !" or "Boum ! Perdu.", gm.win and "win" or "lose") else Say(gm.flagMode and "Mode drapeau : touchez une case pour la marquer." or "") end
end

function MN.New()
    local gm = { game = "mines", mine = {}, open = {}, flag = {}, cnt = {}, over = false, win = false, flagMode = false, start = 0, left = MN.N }
    S.gm = gm
    local iCells = MN.W * MN.W
    for i = 1, iCells do gm.mine[i], gm.open[i], gm.flag[i] = false, false, false end
    local iPlaced = 0
    while iPlaced < MN.N do
        local k = math.random(iCells)
        if not gm.mine[k] then
            gm.mine[k] = true
            iPlaced = iPlaced + 1
        end
    end
    -- nombre de mines voisines, calcule une fois
    for i = 0, iCells - 1 do
        local r, c, n = math.floor(i / MN.W), i % MN.W, 0
        for dr = -1, 1 do
            for dc = -1, 1 do
                local rr, cc = r + dr, c + dc
                if (dr ~= 0 or dc ~= 0) and rr >= 0 and rr < MN.W and cc >= 0 and cc < MN.W and gm.mine[rr * MN.W + cc + 1] then n = n + 1 end
            end
        end
        gm.cnt[i + 1] = n
    end
    MN.Refresh()
end

function MN.Reveal(i)
    local gm = S.gm
    if gm.open[i] or gm.flag[i] then return end
    gm.open[i] = true
    if gm.cnt[i] > 0 then return end
    local r, c = math.floor((i - 1) / MN.W), (i - 1) % MN.W
    for dr = -1, 1 do
        for dc = -1, 1 do
            local rr, cc = r + dr, c + dc
            if rr >= 0 and rr < MN.W and cc >= 0 and cc < MN.W then MN.Reveal(rr * MN.W + cc + 1) end
        end
    end
end

function MN.Tap(i, bFlag)
    local gm = S.gm
    if gm.over then return end
    if gm.start == 0 then gm.start = RealTime() end
    if gm.flagMode or bFlag then
        if gm.open[i] then return end
        gm.flag[i] = not gm.flag[i]
        gm.left = gm.left + (gm.flag[i] and -1 or 1)
    elseif gm.mine[i] then
        gm.over = true
    else
        MN.Reveal(i)
    end
    local iHidden = 0
    for k = 1, MN.W * MN.W do if not gm.open[k] and not gm.mine[k] then iHidden = iHidden + 1 end end
    if iHidden == 0 and not gm.over then
        gm.over, gm.win = true, true
        Record("mines", math.max(1, math.Round(RealTime() - gm.start)), true)
    end
    MN.Refresh()
end

function MN.Paint(self, w, h)
    local gm = S.gm
    local iGap = math.max(1, R(0.15))
    local iSize = math.min(w, h)
    local iCell = math.floor((iSize - iGap * (MN.W - 1)) / MN.W)
    local x0 = math.floor((w - (iCell * MN.W + iGap * (MN.W - 1))) / 2)
    local iI = math.floor(iCell * 0.55)
    for i = 0, MN.W * MN.W - 1 do
        local k = i + 1
        local x = x0 + (i % MN.W) * (iCell + iGap)
        local y = math.floor(i / MN.W) * (iCell + iGap)
        local cx, cy = x + iCell / 2, y + iCell / 2
        if gm.over and gm.mine[k] then
            draw.RoundedBox(R(0.3), x, y, iCell, iCell, COL.Red)
            SunsetUI.DrawIcon("alert", cx - iI / 2, cy - iI / 2, iI, COL.White)
        elseif gm.flag[k] then
            draw.RoundedBox(R(0.3), x, y, iCell, iCell, COL.Card2)
            SunsetUI.DrawIcon("flag", cx - iI / 2, cy - iI / 2, iI, COL.Orange)
        elseif gm.open[k] then
            draw.RoundedBox(R(0.3), x, y, iCell, iCell, COL.Card)
            local n = gm.cnt[k]
            if n > 0 then draw.SimpleText(tNum[n], FNT.S1, cx, cy, COL_MINE_N[n], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
        else
            draw.RoundedBox(R(0.3), x, y, iCell, iCell, COL.Grey2)
        end
    end
    self.iCell, self.iGap, self.x0 = iCell, iGap, x0
end

-- ---------------------------------------------------------------------
-- Snake

local SN = { W = 13 }

function SN.Refresh()
    Stats(S.gm.score, Best("snake"))
    if S.gm.over then Say("Perdu ! Touchez Rejouer.", "lose") else Say("") end
end

function SN.Food()
    local gm = S.gm
    local tBusy = {}
    for _, p in ipairs(gm.sn) do tBusy[p.y * SN.W + p.x] = true end
    local tFree = {}
    for y = 0, SN.W - 1 do
        for x = 0, SN.W - 1 do
            if not tBusy[y * SN.W + x] then tFree[#tFree + 1] = { x = x, y = y } end
        end
    end
    gm.food = (#tFree > 0) and tFree[math.random(#tFree)] or nil
end

function SN.New()
    S.gm = { game = "snake", sn = { { x = 6, y = 6 } }, dx = 1, dy = 0, ndx = 1, ndy = 0, food = nil, score = 0, over = false, tCells = {} }
    SN.Food()
    SN.Refresh()
end

function SN.Tick()
    local gm = S.gm
    if gm.game ~= "snake" or gm.over then return end
    gm.dx, gm.dy = gm.ndx, gm.ndy
    local hx, hy = gm.sn[1].x + gm.dx, gm.sn[1].y + gm.dy
    local bDead = hx < 0 or hy < 0 or hx >= SN.W or hy >= SN.W
    if not bDead then
        for i = 1, #gm.sn - 1 do
            if gm.sn[i].x == hx and gm.sn[i].y == hy then bDead = true break end
        end
    end
    if bDead then
        gm.over = true
        Record("snake", gm.score, false)
        SN.Refresh()
        return
    end
    table.insert(gm.sn, 1, { x = hx, y = hy })
    if gm.food and hx == gm.food.x and hy == gm.food.y then
        gm.score = gm.score + 10
        SN.Food()
        SN.Refresh()
    else
        table.remove(gm.sn)
    end
end

function SN.Turn(dx, dy)
    local gm = S.gm
    if gm.game ~= "snake" or gm.over then return end
    if gm.dx == -dx and gm.dy == -dy then return end
    gm.ndx, gm.ndy = dx, dy
end

function SN.Paint(self, w, h)
    local gm = S.gm
    local iSize = math.min(w, h)
    local iCell = math.floor(iSize / SN.W)
    local iBoard = iCell * SN.W
    local x0 = math.floor((w - iBoard) / 2)
    draw.RoundedBox(U.p5, x0, 0, iBoard, iBoard, COL.Card)
    if gm.food then
        Circle(x0 + gm.food.x * iCell + iCell / 2, gm.food.y * iCell + iCell / 2, iCell * 0.4, COL.Red)
    end
    local tSn = gm.sn
    for i = 1, #tSn do
        local p = tSn[i]
        draw.RoundedBox(math.floor(iCell * 0.25), x0 + p.x * iCell + 1, p.y * iCell + 1, iCell - 2, iCell - 2, (i == 1) and COL_SNAKE_HEAD or COL.Green)
    end
end

-- ---------------------------------------------------------------------
-- Morpion (minimax : neuf cases, autant jouer parfaitement)

local TT = { LINES = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 }, { 1, 4, 7 }, { 2, 5, 8 }, { 3, 6, 9 }, { 1, 5, 9 }, { 3, 5, 7 } } }

function TT.Winner(b)
    for _, l in ipairs(TT.LINES) do
        if b[l[1]] ~= "" and b[l[1]] == b[l[2]] and b[l[2]] == b[l[3]] then return { who = b[l[1]], line = l } end
    end
end

function TT.Full(b)
    for i = 1, 9 do if b[i] == "" then return false end end
    return true
end

function TT.Score(b, sMe, sTurn)
    local w = TT.Winner(b)
    if w then return (w.who == sMe) and 1 or -1 end
    if TT.Full(b) then return 0 end
    local iBest = (sTurn == sMe) and -2 or 2
    for i = 1, 9 do
        if b[i] == "" then
            b[i] = sTurn
            local iSc = TT.Score(b, sMe, (sTurn == "X") and "O" or "X")
            b[i] = ""
            if sTurn == sMe then
                if iSc > iBest then iBest = iSc end
            elseif iSc < iBest then
                iBest = iSc
            end
            -- SUNSET PERF 22/12/2026 : deja le meilleur score possible, inutile de chercher plus loin
            if iBest == ((sTurn == sMe) and 1 or -1) then return iBest end
        end
    end
    return iBest
end

function TT.AI()
    local b = S.gm.b
    local iBest, iMove = -2, nil
    for i = 1, 9 do
        if b[i] == "" then
            b[i] = "O"
            local iSc = TT.Score(b, "O", "X")
            b[i] = ""
            if iSc > iBest then iBest, iMove = iSc, i end
        end
    end
    if iMove then b[iMove] = "O" end
end

function TT.Refresh()
    local gm = S.gm
    Stats(Best("morpion"), "X")
    local sKind = gm.win and ((gm.win.who == "X") and "win" or "lose") or nil
    Say(gm.msg, sKind)
end

function TT.New()
    S.gm = { game = "morpion", b = { "", "", "", "", "", "", "", "", "" }, over = false, win = nil, msg = "", tWin = {} }
    TT.Refresh()
end

function TT.Tap(i)
    local gm = S.gm
    if gm.over or gm.b[i] ~= "" then return end
    gm.b[i] = "X"
    local w = TT.Winner(gm.b)
    if not w and not TT.Full(gm.b) then
        TT.AI()
        w = TT.Winner(gm.b)
    end
    if w then
        gm.over, gm.win = true, w
        for _, k in ipairs(w.line) do gm.tWin[k] = true end
        if w.who == "X" then
            Record("morpion", Best("morpion") + 1, false)
            gm.msg = "Gagné !"
        else
            gm.msg = "Perdu."
        end
    elseif TT.Full(gm.b) then
        gm.over = true
        gm.msg = "Match nul."
    end
    TT.Refresh()
end

function TT.Paint(self, w, h)
    local gm = S.gm
    local iGap = U.p5
    local iSize = math.min(w, h)
    local iCell = math.floor((iSize - iGap * 2) / 3)
    local x0 = math.floor((w - (iCell * 3 + iGap * 2)) / 2)
    for i = 1, 9 do
        local x = x0 + ((i - 1) % 3) * (iCell + iGap)
        local y = math.floor((i - 1) / 3) * (iCell + iGap)
        draw.RoundedBox(U.p8, x, y, iCell, iCell, COL.Card)
        if gm.tWin[i] then draw.RoundedBox(U.p8, x, y, iCell, iCell, COL_WIN) end
        local s = gm.b[i]
        if s ~= "" then
            draw.SimpleText(s, FNT.M44, x + iCell / 2, y + iCell / 2, (s == "X") and COL.Blue or COL.Orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    self.iCell, self.iGap, self.x0 = iCell, iGap, x0
end

-- ---------------------------------------------------------------------
-- Memory

local MEM = {}

function MEM.Refresh()
    local gm = S.gm
    Stats(gm.moves, Best("memory") > 0 and Best("memory") or "-")
    if gm.over then Say("Terminé en " .. gm.moves .. " coups !", "win") else Say("") end
end

function MEM.New()
    local tDeck = {}
    for i = 1, #MEM_ICONS do
        tDeck[#tDeck + 1] = i
        tDeck[#tDeck + 1] = i
    end
    for j = #tDeck, 2, -1 do
        local k = math.random(j)
        tDeck[j], tDeck[k] = tDeck[k], tDeck[j]
    end
    S.gm = { game = "memory", deck = tDeck, up = {}, done = {}, moves = 0, over = false, wait = false }
    MEM.Refresh()
end

function MEM.Tap(i)
    local gm = S.gm
    if gm.wait or gm.done[i] or gm.up[1] == i or gm.over then return end
    gm.up[#gm.up + 1] = i
    if #gm.up == 2 then
        gm.moves = gm.moves + 1
        local a, b = gm.up[1], gm.up[2]
        if gm.deck[a] == gm.deck[b] then
            gm.done[a], gm.done[b] = true, true
            gm.up = {}
            local iLeft = 0
            for k = 1, #gm.deck do if not gm.done[k] then iLeft = iLeft + 1 end end
            if iLeft == 0 then
                gm.over = true
                Record("memory", gm.moves, true)
            end
        else
            -- les deux cartes restent visibles un instant
            gm.wait = true
            timer.Simple(0.7, function()
                if S.gm ~= gm then return end
                gm.up = {}
                gm.wait = false
            end)
        end
    end
    MEM.Refresh()
end

function MEM.Paint(self, w, h)
    local gm = S.gm
    local iGap = U.p5
    local iSize = math.min(w, h)
    local iCell = math.floor((iSize - iGap * 3) / 4)
    local x0 = math.floor((w - (iCell * 4 + iGap * 3)) / 2)
    local iI = math.floor(iCell * 0.5)
    for i = 1, #gm.deck do
        local x = x0 + ((i - 1) % 4) * (iCell + iGap)
        local y = math.floor((i - 1) / 4) * (iCell + iGap)
        local bShown = gm.done[i] or gm.up[1] == i or gm.up[2] == i
        if gm.done[i] then
            draw.RoundedBox(U.p8, x, y, iCell, iCell, COL_MEM_DONE)
        elseif bShown then
            draw.RoundedBox(U.p8, x, y, iCell, iCell, COL.Card2)
        else
            draw.RoundedBox(U.p8, x, y, iCell, iCell, COL.Blue)
        end
        if bShown then
            SunsetUI.DrawIcon(MEM_ICONS[gm.deck[i]], x + (iCell - iI) / 2, y + (iCell - iI) / 2, iI, COL.White)
        else
            draw.SimpleText("?", FNT.M2, x + iCell / 2, y + iCell / 2, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    self.iCell, self.iGap, self.x0 = iCell, iGap, x0
end

-- ---------------------------------------------------------------------
-- Ecran

local START = { ["2048"] = G2.New, mines = MN.New, snake = SN.New, morpion = TT.New, memory = MEM.New }
local PAINT = { ["2048"] = G2.Paint, mines = MN.Paint, snake = SN.Paint, morpion = TT.Paint, memory = MEM.Paint }

-- Case touchee sur une grille carree (iCols colonnes), ou nil
local function CellAt(self, iCols)
    if not self.iCell then return end
    local x, y = self:CursorPos()
    local iStep = self.iCell + self.iGap
    local c, r = math.floor((x - self.x0) / iStep), math.floor(y / iStep)
    if c < 0 or r < 0 or c >= iCols or r >= iCols then return end
    if (x - self.x0) - c * iStep > self.iCell or y - r * iStep > self.iCell then return end
    return r * iCols + c + 1
end

local function GameById(sId)
    for _, g in ipairs(GAMES) do if g.id == sId then return g end end
end

local function PaintStatsBar(self, w, h)
    local gm = S.gm
    local lab = self.tLab
    local iGap = U.p6
    local iW = math.floor((w - iGap) / 2)
    for i = 1, 2 do
        local x = (i - 1) * (iW + iGap)
        draw.RoundedBox(U.listR, x, 0, iW, h, COL.Card)
        draw.SimpleText(lab[i], FNT.M7, x + iW / 2, U.p5, COL.Grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText((i == 1) and (gm.sS1 or "0") or (gm.sS2 or "0"), FNT.B12, x + iW / 2, h - U.p5, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end
end

local function PaintMsg(self, w, h)
    local gm = S.gm
    if gm.sMsg and gm.sMsg ~= "" then draw.SimpleText(gm.sMsg, FNT.S1, w / 2, h / 2, gm.cMsg or COL.Grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
end

local function PaintArrow(self, w, h)
    draw.RoundedBox(U.p8, 0, 0, w, h, self:IsDown() and COL.Card2 or COL.Card)
    local iI = math.floor(math.min(w, h) * 0.5)
    SunsetUI.DrawIcon(self.sIcon, (w - iI) / 2, (h - iI) / 2, iI, COL.White)
    return true
end

-- Croix de boutons fleches (haut, gauche, bas, droite)
local function AddPad(vParent, fcDir)
    local p = vParent:Add("DPanel")
    p:Dock(BOTTOM)
    p:DockMargin(0, U.p6, 0, 0)
    local iKey = R(3.2)
    p:SetTall(iKey * 2 + U.p4)
    p.Paint = NoPaint
    local tKeys = {}
    for _, t in ipairs({ { 0, "chevu" }, { 3, "chevl" }, { 2, "chev" }, { 1, "chevr" } }) do
        local b = p:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b:SetSize(iKey, iKey)
        b.sIcon = t[2]
        b.DoClick = function() fcDir(t[1]) end
        b.Paint = PaintArrow
        tKeys[#tKeys + 1] = b
    end
    function p:PerformLayout(w)
        local cx = math.floor((w - iKey) / 2)
        tKeys[1]:SetPos(cx, 0)
        tKeys[2]:SetPos(cx - iKey - U.p4, iKey + U.p4)
        tKeys[3]:SetPos(cx, iKey + U.p4)
        tKeys[4]:SetPos(cx + iKey + U.p4, iKey + U.p4)
    end
    return p
end

local function BuildGame(ctx, g)
    local sId = g.id
    if not istable(S.gm) or S.gm.game ~= sId then START[sId]() end
    Header(ctx, g.name, { back = "Jeux", action = "Rejouer", onAction = function() START[sId]() end })

    local vBody = ctx.vApp:Add("DPanel")
    vBody:Dock(FILL)
    vBody:DockMargin(U.p10, U.p2, U.p10, U.homeZone)
    vBody.Paint = NoPaint

    local vStats = vBody:Add("DPanel")
    vStats:Dock(TOP)
    vStats:SetTall(FontH("M7") + FontH("B12") + U.p5 * 2 + U.p2)
    vStats.tLab = GM_LABEL[sId]
    vStats.Paint = PaintStatsBar

    local vMsg = vBody:Add("DPanel")
    vMsg:Dock(TOP)
    vMsg:SetTall(FontH("S1") + U.p8)
    vMsg.Paint = PaintMsg

    -- commandes sous la grille
    if sId == "2048" then
        AddPad(vBody, G2.Move)
    elseif sId == "snake" then
        AddPad(vBody, function(iDir)
            SN.Turn((iDir == 3) and -1 or ((iDir == 1) and 1 or 0), (iDir == 0) and -1 or ((iDir == 2) and 1 or 0))
        end)
        ctx.fTickEvery = 0.2
        ctx.fcTick = SN.Tick
    elseif sId == "mines" then
        local vFlag = vBody:Add("DPanel")
        vFlag:Dock(BOTTOM)
        vFlag:DockMargin(0, U.p6, 0, 0)
        vFlag:SetTall(U.btnH)
        vFlag.Paint = NoPaint
        local b = AddButton(vFlag, "", "grey", function()
            S.gm.flagMode = not S.gm.flagMode
            MN.Refresh()
        end)
        b:Dock(FILL)
        function b:Think()
            local bOn = S.gm.flagMode == true
            self.sStyle = bOn and "blue" or "grey"
            self.sLabel = bOn and "Mode drapeau activé" or "Poser un drapeau (ou clic droit)"
        end
    end

    local vBoard = vBody:Add("DPanel")
    vBoard:Dock(FILL)
    vBoard:SetCursor("hand")
    vBoard.Paint = PAINT[sId]
    function vBoard:OnMousePressed(iCode)
        LP.Blur()
        if sId == "2048" then G2.Press(self) return end
        if sId == "snake" then return end
        local iCols = (sId == "mines") and MN.W or ((sId == "morpion") and 3 or 4)
        local i = CellAt(self, iCols)
        if not i then return end
        if sId == "mines" then MN.Tap(i, iCode == MOUSE_RIGHT)
        elseif sId == "morpion" then TT.Tap(i)
        else MEM.Tap(i) end
    end
    function vBoard:OnMouseReleased()
        if sId == "2048" then G2.Release(self) end
    end
end

SCREENS.games = function(ctx)
    if S.sub and S.sub.name == "g" then
        local g = GameById(S.sub.param)
        if g then BuildGame(ctx, g) return end
        S.sub = nil
    end
    Header(ctx, "Jeux")
    Scroll(ctx, function(v)
        AddText(v, "Cinq jeux pour patienter. Les records restent sur votre téléphone.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
        local vList = AddList(v)
        for _, g in ipairs(GAMES) do
            local sId = g.id
            AddRow(vList, { icon = g.icon, iconBg = g.color, title = g.name, sub = g.sub, right = BestLabel(g), chev = true,
                onClick = function()
                    S.sub = { name = "g", param = sId }
                    LP.Render()
                end })
        end
        AddSpace(v, U.p10)
    end)
end
]=])
A("addons/sunseteasy_iphone/lua/","sunseteasy_iphone/cl_phone_lua_social.lua",[=[
--[[
    SunsetEasyRP - iPhone
    Telephone Lua (clients 32 bits), suite : Photos, X, Snap, Annonces, Darknet

    S'appuie sur la boite a outils SunsetPhone.LuaKit (cl_phone_lua.lua) :
    les ecrans s'enregistrent dans SCREENS, les donnees du serveur arrivent
    dans LuaSP, les actions partent par SunsetPhone.Bridge (meme protocole
    que la page HTML des clients 64 bits).

    Images : en 32 bits, chaque photo chargee en texture (capture plein
    ecran) coute ~10 Mo qui ne sont jamais rendus. Les photos (pellicule,
    publications X, annonces, snaps) s'ouvrent donc dans le navigateur
    Steam (gui.OpenURL, hors du processus du jeu) au lieu d'etre affichees
    dans le telephone. Les avatars restent des initiales.

    Ajoute aussi a LuaKit les briques communes aux autres fichiers (argent,
    "il y a", pastilles de categories, champs de formulaire, barre de
    discussion, bulles, choix d'une photo).
]]--

local K = SunsetPhone.LuaKit
if not K then return end

local LP, S, SP, SCREENS, Bridge = K.LP, K.S, K.SP, K.SCREENS, K.Bridge
local COL, U, FNT, R, FontH = K.COL, K.U, K.FNT, K.R, K.FontH
local AddSpace, AddText, AddSection, AddList, AddListText, AddRow = K.AddSpace, K.AddText, K.AddSection, K.AddList, K.AddListText, K.AddRow
local AddButton, AddActions, AddEmpty, AddHero = K.AddButton, K.AddActions, K.AddEmpty, K.AddHero
local Header, Tabs, Scroll, MakeEntry, FocusLater = K.Header, K.Tabs, K.Scroll, K.MakeEntry, K.FocusLater
local Circle, WrapText, NoPaint, Trim = K.Circle, K.WrapText, K.NoPaint, K.Trim
local FmtClock, ShowNum, Initials, CleanNum = K.FmtClock, K.ShowNum, K.Initials, K.CleanNum

local COL_PINK = Color(249, 24, 128)
local COL_RT = Color(0, 186, 124)
local COL_DARK = Color(140, 20, 30)

-- =====================================================================
-- Briques communes (exportees dans LuaKit pour cl_phone_lua_apps.lua)

local MONTHS4 = { "janv", "févr", "mars", "avr", "mai", "juin", "juil", "août", "sept", "oct", "nov", "déc" }
local MONTHS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }

-- Montant affiche comme dans le reste du jeu (devise de la config DarkRP)
local function Money(n)
    n = math.max(0, math.floor(tonumber(n) or 0))
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    local s = tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
    return s .. " $"
end

-- Duree ecoulee : 45 s, 3 min, 2 h, 4 j, puis la date
local function Ago(iTime)
    iTime = tonumber(iTime) or 0
    local d = math.max(0, math.floor(os.time() - iTime))
    if d < 60 then return d .. " s" end
    if d < 3600 then return math.floor(d / 60) .. " min" end
    if d < 86400 then return math.floor(d / 3600) .. " h" end
    if d < 604800 then return math.floor(d / 86400) .. " j" end
    local t = os.date("*t", iTime)
    return t.day .. " " .. MONTHS4[t.month]
end

local function FmtDate(iTime)
    iTime = tonumber(iTime) or 0
    local t = os.date("*t", iTime)
    return t.day .. " " .. MONTHS[t.month] .. " · " .. os.date("%H:%M", iTime)
end

local function IsHttp(s) return isstring(s) and s:find("^https?://") ~= nil end

-- Ouvre une image dans le navigateur Steam (hors du processus du jeu)
local function OpenImage(sUrl)
    if not IsHttp(sUrl) then
        LP.ShowBanner("photos", "Photo", "Photo indisponible.")
        return
    end
    gui.OpenURL(sUrl)
end

local function PaintChip(self, w, h)
    local bOn = self.fcOn and self.fcOn() or self.bOn
    draw.RoundedBox(math.floor(h / 2), 0, 0, w, h, bOn and COL.Blue or (self:IsHovered() and COL.Card2 or COL.Card))
    draw.SimpleText(self.sLabel, FNT.M8, w / 2, h / 2, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return true
end

-- Pastilles de choix (categories) qui passent a la ligne
-- tItems = { { id, name }, ... }
local function AddChips(v, tItems, sCur, fcPick)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p:DockMargin(0, 0, 0, U.p6)
    p.Paint = NoPaint
    local iH = R(1.9)
    local tBtns = {}
    for _, t in ipairs(tItems) do
        local b = p:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b.sLabel = t.name
        b.bOn = t.id == sCur
        b:SetSize(SunsetUI.TextSize(t.name, FNT.M8) + R(1.6), iH)
        b.DoClick = function() LP.Blur() fcPick(t.id) end
        b.Paint = PaintChip
        tBtns[#tBtns + 1] = b
    end
    p:SetTall(iH)
    function p:PerformLayout(w, h)
        local x, y = 0, 0
        for _, b in ipairs(tBtns) do
            if x > 0 and x + b:GetWide() > w then
                x = 0
                y = y + iH + U.p4
            end
            b:SetPos(x, y)
            x = x + b:GetWide() + U.p4
        end
        local iWant = y + iH
        if iWant ~= h then self:SetTall(iWant) end
    end
    return p
end

local function PaintFields(self, w, h)
    draw.RoundedBox(U.listR, 0, 0, w, h, COL.Card)
    local iRowH = self.iRowH
    for i, sLabel in ipairs(self.tLabels) do
        local y = (i - 1) * iRowH
        draw.SimpleText(sLabel, FNT.M1, U.p9, y + iRowH / 2, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if i < #self.tLabels then
            surface.SetDrawColor(COL.Sep)
            surface.DrawRect(U.p9, y + iRowH - 1, w - U.p9, 1)
        end
    end
end

--[[ Carte de champs facon iOS (libelle a gauche, saisie a droite)
     tFields = { { label, placeholder, max, value, digits, onChange(s) }, ... }
     Renvoie les SUI.Entry dans l'ordre. ]]
local function AddFields(v, tFields, iLabelW)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p.iRowH = R(3)
    p.tLabels = {}
    p:SetTall(p.iRowH * #tFields)
    p.Paint = PaintFields
    local tEntries = {}
    iLabelW = iLabelW or R(5.2)
    for i, t in ipairs(tFields) do
        p.tLabels[i] = t.label
        local vE = MakeEntry(p, { placeholder = t.placeholder, max = t.max or 40, value = t.value or "" })
        vE.iRow = i
        if t.digits then
            vE:SetFilter(function(sChar) return sChar:find("^%d$") ~= nil end)
        end
        vE.OnChange = function(_, sValue) if t.onChange then t.onChange(sValue) end end
        tEntries[i] = vE
    end
    function p:PerformLayout(w)
        for i, vE in ipairs(tEntries) do
            vE:SetPos(iLabelW, (i - 1) * self.iRowH + U.p2)
            vE:SetSize(w - iLabelW - U.p4, self.iRowH - U.p4)
        end
    end
    return tEntries, p
end

-- Grand champ multi-ligne dans une carte
local function AddArea(v, sPlaceholder, iMax, sValue, iTall, fcChange)
    local vE = MakeEntry(v, { placeholder = sPlaceholder, max = iMax, value = sValue or "", multiline = true, bg = COL.Card, radius = U.listR })
    vE:Dock(TOP)
    vE:SetTall(iTall or R(6))
    vE.OnChange = function(_, sValue) if fcChange then fcChange(sValue) end end
    return vE
end

local function PaintSend(self, w, h)
    Circle(w / 2, h / 2, math.floor(math.min(w, h) / 2), self.bOn and COL.Blue or COL.Card2)
    local iI = R(1.1)
    SunsetUI.DrawIcon("send", (w - iI) / 2, (h - iI) / 2, iI, COL.White)
    return true
end

local function PaintChatBar(self, w, h)
    draw.RoundedBoxEx(U.screenR, 0, 0, w, h, COL.Compose, false, false, self.bRound, self.bRound)
end

--[[ Barre d'ecriture en bas d'un ecran
     t = { placeholder, max, draft (texte), onChange(s), onSend(s), above (true si des onglets dessous) } ]]
local function AddChatBar(ctx, t)
    local vBar = ctx.vApp:Add("DPanel")
    vBar:Dock(BOTTOM)
    local iBottom = t.above and U.p6 or R(1.5)
    vBar:SetTall(U.p6 + U.sendS + iBottom)
    vBar:DockPadding(U.p8, U.p6, U.p8, iBottom)
    vBar.bRound = not t.above
    vBar.Paint = PaintChatBar
    ctx.bBottom = true

    local vSend = vBar:Add("DButton")
    vSend:Dock(RIGHT)
    vSend:SetWide(U.sendS)
    vSend:DockMargin(U.p5, 0, 0, 0)
    vSend:SetText("")
    vSend:SetCursor("hand")
    vSend.Paint = PaintSend

    local vEntry = MakeEntry(vBar, { placeholder = t.placeholder, max = t.max or 300, value = t.draft or "", radius = math.floor(U.sendS / 2), line = COL.InputLine, bg = COL.Card })
    vEntry:Dock(FILL)
    vSend.bOn = Trim(t.draft) ~= ""

    local function Send()
        local sText = Trim(vEntry:GetValue())
        if sText == "" then return end
        vEntry:SetValue("")
        vSend.bOn = false
        if t.onChange then t.onChange("") end
        t.onSend(sText)
    end
    vEntry.OnChange = function(_, sValue)
        vSend.bOn = Trim(sValue) ~= ""
        if t.onChange then t.onChange(sValue) end
    end
    vEntry.OnEnter = function()
        Send()
        FocusLater(vEntry)
    end
    vSend.DoClick = function() LP.Blur() Send() end
    return vEntry, vBar
end

local function PaintBubble(self, w)
    local bMine = self.bMine
    local iW, iH = self.iBubW, self.iBubH
    local x = bMine and (w - iW) or 0
    local cBg = self.cBg or (bMine and COL.Blue or COL.Card2)
    draw.RoundedBox(U.bubR, x, 0, iW, iH, cBg)
    draw.RoundedBox(U.bubTail, bMine and (x + iW - U.bubR) or x, iH - U.bubR, U.bubR, U.bubR, cBg)
    if self.bClick and self:IsHovered() then draw.RoundedBox(U.bubR, x, 0, iW, iH, COL.Press) end
    local tx, ty = x + self.iPadX, self.iPadY
    if self.sWho then
        draw.SimpleText(self.sWho, FNT.B7, tx, ty, COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        ty = ty + FontH("B7") + U.p1
    end
    if self.sIcon then
        local iI = FontH("M1")
        SunsetUI.DrawIcon(self.sIcon, tx, ty + (U.bubLineH - iI) / 2, iI, COL.White)
        tx = tx + iI + U.p4
    end
    local tLines = self.tLines
    for i = 1, #tLines do
        draw.SimpleText(tLines[i], FNT.M1, tx, ty + (i - 1) * U.bubLineH, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    draw.SimpleText(self.sTime, FNT.M7, x + iW - self.iPadX, iH - self.iPadY + U.p2, COL.TimeTxt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    return true
end

--[[ Bulle de discussion
     t = { text, mine, time, who (nom au-dessus), icon, bg, onClick } ]]
local function AddBubble(v, t)
    local iMaxW = math.floor(U.contentW * 0.76)
    local iPadX, iPadY = U.p8, R(0.55)
    local iIconW = t.icon and (FontH("M1") + U.p4) or 0
    local tLines, iTextW = WrapText(tostring(t.text or ""), FNT.M1, iMaxW - iPadX * 2 - iIconW)
    local sTime = FmtClock(t.time)
    local iTopW = 0
    if t.who then iTopW = SunsetUI.TextSize(t.who, FNT.B7) end
    local iTimeW = SunsetUI.TextSize(sTime, FNT.M7)
    local iBubW = math.min(iMaxW, math.max(iTextW + iIconW, iTimeW, iTopW) + iPadX * 2)
    local iBubH = iPadY * 2 + #tLines * U.bubLineH + FontH("M7") + (t.who and (FontH("B7") + U.p1) or 0)

    local vRow = v:Add("DButton")
    vRow:Dock(TOP)
    vRow:SetTall(iBubH + R(0.28))
    vRow:SetText("")
    vRow.bMine, vRow.tLines, vRow.sTime, vRow.sWho, vRow.sIcon, vRow.cBg = t.mine, tLines, sTime, t.who, t.icon, t.bg
    vRow.iBubW, vRow.iBubH, vRow.iPadX, vRow.iPadY = iBubW, iBubH, iPadX, iPadY
    if t.onClick then
        vRow.bClick = true
        vRow:SetCursor("hand")
        vRow.DoClick = function() LP.Blur() t.onClick() end
    else
        vRow:SetCursor("arrow")
    end
    vRow.Paint = PaintBubble
    return vRow
end

-- Carte coloree (bandeau d'etat, grade, famille)
-- t = { bg, icon, title, sub, top (petit libelle), bar (0-1), left, right (textes sous la barre) }
local function PaintCard(self, w, h)
    local t = self.t
    draw.RoundedBox(R(1.1), 0, 0, w, h, t.bg or COL.Card)
    local x, y = U.p10, U.p9
    if t.icon then
        local iI = R(1.5)
        SunsetUI.DrawIcon(t.icon, x, (t.bar and y or (h - iI) / 2), iI, COL.White)
        x = x + iI + U.p8
    end
    if t.top then
        draw.SimpleText(self.sTop, FNT.B7, x, y, COL.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + FontH("B7") + U.p2
    end
    if not t.bar and not t.top then y = (h - FontH("S1") - (t.sub and FontH("M8") or 0)) / 2 end
    draw.SimpleText(self.sTitle, t.bar and FNT.B12 or FNT.S1, x, y, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    y = y + (t.bar and FontH("B12") or FontH("S1")) + U.p1
    if self.sSub then
        draw.SimpleText(self.sSub, FNT.M8, x, y, COL.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + FontH("M8")
    end
    if t.bar then
        local by = y + U.p6
        local bw = w - x - U.p10
        draw.RoundedBox(R(0.2), x, by, bw, R(0.4), COL.BarBg)
        local fw = math.floor(bw * math.Clamp(t.bar, 0, 1))
        if fw > 0 then draw.RoundedBox(R(0.2), x, by, fw, R(0.4), COL.White) end
        by = by + R(0.4) + U.p4
        if t.left then draw.SimpleText(t.left, FNT.B7, x, by, COL.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
        if t.right then draw.SimpleText(t.right, FNT.B7, x + bw, by, COL.TextSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP) end
    end
end

local function AddCard(v, t)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p:DockMargin(0, 0, 0, U.p8)
    p:SetMouseInputEnabled(false)
    p.t = t
    local iTextW = U.contentW - U.p10 * 2 - (t.icon and (R(1.5) + U.p8) or 0)
    p.sTitle = SunsetUI.Ellipsis(tostring(t.title or ""), t.bar and FNT.B12 or FNT.S1, iTextW)
    p.sSub = t.sub and SunsetUI.Ellipsis(tostring(t.sub), FNT.M8, iTextW) or nil
    p.sTop = t.top and SunsetUI.Upper(t.top) or nil
    local iH = U.p9 * 2 + (t.bar and FontH("B12") or FontH("S1")) + U.p1 + (t.sub and FontH("M8") or 0)
    if t.top then iH = iH + FontH("B7") + U.p2 end
    if t.bar then iH = iH + U.p6 + R(0.4) + U.p4 + FontH("B7") end
    p:SetTall(math.max(iH, R(3.6)))
    p.Paint = PaintCard
    return p
end

local function PaintStats(self, w, h)
    local iGap = U.p6
    local iW = math.floor((w - iGap) / 2)
    for i = 1, 2 do
        local x = (i - 1) * (iW + iGap)
        draw.RoundedBox(U.listR, x, 0, iW, h, COL.Card)
        draw.SimpleText(self.tLabels[i], FNT.M7, x + U.p9, U.p7, COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(self.tValues[i], FNT.S1, x + U.p9, h - U.p7, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
end

-- Deux petites tuiles chiffrees cote a cote
local function AddStats(v, sL1, sV1, sL2, sV2)
    local p = v:Add("DPanel")
    p:Dock(TOP)
    p:DockMargin(0, 0, 0, U.p4)
    p:SetMouseInputEnabled(false)
    p:SetTall(U.p7 * 2 + FontH("M7") + FontH("S1") + U.p2)
    local iMax = math.floor((U.contentW - U.p6) / 2) - U.p9 * 2
    p.tLabels = { tostring(sL1), tostring(sL2) }
    p.tValues = { SunsetUI.Ellipsis(tostring(sV1), FNT.S1, iMax), SunsetUI.Ellipsis(tostring(sV2), FNT.S1, iMax) }
    p.Paint = PaintStats
    return p
end

-- ---------------------------------------------------------------------
-- Pellicule (partagee par Photos, X, Annonces, Darknet, Snap)

S.ph = S.ph or { list = {}, loaded = false, loading = false, uploading = false }

local function LoadPhotos(bForce)
    if S.ph.loading then return end
    if S.ph.loaded and not bForce then return end
    S.ph.loading = true
    Bridge.LoadPhotos()
end

local function PhotoById(iId)
    for _, p in ipairs(S.ph.list) do
        if tostring(p.id) == tostring(iId) then return p end
    end
end

local function OpenPhoto(iId)
    local p = PhotoById(iId)
    local sUrl = p and (IsHttp(p.remote) and p.remote or (IsHttp(p.url) and p.url or nil))
    if sUrl then gui.OpenURL(sUrl) return end
    -- pas de lien web en main : on le demande (cl_phone_lua.lua l'ouvrira)
    K.ACT.OpenPhoto(tostring(iId))
end

-- Choix d'une photo : une ligne par photo (aucune miniature chargee)
local function FillPhotoPick(v, fcPick, sNone)
    -- SUNSET 22/12/2026 : sans forcer. Sans aucune photo, la demande repartait a chaque dessin et
    -- l'ecran restait sur « Chargement... ». Les nouvelles photos arrivent toutes seules (SP.photo).
    LoadPhotos()
    AddSpace(v, U.p2)
    local vList = AddList(v)
    if sNone then AddRow(vList, { glyph = "x", title = sNone, onClick = function() fcPick(0) end }) end
    for _, p in ipairs(S.ph.list) do
        local iId = p.id
        AddRow(vList, { glyph = "image", title = "Photo du " .. FmtDate(p.taken), onClick = function() fcPick(iId) end })
    end
    if #S.ph.list == 0 then
        AddListText(vList, S.ph.loading and "Chargement..." or "Aucune photo. Prenez-en une avec l'app Caméra.")
    end
    AddSpace(v, U.p10)
end

-- Ligne "photo jointe" d'un formulaire : choisir / retirer
local function AddPhotoLine(v, iPhoto, fcPick, fcRemove)
    local vList = AddList(v)
    if (tonumber(iPhoto) or 0) > 0 then
        local p = PhotoById(iPhoto)
        AddRow(vList, { glyph = "image", title = p and ("Photo du " .. FmtDate(p.taken)) or "Photo jointe", sub = "Appuyez pour la voir",
            action = "Retirer", onAction = fcRemove, onClick = function() OpenPhoto(iPhoto) end })
    else
        AddRow(vList, { glyph = "image", title = "Ajouter une photo", titleCol = COL.Blue, chev = true, onClick = fcPick })
    end
    return vList
end

COL.TextSoft = COL.TextSoft or Color(255, 255, 255, 205)
COL.BarBg = COL.BarBg or Color(0, 0, 0, 80)

K.Money, K.Ago, K.FmtDate, K.IsHttp, K.OpenImage = Money, Ago, FmtDate, IsHttp, OpenImage
K.AddChips, K.AddFields, K.AddArea, K.AddChatBar, K.AddBubble = AddChips, AddFields, AddArea, AddChatBar, AddBubble
K.AddCard, K.AddStats = AddCard, AddStats
K.LoadPhotos, K.PhotoById, K.OpenPhoto, K.FillPhotoPick, K.AddPhotoLine = LoadPhotos, PhotoById, OpenPhoto, FillPhotoPick, AddPhotoLine

-- =====================================================================
-- App Photos

SCREENS.photos = function(ctx)
    LoadPhotos()
    local tSub = S.sub
    if tSub and tSub.name == "view" then
        local p = PhotoById(tSub.param)
        if not p then
            S.sub = nil
            LP.Render(true)
            return
        end
        local iId = p.id
        Header(ctx, FmtDate(p.taken), { back = "Photos" })
        Scroll(ctx, function(v)
            AddSpace(v, U.p6)
            AddText(v, "En 32 bits, les photos s'ouvrent dans le navigateur Steam pour ménager la mémoire du jeu.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p6, U.p2)
            AddButton(v, "Voir la photo", "blue", function() OpenPhoto(iId) end)
            AddActions(v, {
                { icon = "send",  label = "Envoyer",   fc = function() S.sub = { name = "sendto", param = iId } LP.Render() end },
                { icon = "trash", label = "Supprimer", red = true, fc = function()
                    LP.Alert({ title = "Supprimer cette photo ?", text = "Elle sera aussi retirée du salon Discord.", ok = "Supprimer", danger = true, cb = function()
                        Bridge.DeletePhoto(tostring(iId))
                    end })
                end },
            })
        end)
        return
    end

    if tSub and tSub.name == "sendto" then
        local iId = tSub.param
        local function SendTo(sNum)
            Bridge.SendSMS(sNum, "[photo:" .. tostring(iId) .. "]")
            K.ACT.OpenConv(sNum)
        end
        Header(ctx, "Envoyer à...", { back = "Annuler", onBack = function() S.sub = { name = "view", param = iId } LP.Render() end })
        Scroll(ctx, function(v)
            AddSpace(v, U.p2)
            local vList = AddList(v)
            AddRow(vList, { glyph = "phone", title = "Saisir un numéro", titleCol = COL.Blue, onClick = function()
                LP.Alert({ title = "Envoyer à", text = "Numéro à " .. K.NumLen() .. " chiffres", input = "06 12 34 56 78", max = K.NumLen() + 4, phone = true, ok = "Envoyer", cb = SendTo })
            end })
            if #S.contacts > 0 then
                AddSection(v, "Contacts")
                vList = AddList(v)
                for _, c in ipairs(S.contacts) do
                    local sNum = c.number
                    AddRow(vList, { avatar = c.name, title = c.name, sub = ShowNum(sNum), onClick = function() SendTo(sNum) end })
                end
            end
            AddSpace(v, U.p10)
        end)
        return
    end

    Header(ctx, "Photos", { action = "Caméra", onAction = function() Bridge.Camera() end })
    Scroll(ctx, function(v)
        AddActions(v, {
            { icon = "image", label = "Photo",  fc = function() Bridge.Camera() end },
            { icon = "user",  label = "Selfie", fc = function() Bridge.Camera("1") end },
        })
        if S.ph.uploading then
            local vUp = AddList(v)
            AddRow(vUp, { glyph = "refresh", title = "Envoi de la photo...", titleCol = COL.Grey })
            AddSpace(v, U.p8)
        end
        if S.ph.loading and not S.ph.loaded then AddEmpty(v, nil, "Chargement...") return end
        if #S.ph.list == 0 then
            if not S.ph.uploading then AddEmpty(v, "image", "Aucune photo", "Prenez-en une avec les boutons ci-dessus.", R(1.5)) end
            return
        end
        AddSection(v, #S.ph.list .. " photo" .. (#S.ph.list > 1 and "s" or ""))
        local vList = AddList(v)
        for _, p in ipairs(S.ph.list) do
            local iId = p.id
            AddRow(vList, { glyph = "image", title = FmtDate(p.taken), chev = true, onClick = function() S.sub = { name = "view", param = iId } LP.Render() end })
        end
        AddSpace(v, U.p10)
    end)
end

function SP.photos(d)
    S.ph.list = (istable(d) and istable(d.list)) and d.list or {}
    S.ph.loaded, S.ph.loading = true, false
    LP.Render()
end

local fcBasePhoto = SP.photo
function SP.photo(d)
    S.ph.uploading = false
    if istable(d) and istable(d.photo) then table.insert(S.ph.list, 1, d.photo) end
    if fcBasePhoto then fcBasePhoto(d) end
    LP.Render()
end

local fcBaseUploading = SP.uploading
function SP.uploading(d)
    S.ph.uploading = istable(d) and d.on == true
    if fcBaseUploading then fcBaseUploading(d) end
    if S.app == "photos" then LP.Render() end
end

function SP.photoDeleted(d)
    if not istable(d) then return end
    for i = #S.ph.list, 1, -1 do
        if tostring(S.ph.list[i].id) == tostring(d.id) then table.remove(S.ph.list, i) end
    end
    if S.app == "photos" and S.sub and tostring(S.sub.param) == tostring(d.id) then S.sub = nil end
    LP.Render()
end

local fcBasePhotoUrl = SP.photoUrl
function SP.photoUrl(d)
    if istable(d) then
        local p = PhotoById(d.id)
        if p then
            p.url = d.url
            if d.remote then p.remote = d.remote end
        end
    end
    if fcBasePhotoUrl then fcBasePhotoUrl(d) end
end

-- =====================================================================
-- App X

S.x = S.x or { me = nil, mySteam = nil, staff = false, cert = false, view = "home", list = {}, trends = {}, notifs = {},
    thread = nil, target = nil, query = "", loading = false, draft = "", pickPhoto = 0, followed = false,
    setupHandle = "", setupName = "", setupPhoto = 0, asked = false, badge = 0, err = nil }
local X = S.x

-- Le serveur ignore une demande trop rapprochee : sans reponse en 1,5 s on redemande (3 fois)
local function XLoad(sView, vParam)
    X.loading = true
    local iTries = 0
    local function Send()
        if sView == "thread" then Bridge.XThread(tostring(vParam)) return end
        Bridge.XFeed(sView, vParam == nil and "" or tostring(vParam))
    end
    Send()
    timer.Create("SunsetPhone:LuaXRetry", 1.5, 3, function()
        iTries = iTries + 1
        if not X.loading or S.app ~= "x" then timer.Remove("SunsetPhone:LuaXRetry") return end
        Send()
    end)
end

local function XApplyToggle(p, d)
    if d.what == "like" then
        p.liked = d.on
        p.likes = (tonumber(p.likes) or 0) + (d.on and 1 or -1)
    else
        p.reposted = d.on
        p.reposts = (tonumber(p.reposts) or 0) + (d.on and 1 or -1)
    end
end

function SP.x(d)
    if not istable(d) then return end
    if d.kind == "profile" then
        X.cert = d.cert == true
        X.me = istable(d.user) and d.user or nil
        X.mySteam = d.steam or X.mySteam
        X.staff = d.staff == true
        X.loading = false
        if S.sub and S.sub.name == "xedit" then S.sub = nil end
        if S.app == "x" then LP.Render(true) end
        return
    end
    if d.kind == "modinfo" then
        local sSteam = tostring(d.steam or "")
        LP.Alert({
            title = "Auteur de la publication",
            text = "Joueur : " .. tostring(d.nick or "") .. "\nCompte X : @" .. tostring(d.handle or "") .. " · " .. tostring(d.name or "")
                .. "\nSteamID : " .. sSteam .. "\nMétier : " .. tostring(d.job or "") .. "\nPublié : " .. FmtDate(d.time),
            ok = "Copier le SteamID", cancelLabel = "Fermer",
            cb = function() K.ACT.Copy(sSteam) end,
        })
        return
    end
    if d.kind == "badge" then
        X.badge = tonumber(d.n) or 0
        LP.UpdateBadges() -- SUNSET PERF 22/12/2026 : pastilles lues a chaque dessin, rien a reconstruire
        return
    end
    if d.kind == "profile_error" then
        if IsValid(LP.vAlert) then LP.AlertError(d.error) return end
        X.err = tostring(d.error or "Impossible.")
        if S.app == "x" then LP.Render(true) end
        return
    end
    if d.kind == "feed" then
        X.loading = false
        X.list = istable(d.list) and d.list or {}
        if d.query ~= nil then X.query = tostring(d.query) end
        if d.target then X.target = d.target end
    elseif d.kind == "trends" then
        X.loading = false
        X.trends = istable(d.list) and d.list or {}
    elseif d.kind == "notifs" then
        X.loading = false
        X.notifs = istable(d.list) and d.list or {}
        X.badge = 0
        K.DropNotifs(function(t) return t.app == "x" end)
    elseif d.kind == "thread" then
        X.loading = false
        X.thread = { post = d.post, list = istable(d.list) and d.list or {} }
    elseif d.kind == "image" then
        local function Fix(p) if istable(p) and tostring(p.id) == tostring(d.id) then p.photo_url = d.url end end
        for _, p in ipairs(X.list) do Fix(p) end
        if X.thread then
            Fix(X.thread.post)
            for _, p in ipairs(X.thread.list) do Fix(p) end
        end
        return
    elseif d.kind == "posted" then
        X.draft, X.pickPhoto = "", 0
        LP.CloseAlert()
        if (tonumber(d.reply_to) or 0) > 0 and X.thread then
            S.sub = { name = "xthread" }
            XLoad("thread", X.thread.post.id)
        else
            S.sub = nil
            XLoad(X.view)
        end
        if S.app == "x" then LP.Render(true) end
        return
    elseif d.kind == "toggled" then
        for _, p in ipairs(X.list) do if p.id == d.id then XApplyToggle(p, d) end end
        if X.thread then
            if X.thread.post.id == d.id then XApplyToggle(X.thread.post, d) end
            for _, p in ipairs(X.thread.list) do if p.id == d.id then XApplyToggle(p, d) end end
        end
        return -- SUNSET PERF 22/12/2026 : compteur et couleur lus au dessin (PaintXAct), fil garde tel quel
    elseif d.kind == "followed" then
        X.followed = d.on == true
    elseif d.kind == "deleted" then
        XLoad(X.view)
        return
    else
        return
    end
    if S.app == "x" then LP.Render() end
end

local function XOpen(iId)
    iId = tonumber(iId) or 0
    if iId <= 0 then return end
    X.thread = nil
    S.sub = { name = "xthread", param = iId }
    XLoad("thread", iId)
    LP.Render()
end

local function XMod(iId)
    LP.Alert({ title = "Modération", text = "Que voulez-vous faire ?", ok = "Voir l'auteur", cancelLabel = "Supprimer",
        cb = function() Bridge.XMod("info", tostring(iId)) end,
        onCancel = function()
            LP.Alert({ title = "Supprimer cette publication ?", text = "Action de modération, elle sera consignée.", ok = "Supprimer", danger = true,
                cb = function() Bridge.XMod("delete", tostring(iId)) end })
        end })
end

local function PaintXAct(self, w, h)
    local c = self.cOn and self.fcOn() and self.cOn or COL.Grey
    if self:IsHovered() and not (self.cOn and self.fcOn()) then c = COL.White end
    local iI = R(1)
    SunsetUI.DrawIcon(self.sIcon, 0, (h - iI) / 2, iI, c)
    local sChamp = self.sChamp
    if sChamp and self.tPost[sChamp] ~= self.nVu then -- j'aime / reposts : le nombre a change
        self.nVu = self.tPost[sChamp]
        self.sText = tostring(tonumber(self.nVu) or 0)
    end
    if self.sText then draw.SimpleText(self.sText, FNT.M7, iI + U.p4, h / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    return true
end

local function PaintXPost(self, w, h)
    if self:IsHovered() then draw.RoundedBox(U.p8, 0, 0, w, h - 1, COL.RowHover) end
    surface.SetDrawColor(COL.Sep)
    surface.DrawRect(0, h - 1, w, 1)
    local r = U.avRow / 2
    Circle(U.p2 + r, U.p8 + r, r, COL.Avatar)
    draw.SimpleText(self.sIni, FNT.B1, U.p2 + r, U.p8 + r, COL.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    local x = U.p2 + U.avRow + U.p7
    local y = U.p8
    local iNameW = draw.SimpleText(self.sName, FNT.S1, x, y, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    if self.bCert then
        local iC = R(0.85)
        SunsetUI.DrawIcon("shieldok", x + iNameW + U.p2, y + (FontH("S1") - iC) / 2, iC, COL.Blue)
        iNameW = iNameW + iC + U.p2
    end
    draw.SimpleText(self.sMeta, FNT.M8, x + iNameW + U.p4, y + FontH("S1") / 2, COL.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    y = y + FontH("S1") + U.p2
    local tLines = self.tLines
    for i = 1, #tLines do
        draw.SimpleText(tLines[i], FNT.M1, x, y + (i - 1) * U.bubLineH, COL.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    return true
end

-- Une publication X : avatar, nom, texte, photo (ouverte dans Steam), actions
local function AddXPost(v, p)
    local iX = U.p2 + U.avRow + U.p7
    local iTextW = U.contentW - iX - U.p2
    local tLines = (p.text and p.text ~= "") and WrapText(tostring(p.text), FNT.M1, iTextW) or {}
    local bPhoto = IsHttp(p.photo_url)
    local iActH = R(2)
    local iH = U.p8 + FontH("S1") + U.p2 + #tLines * U.bubLineH + (bPhoto and (R(2.3) + U.p4) or 0) + U.p4 + iActH + U.p4

    local vPost = v:Add("DButton")
    vPost:Dock(TOP)
    vPost:SetTall(iH)
    vPost:SetText("")
    vPost:SetCursor("hand")
    vPost.sIni = Initials(p.name)
    vPost.bCert = p.cert == true
    local iNameMax = math.floor(iTextW * 0.55)
    vPost.sName = SunsetUI.Ellipsis(tostring(p.name or "?"), FNT.S1, iNameMax)
    local iNameW = SunsetUI.TextSize(vPost.sName, FNT.S1) + (vPost.bCert and (R(0.85) + U.p2) or 0)
    vPost.sMeta = SunsetUI.Ellipsis("@" .. tostring(p.handle or "") .. " · " .. Ago(p.time), FNT.M8, math.max(10, iTextW - iNameW - U.p4 - R(3)))
    vPost.tLines = tLines
    vPost.DoClick = function() LP.Blur() XOpen(p.id) end
    vPost.Paint = PaintXPost

    local y = U.p8 + FontH("S1") + U.p2 + #tLines * U.bubLineH + U.p4
    if bPhoto then
        local b = vPost:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b:SetPos(iX, y)
        b:SetSize(R(9), R(2.3))
        b.DoClick = function() OpenImage(p.photo_url) end
        function b:Paint(w, h)
            draw.RoundedBox(U.p8, 0, 0, w, h, self:IsHovered() and COL.Card2 or COL.Card)
            local iI = R(1.1)
            SunsetUI.DrawIcon("image", U.p7, (h - iI) / 2, iI, COL.Blue)
            draw.SimpleText("Voir la photo", FNT.M8, U.p7 + iI + U.p4, h / 2, COL.Blue, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return true
        end
        y = y + R(2.3) + U.p4
    end

    local function Act(sIcon, sText, x, fcClick, cOn, fcOn)
        local b = vPost:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b:SetPos(x, y)
        b:SetSize(R(4), iActH)
        b.sIcon, b.sText, b.cOn, b.fcOn, b.tPost = sIcon, sText, cOn, fcOn, p
        b.DoClick = function() LP.Blur() fcClick() end
        b.Paint = PaintXAct
        return b
    end
    local iId = p.id
    Act("msg", tostring(tonumber(p.replies) or 0), iX, function()
        X.draft = ""
        X.replyHandle = p.handle
        S.sub = { name = "xcompose", param = tonumber(iId) or 0 }
        LP.Render()
    end)
    Act("refresh", tostring(tonumber(p.reposts) or 0), iX + R(4.6), function() Bridge.XAction("repost", tostring(iId)) end, COL_RT, function() return p.reposted == true end).sChamp = "reposts"
    Act("heart", tostring(tonumber(p.likes) or 0), iX + R(9.2), function() Bridge.XAction("like", tostring(iId)) end, COL_PINK, function() return p.liked == true end).sChamp = "likes"
    local xr = U.contentW - R(2)
    if p.author ~= nil and p.author == X.mySteam then
        Act("trash", nil, xr, function()
            LP.Alert({ title = "Supprimer cette publication ?", ok = "Supprimer", danger = true, cb = function() Bridge.XAction("delete", tostring(iId)) end })
        end):SetWide(R(1.6))
        xr = xr - R(2.2)
    end
    if X.staff then
        Act("shield", nil, xr, function() XMod(iId) end):SetWide(R(1.6))
    end
    return vPost
end

local XT = {
    { id = "home",   name = "Accueil",       icon = "home" },
    { id = "search", name = "Rechercher",    icon = "search" },
    { id = "notifs", name = "Notifications", icon = "bell", badge = function() return (X.badge or 0) > 0 and (X.badge > 9 and "9+" or tostring(X.badge)) or nil end },
    { id = "me",     name = "Profil",        icon = "user" },
}

local function XPickTab(sId)
    X.view = sId
    X.list = {}
    S.sub = nil
    if sId == "search" then
        X.query = ""
        XLoad("search", "")
    elseif sId == "notifs" then
        XLoad("notifs")
    elseif sId == "me" then
        X.target = nil
        XLoad("profile", "")
    else
        XLoad("home")
    end
    LP.Render(true)
end

-- Creation ou modification du compte (X ou Snap)
local function SetupForm(ctx, t)
    ctx.bNoRefill = true
    Scroll(ctx, function(v)
        AddHero(v, Trim(t.state.setupName) ~= "" and t.state.setupName or S.me.name, t.subtitle)
        local vList = AddList(v)
        local p = PhotoById(t.state.setupPhoto)
        AddRow(vList, { glyph = "image", title = (tonumber(t.state.setupPhoto) or 0) > 0 and ("Photo du " .. (p and FmtDate(p.taken) or "...")) or "Choisir une photo de profil",
            titleCol = COL.Blue, chev = true, onClick = t.onPickPhoto })
        AddSpace(v, U.p8)
        local tEntries = AddFields(v, {
            { label = "@", placeholder = t.handleHint, max = 15, value = t.state.setupHandle },
            { label = "Nom", placeholder = "Nom affiché", max = 24, value = t.state.setupName ~= "" and t.state.setupName or S.me.name },
        }, R(4))
        local vHandle, vName = tEntries[1], tEntries[2]
        -- identifiant : minuscules, chiffres et _ seulement
        vHandle.OnChange = function(self, sValue)
            if self.bFormatting then return end
            local sClean = string.lower(sValue):gsub("[^a-z0-9_]", "")
            t.state.setupHandle = sClean
            if sClean ~= sValue then
                self.bFormatting = true
                self.vEntry:SetText(sClean)
                self.vEntry:SetCaretPos(#sClean)
                self.bFormatting = false
            end
        end
        vName.OnChange = function(_, sValue) t.state.setupName = sValue end
        if t.state.err then AddText(v, t.state.err, FNT.M8, COL.Red, TEXT_ALIGN_LEFT, U.p5, 0, U.p9) end
        AddSpace(v, U.p8)
        AddButton(v, t.button, "blue", function()
            local sHandle = Trim(t.state.setupHandle)
            if #sHandle < 3 then
                t.state.err = t.shortError
                LP.Render(true)
                return
            end
            t.state.err = nil
            local sName = Trim(t.state.setupName)
            if sName == "" then sName = S.me.name end
            t.onSave(sHandle, sName, tostring(t.state.setupPhoto or 0))
        end)
        AddSpace(v, U.p10)
    end)
end

SCREENS.x = function(ctx)
    local tSub = S.sub
    if not X.me then
        if not X.loading and not X.asked then
            X.asked = true
            XLoad("home")
        end
        if tSub and tSub.name == "xavatar" then
            Header(ctx, "Photo de profil", { back = "Retour" })
            Scroll(ctx, function(v) FillPhotoPick(v, function(iId) X.setupPhoto = iId S.sub = nil LP.Render() end, "Aucune photo") end)
            return
        end
        Header(ctx, "X")
        SetupForm(ctx, { state = X, subtitle = "Bienvenue sur X", handleHint = "identifiant", button = "Créer mon compte",
            shortError = "L'identifiant fait au moins 3 caractères.",
            onPickPhoto = function() S.sub = { name = "xavatar" } LP.Render() end,
            onSave = function(h, n, ph) Bridge.XProfile(h, n, ph) end })
        return
    end

    if tSub and (tSub.name == "xpick" or tSub.name == "xavatar") then
        local bAvatar = tSub.name == "xavatar"
        Header(ctx, bAvatar and "Photo de profil" or "Photo", { back = "Retour" })
        Scroll(ctx, function(v)
            FillPhotoPick(v, function(iId)
                if bAvatar then
                    X.setupPhoto = iId
                    S.sub = { name = "xedit" }
                else
                    X.pickPhoto = iId
                    S.sub = { name = "xcompose", param = X.composeReply or 0 }
                end
                LP.Render()
            end, bAvatar and "Aucune photo" or nil)
        end)
        return
    end

    if tSub and tSub.name == "xcompose" then
        local iReply = tonumber(tSub.param) or 0
        X.composeReply = iReply
        Header(ctx, iReply > 0 and "Répondre" or "Publier", { back = "Annuler" })
        ctx.bNoRefill = true
        Scroll(ctx, function(v)
            AddSpace(v, U.p2)
            if iReply > 0 and X.replyHandle then AddText(v, "En réponse à @" .. tostring(X.replyHandle), FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p4, U.p2) end
            local vText = AddArea(v, "Quoi de neuf ?", 280, X.draft, R(8), function(s) X.draft = s end)
            FocusLater(vText)
            AddSpace(v, U.p6)
            AddPhotoLine(v, X.pickPhoto, function() S.sub = { name = "xpick" } LP.Render() end, function() X.pickPhoto = 0 LP.Render(true) end)
            AddSpace(v, U.p8)
            AddButton(v, "Publier", "blue", function()
                local sText = Trim(X.draft)
                if sText == "" and (tonumber(X.pickPhoto) or 0) == 0 then return end
                Bridge.XPost(sText, tostring(X.pickPhoto or 0), tostring(iReply))
            end)
            AddText(v, "280 caractères au maximum. Votre identifiant est visible de tous.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p6, 0, U.p2)
        end)
        return
    end

    if tSub and tSub.name == "xedit" then
        Header(ctx, "Mon profil", { back = "Retour" })
        if X.setupHandle == "" then X.setupHandle = tostring(X.me.handle or "") end
        if X.setupName == "" then X.setupName = tostring(X.me.name or "") end
        SetupForm(ctx, { state = X, subtitle = "@" .. tostring(X.me.handle or ""), handleHint = "identifiant", button = "Enregistrer",
            shortError = "L'identifiant fait au moins 3 caractères.",
            onPickPhoto = function() S.sub = { name = "xavatar" } LP.Render() end,
            onSave = function(h, n, ph) Bridge.XProfile(h, n, ph) end })
        return
    end

    if tSub and tSub.name == "xthread" then
        Header(ctx, "Publication", { back = "Retour" })
        Scroll(ctx, function(v)
            if not X.thread or not istable(X.thread.post) then AddEmpty(v, nil, "Chargement...") return end
            AddXPost(v, X.thread.post)
            AddSection(v, "Réponses")
            if #X.thread.list == 0 then AddEmpty(v, nil, "Aucune réponse", nil, R(1)) end
            for _, p in ipairs(X.thread.list) do AddXPost(v, p) end
            AddSpace(v, U.p10)
        end)
        return
    end

    local sView = X.view or "home"
    local sTab = (sView == "following") and "home" or sView
    if sView == "search" then
        Header(ctx, "Rechercher")
        local vBar = ctx.vApp:Add("DPanel")
        vBar:Dock(TOP)
        vBar:SetTall(R(3.4))
        vBar:DockPadding(U.p10, U.p2, U.p10, U.p8)
        vBar.Paint = NoPaint
        local vQ = MakeEntry(vBar, { placeholder = "Rechercher sur X (Entrée)", max = 40, value = X.query or "", icon = "search", bg = COL.Card })
        vQ:Dock(FILL)
        vQ.OnEnter = function(_, sValue)
            X.query = Trim(sValue)
            XLoad("search", X.query)
        end
    elseif sView == "notifs" then
        Header(ctx, "Notifications")
    elseif sView == "me" then
        Header(ctx, "Profil")
    else
        Header(ctx, "X", { icon = "plus", onAction = function()
            X.draft = ""
            S.sub = { name = "xcompose", param = 0 }
            LP.Render()
        end })
    end
    Tabs(ctx, XT, sTab, XPickTab)

    Scroll(ctx, function(v)
        if sView == "search" then
            if X.query ~= "" then
                if #X.list == 0 then AddEmpty(v, nil, X.loading and "Recherche..." or ("Aucun résultat pour « " .. X.query .. " »"), nil, R(2)) end
                for _, p in ipairs(X.list) do AddXPost(v, p) end
            else
                AddSection(v, "Tendances")
                if #X.trends == 0 then AddEmpty(v, nil, "Pas encore de tendance.", nil, R(1.5)) return end
                local vList = AddList(v)
                for _, t in ipairs(X.trends) do
                    local sTag = "#" .. tostring(t.tag)
                    local n = tonumber(t.n) or 0
                    AddRow(vList, { title = sTag, titleCol = COL.Blue, sub = n .. " publication" .. (n > 1 and "s" or ""), onClick = function()
                        X.query = sTag
                        XLoad("search", sTag)
                        LP.Render(true)
                    end })
                end
            end
        elseif sView == "notifs" then
            if #X.notifs == 0 then AddEmpty(v, "bell", X.loading and "Chargement..." or "Aucune notification") return end
            local tLabel = { like = "a aimé votre publication", repost = "a reposté votre publication", reply = "a répondu à votre publication", follow = "a commencé à vous suivre" }
            local tIcon = { like = "heart", repost = "refresh", reply = "msg", follow = "userplus" }
            local tCol = { like = COL_PINK, repost = COL_RT, reply = COL.Blue, follow = COL.Blue }
            AddSpace(v, U.p2)
            local vList = AddList(v)
            for _, n in ipairs(X.notifs) do
                local iPost = n.post
                AddRow(vList, { glyph = tIcon[n.kind] or "bell", glyphCol = tCol[n.kind] or COL.White,
                    title = tostring(n.name or "?") .. " " .. (tLabel[n.kind] or ""), sub = (n.text and n.text ~= "") and tostring(n.text) or Ago(n.time),
                    onClick = (tonumber(iPost) or 0) > 0 and function() XOpen(iPost) end or nil })
            end
        elseif sView == "me" then
            local bMe = not X.target or X.target == X.mySteam
            local tFirst = X.list[1]
            local sName = bMe and tostring(X.me.name or "") or tostring(tFirst and tFirst.name or "?")
            local sHandle = bMe and tostring(X.me.handle or "") or tostring(tFirst and tFirst.handle or "?")
            AddHero(v, sName, "@" .. sHandle .. ((bMe and X.cert) and " · certifié" or ""))
            if bMe then
                AddButton(v, "Modifier le profil", "grey", function()
                    X.setupHandle, X.setupName, X.setupPhoto = "", "", 0
                    S.sub = { name = "xedit" }
                    LP.Render()
                end)
            else
                local sTarget = X.target
                AddButton(v, X.followed and "Abonné" or "Suivre", X.followed and "grey" or "blue", function() Bridge.XAction("follow", tostring(sTarget)) end)
            end
            AddSpace(v, U.p8)
            if #X.list == 0 then AddEmpty(v, nil, X.loading and "Chargement..." or "Aucune publication", nil, R(1)) end
            for _, p in ipairs(X.list) do AddXPost(v, p) end
        else
            AddChips(v, { { id = "home", name = "Tout" }, { id = "following", name = "Suivi(e)s" } }, sView, function(sId)
                X.view = sId
                X.list = {}
                XLoad(sId)
                LP.Render(true)
            end)
            if #X.list == 0 then
                AddEmpty(v, nil, X.loading and "Chargement..." or (sView == "following" and "Suivez des comptes pour voir leurs publications." or "Aucune publication pour le moment."), nil, R(2))
            end
            for _, p in ipairs(X.list) do AddXPost(v, p) end
        end
        AddSpace(v, U.p10)
    end)
end

-- =====================================================================
-- App Snap

S.sn = S.sn or { me = nil, mySteam = nil, cert = false, friends = {}, requests = {}, chat = nil, target = nil, loaded = false,
    capturing = false, ready = false, pick = {}, setupHandle = "", setupName = "", setupPhoto = 0, listAt = 0, err = nil }
local N = S.sn

local function SnRestoreLeft(f) return math.floor((tonumber(f.restoreIn) or 0) - (RealTime() - (N.listAt or RealTime()))) end
local function SnCanRestore(f) return (tonumber(f.lost) or 0) > 0 and SnRestoreLeft(f) > 0 end
local function SnLeft(s)
    s = math.max(0, s or 0)
    local h, m = math.floor(s / 3600), math.floor((s % 3600) / 60)
    return h > 0 and (h .. " h " .. string.format("%02d", m)) or (m .. " min")
end

local function SnFriend(sSteam)
    for _, f in ipairs(N.friends) do if f.steam == sSteam then return f end end
end

function SP.snap(d)
    if not istable(d) then return end
    if d.kind == "profile" then
        N.cert = d.cert == true
        N.me = istable(d.user) and d.user or nil
        N.mySteam = d.steam or N.mySteam
        if S.sub and S.sub.name == "snedit" then S.sub = nil end
        if S.app == "snap" then LP.Render(true) end
        return
    end
    if d.kind == "profile_error" then
        if IsValid(LP.vAlert) then LP.AlertError(d.error) return end
        N.err = tostring(d.error or "Impossible.")
        if S.app == "snap" then LP.Render(true) end
        return
    end
    if d.kind == "friend_error" then
        if IsValid(LP.vAlert) then LP.AlertError(d.error) else LP.Alert({ title = "Snap", text = tostring(d.error or ""), cancel = false }) end
        return
    end
    if d.kind == "restored" then
        LP.ShowBanner("snap", "Snap", "Flammes rallumées : " .. tostring(d.streak or 0) .. " jours")
        return
    end
    if d.kind == "list" then
        N.friends = istable(d.friends) and d.friends or {}
        N.requests = istable(d.requests) and d.requests or {}
        N.loaded = true
        N.listAt = RealTime()
        if IsValid(LP.vAlert) and LP.tAlert and LP.tAlert.bSnapAdd then LP.CloseAlert() end
    elseif d.kind == "chat" then
        N.chat = { target = d.target, list = istable(d.list) and d.list or {} }
        K.DropNotifs(function(t) return t.app == "snap" and istable(t.target) and istable(t.target.sub) and t.target.sub.param == d.target end)
    elseif d.kind == "captured" then
        N.capturing = false
        N.ready = true
        S.app = "snap"
        S.sub = { name = "snsend" }
    elseif d.kind == "capture_error" then
        N.capturing = false
        LP.Alert({ title = "Snap", text = tostring(d.error or "Envoi impossible."), cancel = false })
    elseif d.kind == "sent" then
        N.ready = false
        N.pick = {}
        if S.app == "snap" then S.sub = nil end
        local n = tonumber(d.n) or 0
        LP.ShowBanner("snap", "Snap", "Envoyé à " .. n .. " ami" .. (n > 1 and "s" or ""))
    elseif d.kind == "open" then
        -- un snap ne se regarde qu'une fois : il s'ouvre dans le navigateur Steam
        if not IsHttp(d.url) then
            LP.Alert({ title = "Snap", text = "Cette photo a déjà été vue.", cancel = false })
        else
            gui.OpenURL(d.url)
        end
        if N.chat and N.chat.target then
            local sTarget = N.chat.target
            timer.Simple(1, function() Bridge.SnapChat(sTarget) end)
        end
        return
    else
        return
    end
    if S.app == "snap" then LP.Render() end
end

function SP.snapCapturing()
    N.capturing = true
    if S.app == "snap" then LP.Render(true) end
end

-- Badge de l'accueil : demandes + messages non lus
local fcBaseBadges = LP.UpdateBadges
function LP.UpdateBadges()
    fcBaseBadges()
    local n = #N.requests
    for _, f in ipairs(N.friends) do n = n + (tonumber(f.unread) or 0) end
    LP.tBadges.snap = n > 0 and (n > 99 and "99+" or tostring(n)) or nil
    local nx = tonumber(X.badge) or 0
    LP.tBadges.x = nx > 0 and (nx > 99 and "99+" or tostring(nx)) or nil
end

local function SnChat(sSteam)
    N.target = sSteam
    N.chat = nil
    S.sub = { name = "snchat", param = sSteam }
    Bridge.SnapChat(sSteam)
    LP.Render()
end

SCREENS.snap = function(ctx)
    local tSub = S.sub
    if tSub and tSub.name == "snavatar" then
        Header(ctx, "Photo de profil", { back = "Retour" })
        Scroll(ctx, function(v)
            FillPhotoPick(v, function(iId)
                N.setupPhoto = iId
                S.sub = N.me and { name = "snedit" } or nil
                LP.Render()
            end, "Aucune photo")
        end)
        return
    end

    if not N.me then
        if not N.loaded then
            N.loaded = true
            Bridge.SnapList()
        end
        Header(ctx, "Snap")
        SetupForm(ctx, { state = N, subtitle = "Bienvenue sur Snap", handleHint = "pseudo", button = "Créer mon compte",
            shortError = "Le pseudo fait au moins 3 caractères.",
            onPickPhoto = function() S.sub = { name = "snavatar" } LP.Render() end,
            onSave = function(h, n, ph) Bridge.SnapProfile(h, n, ph) end })
        return
    end

    if tSub and tSub.name == "snedit" then
        Header(ctx, "Mon profil", { back = "Retour" })
        if N.setupHandle == "" then N.setupHandle = tostring(N.me.handle or "") end
        if N.setupName == "" then N.setupName = tostring(N.me.name or "") end
        SetupForm(ctx, { state = N, subtitle = "@" .. tostring(N.me.handle or ""), handleHint = "pseudo", button = "Enregistrer",
            shortError = "Le pseudo fait au moins 3 caractères.",
            onPickPhoto = function() S.sub = { name = "snavatar" } LP.Render() end,
            onSave = function(h, n, ph) Bridge.SnapProfile(h, n, ph) end })
        return
    end

    if tSub and tSub.name == "snsend" then
        Header(ctx, "Envoyer à...", { back = "Annuler" })
        Scroll(ctx, function(v)
            AddText(v, "À qui envoyer ce snap ?", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p2, U.p8, U.p2)
            if #N.friends == 0 then AddEmpty(v, "users", "Aucun ami", "Ajoutez d'abord des amis.", R(1)) return end
            local vList = AddList(v)
            for _, f in ipairs(N.friends) do
                local sSteam = f.steam
                local iStreak = tonumber(f.streak) or 0
                AddRow(vList, { avatar = f.name, title = f.name, sub = "@" .. tostring(f.handle or "") .. (iStreak > 0 and (" · " .. iStreak .. " j de flammes") or ""),
                    switch = function() return N.pick[sSteam] == true end,
                    onClick = function() N.pick[sSteam] = (not N.pick[sSteam]) or nil end })
            end
            AddSpace(v, U.p8)
            AddButton(v, "Envoyer", "blue", function()
                local tIds = {}
                for sSteam in pairs(N.pick) do tIds[#tIds + 1] = sSteam end
                if #tIds == 0 then LP.Alert({ title = "Snap", text = "Choisissez au moins un ami.", cancel = false }) return end
                Bridge.SnapSend("snap", table.concat(tIds, ","), "")
            end)
            AddSpace(v, U.p10)
        end)
        return
    end

    if tSub and tSub.name == "snchat" then
        local sTarget = tostring(tSub.param or N.target or "")
        local f = SnFriend(sTarget)
        Header(ctx, f and f.name or "@?", { back = "Snap", icon = "image", onAction = function() Bridge.SnapCamera() end })
        local vEntry = AddChatBar(ctx, { placeholder = "Message", max = 200, onSend = function(sText)
            Bridge.SnapSend("text", sTarget, sText)
            timer.Simple(0.4, function() Bridge.SnapChat(sTarget) end)
        end })
        ctx.bStickBottom = true
        Scroll(ctx, function(v)
            AddSpace(v, U.p6)
            local tList = (N.chat and N.chat.target == sTarget) and N.chat.list or {}
            if not N.chat then AddEmpty(v, nil, "Chargement...", nil, R(2)) return end
            if #tList == 0 then AddEmpty(v, "image", "Rien pour le moment", "Envoyez le premier snap.", R(2)) end
            for _, m in ipairs(tList) do
                if m.kind == "photo" then
                    local bDone = m.opened or m.mine
                    local sText = m.mine and (m.opened and "Ouvert" or "Envoyé") or (m.opened and "Ouvert" or "Appuyez pour voir")
                    local iId = m.id
                    AddBubble(v, { text = sText, mine = m.mine, time = m.time, icon = "image", bg = (not bDone) and COL.Red or nil,
                        onClick = (not bDone) and function() Bridge.SnapOpen(tostring(iId)) end or nil })
                else
                    AddBubble(v, { text = m.text, mine = m.mine, time = m.time })
                end
            end
            AddSpace(v, U.p10)
        end)
        ctx.vScroll.iWait = 2
        ctx.vScroll.bToBottom = true
        FocusLater(vEntry)
        return
    end

    if not N.loaded then
        N.loaded = true
        Bridge.SnapList()
    end
    Header(ctx, "Snap", { action = "+ Ami", onAction = function()
        LP.Alert({ title = "Ajouter un ami", text = "Entrez son pseudo Snap.", input = "pseudo", max = 15, ok = "Ajouter", keepOpen = true, bSnapAdd = true,
            validate = function(s) return #(tostring(s):gsub("[^%w_]", "")) < 3 and "Pseudo trop court." or nil end,
            cb = function(s) Bridge.SnapFriend("add", tostring(s)) timer.Simple(0.6, function() if LP.tAlert and LP.tAlert.bSnapAdd and not LP.sAlertErr then LP.CloseAlert() end end) end })
    end })
    local vBottom = ctx.vApp:Add("DPanel")
    vBottom:Dock(BOTTOM)
    vBottom:SetTall(U.btnH + U.p4 + U.homeZone)
    vBottom:DockPadding(U.p10, U.p4, U.p10, U.homeZone)
    vBottom.Paint = NoPaint
    ctx.bBottom = true
    AddButton(vBottom, N.capturing and "Envoi de la photo..." or "Prendre un snap", "blue", function() Bridge.SnapCamera() end)

    Scroll(ctx, function(v)
        AddSpace(v, U.p2)
        local vMe = AddList(v)
        AddRow(vMe, { avatar = N.me.name, avatarCol = COL.AvatarMe, title = tostring(N.me.name or "") .. (N.cert and " (certifié)" or ""), sub = "@" .. tostring(N.me.handle or "") .. " · modifier mon profil", chev = true,
            onClick = function()
                N.setupHandle, N.setupName, N.setupPhoto = "", "", 0
                S.sub = { name = "snedit" }
                LP.Render()
            end })

        if #N.requests > 0 then
            AddSection(v, "Demandes reçues")
            local vReq = AddList(v)
            for _, q in ipairs(N.requests) do
                local sSteam = q.steam
                AddRow(vReq, { avatar = q.name, title = q.name, sub = "@" .. tostring(q.handle or ""), action = "Accepter", onAction = function() Bridge.SnapFriend("accept", sSteam) end })
            end
        end

        if #N.friends == 0 then
            AddEmpty(v, "users", "Aucun ami pour l'instant", "Ajoutez vos amis avec « + Ami » et leur pseudo, puis envoyez-vous une photo chacun dans la journée : c'est comme ça que les flammes démarrent.", R(1.5))
            return
        end
        AddSection(v, "Mes amis (" .. #N.friends .. ")")
        local vList = AddList(v)
        for _, f in ipairs(N.friends) do
            local sSteam = f.steam
            local iUnread = tonumber(f.unread) or 0
            local iTexts = tonumber(f.utext) or 0
            local iPhotos = math.max(0, iUnread - iTexts)
            local sSub
            if iUnread > 0 then
                if iPhotos > 0 then
                    sSub = iPhotos .. " nouveau" .. (iPhotos > 1 and "x" or "") .. " snap" .. (iPhotos > 1 and "s" or "") .. (iTexts > 0 and (" · " .. iTexts .. " message" .. (iTexts > 1 and "s" or "")) or "")
                else
                    sSub = iTexts .. " nouveau" .. (iTexts > 1 and "x" or "") .. " message" .. (iTexts > 1 and "s" or "")
                end
            else
                sSub = (tonumber(f.last) or 0) > 0 and ("Vu il y a " .. Ago(f.last)) or ("@" .. tostring(f.handle or ""))
            end
            local iStreak = tonumber(f.streak) or 0
            local tRow = { avatar = f.name, title = f.name, sub = sSub, dot = iUnread > 0 and (iPhotos > 0 and COL.Red or COL.Blue) or false,
                onClick = function() SnChat(sSteam) end }
            if SnCanRestore(f) then
                tRow.action = "Rallumer"
                tRow.onAction = function()
                    local iLost, iPrice = tonumber(f.lost) or 0, tonumber(f.lostPrice) or 0
                    LP.Alert({ title = "Rallumer les flammes",
                        text = "Vos " .. iLost .. " jour" .. (iLost > 1 and "s" or "") .. " de flammes avec " .. tostring(f.name) .. " sont perdus. Rallumez-les pour vous deux contre "
                            .. iPrice .. " Suncoins. Il reste " .. SnLeft(SnRestoreLeft(f)) .. " pour le faire. Ensuite, envoyez-vous chacun un snap dans les 24 h.",
                        ok = "Payer " .. iPrice .. " Suncoins", cb = function() Bridge.SnapFriend("restore", sSteam) end })
                end
            elseif iStreak > 0 then
                tRow.right = iStreak .. " j"
                tRow.rightCol = COL.Orange
            end
            AddRow(vList, tRow)
        end
        AddText(v, "Les flammes : envoyez-vous un snap chacun dans la même journée pour faire monter le compteur.", FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p8, U.p10, U.p2)
    end)
end

-- =====================================================================
-- Annonces et Darknet (meme moteur)

local AD_CATS = {
    { id = "tous", name = "Tout" }, { id = "vehicule", name = "Véhicules" }, { id = "arme", name = "Armes" },
    { id = "immo", name = "Immobilier" }, { id = "objet", name = "Objets" }, { id = "service", name = "Services" },
    { id = "autre", name = "Autre" },
}
local DK_CATS = {
    { id = "tous", name = "Tout" }, { id = "dark_arme", name = "Armes" }, { id = "dark_drogue", name = "Drogues" },
    { id = "dark_service", name = "Services" }, { id = "dark_objet", name = "Objets volés" }, { id = "dark_autre", name = "Autre" },
}

local function CatName(tCats, sId)
    for _, t in ipairs(tCats) do if t.id == sId then return t.name end end
    return "Autre"
end

S.ad = S.ad or { list = {}, cat = "tous", query = "", loaded = false, loading = false, pickPhoto = 0, staff = false,
    draft = { title = "", text = "", price = "", cat = "objet" } }
S.dk = S.dk or { list = {}, cat = "tous", query = "", loaded = false, loading = false, pickPhoto = 0, staff = false, handle = "", name = "",
    draft = { title = "", text = "", price = "", cat = "dark_arme" }, taps = 0, tapT = 0 }
local AD, DK = S.ad, S.dk

local function AdLoad()
    AD.loading = true
    Bridge.Ads(AD.cat, AD.query)
end

local function DkLoad()
    DK.loading = true
    Bridge.Dark(DK.cat, DK.query)
end

function SP.ads(d)
    if not istable(d) then return end
    if d.error then
        AD.loading = false
        LP.Alert({ title = "Annonce refusée", text = tostring(d.error), cancel = false })
        return
    end
    if d.posted then
        AD.draft = { title = "", text = "", price = "", cat = AD.draft.cat }
        AD.pickPhoto = 0
        if S.app == "ads" then S.sub = nil end
        AdLoad()
        LP.Render(true)
        return
    end
    if d.deleted then
        if S.app == "ads" then S.sub = nil end
        AdLoad()
        LP.Render(true)
        return
    end
    AD.list = istable(d.list) and d.list or {}
    AD.staff = d.staff == true
    AD.loaded, AD.loading = true, false
    if S.app == "ads" then LP.Render() end
end

function SP.dark(d)
    if not istable(d) then return end
    if d.error then
        DK.loading = false
        LP.Alert({ title = "Darknet", text = tostring(d.error), cancel = false })
        return
    end
    if d.contacted then
        LP.Alert({ title = "Message envoyé", text = "Votre SMS est parti vers " .. tostring(d.contacted) .. ". La suite se passe dans Messages.", cancel = false })
        return
    end
    -- premiere reponse : l'ecran peut basculer sur le choix du pseudo
    local bRebuild = not DK.loaded
    if d.handleSet then
        DK.handle = tostring(d.handleSet)
        if S.app == "darknet" then S.sub = nil end
        bRebuild = true
    end
    if d.posted then
        DK.draft = { title = "", text = "", price = "", cat = DK.draft.cat }
        DK.pickPhoto = 0
        if S.app == "darknet" then S.sub = nil end
        bRebuild = true
    end
    if d.deleted then
        if S.app == "darknet" then S.sub = nil end
        bRebuild = true
    end
    if istable(d.list) then DK.list = d.list end
    if isstring(d.handle) then DK.handle = d.handle end
    DK.staff = d.staff == true
    DK.loaded, DK.loading = true, false
    if S.app == "darknet" then LP.Render(bRebuild) end
end

-- Liste commune : recherche, categories, annonces
local function AdBuildList(ctx, t)
    local vBar = ctx.vApp:Add("DPanel")
    vBar:Dock(TOP)
    vBar:SetTall(R(3.4))
    vBar:DockPadding(U.p10, U.p2, U.p10, U.p8)
    vBar.Paint = NoPaint
    local vQ = MakeEntry(vBar, { placeholder = t.searchHint, max = 40, value = t.state.query, icon = "search", bg = COL.Card })
    vQ:Dock(FILL)
    vQ.OnChange = function(_, sValue)
        t.state.query = sValue
        timer.Create("SunsetPhone:LuaAdSearch", 0.35, 1, t.load)
    end
    if t.bottom then t.bottom(ctx) end
    Scroll(ctx, function(v)
        AddChips(v, t.cats, t.state.cat, function(sId)
            t.state.cat = sId
            t.load()
            LP.Render()
        end)
        if not t.state.loaded then AddEmpty(v, nil, t.loadingText, nil, R(2)) return end
        if #t.state.list == 0 then
            AddEmpty(v, t.emptyIcon, t.emptyText, (t.state.query ~= "" or t.state.cat ~= "tous") and "Essayez une autre recherche." or "Publiez la première avec le +.", R(2))
            return
        end
        local vList = AddList(v)
        for _, a in ipairs(t.state.list) do
            local iId = a.id
            local iPrice = tonumber(a.price) or 0
            AddRow(vList, { glyph = t.glyph, glyphCol = t.glyphCol, title = a.title,
                sub = (iPrice > 0 and Money(iPrice) or "À débattre") .. " · " .. tostring(a.seller or "") .. " · " .. CatName(t.cats, a.cat) .. " · il y a " .. Ago(a.time),
                right = a.mine and "Mon annonce" or nil, rightCol = COL.Blue, chev = true,
                onClick = function() S.sub = { name = t.detailSub, param = iId } LP.Render() end })
        end
        AddSpace(v, U.p10)
    end)
end

local function AdFind(tList, vId)
    for _, a in ipairs(tList) do if tostring(a.id) == tostring(vId) then return a end end
end

-- Fiche d'une annonce (commune)
local function AdFillDetail(v, a, t)
    if not a then AddEmpty(v, nil, t.goneText) return end
    AddSpace(v, U.p4)
    local iPrice = tonumber(a.price) or 0
    AddText(v, iPrice > 0 and Money(iPrice) or "Prix à débattre", FNT.B15, COL.Green, TEXT_ALIGN_LEFT, 0, U.p2, U.p2)
    AddText(v, a.title, FNT.B12, COL.White, TEXT_ALIGN_LEFT, 0, U.p2, U.p2)
    AddText(v, CatName(t.cats, a.cat) .. " · publiée il y a " .. Ago(a.time), FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, 0, U.p6, U.p2)
    if a.text and a.text ~= "" then AddText(v, a.text, FNT.M1, COL.White, TEXT_ALIGN_LEFT, 0, U.p6, U.p2) end
    if IsHttp(a.url) then
        local sUrl = a.url
        AddButton(v, "Voir la photo", "grey", function() OpenImage(sUrl) end)
    end
    AddSection(v, "Vendeur")
    local vList = AddList(v)
    t.sellerRow(vList, a)
    AddSpace(v, U.p9)
    t.buttons(v, a)
    AddSpace(v, U.p10)
end

-- Formulaire commun (titre, prix, categorie, description, photo)
local function AdFillForm(v, t)
    local tDraft = t.state.draft
    AddSpace(v, U.p2)
    AddFields(v, {
        { label = "Titre", placeholder = t.titleHint, max = 48, value = tDraft.title, onChange = function(s) tDraft.title = s end },
        { label = "Prix", placeholder = "0 pour à débattre", max = 12, value = tDraft.price, digits = true, onChange = function(s) tDraft.price = s end },
    })
    AddSection(v, "Catégorie")
    local tCats = {}
    for i = 2, #t.cats do tCats[#tCats + 1] = t.cats[i] end
    AddChips(v, tCats, tDraft.cat, function(sId)
        tDraft.cat = sId
        LP.Render(true)
    end)
    AddSection(v, "Description")
    AddArea(v, t.descHint, 240, tDraft.text, R(6), function(s) tDraft.text = s end)
    AddSpace(v, U.p7)
    AddPhotoLine(v, t.state.pickPhoto, function() S.sub = { name = t.pickSub } LP.Render() end, function() t.state.pickPhoto = 0 LP.Render(true) end)
    AddSpace(v, U.p9)
    AddButton(v, t.publishLabel, "blue", function()
        if Trim(tDraft.title) == "" then LP.Alert({ title = "Titre manquant", text = "Donnez un titre à votre annonce.", cancel = false }) return end
        t.publish(tDraft.title, tDraft.text, tostring(tonumber(tDraft.price) or 0), tDraft.cat, tostring(t.state.pickPhoto or 0))
    end)
    AddText(v, t.note, FNT.M8, COL.Grey, TEXT_ALIGN_LEFT, U.p7, U.p10, U.p2)
end

SCREENS.ads = function(ctx)
    local tSub = S.sub
    if tSub and tSub.name == "ad" then
        Header(ctx, "Annonce", { back = "Annonces" })
        Scroll(ctx, function(v)
            AdFillDetail(v, AdFind(AD.list, tSub.param), {
                cats = AD_CATS, goneText = "Cette annonce n'existe plus.",
                sellerRow = function(vList, a) AddRow(vList, { avatar = a.seller, title = a.seller, sub = ShowNum(a.number) }) end,
                buttons = function(vB, a)
                    local sNum, iId = CleanNum(a.number), a.id
                    AddButton(vB, "Contacter par SMS", "blue", function() if sNum ~= "" then K.ACT.OpenConv(sNum) end end)
                    AddSpace(vB, U.p5)
                    AddButton(vB, "Appeler le vendeur", "", function() K.ACT.Call(sNum) end)
                    if a.mine or AD.staff then
                        AddSpace(vB, U.p5)
                        AddButton(vB, a.mine and "Retirer mon annonce" or "Retirer (modération)", "red", function()
                            LP.Alert({ title = "Retirer cette annonce ?", text = "Elle disparaîtra pour tout le monde.", ok = "Retirer", danger = true, cb = function() Bridge.AdDelete(tostring(iId)) end })
                        end)
                    end
                end,
            })
        end)
        return
    end
    if tSub and tSub.name == "adpick" then
        Header(ctx, "Photo", { back = "Retour", onBack = function() S.sub = { name = "adnew" } LP.Render() end })
        Scroll(ctx, function(v) FillPhotoPick(v, function(iId) AD.pickPhoto = iId S.sub = { name = "adnew" } LP.Render() end) end)
        return
    end
    if tSub and tSub.name == "adnew" then
        Header(ctx, "Nouvelle annonce", { back = "Annonces" })
        ctx.bNoRefill = true
        Scroll(ctx, function(v)
            AdFillForm(v, { state = AD, cats = AD_CATS, titleHint = "Ce que vous vendez", descHint = "Décrivez votre article, où vous retrouver...",
                pickSub = "adpick", publishLabel = "Publier l'annonce",
                note = "Votre nom et votre numéro sont joints à l'annonce. 5 annonces maximum, retirées automatiquement au bout d'une semaine.",
                publish = Bridge.AdPost })
        end)
        return
    end
    Header(ctx, "Annonces", { icon = "plus", onAction = function() S.sub = { name = "adnew" } LP.Render() end })
    if not AD.loaded and not AD.loading then AdLoad() end
    AdBuildList(ctx, { state = AD, cats = AD_CATS, load = AdLoad, searchHint = "Rechercher une annonce", loadingText = "Chargement des annonces...",
        emptyIcon = "tag", emptyText = "Aucune annonce", glyph = "tag", detailSub = "ad" })
end

local function PaintDarkExit(self, w, h)
    draw.RoundedBox(U.btnR, 0, 0, w, h, self:IsHovered() and COL_DARK or COL.Card)
    draw.SimpleText("QUITTER LE RÉSEAU", FNT.B7, w / 2, h / 2, COL.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return true
end

-- Pied du Darknet : un tap ferme le reseau et ramene a l'accueil
local function DarkExit(ctx)
    local vBottom = ctx.vApp:Add("DPanel")
    vBottom:Dock(BOTTOM)
    vBottom:SetTall(R(2.4) + U.p4 + U.homeZone)
    vBottom:DockPadding(U.p10, U.p4, U.p10, U.homeZone)
    vBottom.Paint = NoPaint
    ctx.bBottom = true
    local b = vBottom:Add("DButton")
    b:Dock(FILL)
    b:SetText("")
    b:SetCursor("hand")
    b.DoClick = function() LP.Blur() LP.GoHome() end
    b.Paint = PaintDarkExit
end

SCREENS.darknet = function(ctx)
    local tSub = S.sub
    if not DK.loaded and not DK.loading then DkLoad() end
    local tBack = { back = "Retour" }

    if DK.loaded and DK.handle == "" then
        Header(ctx, "Darknet")
        DarkExit(ctx)
        ctx.bNoRefill = true
        Scroll(ctx, function(v)
            AddEmpty(v, "skull", "DARKNET", "Ici personne ne porte son nom. Choisissez un pseudo : c'est lui qui signera vos annonces. Lettres, chiffres, _ et - seulement.", R(1.5))
            local tEntries = AddFields(v, { { label = "Pseudo", placeholder = "pseudo", max = 16, value = DK.name, onChange = function(s) DK.name = s end } })
            FocusLater(tEntries[1])
            AddSpace(v, U.p8)
            AddButton(v, "Entrer sur le réseau", "blue", function()
                local sName = Trim(DK.name)
                if #sName < 3 then LP.Alert({ title = "Darknet", text = "Au moins 3 caractères.", cancel = false }) return end
                Bridge.DarkHandle(sName)
            end)
            AddText(v, "Le staff voit qui se cache derrière chaque pseudo.", FNT.M8, COL.Grey, TEXT_ALIGN_CENTER, U.p8, 0, U.p2)
        end)
        return
    end

    if tSub and tSub.name == "dk" then
        Header(ctx, "Annonce", tBack)
        DarkExit(ctx)
        Scroll(ctx, function(v)
            AdFillDetail(v, AdFind(DK.list, tSub.param), {
                cats = DK_CATS, goneText = "Cette annonce a disparu du réseau.",
                sellerRow = function(vList, a)
                    local sSub = "pseudo · identité masquée"
                    if DK.staff and a.authorSteam then sSub = tostring(a.authorNick or "") .. " · " .. tostring(a.authorSteam) end
                    local sSteam = a.authorSteam
                    AddRow(vList, { icon = "skull", iconBg = COL.Card2, title = a.seller, sub = sSub,
                        onClick = (DK.staff and sSteam) and function() K.ACT.Copy(tostring(sSteam)) end or nil })
                end,
                buttons = function(vB, a)
                    local iId, sSeller = a.id, tostring(a.seller or "")
                    if not a.mine then
                        AddButton(vB, "Contacter le vendeur", "blue", function()
                            LP.Alert({ title = "Contacter " .. sSeller, text = "Un SMS sera envoyé au vendeur depuis votre numéro. Continuer ?", ok = "Écrire", cb = function() Bridge.DarkContact(tostring(iId)) end })
                        end)
                    end
                    if a.mine or DK.staff then
                        AddSpace(vB, U.p5)
                        AddButton(vB, a.mine and "Retirer mon annonce" or "Retirer (modération)", "red", function()
                            LP.Alert({ title = "Retirer cette annonce ?", text = "Elle disparaît du réseau.", ok = "Retirer", danger = true, cb = function() Bridge.DarkDelete(tostring(iId)) end })
                        end)
                    end
                end,
            })
        end)
        return
    end
    if tSub and tSub.name == "dkpick" then
        Header(ctx, "Photo", { back = "Retour", onBack = function() S.sub = { name = "dknew" } LP.Render() end })
        DarkExit(ctx)
        Scroll(ctx, function(v) FillPhotoPick(v, function(iId) DK.pickPhoto = iId S.sub = { name = "dknew" } LP.Render() end) end)
        return
    end
    if tSub and tSub.name == "dknew" then
        Header(ctx, "Publier", tBack)
        DarkExit(ctx)
        ctx.bNoRefill = true
        Scroll(ctx, function(v)
            AdFillForm(v, { state = DK, cats = DK_CATS, titleHint = "Ce que vous proposez", descHint = "Détails, point de rendez-vous...",
                pickSub = "dkpick", publishLabel = "Publier sur le réseau",
                note = "Signée de votre pseudo, jamais de votre nom. 5 annonces maximum, retirées au bout d'une semaine.",
                publish = Bridge.DarkPost })
        end)
        return
    end

    Header(ctx, "Darknet", { icon = "plus", onAction = function() S.sub = { name = "dknew" } LP.Render() end })
    AdBuildList(ctx, { state = DK, cats = DK_CATS, load = DkLoad, searchHint = "Rechercher", loadingText = "Connexion au réseau...",
        emptyIcon = "skull", emptyText = "Rien sur le réseau", glyph = "skull", glyphCol = COL.Red, detailSub = "dk",
        bottom = function(c)
            DarkExit(c)
            local vWho = c.vApp:Add("DPanel")
            vWho:Dock(BOTTOM)
            vWho:SetTall(R(3.4))
            vWho:DockPadding(U.p10, 0, U.p10, U.p4)
            vWho.Paint = NoPaint
            local vList = AddList(vWho)
            AddRow(vList, { icon = "skull", iconBg = COL_DARK, title = "Connecté en tant que " .. DK.handle, action = "Changer", onAction = function()
                LP.Alert({ title = "Pseudo", text = "Nouveau pseudo. Vos annonces en cours le prendront aussi.", input = "pseudo", value = DK.handle, max = 16, ok = "Changer", cb = function(s)
                    s = Trim(s)
                    if #s >= 3 then Bridge.DarkHandle(s) end
                end })
            end })
        end })
end

-- Sept taps sur l'heure en moins de quatre secondes ouvrent le reseau (sans l'intro animee)
function LP.OnClockTap()
    local fNow = RealTime()
    if fNow - (DK.tapT or 0) > 4 then DK.taps = 0 end
    DK.tapT = fNow
    DK.taps = (DK.taps or 0) + 1
    if DK.taps < 7 then return end
    DK.taps = 0
    SunsetPhone:PlaySound("unlock")
    DK.loaded = false
    LP.OpenApp("darknet")
end
]=])
A("addons/sunseteasy_iphone/lua/","sunseteasy_iphone/sh_apps.lua",[=[
--[[
    SunsetEasyRP - iPhone
    Registre des applications + helpers partages

    Une app = { id, name, icon, kind, dock, order }
      kind = "screen"  : ecran integre dans l'interface (phone, sms, contacts, settings,
                         calculator, notes, services)
      kind = "command" : ferme le telephone et lance une commande console (command = "...")
      kind = "soon"    : icone presente, ecran "Bientot disponible"

    Un autre addon peut ajouter une app depuis un fichier partage :
        SunsetPhone:RegisterApp({ id = "banque", name = "Banque", icon = "wallet.png",
                                  kind = "command", command = "bank_open", order = 50 })
    L'icone est un PNG dans materials/sunseteasy_iphone/apps/ (pack content).
]]--

SunsetPhone = SunsetPhone or {}
SunsetPhone.Apps = SunsetPhone.Apps or {}

local C = SunsetPhone.Config

-- Actions client -> serveur (net "SunsetPhone:Action")
SunsetPhone.ACT_SYNC        = 1
SunsetPhone.ACT_SMS         = 2
SunsetPhone.ACT_CONTACT_ADD = 3
SunsetPhone.ACT_CONTACT_DEL = 4
SunsetPhone.ACT_CALL        = 5
SunsetPhone.ACT_ANSWER      = 6
SunsetPhone.ACT_HANGUP      = 7
SunsetPhone.ACT_PHOTOS      = 8  -- liste de mes photos
SunsetPhone.ACT_PHOTO_DEL   = 9  -- supprimer une photo (id)
SunsetPhone.ACT_PHOTO_URL   = 10 -- URL a jour d'une photo recue par SMS (id)
SunsetPhone.ACT_CARD        = 11 -- modifier ma carte de visite (nom, id de photo)
SunsetPhone.ACT_AIRDROP_NEAR= 12 -- qui est a portee d'AirDrop ?
SunsetPhone.ACT_AIRDROP_SEND= 13 -- envoyer (steamid64 cible, type, valeur)
SunsetPhone.ACT_AIRDROP_ANS = 14 -- repondre a une demande (id, 1/0)
SunsetPhone.ACT_BLOCK       = 15 -- bloquer / debloquer un numero
SunsetPhone.ACT_X_PROFILE   = 16 -- creer ou modifier son profil X
SunsetPhone.ACT_X_FEED      = 17 -- charger un fil (home, following, search, profile, notifs)
SunsetPhone.ACT_X_POST      = 18 -- publier (texte, photo, reponse a)
SunsetPhone.ACT_X_ACTION    = 19 -- aimer / reposter / suivre / supprimer
SunsetPhone.ACT_X_THREAD    = 20 -- une publication et ses reponses
SunsetPhone.ACT_X_MOD       = 21 -- moderation staff (voir l'auteur, supprimer)
SunsetPhone.ACT_SNAP_PROFILE= 22 -- creer / modifier son compte Snap
SunsetPhone.ACT_SNAP_LIST   = 23 -- amis, demandes et conversations
SunsetPhone.ACT_SNAP_FRIEND = 24 -- ajouter / accepter / retirer un ami
SunsetPhone.ACT_SNAP_SEND   = 25 -- envoyer le snap en attente (ou un texte)
SunsetPhone.ACT_SNAP_OPEN   = 26 -- ouvrir un snap recu (il disparait ensuite)
SunsetPhone.ACT_SNAP_CHAT   = 27 -- une conversation
SunsetPhone.ACT_PRINTERS    = 28 -- etat de mes imprimantes
SunsetPhone.ACT_WANTED      = 29 -- joueurs recherches (app Services)
SunsetPhone.ACT_SECURITY    = 30 -- mes keypads et les tentatives d'effraction
SunsetPhone.ACT_ADS         = 31 -- petites annonces (categorie, recherche)
SunsetPhone.ACT_AD_POST     = 32 -- publier une annonce
SunsetPhone.ACT_AD_DEL      = 33 -- retirer une annonce
SunsetPhone.ACT_FAMILY      = 34 -- ma famille
SunsetPhone.ACT_FAM_CHAT    = 35 -- ecrire dans le chat de la famille
SunsetPhone.ACT_STORE       = 36 -- catalogue de la boutique
SunsetPhone.ACT_STORE_BUY   = 37 -- acheter un article
SunsetPhone.ACT_STORE_ADMIN = 38 -- ajouter / modifier / retirer un article
SunsetPhone.ACT_GOV         = 39 -- mairie, lois, couvre-feu
SunsetPhone.ACT_POLICE      = 40 -- grade, effectif, fichier
SunsetPhone.ACT_POLICE_FILE = 41 -- la fiche d'une personne
SunsetPhone.ACT_MARLEY      = 42 -- etat du chien
SunsetPhone.ACT_MARLEY_ADOPT= 43 -- adopter un chiot
SunsetPhone.ACT_MARLEY_ACT  = 44 -- nourrir, caresser, jouer, renommer
SunsetPhone.ACT_GOV_RUN     = 45 -- se presenter a l'election
SunsetPhone.ACT_GOV_VOTE    = 46 -- voter pour un candidat
SunsetPhone.ACT_DARK        = 47 -- darknet : liste
SunsetPhone.ACT_DARK_HANDLE = 48 -- darknet : choisir son pseudo
SunsetPhone.ACT_DARK_POST   = 49 -- darknet : publier
SunsetPhone.ACT_DARK_DEL    = 50 -- darknet : retirer
SunsetPhone.ACT_DARK_MSG    = 51 -- darknet : premier SMS a un vendeur
SunsetPhone.ACT_CALL_OPT    = 52 -- appel : muet / haut-parleur
SunsetPhone.ACT_AIRPLANE    = 53 -- mode avion (le serveur doit le savoir)
SunsetPhone.ACT_SMS_REACT   = 54 -- reaction sur un message
SunsetPhone.ACT_PREFS       = 55 -- reglages partages avec le telephone web

-- Donnees serveur -> client (net "SunsetPhone:Data")
SunsetPhone.DATA_SYNC      = 1
SunsetPhone.DATA_SMS       = 2
SunsetPhone.DATA_CALL      = 3
SunsetPhone.DATA_NOTIFY    = 4
SunsetPhone.DATA_CONTACTS  = 5
SunsetPhone.DATA_PHOTO     = 6 -- nouvelle photo enregistree
SunsetPhone.DATA_PHOTOS    = 7 -- liste des photos
SunsetPhone.DATA_PHOTO_DEL = 8 -- photo supprimee
SunsetPhone.DATA_PHOTO_URL = 9 -- URL d'une photo demandee
SunsetPhone.DATA_CARD      = 10 -- ma carte de visite
SunsetPhone.DATA_NEARBY    = 11 -- joueurs a portee d'AirDrop
SunsetPhone.DATA_AIRDROP   = 12 -- demande AirDrop entrante / resultat d'un envoi
SunsetPhone.DATA_BLOCKED   = 13 -- liste des numeros bloques
SunsetPhone.DATA_X         = 14 -- application X (profil, fil, notifications...)
SunsetPhone.DATA_SNAP      = 15 -- application Snap
SunsetPhone.DATA_PRINTERS  = 16 -- mes imprimantes
SunsetPhone.DATA_WANTED    = 17 -- joueurs recherches
SunsetPhone.DATA_SECURITY  = 18 -- keypads et effractions
SunsetPhone.DATA_ADS       = 19 -- petites annonces
SunsetPhone.DATA_FAMILY    = 20 -- ma famille
SunsetPhone.DATA_FAM_MSG   = 21 -- un message de famille en direct
SunsetPhone.DATA_STORE     = 22 -- catalogue, achats et solde de Suncoins
SunsetPhone.DATA_GOV       = 23 -- mairie, lois, couvre-feu
SunsetPhone.DATA_POLICE    = 24 -- grade et tableau de bord
SunsetPhone.DATA_POLICE_FILE = 25 -- une fiche
SunsetPhone.DATA_MARLEY    = 26 -- le chien, les gamelles, le cimetiere
SunsetPhone.DATA_DARK      = 27 -- darknet
SunsetPhone.DATA_SMS_REACT = 28 -- reactions d'un message
SunsetPhone.DATA_PREFS     = 29 -- reglages venus de la base

function SunsetPhone:RegisterApp(tApp)
    if not istable(tApp) or not isstring(tApp.id) then return end
    tApp.kind = tApp.kind or "soon"
    tApp.order = tApp.order or 100
    tApp.icon = tApp.icon or (tApp.id .. ".png")
    tApp.name = tApp.name or tApp.id

    for i, tOld in ipairs(self.Apps) do
        if tOld.id == tApp.id then
            self.Apps[i] = tApp
            return
        end
    end
    self.Apps[#self.Apps + 1] = tApp
end

-- Liste triee (ordre puis nom), pour l'ecran d'accueil
-- Une app peut etre reservee a des metiers : `jobs = { "TEAM_POLICE", ... }`.
-- Les metiers sont declares en globales par DarkRP APRES nous, on les resout
-- donc au moment de la lecture et jamais au chargement.
function SunsetPhone:JobAllowed(tApp, iTeam)
    if not istable(tApp.jobs) then return true end
    for _, vTeam in ipairs(tApp.jobs) do
        local iAllowed = isnumber(vTeam) and vTeam or _G[vTeam]
        if isnumber(iAllowed) and iAllowed == iTeam then return true end
    end
    return false
end

-- iTeam : le metier du joueur concerne. Cote client on passe le sien.
function SunsetPhone:GetApps(iTeam)
    local tList = {}
    for _, tApp in ipairs(self.Apps) do
        if iTeam == nil or self:JobAllowed(tApp, iTeam) then
            tList[#tList + 1] = table.Copy(tApp)
        end
    end
    table.sort(tList, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.name < b.name
    end)
    return tList
end

-- Apps par defaut (memes que la maquette : Reglages, Apps, Calculatrice, Notes, Camera,
-- Photos, Messenger, Plans, Services, Marketplace, Telephone, SMS, Radio, Activite)
SunsetPhone:RegisterApp({ id = "settings",    name = "Réglages",     kind = "screen",  order = 10 })
SunsetPhone:RegisterApp({ id = "store",       name = "Store",        kind = "screen",  order = 11 })
SunsetPhone:RegisterApp({ id = "calculator",  name = "Calculatrice", kind = "screen",  order = 12 })
SunsetPhone:RegisterApp({ id = "notes",       name = "Notes",        kind = "screen",  order = 13 })
-- kind = "camera" : ferme le telephone et passe en mode viseur plein ecran
SunsetPhone:RegisterApp({ id = "camera",      name = "Caméra",       kind = "camera",  order = 20, dock = 3 })
SunsetPhone:RegisterApp({ id = "photos",      name = "Photos",       kind = "screen",  order = 21, dock = 4 })
SunsetPhone:RegisterApp({ id = "x",           name = "X",            kind = "screen",  order = 22 })
SunsetPhone:RegisterApp({ id = "snap",        name = "Snap",         kind = "screen",  order = 23 })
SunsetPhone:RegisterApp({ id = "printers",    name = "Printers",     kind = "screen",  order = 24 })
SunsetPhone:RegisterApp({ id = "ads",         name = "Annonces",     kind = "screen",  order = 25 })
SunsetPhone:RegisterApp({ id = "security",    name = "Sécurité",     kind = "screen",  order = 26 })
SunsetPhone:RegisterApp({ id = "family",      name = "Famille",      kind = "screen",  order = 27 })
SunsetPhone:RegisterApp({ id = "games",       name = "Jeux",         kind = "screen",  order = 28 })
SunsetPhone:RegisterApp({ id = "gov",         name = "Gouvernement", kind = "screen",  order = 29 })
-- Reservee aux forces de l'ordre : l'icone n'apparait meme pas pour les autres
SunsetPhone:RegisterApp({ id = "police",      name = "Police",       kind = "screen",  order = 30,
                          jobs = { "TEAM_POLICE", "TEAM_CHIEF" } })
SunsetPhone:RegisterApp({ id = "marley",      name = "Marley",       kind = "screen",  order = 31 })
-- Cachee : n'apparait pas sur l'accueil, s'ouvre en tapant 7 fois sur l'heure
SunsetPhone:RegisterApp({ id = "darknet",     name = "Darknet",      kind = "screen",  order = 99, hidden = true })
SunsetPhone:RegisterApp({ id = "services",    name = "Services",     kind = "screen",  order = 30 })
SunsetPhone:RegisterApp({ id = "phone",       name = "Téléphone",    kind = "screen",  order = 32, dock = 1 })
SunsetPhone:RegisterApp({ id = "sms",         name = "Messages",     kind = "screen",  order = 33, dock = 2 })

-- =====================================================================
-- Helpers partages

-- "0612345678" -> "06 12 34 56 78"
function SunsetPhone:FormatNumber(sNumber)
    sNumber = tostring(sNumber or ""):gsub("%D", "")
    if #sNumber == 0 then return "" end
    return (sNumber:gsub("(%d%d)", "%1 "):gsub("%s+$", ""))
end

-- Garde uniquement les chiffres et verifie la longueur attendue
function SunsetPhone:CleanNumber(sNumber)
    sNumber = tostring(sNumber or ""):gsub("%D", "")
    local iLen = #C.NumberPrefix + C.NumberDigits
    if #sNumber ~= iLen then return nil end
    return sNumber
end

-- Longueurs maximales acceptees (caracteres). Le client les applique aussi dans ses
-- champs de saisie, mais c'est bien le serveur qui tranche.
SunsetPhone.MaxLen = {
    famchat   = 300,
    darkhandle = 16,
    sms     = 300,
    contact = 32,
    card    = 24,
    service = 80,
}

-- Nettoie un texte venant du client (SMS, nom de contact, nom de carte).
-- Coupe d'abord en octets : un client modifie peut envoyer des dizaines de milliers
-- de caracteres, inutile de les faire traverser utf8.len.
function SunsetPhone:CleanText(sText, iMax)
    sText = tostring(sText or "")
    iMax = math.max(1, math.floor(tonumber(iMax) or 32))

    -- 4 octets par caractere au maximum en UTF-8
    if #sText > iMax * 4 then sText = sText:sub(1, iMax * 4) end

    -- caracteres de controle et espaces repetes
    sText = sText:gsub("%c", " "):gsub("%s%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")

    local iLen = utf8.len(sText)
    if not iLen then
        -- UTF-8 casse (coupe au milieu d'un caractere) : on ne garde que l'ASCII
        sText = sText:gsub("[\128-\255]", "")
        iLen = #sText
    end
    if iLen > iMax then
        sText = utf8.sub and utf8.sub(sText, 1, iMax) or sText:sub(1, iMax)
    end
    return sText
end

-- Le joueur fait-il partie du staff (moderation de l'app X) ?
function SunsetPhone:IsStaff(pPlayer)
    if not IsValid(pPlayer) then return false end
    if pPlayer:IsSuperAdmin() then return true end
    return (self.Config.StaffRanks or {})[pPlayer:GetUserGroup()] == true
end

-- Nom RP d'un joueur, tronque : il part vers les autres clients (annuaire, AirDrop)
function SunsetPhone:SafeNick(pPlayer)
    if not IsValid(pPlayer) then return "?" end
    return self:CleanText(pPlayer:Nick(), 40)
end

-- Table compressee dans un net message (evite la limite des strings)
function SunsetPhone:WriteTable(tTable)
    local sData = util.Compress(util.TableToJSON(tTable or {}))
    net.WriteUInt(#sData, 24)
    net.WriteData(sData, #sData)
end

-- util.JSONToTable transforme toute CLE qui ressemble a un nombre en nombre :
-- "0664359670" devenait 664359670 (zero de tete perdu, numero invalide), un
-- SteamID64 en cle serait arrondi. On marque ces cles avant de decoder, puis
-- on retire la marque : les cles redeviennent les chaines d'origine.
local KEY_MARK = "k#"

local function UnmarkKeys(tTable, tSeen)
    tSeen = tSeen or {}
    if tSeen[tTable] then return end
    tSeen[tTable] = true
    local tRename = {}
    for k, v in pairs(tTable) do
        if istable(v) then UnmarkKeys(v, tSeen) end
        if isstring(k) and k:sub(1, 2) == KEY_MARK then tRename[k] = v end
    end
    for k, v in pairs(tRename) do
        tTable[k] = nil
        tTable[k:sub(3)] = v
    end
end

function SunsetPhone:ReadTable()
    local iSize = net.ReadUInt(24)
    local sData = net.ReadData(iSize)
    local sJSON = util.Decompress(sData, 8 * 1024 * 1024)
    if not isstring(sJSON) then return {} end
    -- une cle JSON est une chaine entre guillemets suivie de « : » ; dans une
    -- valeur, les guillemets sont echappes, donc pas de confusion possible
    sJSON = sJSON:gsub('"(%-?%d[%d%.eE%+%-]*)"(%s*:)', '"' .. KEY_MARK .. '%1"%2')
    local tTable = util.JSONToTable(sJSON) or {}
    UnmarkKeys(tTable)
    return tTable
end

function SunsetPhone:Log(sFormat, ...)
    if not C.Debug then return end
    print(("[SunsetPhone] " .. sFormat):format(...))
end
]=])

