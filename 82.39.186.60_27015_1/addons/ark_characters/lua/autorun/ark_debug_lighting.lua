-- oink.industries
-- lua source: addons/ark_characters/lua/autorun/ark_debug_lighting.lua
-- Diagnostic de l'eclairage effectivement charge sur le client.
if SERVER then AddCSLuaFile() return end
-- Certaines API natives ne renvoient AUCUNE valeur pour une cle absente.
-- Un parametre nomme transforme ce cas en nil avant tostring.
local function Value(value)
    if value == nil then return "indisponible" end
    return tostring(value)
end
concommand.Add("ark_debug_lighting", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:IsSuperAdmin() then return end
    local lines = {}
    local function out(s) lines[#lines + 1] = s; print(s) end
    out("=== ARK ECLAIRAGE JOUEUR ===")
    for _, name in ipairs({"mat_fullbright", "r_ambientboost", "r_modelAmbientMin", "r_shadows", "r_dynamic"}) do
        local cv = GetConVar(name)
        out(name .. "=" .. (cv and cv:GetString() or "indisponible"))
    end
    out("Lumiere aux pieds=" .. Value(render.GetLightColor(ply:GetPos() + Vector(0, 0, 8))))
    out("Lumiere aux yeux=" .. Value(render.GetLightColor(ply:EyePos())))
    local function inspect(label, ent)
        if not IsValid(ent) then return end
        out(label .. "=" .. Value(ent:GetModel()) .. " global=" .. ent:GetMaterial())
        if ent.RenderOverride then
            local info = debug.getinfo(ent.RenderOverride, "S")
            out("RenderOverride=" .. Value(info.short_src) .. ":" .. Value(info.linedefined))
        end
        for i, original in ipairs(ent:GetMaterials() or {}) do
            local override = ent:GetSubMaterial(i - 1)
            local path = ent:GetMaterial() ~= "" and ent:GetMaterial()
                or (override and override ~= "" and override or original)
            local clean = path:gsub("^!", "")
            local mat = Material(clean)
            out("slot " .. (i - 1) .. "=" .. path .. " shader=" .. Value(mat:GetShader())
                .. " selfillum=" .. Value(mat:GetInt("$selfillum"))
                .. " flags=" .. Value(mat:GetInt("$flags")))
        end
    end
    inspect("Corps", ply); inspect("Tete", ply.ARKHead)
    -- Identifier les hooks de la version en jeu, qui peut differer du depot.
    local all = hook.GetTable()
    for _, event in ipairs({"PrePlayerDraw", "PostPlayerDraw", "PreDrawOpaqueRenderables"}) do
        local names = {}
        for name in pairs(all[event] or {}) do names[#names + 1] = name end
        table.sort(names, function(a,b) return Value(a)<Value(b) end)
        for _, name in ipairs(names) do
            local fn = all[event][name]
            if isfunction(fn) then
                local info = debug.getinfo(fn, "S")
                out(event .. " / " .. Value(name) .. " / " .. Value(info.short_src) .. ":" .. Value(info.linedefined))
            end
        end
    end
    out("=== FIN ARK ECLAIRAGE ===")
    file.CreateDir("ark_debug")
    file.Write("ark_debug/eclairage_joueur.txt", table.concat(lines, "\n"))
    print("Rapport : garrysmod/data/ark_debug/eclairage_joueur.txt")
end)

