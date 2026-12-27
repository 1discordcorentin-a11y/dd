-- oink.industries
-- lua source: @entities/lvs_wheeldrive_wheel/cl_skidmarks.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")

ENT.SkidmarkMaterial = Material("sprites/lvs/skidmark")
ENT.SkidmarkMaterialDamaged = Material("sprites/lvs/skidmark_damaged")

ENT.SkidmarkTraceAdd = Vector(0,0,10)
ENT.SkidmarkDelay = 0.05
ENT.SkidmarkLifetime = 12

ENT.SkidmarkRed = 0
ENT.SkidmarkGreen = 0
ENT.SkidmarkBlue = 0
ENT.SkidmarkAlpha = 150

ENT.SkidmarkSurfaces = {
[""] = true,
["concrete"] = true,
["plastic_barrel_buoyant"] = true,
["phx_rubbertire2"] = true,
["tile"] = true,
["metal"] = true,
["boulder"] = true,
["default"] = true,
}

ENT.DustEffectSurfaces = {
["sand"] = true,
["dirt"] = true,
["grass"] = true,
["antlionsand"] = true,
["gravel"] = true,
}


local SkidmarkWheels = {}
local SkidmarkColor = Color( 0, 0, 0, 0 )

function ENT:GetSkidMarks()
if not istable( self._activeSkidMarks ) then
self._activeSkidMarks = {}
end

return self._activeSkidMarks
end

function ENT:StartSkidmark( pos )
if self:GetWidth() <= 0 or self._SkidMarkID or not LVS.ShowTraileffects then return end

local ID = 1
for _,_ in ipairs( self:GetSkidMarks() ) do
ID = ID + 1
end

self._activeSkidMarks[ ID ] = {
active = true,
startpos = pos + self.SkidmarkTraceAdd,
delay = CurTime() + self.SkidmarkDelay,
damaged = self:GetNWDamaged(),
positions = {},
}

self._SkidMarkID = ID

SkidmarkWheels[ self ] = true
end

function ENT:FinishSkidmark()
local EntTable = self:GetTable()

if not EntTable._SkidMarkID then return end

self._activeSkidMarks[ EntTable._SkidMarkID ].active = false

local Num = #EntTable._activeSkidMarks[ EntTable._SkidMarkID ].positions

for i = 0, 3 do
if not EntTable._activeSkidMarks[ EntTable._SkidMarkID ].positions[ Num - i ] then break end

EntTable._activeSkidMarks[ self._SkidMarkID ].positions[ Num - i ].alpha = EntTable._activeSkidMarks[ self._SkidMarkID ].positions[ Num - i ].alpha * ((1 + i) / 4)
end

EntTable._SkidMarkID = nil
end

function ENT:RemoveSkidmark( id )
if not id then return end

self._activeSkidMarks[ id ] = nil
end

function ENT:CalcSkidmark( trace, Filter )
local T = CurTime()
local CurActive = self:GetSkidMarks()[ self._SkidMarkID ]

if not CurActive or not CurActive.active or CurActive.delay >= T then return end

CurActive.delay = T + self.SkidmarkDelay

local W = self:GetWidth()

local cur = trace.HitPos + self.SkidmarkTraceAdd * 0.5

local prev = CurActive.positions[ #CurActive.positions ]

if not prev then
local sub = cur - CurActive.startpos

local L = sub:Length() * 0.5
local C = (cur + CurActive.startpos) * 0.5

local Ang = sub:Angle()
local Forward = Ang:Right()
local Right = Ang:Forward()

local p1 = C + Forward * W + Right * L
local p2 = C - Forward * W + Right * L

local t1 = util.TraceLine( { start = p1, endpos = p1 - self.SkidmarkTraceAdd } )
local t2 = util.TraceLine( { start = p2, endpos = p2 - self.SkidmarkTraceAdd } )

prev = {
px = CurActive.startpos,
p1 = t1.HitPos + t1.HitNormal,
p2 = t2.HitPos + t2.HitNormal,
lifetime = T + self.SkidmarkLifetime - self.SkidmarkDelay,
alpha = 0,
}
end

local sub = cur - prev.px

local L = sub:Length() * 0.5
local C = (cur + prev.px) * 0.5

local Ang = sub:Angle()
local Forward = Ang:Right()
local Right = Ang:Forward()

local p1 = C + Forward * W + Right * L
local p2 = C - Forward * W + Right * L

local t1 = util.TraceLine( { start = p1, endpos = p1 - self.SkidmarkTraceAdd, filter = Filter, } )
local t2 = util.TraceLine( { start = p2, endpos = p2 - self.SkidmarkTraceAdd, filter = Filter, } )

local nextID = #CurActive.positions + 1

CurActive.positions[ nextID ] = {
px = cur,
p1 = t1.HitPos + t1.HitNormal,
p2 = t2.HitPos + t2.HitNormal,
lifetime = T + self.SkidmarkLifetime,
alpha = math.min( nextID / 10, 1 ),
}
end


function ENT:RenderSkidMarks()
local T = CurTime()
local EntTable = self:GetTable()
local Lifetime = EntTable.SkidmarkLifetime
local MaxAlpha = EntTable.SkidmarkAlpha
local SkidMarks = self:GetSkidMarks()

SkidmarkColor.r = EntTable.SkidmarkRed
SkidmarkColor.g = EntTable.SkidmarkGreen
SkidmarkColor.b = EntTable.SkidmarkBlue

for id, skidmark in pairs( SkidMarks ) do
local AmountDrawn = 0
local positions = skidmark.positions
local prev = positions[ 1 ]


render.SetMaterial( skidmark.damaged and EntTable.SkidmarkMaterialDamaged or EntTable.SkidmarkMaterial )


for markID = 2, #positions do
local data = positions[ markID ]
local Mul = math.max( data.lifetime - T, 0 ) / Lifetime

if Mul > 0 then
AmountDrawn = AmountDrawn + 1
SkidmarkColor.a = math.min( 255 * Mul * data.alpha, MaxAlpha )
render.DrawQuad( data.p2, data.p1, prev.p1, prev.p2, SkidmarkColor )
end

prev = data
end

if not skidmark.active and AmountDrawn == 0 then
self:RemoveSkidmark( id )
end
end

return next( SkidMarks ) == nil
end

hook.Add( "PreDrawTranslucentRenderables", "!!!!lvs_skidmarks", function( bDepth, bSkybox )
if bSkybox then return end

for wheel in pairs( SkidmarkWheels ) do
if not IsValid( wheel ) or wheel:RenderSkidMarks() then
SkidmarkWheels[ wheel ] = nil
end
end
end)
