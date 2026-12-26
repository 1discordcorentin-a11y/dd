-- oink.industries
-- lua source: addons/avantages/lua/avantages/client/10_card.lua
-- Les textes d'un avantage (titre, description, avancement, récompenses), ses boutons, et sa carte.
local A = Limule.GetAddon("avantages")
local UI = Limule.UI
local S = function(v) return UI.S(v) end

Avantages = Avantages or {}
local AV = Avantages

-- === Couleurs ==================================================================
-- Celles de la vitrine si elle est installée (même identité), sinon l'accent de LimuleLib.

function AV.Accent()
    return Vitrine and Vitrine.Accent and Vitrine.Accent() or UI.Colors.Accent
end

function AV.AccentText()
    return Vitrine and Vitrine.AccentText and Vitrine.AccentText() or UI.Colors.AccentText
end

function AV.Primary(btn)
    if Vitrine and Vitrine.Primary then return Vitrine.Primary(btn) end
    btn:SetVariant("primary")
    return btn
end

-- Change la hauteur d'un panneau et prévient ses parents, qui suivent.
function AV.SetHeight(pnl, h)
    if pnl:GetTall() == h then return end
    pnl:SetTall(h)
    UI.Bubble(pnl)
end

-- === Au serveur ================================================================

local function fitBytes(s, max)
    s = tostring(s or "")
    while #s > max do s = Limule.String.Truncate(s, math.max(Limule.String.Len(s) - 1, 0)) end
    return s
end

function AV.Send(what, key, value)
    A.Net.SendToServer("act", { what = what, key = fitBytes(key, 48), value = fitBytes(value, 64) })
end

function AV.Copy(text)
    SetClipboardText(text)
    UI.Sound("copy")
    Limule.Notify.Show(A.L("copied", { text = text }), Limule.NOTIFY.SUCCESS)
end

-- === Textes ====================================================================

local PLURAL = { tag = true, invites = true, referral = true, playtime = true, streak = true }

local function scale(q)
    local t = AV.TYPE[q.kind]
    return t and t.scale or 1
end

-- L'objectif tel que l'admin l'a écrit : jours pour le tag, heures pour le temps de jeu.
local function goalN(q) return math.floor(q.goal / scale(q)) end

function AV.Title(q)
    if q.title ~= "" then return q.title end
    if PLURAL[q.kind] then return Limule.Plural("avantages.q." .. q.kind, goalN(q), { tag = AV.State.tag }) end
    return A.L("q." .. q.kind)
end

function AV.Duration(min)
    if min < 60 then return A.L("time.min", { n = min }) end
    local h, m = math.floor(min / 60), min % 60
    if m == 0 then return A.L("time.h", { n = h }) end
    return A.L("time.hm", { h = h, m = string.format("%02d", m) })
end

function AV.Desc(q)
    local st, k = AV.State, q.kind
    local text
    if k == "tag" then
        local where = (st.where == "steam" or st.where == "discord") and st.where or "any"
        text = A.L("q.tag_desc_" .. where, { tag = st.tag })
    elseif k == "referral" then
        text = A.L(st.refdiscord and "q.referral_desc_discord" or "q.referral_desc",
            { code = st.refcode, time = AV.Duration(st.refmin) })
    elseif k == "sponsored" and st.sponsorName ~= "" then
        text = A.L("q.sponsored_done", { name = st.sponsorName })
    elseif k == "sponsored" then
        text = Limule.Plural("avantages.q.sponsored_desc", st.sponsorDays)
    else
        text = A.L("q." .. k .. "_desc")
    end
    if q.state == 3 then return text .. "\n" .. A.L("state.paused_tip") end
    if q.keep then return text .. " " .. A.L("reward.keep") end
    return text
end

-- Pas de barre pour ce qui est fait ou pas (rejoindre, booster...) : seulement pour ce qui se compte.
function AV.HasBar(q)
    local t = AV.TYPE[q.kind]
    return t and not t.once
end

