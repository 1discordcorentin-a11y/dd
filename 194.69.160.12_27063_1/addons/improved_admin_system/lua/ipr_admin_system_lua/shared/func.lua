-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/shared/func.lua
local ipr_FuncVgui = {}
ipr_FuncVgui.Bticket = {}
ipr_FuncVgui.BVgui = {}
ipr_FuncVgui.BCmds = {}

if (CLIENT) then
    function Improved_Admin_System:AddCmdBut(name, cmds, icon)
        local ipr_Lenght = #ipr_FuncVgui.BCmds + 1

        ipr_FuncVgui.BCmds[ipr_Lenght] = {}
        ipr_FuncVgui.BCmds[ipr_Lenght]["Name"] = name
        ipr_FuncVgui.BCmds[ipr_Lenght]["Commands"] = cmds
        ipr_FuncVgui.BCmds[ipr_Lenght]["Icon"] = icon
    end

    function Improved_Admin_System:ClearCmdBut()
        ipr_FuncVgui.BCmds = {}
    end

    function Improved_Admin_System:CmdTbl()
        return ipr_FuncVgui.BCmds
    end

    function Improved_Admin_System:AddVGui(int, gui)
        ipr_FuncVgui.BVgui[int] = {}
        ipr_FuncVgui.BVgui[int].gui = gui
    end

    net.Receive("admin_sys:vguimanage", function()
        local ipr_int = net.ReadUInt(4)

        local ipr_Manage = ipr_FuncVgui.BVgui[ipr_int]
        if not ipr_Manage then
            return
        end

        ipr_Manage.gui()
    end)
end

function Improved_Admin_System:AddTicketBut(id, name, link, complement, rating)
    ipr_FuncVgui.Bticket[id] = {}
    ipr_FuncVgui.Bticket[id]["NameButton"] = name
    ipr_FuncVgui.Bticket[id]["Rating"] = rating
    ipr_FuncVgui.Bticket[id]["WebLink"] = link
    ipr_FuncVgui.Bticket[id]["Manage"] = (link == "") and not complement and 2 or (link ~= "") and 1 or 0
end

function Improved_Admin_System:Tickets()
    return ipr_FuncVgui.Bticket
end

local ipr_Langs = {}

function Improved_Admin_System:ReturnLang(name)
    return ipr_Langs[name] or "Text Manquant !"
end

function Improved_Admin_System:AddLang(tbl)
    if not ipr_Langs[tbl.Name] then
        ipr_Langs[tbl.Name] = tbl.Text
    end
end
