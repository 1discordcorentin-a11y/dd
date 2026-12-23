-- oink.industries
-- lua source: addons/ld_mapscript/lua/autorun/ld_mapscript_safety.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ld_mapscript/cl_safety.lua")
    AddCSLuaFile("sam/modules/sh_ld_reactor.lua")
    include("ld_mapscript/sv_safety.lua")
    print("[LD Mapscript] Reactor safety loaded (SAM commands: reactor / reactor_status).")
else
    include("ld_mapscript/cl_safety.lua")
end

-- Enregistre les commandes dans les deux realms, meme si SAM charge plus tard.
local registeredSAM
local function Register()
    local sam = _G.sam
    if not sam or not sam.command or not sam.command.new then return end

    local command = sam.command
    local permissions = sam.permissions
    if registeredSAM == sam and command.get_command("reactor_status")
        and command.get_command("reactor_approve") and command.get_command("reactor_revoke")
        and command.get_command("reactor_abort") and permissions and permissions.exists
        and permissions.exists("ld_mapscript_approve_meltdown")
        and (CLIENT or (sam.ranks and sam.ranks.ranks_loaded and sam.ranks.ranks_loaded())) then
        return
    end

    include("sam/modules/sh_ld_reactor.lua")
    registeredSAM = sam
end
Register()
hook.Add("InitPostEntity", "LD.Reactor.Commands", Register)
hook.Add("PostGamemodeLoaded", "LD.Reactor.Commands", Register)
timer.Create("LD.Reactor.Commands", 1, 30, Register)
if CLIENT then
    timer.Create("LD.Reactor.Menu", 1, 0, function()
        local sam = _G.sam
        if not sam or not sam.menu or not sam.menu.open_menu then return end
        local original = sam.menu.open_menu
        sam.menu.open_menu = function(...)
            Register()
            return original(...)
        end
        timer.Remove("LD.Reactor.Menu")
    end)
end

-- Diagnostic de lecture seulement : disponible serveur et client, sans modifier le reacteur.
concommand.Add("ld_reactor_debug", function(ply)
    if SERVER and IsValid(ply) and (not LDMapScriptSafety or not LDMapScriptSafety.Allowed(ply)) then return end
    Register()
    local sam = _G.sam
    local loaded = sam and sam.command and sam.command.get_command("reactor_status")
    print("[LD Reactor] realm=" .. (SERVER and "server" or "client") .. " map=" .. game.GetMap()
        .. " command=" .. tostring(loaded ~= nil and loaded ~= false))
    if SERVER then
        local reactor = A13 and A13.Reactor
        print("[LD Reactor] reactor=" .. tostring(reactor ~= nil)
            .. " arms=" .. tostring(A13 and A13.MapEnts and A13.MapEnts.Arms_Lua and table.Count(A13.MapEnts.Arms_Lua) or 0)
            .. " blackout=" .. tostring(A13 and A13.Blackout))
        if reactor then
            local core = reactor.Core
            print(("[LD Reactor] temp=%.2f pressure=%.2f field=%.0f volume=%.2f running=%s starting=%s thinkTimeLeft=%s"):format(
                core.Temp, core.Pressure, core.MagneticField, core.Volume, tostring(reactor.Running),
                tostring(reactor.Starting), tostring(timer.TimeLeft("A13.Reactor.Think"))))
        end
        local keycards = _G.SCPKC
        if reactor and keycards and keycards.GetGateAccessEntity then
            for _, name in ipairs({
                "start_generator", "startup", "beam_pre", "laser_button", "Arm_button", "laser_button2",
                "emer_shut", "center_larger_door", "center_smaller_door"
            }) do
                local ent = ents.FindByName(name)[1]
                if IsValid(ent) then
                    local gate = keycards.GetGateAccessEntity(ent)
                    print(("[LD Reactor] keycards %s mapID=%d gate=%s"):format(name, ent:MapCreationID(),
                        IsValid(gate) and tostring(gate:MapCreationID()) or "none"))
                end
            end
        end
    end
end)

