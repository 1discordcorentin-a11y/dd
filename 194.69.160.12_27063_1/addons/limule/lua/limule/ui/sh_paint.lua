-- oink.industries
-- lua source: addons/limule/lua/limule/ui/sh_paint.lua
--[[ Dégradés sans bandes : lib paint de Jaffies (MIT), copiée dans limule/thirdparty/paint et rangée dans
     Limule.Paint. Elle dessine par maillages, avec un petit shader qui trame les dégradés (plus de marches).
     Chargée à part et protégée : si elle plante (branche de GMod, carte graphique), Limule.Paint reste nil
     et le menu garde ses dégradés en bandes (UI.HGradient). ]]--

local DIR = "limule/thirdparty/paint/"
local FILES = { "main_cl", "batch_cl", "rects_cl", "rounded_boxes_cl", "circles_cl" }

if SERVER then
    for _, f in ipairs(FILES) do AddCSLuaFile(DIR .. f .. ".lua") end
    return
end

Limule.Paint = nil
for _, f in ipairs(FILES) do
    local path = DIR .. f .. ".lua"
    local fn, err = Limule._CompileLua(path) -- version du serveur, pas une copie locale du joueur
    local ok = fn ~= nil
    if ok then ok, err = pcall(fn) end
    if not ok then
        Limule.Log("limule").warn("paint (%s) not loaded, gradients fall back to bands: %s", f, tostring(err or "missing file"))
        Limule.Paint = nil
        break
    end
end
if Limule.Paint and not (Limule.Paint.rects and Limule.Paint.roundedBoxes and Limule.Paint.circles) then Limule.Paint = nil end

