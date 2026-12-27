-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/_core/sh_init.lua
-- Core Functions
function aradio.L(key, ...)
    if !aradio.Lang[key] then
        print("[aradio] Missing text in language table : " .. key)
    end

    if ... and aradio.Lang[key] then
        return string.format( aradio.Lang[key], ... )
    else
        return aradio.Lang[key] or key
    end
end

function aradio.NetCD(ply, name, cd)
    if IsValid(ply) then
        name = "aradio_" .. name

        if (ply[name] or 0) + cd < CurTime() then
            ply[name] = CurTime()

            return true
        end
    end
end
