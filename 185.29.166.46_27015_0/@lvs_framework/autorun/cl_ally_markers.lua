-- oink.industries
-- lua source: @lvs_framework/autorun/cl_ally_markers.lua




local RANGE_SQR = ( 250 * 52.5 ) ^ 2
local REFRESH = 0.2
local HEIGHT = 14


local EQUIPPED_TYPES = { helicopter = true, tank = true }


local EQUIPPED = {

marnal_mrp_lvs_wheeldrive_upd_vbmr = true,
marnal_mrp_lvs_wheeldrive_upd_vbmr_unarmed = true,
lvs_wheeldrive_marnal_griffon_mepac = true,
marnal_serval_lvs = true,
marnal_mrp_sw_jaguar = true,
marnal_mrp_sw_caesar = true,
marnal_centaure_lvs = true,
marnal_mrp_lvs_wheeldrive_upd_amx = true,
marnal_mrp_lvs_wheeldrive_upd_vab127 = true,
marnal_mrp_lvs_wheeldrive_upd_vabm = true,
marnal_mrp_lvs_wheeldrive_upd_vbci = true,
marnal_mrp_lvs_wheeldrive_upd_vbl = true,
marnal_mrp_sw_crab = true,


marnal_mrp_sw_caesar_de = true,


marnal_mrp_sw_gaz2330 = true,
marnal_mrp_sw_gaz2330_non_arme = true,
marnal_mrp_sw_gaz2330_arme_v2 = true,
marnal_mrp_sw_gaz2330_arme_v3 = true,
marnal_mrp_sw_gaz2330_tourelle_auto = true,
marnal_mrp_sw_k4386 = true,
marnal_mrp_sw_k4386_armed = true,
marnal_mrp_sw_kamaz63968_cab = true,
marnal_mrp_brdm_rp_dobruja_digger = true,
marnal_mrp_sw_caesar_ru = true,


marnal_mrp_sw_caesar_kp = true,
}

local function isEquipped( vehicle )
return EQUIPPED[ vehicle:GetClass() ] or EQUIPPED_TYPES[ vehicle:GetVehicleType() ] or false
end

local function roofPos( vehicle, height )
local pos = vehicle:OBBCenter()
pos.z = vehicle:OBBMaxs().z + height

return vehicle:LocalToWorld( pos )
end

local visible = {}
local nextRefresh = 0
local lastVehicle


local trace = { mask = MASK_NPCWORLDSTATIC }

local function refresh( own, team )
visible = {}

trace.start = EyePos()

for _, vehicle in pairs( LVS:GetVehicles() ) do
if vehicle == own or vehicle:GetAITEAM() ~= team or vehicle:GetHP() <= 0 then continue end

trace.endpos = roofPos( vehicle, 0 )

if trace.start:DistToSqr( trace.endpos ) > RANGE_SQR or util.TraceLine( trace ).Hit then continue end

visible[ #visible + 1 ] = vehicle
end
end

function LVS:PaintAllyMarkers( own, ply )
if not self.ShowIdent or self:IsIndicatorForced() or not isEquipped( own ) then return end


local spectate = ParadoxMRP and ParadoxMRP.Spectate
if not spectate or not spectate.DrawAllyPoint then return end

local team = own:GetAITEAM()


if team ~= 1 and team ~= 2 or ply:lvsGetAITeam() ~= team then return end

local now = CurTime()

if now >= nextRefresh or own ~= lastVehicle then
nextRefresh = now + REFRESH
lastVehicle = own
refresh( own, team )
end

for _, vehicle in ipairs( visible ) do

if not IsValid( vehicle ) or vehicle:GetAITEAM() ~= team then continue end

local screen = roofPos( vehicle, HEIGHT ):ToScreen()

if screen.visible then
spectate.DrawAllyPoint( math.Round( screen.x ), math.Round( screen.y ) )
end
end
end

