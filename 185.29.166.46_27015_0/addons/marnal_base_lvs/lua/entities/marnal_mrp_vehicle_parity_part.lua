-- oink.industries
-- lua source: addons/marnal_base_lvs/lua/entities/marnal_mrp_vehicle_parity_part.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Military RP vehicle assembly"
ENT.Spawnable = false
ENT.DoNotDuplicate = true
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
-- FollowMount runs every server tick and twice per client frame (Think + Draw):
-- MarnalPackChemins.Material(string) allocates (string.Replace -> string.Explode + lower) and is a pure
-- function of its string, and the painted-panel index only depends on the base model's material list.
local resolvedMaterials={}
local function resolveMaterial(path)
 if not isstring(path) then return MarnalPackChemins.Material(path) end
 local resolved=resolvedMaterials[path]
 if resolved==nil then resolved=MarnalPackChemins.Material(path) resolvedMaterials[path]=resolved end
 return resolved
end
local paintIndexByModel={}
local function paintMaterialIndex(b)
 local model=b:GetModel()
 local index=paintIndexByModel[model]
 if index~=nil then return index end
 local materials=b:GetMaterials()
 index=false
 for i,m in ipairs(materials) do
  if m:match('/m_body$') or m:match('/bmpt90/turret$') then index=i break end
 end
 -- an empty list means the model is not loaded yet: retry next call instead of caching "no panel"
 if #materials>0 then paintIndexByModel[model]=index end
 return index
end
function ENT:FollowMount()
 local b=self:GetNWEntity('AssemblyBase') if not IsValid(b) then return end
 local frame=b:MarnalTurretFrame()
 local mountAttachment=self:GetNWString('AssemblyAttachment')
 if mountAttachment~='' then
  frame=b:GetAttachment(b:LookupAttachment(mountAttachment))
  if frame then
   frame.Ang=Angle(frame.Ang.p,frame.Ang.y,frame.Ang.r)
   frame.Ang:RotateAroundAxis(frame.Ang:Forward(),-90)
  end
 end
 if not frame then return end
 local origin=self:GetNWVector('AssemblyOrigin')
 local offset=self:GetNWVector('AssemblyAnchor')-origin-self:GetNWVector('AssemblyPivot')*self:GetModelScale()
 local pos,ang=LocalToWorld(offset,angle_zero,frame.Pos,frame.Ang)
 self:SetPos(pos)
 self:SetAngles(ang)
 if CLIENT then
  -- Render overrides cannot be replaced by the entity's network interpolation.
  self:SetRenderOrigin(pos) self:SetRenderAngles(ang)
  self:InvalidateBoneCache()
 end
 self:SetSkin(math.Clamp(b:GetSkin(),0,3))
 self:SetColor(b:GetColor())
 self:SetRenderMode(b:GetRenderMode())
 self:SetMaterial(resolveMaterial(b:GetMaterial()))
 if CLIENT then
  -- Propagate a custom body material to painted panels only.
  local index=paintMaterialIndex(b)
  local override=index and b:GetSubMaterial(index-1) or ''
  if self.MarnalPaintOverride~=override then
   for i,m in ipairs(self:GetMaterials()) do if m:find('models/marnal/vehicules/mrp/parity/',1,true) then self:SetSubMaterial(i-1,MarnalPackChemins.Material(override)) end end
   self.MarnalPaintOverride=override
  end
 end
end
if SERVER then
 function ENT:Initialize()
  self:SetMoveType(MOVETYPE_NONE)
  self:SetSolid(SOLID_NONE)
  self:ResetSequence("idle")
  self:SetPlaybackRate(1)
 end
 function ENT:Think()
  self:FollowMount()
  self:NextThink(CurTime())
  return true
 end
else
 function ENT:Think() self:FollowMount() end
 function ENT:Draw() self:FollowMount() self:SetupBones() self:DrawModel() end
end

