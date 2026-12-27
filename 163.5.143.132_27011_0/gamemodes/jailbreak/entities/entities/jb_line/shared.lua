-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_line/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Ligne de couleur"
ENT.Category = "Jailbreak"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

-- Painted line, placed with !jbedit (type "line", mapedit/sh_mapedit.lua). Only seen: no collision, no effect in game.
function ENT:SetupDataTables()
    self:NetworkVar("Vector", 0, "LineStart")
    self:NetworkVar("Vector", 1, "LineEnd")
    self:NetworkVar("Vector", 2, "LineNormal") -- direction the painted surface faces
    self:NetworkVar("Int", 0, "LineWidth")
    self:NetworkVar("String", 0, "LineColor")  -- key of JailBreak.MapEdit.LineColors
end