function AV.ProgressText(q)
    if q.kind == "tag" then
        -- Le joueur voit tout de suite que son tag est vu : en heures le premier jour, puis en jours.
        if q.state ~= 0 then return A.L("prog.days", { p = math.floor(q.progress / 86400), n = goalN(q) }) end
        if q.progress <= 0 then return A.L("prog.tag_off", { n = goalN(q) }) end
        if q.progress < 86400 then return A.L("prog.tag_on_h", { h = math.floor(q.progress / 3600), n = goalN(q) }) end
        return A.L("prog.tag_on_d", { p = math.floor(q.progress / 86400), n = goalN(q) })
    end
    if q.kind == "playtime" then return A.L("prog.hours", { p = math.floor(q.progress / 60), n = goalN(q) }) end
    return A.L("prog.count", { p = q.progress, n = q.goal })
end

-- Ce qui reste à faire, dans l'unité du type : « 2 j », « 3 h », « 4 ».
function AV.LeftText(q)
    local left = math.max(q.goal - q.progress, 0)
    if q.kind == "tag" then return A.L("left.days", { n = math.ceil(left / 86400) }) end
    if q.kind == "playtime" then return A.L("left.hours", { n = math.ceil(left / 60) }) end
    return A.L("left.count", { n = left })
end

-- === Récompenses ===============================================================

local function thousands(n)
    local s = string.reverse(tostring(math.floor(n)))
    s = string.gsub(s, "(%d%d%d)", "%1 ")
    return string.Trim(string.reverse(s))
end

function AV.Money(n)
    local cur = AV.State.currency
    if cur == "money" and DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    if cur == "money" then return A.L("reward.money", { n = thousands(n) }) end
    if cur == "ps2premium" then return A.L("reward.premium", { n = thousands(n) }) end
    return A.L("reward.points", { n = thousands(n) })
end

AV.Number = thousands

local function groupName(g)
    if #g <= 3 then return string.upper(g) end
    return string.upper(string.sub(g, 1, 1)) .. string.sub(g, 2)
end
AV.GroupName = groupName

function AV.WeaponName(class)
    local w = weapons.GetStored(class)
    local name = w and w.PrintName or class
    return language.GetPhrase(name)
end

