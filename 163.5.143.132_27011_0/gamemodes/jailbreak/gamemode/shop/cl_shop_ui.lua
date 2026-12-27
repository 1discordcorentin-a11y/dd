-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/shop/cl_shop_ui.lua
-- Vending machine window in HTML. Opened by the server (net "JailBreak:Shop_Open") when the player uses a machine.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local panel, ready, current = nil, false, nil
local lastMoney

local function Data()
    local ply = LocalPlayer()
    return {
        role = JailBreak:TeamThemeKey(ply:Team()),
        title = "Distributeur",
        location = IsValid(current.ent) and current.ent:GetNW2String("location", "") or "",
        money = ply:GetNW2Int("jb_money", 0),
        products = current.products or JailBreak.Shop.Products,
        blocked = current.blocked or {},
        hint = "",
    }
end

local function Push()
    if not ready or not IsValid(panel) or not current then return end
    panel:QueueJavascript("JB.emit('shop'," .. util.TableToJSON(Data()) .. ")")
end

function JailBreak:CloseShop()
    if IsValid(panel) then panel:Remove() end
    panel, ready, current = nil, false, nil
end

-- offer: { {id, price} } sold by this machine (map edit mode), nil = whole catalogue
local function Products(offer)
    if not istable(offer) then return nil end
    local out = {}
    for _, it in ipairs(offer) do
        local p = JailBreak.Shop.ById[it.id]
        if p then
            local copy = table.Copy(p)
            copy.price = it.price
            out[#out + 1] = copy
        end
    end
    return out
end

function JailBreak:OpenShop(ent, blocked, offer)
    self:CloseShop()
    current = { ent = ent, blocked = blocked, products = Products(offer) }
    lastMoney = nil

    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("shop", panel, function() JailBreak:CloseShop() end)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:MakePopup()
    panel:SetKeyboardInputEnabled(false)
    panel.OnDocumentReady = function(self)
        self:AddFunction("jb", "buy", function(id)
            if not current or not IsValid(current.ent) then return end
            net.Start("JailBreak:Shop_Buy")
            net.WriteEntity(current.ent)
            net.WriteString(tostring(id))
            net.SendToServer()
        end)
        self:AddFunction("jb", "close", function() JailBreak:CloseShop() end)
        ready = true
        Push()
    end
    -- Money is a networked var: refresh the window when it changes.
    -- Keep DHTML's own Think: it is what runs the queued JavaScript (overriding it left the window empty).
    local baseThink = panel.Think
    panel.Think = function(s)
        if baseThink then baseThink(s) end
        local money = LocalPlayer():GetNW2Int("jb_money", 0)
        if money ~= lastMoney then lastMoney = money; Push() end
    end
    local m = self.ShopMarkup
    panel:SetHTML(self.UI:Document(m.body, m.css, m.js))
end

-- Escape closes the window instead of opening the game menu
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if IsValid(panel) then
        self:CloseShop()
        return false
    end
end, "Shop_Escape")

-- E again closes the window (and does not use the machine a second time)
JailBreak.AddHook("PlayerBindPress", function(self, ply, bind, pressed)
    if pressed and IsValid(panel) and string.find(bind, "+use", 1, true) then
        self:CloseShop()
        return true
    end
end, "Shop_UseCloses")

-- Too far from the machine, or dead: close
timer.Create("JailBreak:Shop_Distance", 0.5, 0, function()
    if not IsValid(panel) or not current then return end
    local ply = LocalPlayer()
    if not IsValid(current.ent) or not ply:Alive() or ply:GetPos():Distance(current.ent:GetPos()) > JailBreak.Shop.USE_DISTANCE then
        JailBreak:CloseShop()
    end
end)

net.Receive("JailBreak:Shop_Open", function()
    local ent = net.ReadEntity()
    local blocked = net.ReadTable()
    local offer = net.ReadTable()
    JailBreak:OpenShop(ent, blocked, offer)
end)

net.Receive("JailBreak:Shop_Result", function()
    local ok = net.ReadBool()
    local message = net.ReadString()
    local blocked = net.ReadTable()
    if current then current.blocked = blocked; Push() end
    notification.AddLegacy(ok and ("Acheté : " .. message) or message, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 3)
    surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
end)

