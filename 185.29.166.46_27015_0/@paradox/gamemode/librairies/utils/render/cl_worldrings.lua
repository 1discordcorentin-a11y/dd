-- oink.industries
-- lua source: @paradox/gamemode/librairies/utils/render/cl_worldrings.lua
local Color = Color
local render = render
local cam = cam
local math = math
local table = table
local LocalPlayer = LocalPlayer
local ipairs = ipairs



local color_mask2 = Color(0,0,0,0)

local function drawStencilSphere( pos, ref, compare_func, radius, color, detail )
render.SetStencilReferenceValue( ref )
render.SetStencilCompareFunction( compare_func )
render.DrawSphere(pos, radius, detail, detail, color)
end


function render.StartWorldRings()
render.WORLD_RINGS = {}
cam.IgnoreZ(false)
render.SetStencilEnable(true)

render.SetStencilCompareFunction( STENCIL_ALWAYS )
render.SetStencilPassOperation( STENCIL_KEEP )
render.SetStencilFailOperation( STENCIL_KEEP )
render.SetStencilZFailOperation( STENCIL_KEEP )
render.SetStencilTestMask(255)
render.SetStencilWriteMask(255)
render.ClearStencil()
render.SetColorMaterial()
end



function render.AddWorldRing(pos, radius, thicc, detail)
detail = detail or 25
thicc = thicc or 10
local z = {detail=detail, thicc=thicc, pos=pos, outer_r=radius, inner_r=math.max(radius-thicc,0)}
table.insert(render.WORLD_RINGS, z)
end


function render.FinishWorldRings(color, texture)
local ply = LocalPlayer()
local zones = render.WORLD_RINGS

render.SetStencilZFailOperation( STENCILOPERATION_REPLACE )

for i, zone in ipairs(zones) do
local outer_r = zone.radius
drawStencilSphere(zone.pos, 1, STENCILCOMPARISONFUNCTION_ALWAYS, -zone.outer_r, color_mask2, zone.detail )
end
render.SetStencilZFailOperation( STENCILOPERATION_DECR )
for i, zone in ipairs(zones) do
local outer_r = zone.radius
drawStencilSphere(zone.pos, 1, STENCILCOMPARISONFUNCTION_ALWAYS, zone.outer_r, color_mask2, zone.detail )
end
render.SetStencilZFailOperation( STENCILOPERATION_INCR )
for i, zone in ipairs(zones) do
drawStencilSphere(zone.pos, 1, STENCILCOMPARISONFUNCTION_ALWAYS, -zone.inner_r, color_mask2, zone.detail )
end
render.SetStencilZFailOperation( STENCILOPERATION_DECR )
for i, zone in ipairs(zones) do
drawStencilSphere(zone.pos, 1, STENCILCOMPARISONFUNCTION_ALWAYS, zone.inner_r, color_mask2, zone.detail )
end
render.SetStencilCompareFunction( STENCILCOMPARISONFUNCTION_EQUAL )

local cam_pos = ply:EyePos()
local cam_angle = ply:EyeAngles()
local cam_normal = cam_angle:Forward()
cam.IgnoreZ(true)
render.SetStencilReferenceValue( 1 )

if texture then
render.SetMaterial(texture)
end
render.DrawQuadEasy(cam_pos + cam_normal * 10, -cam_normal,10000,10000,color,cam_angle.roll)
cam.IgnoreZ(false)
render.SetStencilEnable(false)


render.SetColorMaterial()
end