-- Les pastilles d'une récompense (avantage ou niveau) : { icon, text }.
-- r : points, xp, money, group, weapons (« a,b »), cmd (vrai) ou label (nom d'une commande).
function AV.Rewards(r)
    local out = {}
    if (r.points or 0) > 0 then out[#out + 1] = { icon = "coins", text = A.L("reward.pts", { n = thousands(r.points) }) } end
    if (r.xp or 0) > 0 then out[#out + 1] = { icon = "star", text = A.L("reward.xp", { n = thousands(r.xp) }) } end
    if (r.money or 0) > 0 then out[#out + 1] = { icon = "money", text = "+" .. AV.Money(r.money) } end
    if (r.group or "") ~= "" then
        out[#out + 1] = { icon = "crown-simple", text = A.L("reward.group", { group = groupName(r.group) }) }
    end
    for class in string.gmatch(r.weapons or "", "[^,]+") do
        out[#out + 1] = { icon = "package", text = AV.WeaponName(class) }
    end
    if r.label and r.label ~= "" then
        out[#out + 1] = { icon = "sparkle", text = r.label == "+" and A.L("reward.bonus") or r.label }
    elseif r.cmd then
        out[#out + 1] = { icon = "sparkle", text = A.L("reward.bonus") }
    end
    return out
end

-- === Boutons ===================================================================
-- Ce que le joueur peut faire pour avancer : { label, icon, primary, run, check }.

local function check(q)
    return { label = "btn.check", icon = "arrows-clockwise", check = true, run = function() AV.Send("refresh", q.key) end }
end

local function url(label, icon, link, primary)
    return { label = label, icon = icon, primary = primary, run = function() gui.OpenURL(link) end }
end

function AV.Actions(q)
    local st, k = AV.State, q.kind
    if q.state == 1 then
        return { { label = "btn.claim", icon = "gift", primary = true, run = function() AV.Send("claim", q.key) end } }
    end
    if q.state ~= 0 then return {} end

    local needLink = (AV.TYPE[k] and AV.TYPE[k].link) or (k == "tag" and st.where == "discord")
    if needLink and not st.linked then
        local out = {}
        if k == "discord" and st.invite ~= "" then out[#out + 1] = url("btn.join", "sign-in", st.invite) end
        out[#out + 1] = { label = "btn.link", icon = "link", primary = true, run = AV.AskLink }
        return out
    end

    if k == "discord" then
        local out = {}
        if not st.member and st.invite ~= "" then out[#out + 1] = url("btn.join", "sign-in", st.invite, true) end
        out[#out + 1] = check(q)
        return out
    elseif k == "tag" then
        return { { label = "btn.copy_tag", icon = "copy", run = function() AV.Copy(st.tag) end }, check(q) }
    elseif k == "steam_group" then
        local out = {}
        if st.group ~= "" then out[#out + 1] = url("btn.group", "steam-logo", st.group, true) end
        out[#out + 1] = check(q)
        return out
    elseif k == "boost" or k == "invites" then
        return { check(q) }
    elseif k == "referral" and st.refcode ~= "" then
        return { { label = "btn.copy_code", icon = "copy", run = function() AV.Copy(st.refcode) end }, check(q) }
    elseif k == "sponsored" and st.sponsorOpen then
        return { { label = "btn.sponsor", icon = "hand-heart", primary = true, run = AV.AskSponsor } }
    elseif k == "code" then
        return { { label = "btn.enter", icon = "key", primary = true, run = AV.AskCode } }
    end
    return {}
end

-- === Carte =====================================================================

local CARD = {}
local PAD, ICON, BTN_H, PILL_H = 18, 40, 30, 24

function CARD:Init()
    self.buttons = {}
    self.bar = 0
end

function CARD:Setup(q)
    self.q = q
    self.title, self.desc = AV.Title(q), AV.Desc(q)
    self.rewards = AV.Rewards(q)
    self.progText = AV.HasBar(q) and AV.ProgressText(q) or nil

    -- Mêmes boutons qu'avant : on les garde (pas de clignotement), on lève juste l'attente.
    local acts = AV.Actions(q)
    local sig = {}
    for i, a in ipairs(acts) do sig[i] = a.label end
    sig = table.concat(sig, ",")
    if sig ~= self.actSig then
        self.actSig = sig
        for _, b in ipairs(self.buttons) do b:Remove() end
        self.buttons = {}
        for _, a in ipairs(acts) do
            local b = vgui.Create("LimuleUIButton", self)
            b:SetSmall(true)
            b:SetIcon(a.icon)
            b:SetLabel(A.L(a.label))
            if a.primary then AV.Primary(b) end
            b.DoClick = function(s)
                if a.check or a.label == "btn.claim" then
                    s:SetBusy(true, a.check and A.L("btn.checking") or nil)
                    timer.Simple(8, function() if IsValid(s) then s:SetBusy(false) end end)
                end
                a.run()
            end
            self.buttons[#self.buttons + 1] = b
        end
    else
        for _, b in ipairs(self.buttons) do
            if b:IsBusy() then b:SetBusy(false) end
        end
    end
    self:InvalidateLayout()
end

local function fonts()
    return UI.Font(15, 700), UI.Font(12, 500), UI.Font(11, 600), UI.Font(12, 600)
end

-- Les pastilles des récompenses, rangées en lignes dans la largeur donnée.
local function placePills(list, font, maxW)
    local x, y, out = 0, 0, {}
    for _, r in ipairs(list) do
        local pw = S(10) + S(14) + S(6) + UI.TextW(r.text, font) + S(10)
        if x > 0 and x + pw > maxW then x, y = 0, y + S(PILL_H) + S(6) end
        out[#out + 1] = { x = x, y = y, w = math.min(pw, maxW), r = r }
        x = x + pw + S(6)
    end
    return out, #list > 0 and (y + S(PILL_H)) or 0
end

function CARD:PerformLayout(w, h)
    if not self.q or w < S(120) then return end
    local titleF, descF, pillF, progF = fonts()
    local pad = S(PAD)
    local tx = pad + S(ICON) + S(14)
    local tw = w - tx - pad

    -- Le titre laisse la place de l'étiquette d'état, à droite.
    self.stateText = self.q.state == 1 and A.L("state.ready") or self.q.state == 2 and A.L("state.claimed")
        or self.q.state == 3 and A.L("state.paused") or nil
    local stateW = self.stateText and (UI.TextW(self.stateText, pillF) + S(28)) or 0
    self.titleLines = UI.Wrap(self.title, titleF, math.max(tw - stateW, S(60)))
    self.descLines = UI.Wrap(self.desc, descF, tw)
    if #self.descLines > 5 then
        for i = #self.descLines, 6, -1 do self.descLines[i] = nil end
        self.descLines[5] = self.descLines[5] .. "…"
    end

    local y = pad + #self.titleLines * UI.LineH(titleF) + S(4)
    self.descY = y
    y = y + #self.descLines * (UI.LineH(descF) + S(2))
    if self.progText then
        y = y + S(12)
        self.progY = y
        y = y + S(16)
    end
    self.pills, self.pillsH = placePills(self.rewards, pillF, tw)
    if #self.pills > 0 then
        y = y + S(12)
        self.pillsY = y
        y = y + self.pillsH
    end
    if #self.buttons > 0 then y = y + S(14) + S(BTN_H) end
    local nat = math.max(y + pad, pad * 2 + S(ICON))
    -- La grille étire les cartes d'une rangée à la plus haute : on ne fait que grandir.
    if h < nat then AV.SetHeight(self, nat) h = nat end

    local bx = w - pad
    for i = #self.buttons, 1, -1 do
        local b = self.buttons[i]
        bx = bx - b:GetWide()
        b:SetPos(bx, h - pad - b:GetTall())
        bx = bx - S(8)
    end
    self.tx, self.tw = tx, tw
end

function CARD:Paint(w, h)
    local q = self.q
    if not q or not self.titleLines then return end
    local C, a = UI.Colors, AV.Accent()
    local titleF, descF, pillF, progF = fonts()
    local pad = S(PAD)

    -- À réclamer : teinté de l'accent ; obtenu : plus discret ; suspendu : teinte d'alerte.
    if q.state == 1 then
        UI.Box(0, 0, w, h, UI.Mix(C.Surface1, a, 0.10), UI.Mix(C.Line, a, 0.55))
    elseif q.state == 3 then
        UI.Box(0, 0, w, h, UI.Mix(C.Surface1, C.Warn, 0.05), UI.Mix(C.Line, C.Warn, 0.35))
    else
        UI.Box(0, 0, w, h, C.Surface1, C.Line)
    end

    local t = AV.TYPE[q.kind]
    local done = q.state == 2
    local tile = S(ICON)
    UI.RoundRect(pad, pad, tile, tile, UI.R(), done and UI.Mix(C.Surface2, C.Ok, 0.18) or UI.Mix(C.Surface2, a, 0.18))
    UI.DrawIcon(done and "check-circle" or (t and t.icon or "gift"), pad + tile / 2, pad + tile / 2, 20,
        done and C.Ok or AV.AccentText(), "fill")

    local tx, tw = self.tx or (pad + tile + S(14)), self.tw or (w - pad * 2 - tile - S(14))
    local y = pad
    for _, l in ipairs(self.titleLines) do
        UI.Text(l, titleF, tx, y, done and C.Text2 or C.Text)
        y = y + UI.LineH(titleF)
    end
    if self.stateText then
        local col = q.state == 1 and AV.AccentText() or q.state == 2 and C.Ok or C.Warn
        UI.DrawPill(self.stateText, w - pad, pad + UI.LineH(titleF) / 2, col, true)
    end

    y = self.descY or y
    for _, l in ipairs(self.descLines or {}) do
        UI.Text(l, descF, tx, y, C.Text2)
        y = y + UI.LineH(descF) + S(2)
    end

    -- Barre d'avancement, qui glisse vers sa valeur.
    if self.progText and self.progY then
        local frac = q.goal > 0 and math.Clamp(q.progress / q.goal, 0, 1) or 0
        local f = UI.Anim(self, "bar", frac, 10)
        local textW = UI.TextW(self.progText, progF)
        local barW = tw - textW - S(12)
        local by = self.progY + S(5)
        UI.Pill(tx, by, barW, S(6), C.Surface2)
        if f > 0.001 then UI.Pill(tx, by, math.max(barW * f, S(6)), S(6), frac >= 1 and C.Ok or a) end
        UI.TextMid(self.progText, progF, tx + tw, self.progY + S(8), C.Text2, TEXT_ALIGN_RIGHT)
    end

    if self.pills and self.pillsY then
        for _, p in ipairs(self.pills) do
            local px, py, ph = tx + p.x, self.pillsY + p.y, S(PILL_H)
            UI.Box(px, py, p.w, ph, C.Surface2, C.Line, ph / 2)
            UI.DrawIcon(p.r.icon, px + S(10) + S(7), py + ph / 2, 14, done and C.Text3 or AV.AccentText(), "fill")
            UI.TextMid(UI.Ellipsis(p.r.text, pillF, p.w - S(10) - S(14) - S(6) - S(10)), pillF,
                px + S(10) + S(14) + S(6), py + ph / 2, done and C.Text3 or C.Text)
        end
    end
end

vgui.Register("AvantagesCard", CARD, "Panel")

-- === Prochaine étape ===========================================================
-- Le bandeau en haut de la liste : tout réclamer, lier son Discord, ou l'avantage le plus proche d'être rempli.

function AV.NextStep(st)
    local ready, pts, xp = 0, 0, 0
    for _, q in ipairs(st.quests) do
        if q.state == 1 then
            ready = ready + 1
            pts, xp = pts + q.points, xp + q.xp
        end
    end
    if ready > 0 then
        return {
            icon = "gift",
            title = Limule.Plural("avantages.next.ready", ready),
            text = A.L("next.ready_text", { points = AV.Number(pts), xp = AV.Number(xp) }),
            cta = ready > 1 and A.L("btn.claim_all") or A.L("btn.claim"), ctaIcon = "gift",
            run = function() AV.Send("claimall") end,
        }
    end

    if st.bot and not st.linked then
        local n = 0
        for _, q in ipairs(st.quests) do
            local t = AV.TYPE[q.kind]
            if t and t.link and q.state == 0 then n = n + 1 end
        end
        if n > 0 then
            return {
                icon = "discord-logo", title = A.L("next.link"), text = Limule.Plural("avantages.next.link_text", n),
                cta = A.L("btn.link"), ctaIcon = "link", run = AV.AskLink,
            }
        end
    end

    local best, bestF
    for _, q in ipairs(st.quests) do
        if q.state == 0 and AV.HasBar(q) and q.goal > 0 and q.progress < q.goal then
            local f = q.progress / q.goal
            if not best or f > bestF then best, bestF = q, f end
        end
    end
    if best then
        local t = AV.TYPE[best.kind]
        return {
            icon = t and t.icon or "gift", title = AV.Title(best), bar = bestF, prog = AV.ProgressText(best),
            text = A.L("next.almost", { left = AV.LeftText(best), points = AV.Number(best.points), xp = AV.Number(best.xp) }),
        }
    end
    return { icon = "check-circle", title = A.L("next.done"), text = A.L("next.done_text") }
end

local BANNER = {}
local B_PAD, B_TILE = 20, 48

function BANNER:Setup()
    local s = AV.NextStep(AV.State)
    self.step = s
    local sig = (s.cta or "") .. "|" .. s.title
    if sig ~= self.btnSig then
        self.btnSig = sig
        if IsValid(self.btn) then self.btn:Remove() end
        self.btn = nil
        if s.cta then
            local b = vgui.Create("LimuleUIButton", self)
            b:SetIcon(s.ctaIcon)
            b:SetLabel(s.cta)
            AV.Primary(b)
            b.DoClick = function(btn)
                btn:SetBusy(true)
                timer.Simple(6, function() if IsValid(btn) then btn:SetBusy(false) end end)
                s.run()
            end
            self.btn = b
        end
    elseif IsValid(self.btn) and self.btn:IsBusy() then
        self.btn:SetBusy(false)
    end
    self:InvalidateLayout()
end

function BANNER:PerformLayout(w, h)
    if not self.step or w < S(200) then return end
    local pad = S(B_PAD)
    local tx = pad + S(B_TILE) + S(18)
    local right = IsValid(self.btn) and (self.btn:GetWide() + S(18)) or 0
    local tw = w - tx - pad - right
    local titleF, textF = UI.Font(17, 700), UI.Font(13, 500)
    self.titleLines = UI.Wrap(self.step.title, titleF, tw)
    self.textLines = UI.Wrap(self.step.text, textF, tw)
    local y = S(18) + UI.LineH(UI.Font(11, 700)) + S(3)
    self.titleY = y
    y = y + #self.titleLines * UI.LineH(titleF) + S(3)
    self.textY = y
    y = y + #self.textLines * (UI.LineH(textF) + S(2))
    if self.step.bar then
        self.barY = y + S(10)
        y = self.barY + S(8)
    end
    local nat = math.max(y + S(18), pad * 2 + S(B_TILE))
    AV.SetHeight(self, nat)
    self.tx, self.tw = tx, tw
    if IsValid(self.btn) then
        self.btn:SetTall(S(40))
        self.btn:SetPos(w - pad - self.btn:GetWide(), math.Round((self:GetTall() - self.btn:GetTall()) / 2))
    end
end

function BANNER:Paint(w, h)
    local s = self.step
    if not s or not self.titleLines then return end
    local C, a = UI.Colors, AV.Accent()
    UI.Box(0, 0, w, h, UI.Mix(C.Surface1, a, 0.09), UI.Mix(C.Line, a, 0.5))
    local tile, pad = S(B_TILE), S(B_PAD)
    local ty = math.Round((h - tile) / 2)
    UI.RoundRect(pad, ty, tile, tile, S(12), UI.Mix(C.Surface2, a, 0.25))
    UI.DrawIcon(s.icon, pad + tile / 2, ty + tile / 2, 26, AV.AccentText(), "fill")

    local tx = self.tx
    UI.Text(Limule.String.Upper(A.L("next.eyebrow")), UI.Font(11, 700), tx, S(18), AV.AccentText())
    local titleF, textF = UI.Font(17, 700), UI.Font(13, 500)
    local y = self.titleY
    for _, l in ipairs(self.titleLines) do
        UI.Text(l, titleF, tx, y, C.Text)
        y = y + UI.LineH(titleF)
    end
    y = self.textY
    for _, l in ipairs(self.textLines) do
        UI.Text(l, textF, tx, y, C.Text2)
        y = y + UI.LineH(textF) + S(2)
    end
    if s.bar and self.barY then
        local progF = UI.Font(12, 500, { mono = true })
        local barW = math.min(self.tw, S(420)) - UI.TextW(s.prog, progF) - S(12)
        local f = UI.Anim(self, "bar", s.bar, 10)
        UI.Pill(tx, self.barY + S(1), barW, S(6), C.Surface3)
        UI.Pill(tx, self.barY + S(1), math.max(barW * f, S(6)), S(6), a)
        UI.TextMid(s.prog, progF, tx + barW + S(12), self.barY + S(4), C.Text2)
    end
end

vgui.Register("AvantagesBanner", BANNER, "Panel")

-- === Avantage obtenu (liste compacte) ==========================================

local DONE = {}

function DONE:Setup(q, first)
    self.q, self.first = q, first
    local parts = {}
    if q.points > 0 then parts[#parts + 1] = A.L("reward.pts", { n = AV.Number(q.points) }) end
    if q.xp > 0 then parts[#parts + 1] = A.L("reward.xp", { n = AV.Number(q.xp) }) end
    self.title = AV.Title(q)
    self.rewards = table.concat(parts, " · ")
    self.when = q.at > 0 and os.date("%d/%m", q.at) or ""
    self:SetTall(S(42))
end

function DONE:Paint(w, h)
    if not self.q then return end
    local C = UI.Colors
    if not self.first then
        surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
        surface.DrawRect(S(16), 0, w - S(32), 1)
    end
    local paused = self.q.state == 3
    local col = paused and C.Warn or C.Ok
    UI.Dot(S(16) + S(11), h / 2, S(22), UI.Mix(C.Surface2, col, 0.25))
    UI.DrawIcon(paused and "pause" or "check", S(16) + S(11), h / 2, 13, col, "bold")
    local whenW = UI.TextW(self.when, UI.Font(12, 500, { mono = true }))
    local rewF = UI.Font(12, 600)
    local rewW = UI.TextW(self.rewards, rewF)
    local x = S(16) + S(22) + S(12)
    UI.TextMid(UI.Ellipsis(self.title, UI.Font(13, 700), w - x - rewW - whenW - S(56)), UI.Font(13, 700), x, h / 2, C.Text2)
    UI.TextMid(self.rewards, rewF, w - S(16) - whenW - S(20), h / 2, C.Text3, TEXT_ALIGN_RIGHT)
    UI.TextMid(self.when, UI.Font(12, 500, { mono = true }), w - S(16), h / 2, C.Text3, TEXT_ALIGN_RIGHT)
end

vgui.Register("AvantagesDoneRow", DONE, "Panel")

