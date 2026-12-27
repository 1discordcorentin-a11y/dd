-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/admin/cl_admin.lua
-- Admin menu window (HTML). The server opens it (net JailBreak:Admin_Open) after checking jb_menu,
-- then streams data (JailBreak:Admin_Data). Every click goes back to the server, which checks the permission again.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local panel, ready, pending = nil, false, {}

local function Run(json)
    if not IsValid(panel) then return end
    if not ready then pending[#pending + 1] = json return end
    panel:QueueJavascript("JB.recv(" .. json .. ")")
end

function JailBreak:AdminMenuRun(json) Run(json) end -- screen grabs (detect/cl_grab.lua)

function JailBreak:CloseAdminMenu()
    if IsValid(panel) then panel:Remove() end
    panel, ready, pending = nil, false, {}
end

function JailBreak:OpenAdminMenu()
    if IsValid(panel) then return end
    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("admin", panel, function() JailBreak:CloseAdminMenu() end)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:MakePopup()
    panel:SetKeyboardInputEnabled(true) -- player search field
    panel.OnDocumentReady = function(s)
        s:AddFunction("jb", "req", function(json)
            net.Start("JailBreak:Admin_Request")
            net.WriteString(tostring(json or "{}"))
            net.SendToServer()
        end)
        s:AddFunction("jb", "close", function() JailBreak:CloseAdminMenu() end)
        s:AddFunction("jb", "copy", function(text) SetClipboardText(tostring(text or "")) end) -- Logs tab
        s:AddFunction("jb", "grabfetch", function(id) JailBreak:GrabFetch(tonumber(id) or 0) end) -- Détections tab
        s:AddFunction("jb", "grabsave", function(id, jpeg)
            Run(util.TableToJSON({ kind = "toast", data = { text = JailBreak:GrabSave(tonumber(id) or 0, jpeg), ok = true } }))
        end)
        ready = true
        for _, json in ipairs(pending) do s:QueueJavascript("JB.recv(" .. json .. ")") end
        pending = {}
    end
    local m = self.AdminMarkup
    panel:SetHTML(self.UI:Document(m.body, m.css .. (self.UI.BadgeCSS or ""), m.js))
end

net.Receive("JailBreak:Admin_Open", function()
    JailBreak:OpenAdminMenu()
end)

net.Receive("JailBreak:Admin_Data", function()
    local len = net.ReadUInt(32)
    local raw = util.Decompress(net.ReadData(len) or "")
    if raw and raw ~= "" then Run(raw) end
end)

-- Escape closes the menu instead of opening the game menu
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if IsValid(panel) then
        self:CloseAdminMenu()
        return false
    end
end, "Admin_Escape")

