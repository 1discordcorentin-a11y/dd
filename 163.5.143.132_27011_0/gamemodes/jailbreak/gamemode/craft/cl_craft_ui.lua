-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/craft/cl_craft_ui.lua
-- Craft table window in HTML. Opened by the server (net "CraftMenu_Open") when the player uses a table.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local panel, ready, current = nil, false, nil

local function Data()
    local ply = LocalPlayer()
    return {
        role = JailBreak:TeamThemeKey(ply:Team()),
        title = "Établi",
        location = current.location or "",
        bench = current.bench,
        items = JailBreak.Inventory or {},
        recipes = current.recipes,
        hint = "Les recettes dépendent du type d'établi et de l'endroit",
    }
end

local function Push()
    if not ready or not IsValid(panel) or not current then return end
    panel:QueueJavascript("JB.emit('craft'," .. util.TableToJSON(Data()) .. ")")
end

function JailBreak:CloseCraftMenu()
    if IsValid(panel) then panel:Remove() end
    panel, ready, current = nil, false, nil
end

function JailBreak:OpenCraftMenu(recipes, bench, location)
    self:CloseCraftMenu()
    current = { recipes = recipes, bench = bench, location = location }

    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("craft", panel, function() JailBreak:CloseCraftMenu() end)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:MakePopup()
    panel:SetKeyboardInputEnabled(false) -- like the vending machine: the player can still move, the mouse clicks the menu
    panel.OnDocumentReady = function(self)
        self:AddFunction("jb", "craft", function(id)
            net.Start("CraftMenu_CraftRequest")
            net.WriteString(tostring(id))
            net.SendToServer()
        end)
        self:AddFunction("jb", "close", function() JailBreak:CloseCraftMenu() end)
        ready = true
        Push()
    end
    local m = self.CraftMarkup
    panel:SetHTML(self.UI:Document(m.body, m.css, m.js))
end

-- Escape closes the window instead of opening the game menu
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if IsValid(panel) then
        self:CloseCraftMenu()
        return false
    end
end, "Craft_Escape")

-- E again closes the window (and does not use the table a second time)
JailBreak.AddHook("PlayerBindPress", function(self, ply, bind, pressed)
    if pressed and IsValid(panel) and string.find(bind, "+use", 1, true) then
        self:CloseCraftMenu()
        return true
    end
end, "Craft_UseCloses")

-- New inventory from the server (after a craft): refresh the cards
JailBreak.AddHook("JailBreak:InventoryUpdated", function() Push() end, "Craft_UI")

-- Too far from the table: close
timer.Create("JailBreak:Craft_Distance", 0.5, 0, function()
    if not IsValid(panel) or not current then return end
    local ply = LocalPlayer()
    if not ply:Alive() or (current.ent ~= nil and (not IsValid(current.ent) or ply:GetPos():Distance(current.ent:GetPos()) > 120)) then
        JailBreak:CloseCraftMenu()
    end
end)

net.Receive("CraftMenu_Open", function()
    local recipes = net.ReadTable()
    local bench = net.ReadString()
    local ent = net.ReadEntity()
    JailBreak:OpenCraftMenu(recipes, bench, ent:GetNW2String("location", ""))
    current.ent = ent
end)

net.Receive("CraftMenu_CraftResult", function()
    local ok = net.ReadBool()
    local message = net.ReadString()
    notification.AddLegacy(ok and ("Fabriqué : " .. message) or message, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 3)
    surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
end)

