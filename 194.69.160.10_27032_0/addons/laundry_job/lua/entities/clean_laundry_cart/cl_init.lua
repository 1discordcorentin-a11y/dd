-- oink.industries
-- lua source: addons/laundry_job/lua/entities/clean_laundry_cart/cl_init.lua
include("shared.lua")

function ENT:Draw()
  self:DrawModel()

  local pos = self:LocalToWorld(self:OBBCenter())
  local ang = self:GetAngles()

  --local phrase = string.gsub(LaundryConfig.PhraseCleanClothes, "<clothes>", self:GetClothesNumber())

  cam.Start3D2D(pos + (ang:Up() * 5) + (ang:Right() * 21), ang + Angle(0,0,90), 0.25)
    draw.SimpleText("Vêtements propres <E>", "DermaLarge", 0, 0, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  cam.End3D2D()

end

