-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_debug.lua
--[[ LimuleLib v2 — système de debug (pas de log verbeux).
     Off par défaut, no-op total quand désactivé, canaux par sous-système,
     tag de réalm [SV]/[CL]. Active avec `limulelib_debug 1`.

     Usage :
         local dbg = LimuleLib.Debugger("modules")
         dbg("module chargé", id)
     Hot path :
         if LimuleLib.Debug.On("modules") then dbg("dump", util.TableToJSON(t)) end
]]

LimuleLib = LimuleLib or {}
LimuleLib.Debug = LimuleLib.Debug or {}
LimuleLib.Debug.Channels = LimuleLib.Debug.Channels or {} -- canaux connus (remplis par Debugger)

local enabled = CreateConVar("limulelib_debug", "0", FCVAR_ARCHIVE, "Active le debug de LimuleLib")
local disabled = {} -- canaux coupés individuellement

function LimuleLib.Debug.SetChannel(channel, on)
    disabled[channel] = (on == false) and false or nil
end

function LimuleLib.Debug.On(channel)
    if not enabled:GetBool() then return false end
    if channel and disabled[channel] == false then return false end
    return true
end

local realmTag = SERVER and "[SV]" or "[CL]"
local colTag = Color(120, 180, 255)

function LimuleLib.Debugger(channel)
    LimuleLib.Debug.Channels[channel] = true
    local tag = realmTag .. "[" .. channel .. "] "
    return function(...)
        if not LimuleLib.Debug.On(channel) then return end
        MsgC(colTag, tag, color_white, ...)
        Msg("\n")
    end
end

-- Exécute fn en protégé : une erreur ne casse pas le chargement, elle est remontée proprement.
function LimuleLib.SafeCall(label, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        ErrorNoHalt("[LimuleLib] " .. tostring(label) .. " a echoue : " .. tostring(err) .. "\n")
    end
    return ok
end

