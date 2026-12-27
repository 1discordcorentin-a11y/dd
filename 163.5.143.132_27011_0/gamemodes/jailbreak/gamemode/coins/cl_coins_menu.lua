-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/coins/cl_coins_menu.lua
-- Window of the VIP machine (HTML, cl_coins_vip_markup.lua). The server says what can be bought and does every purchase.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local panel, ready, ent, state

local function Items()
    local out = {}
    for i, it in ipairs(JailBreak.Coins.Items) do
        local s = state.items and state.items[it.id] or {}
        out[i] = {
            id = it.id, tab = it.tab, shelf = it.shelf, icon = it.icon, code = it.code, name = it.name, price = it.price, meta = it.meta, desc = it.desc,
            say = it.say, listen = it.listen, owned = s.owned, on = s.on, block = s.block, wait = s.wait,
        }
        if it.id == "radio" then
            local opts = {}
            for _, song in ipairs(JailBreak.Coins.Songs) do
                if file.Exists("sound/" .. song.file, "GAME") then opts[#opts + 1] = { id = song.id, name = song.name } end
            end
            out[i].opts = opts
            if #opts == 0 then out[i].opts, out[i].block = nil, "Musiques introuvables" end
        end
    end
    return out
end

function JailBreak:VipPush()
    if not ready or not IsValid(panel) or not state then return end
    local running, queued = self:GiftsRunning()
    self.UI:Push(panel, "vip", { me = LocalPlayer():Nick(), coins = state.coins, items = Items(), running = running, queued = queued })
end

local function Send(what, id, opt)
    net.Start("JailBreak:Coins_Act")
    net.WriteString(what)
    net.WriteString(id or "")
    net.WriteString(opt or "")
    net.SendToServer()
end

function JailBreak:CloseVip()
    if IsValid(panel) then
        panel:Remove()
        Send("close")
        self:SongPreview() -- stops the extract
    end
    panel, ready, ent, state = nil, false, nil, nil
end

local function Open(machine)
    JailBreak:CloseVip()
    ent = machine
    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("vip", panel, function() JailBreak:CloseVip() end)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:MakePopup()
    panel:SetKeyboardInputEnabled(false)
    panel.OnDocumentReady = function(self)
        self:AddFunction("jb", "close", function() JailBreak:CloseVip() end)
        self:AddFunction("jb", "buy", function(id, opt) Send("buy", tostring(id), tostring(opt or "")) end)
        self:AddFunction("jb", "equip", function(id) Send("equip", tostring(id)) end)
        self:AddFunction("jb", "listen", function(id, opt)
            if id == "radio" then JailBreak:SongPreview(tostring(opt)) else JailBreak:KillSound(tostring(id), true) end
        end)
        ready = true
        JailBreak:VipPush()
    end
    local m = JailBreak.VipMarkup
    panel:SetHTML(JailBreak.UI:Document(m.body, m.css, m.js))
end

net.Receive("JailBreak:Coins_Open", function()
    local machine = net.ReadEntity()
    if IsValid(machine) then Open(machine) end
end)
net.Receive("JailBreak:Coins_State", function()
    state = util.JSONToTable(net.ReadString())
    JailBreak:VipPush()
end)
net.Receive("JailBreak:Coins_Result", function()
    local ok, id, msg = net.ReadBool(), net.ReadString(), net.ReadString()
    if IsValid(panel) then JailBreak.UI:Push(panel, "vipresult", { ok = ok, id = id, msg = msg }) end
    if ok then JailBreak:SongPreview() else surface.PlaySound("buttons/button10.wav") end
end)

-- Escape closes the window instead of opening the game menu, E closes it too
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if IsValid(panel) then self:CloseVip() return false end
end, "Vip_Escape")
JailBreak.AddHook("PlayerBindPress", function(self, ply, bind, pressed)
    if pressed and IsValid(panel) and string.find(bind, "+use", 1, true) then self:CloseVip() return true end
end, "Vip_UseCloses")

-- Too far, dead or hit: close
local lastHealth = 0
timer.Create("JailBreak:Vip_Distance", 0.2, 0, function()
    if not IsValid(panel) then lastHealth = 0 return end
    local ply = LocalPlayer()
    local total = ply:Health() + ply:Armor()
    if not IsValid(ent) or not ply:Alive() or total < lastHealth or ply:GetPos():Distance(ent:GetPos()) > JailBreak.Coins.Machine.useDistance + 20 then
        JailBreak:CloseVip()
    end
    lastHealth = total
end)

