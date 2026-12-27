-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa_tom/reticles.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
if not CLIENT then return end
-- CW2_KK_INS2_base/client/stencil_sight.lua: size is a world-space quad,
-- placed at attachment + Forward * (distance to eye * 50), not screen pixels.
-- Keep TFA's existing lens stencil and draw only the recovered CW reticle.
-- Called every frame while the sight is drawn: materials and colours are constant.
local reticleMaterials={}
local tint=Color(255,100,0)
local highlight=Color(math.sqrt(tint.r)+150,math.sqrt(tint.g)+150,math.sqrt(tint.b)+150)
function TFA_TOM_DrawCWReticle(wep,element,size,material)
    local model=element and element.curmodel
    if not IsValid(model) then return false end
    local origin=model:GetAttachment(1)
    if not origin then return false end
    local mats=reticleMaterials[material]
    if not mats then
        mats={Material(MarnalPackChemins.Material(material.."_col")),Material(MarnalPackChemins.Material(material.."_top"))}
        reticleMaterials[material]=mats
    end
    local main,top=mats[1],mats[2]
    if main:IsError() or top:IsError() then return false end
    local distance=origin.Pos:Distance(EyePos())*50
    local pos=origin.Pos+origin.Ang:Forward()*distance
    local normal=origin.Ang:Forward() local rotation=90+origin.Ang.r
    cam.IgnoreZ(true)
    render.CullMode(MATERIAL_CULLMODE_CW)
    render.SetMaterial(MarnalPackChemins.Material(main)) render.DrawQuadEasy(pos,normal,size,size,tint,rotation)
    render.SetMaterial(MarnalPackChemins.Material(top)) render.DrawQuadEasy(pos,normal,size,size,highlight,rotation)
    render.CullMode(MATERIAL_CULLMODE_CCW)
    cam.IgnoreZ(false)
    wep.TomCWReticleDraw={frame=FrameNumber(),size=size,distance=distance,
        source=material,attachment=1,position=pos,mode="cw_world_quad",color=tint}
    return false -- the native stencil must not add its flat duplicate
end

