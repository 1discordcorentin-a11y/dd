-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/inventory/cl_inventory_ui.lua
-- Inventory window in HTML, toggled with the I key. The mouse is shown (to drop resources); the keyboard stays in game so the player keeps moving.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local KEY = KEY_I
local panel, ready, lastJSON = nil, false, nil
local chatOpen = false

hook.Add("StartChat", "JailBreak:Inventory_Chat", function() chatOpen = true end)
hook.Add("FinishChat", "JailBreak:Inventory_Chat", function() chatOpen = false end)

local function Data()
    local ply = LocalPlayer()
    return {
        role = JailBreak:TeamThemeKey(ply:Team()),
        money = ply:GetNW2Int("jb_money", 0),
        items = JailBreak.Inventory or {},
    }
end

local function Push(force)
    if not ready or not IsValid(panel) or not panel:IsVisible() then return end
    local json = util.TableToJSON(Data())
    if not force and json == lastJSON then return end
    lastJSON = json
    panel:QueueJavascript("JB.emit('inventory'," .. json .. ")")
end

local function Create()
    if IsValid(panel) then panel:Remove() end
    ready, lastJSON = false, nil
    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("inventory", panel, function() if IsValid(panel) then panel:SetVisible(false) end end, true)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:SetVisible(false)
    panel.OnDocumentReady = function(self)
        -- JS -> Lua: click on a slot = drop 1, right click = drop all
        self:AddFunction("jb", "drop", function(res, all)
            net.Start("JailBreak:DropResource")
            net.WriteString(tostring(res))
            net.WriteBool(all == true)
            net.SendToServer()
        end)
        self:AddFunction("jb", "close", function() JailBreak:ToggleInventory(false) end)
        ready = true
        Push(true)
    end
    local m = JailBreak.InventoryMarkup
    panel:SetHTML(JailBreak.UI:Document(m.body, m.css, m.js))
end

function JailBreak:ToggleInventory(state)
    if not IsValid(panel) then Create() end
    if state == nil then state = not panel:IsVisible() end
    panel:SetVisible(state)
    if state then
        panel:MakePopup()                    -- mouse visible and usable
        panel:SetKeyboardInputEnabled(false) -- keyboard stays in game: moving, I to close
        Push(true)
    end
end

hook.Add("PlayerButtonDown", "JailBreak:Inventory_Key", function(ply, btn)
    if btn ~= KEY or not IsFirstTimePredicted() then return end
    if ply ~= LocalPlayer() or chatOpen or gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) then return end
    JailBreak:ToggleInventory()
end)

-- Escape closes the window instead of opening the game menu
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if IsValid(panel) and panel:IsVisible() then
        self:ToggleInventory(false)
        return false
    end
end, "Inventory_Escape")

-- Dead: close
timer.Create("JailBreak:Inventory_Alive", 0.5, 0, function()
    if IsValid(panel) and panel:IsVisible() and not LocalPlayer():Alive() then JailBreak:ToggleInventory(false) end
end)

-- Refresh: when the server sends the inventory, and a few times per second for the money
JailBreak.AddHook("JailBreak:InventoryUpdated", function() Push(false) end, "Inventory_UI")
timer.Create("JailBreak:Inventory_UI", 0.25, 0, function() Push(false) end)

JailBreak.AddHook("InitPostEntity", Create, "Inventory_Preload")
JailBreak.AddHook("OnScreenSizeChanged", Create, "Inventory_Resize")
JailBreak.UI:Rebuild("inventory", Create) -- Lua refresh
concommand.Add("jb_inventory_reload", Create)

