-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_line/cl_init.lua
include("shared.lua")

-- Drawn from one hook, not from ENT:Draw: that one is skipped when the engine has the wrong bounds for the entity,
-- which made the lines disappear once they were spawned again (new round, save or test in !jbedit; user 2026-12-27).
local PIECE = 64    -- units: one light sample per piece, so the paint is dark where the floor is dark
local REFRESH = 0.5 -- seconds between two looks at which lines exist and whether they changed

function ENT:Draw() end

local function Light(pos, normal)
    local l = render.ComputeLighting(pos + normal * 2, normal)
    return math.Clamp(math.max(l.x, l.y, l.z, 0) ^ (1 / 2.2) * 1.3, 0.35, 1)
end

-- The key goes with the mesh: OnRemove also runs on entities that stay (full update), they must build it again
function ENT:FreeMesh()
    if self.PaintMesh then self.PaintMesh:Destroy() end
    self.PaintMesh, self.PaintKey = nil, nil
end

function ENT:BuildMesh()
    local ME = JailBreak.MapEdit
    local a, b, side, normal = ME:LineShape(self:GetLineStart(), self:GetLineEnd(), self:GetLineNormal(), self:GetLineWidth())
    if not a then return end -- values not received yet
    local color = (ME.LineColors[self:GetLineColor()] or ME.LineColors.blue).color
    local n = math.Clamp(math.ceil(a:Distance(b) / PIECE), 1, 256)

    local cols = {}
    for i = 0, n do
        local k = Light(LerpVector(i / n, a, b), normal)
        cols[i] = { color.r * k, color.g * k, color.b * k }
    end
    self.PaintMesh = Mesh(ME.LineMaterial)
    mesh.Begin(self.PaintMesh, MATERIAL_QUADS, n)
    local function vertex(pos, c)
        mesh.Position(pos)
        mesh.Normal(normal)
        mesh.TexCoord(0, 0, 0)
        mesh.Color(c[1], c[2], c[3], 255)
        mesh.AdvanceVertex()
    end
    for i = 1, n do
        local p, q = LerpVector((i - 1) / n, a, b), LerpVector(i / n, a, b)
        vertex(p - side, cols[i - 1])
        vertex(p + side, cols[i - 1])
        vertex(q + side, cols[i])
        vertex(q - side, cols[i])
    end
    mesh.End()
end

function ENT:RefreshLine()
    if not self.GetLineStart then return end
    local key = table.concat({ tostring(self:GetLineStart()), tostring(self:GetLineEnd()), tostring(self:GetLineNormal()),
        self:GetLineWidth(), self:GetLineColor() }, "|")
    if key == self.PaintKey then return end
    self:FreeMesh()
    self.PaintKey = key
    self:BuildMesh()
end

function ENT:OnRemove() self:FreeMesh() end

local lines, nextLook = {}, 0
hook.Add("PostDrawOpaqueRenderables", "JailBreak:MapLines", function(depth, sky)
    if depth or sky or not (JailBreak.MapEdit and JailBreak.MapEdit.LineMaterial) then return end
    if RealTime() >= nextLook then
        nextLook = RealTime() + REFRESH
        lines = ents.FindByClass("jb_line")
        for _, ent in ipairs(lines) do if ent.RefreshLine then ent:RefreshLine() end end
    end
    if #lines == 0 then return end
    render.SetMaterial(JailBreak.MapEdit.LineMaterial)
    for _, ent in ipairs(lines) do
        if IsValid(ent) and ent.PaintMesh then ent.PaintMesh:Draw() end
    end
end)

