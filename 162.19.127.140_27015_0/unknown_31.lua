-- oink.industries
-- lua source: kvn_noel_affiche
local MAT="models/cheesegoat/glifenew/propper/cheesegoat/suncoast/gmm"
KNA=KNA or {}
local m=Material(MAT)
if not KNA.orig and m and not m:IsError() then KNA.orig=m:GetTexture("$basetexture") end
function KNA.Retour() timer.Remove("kvn_noel_rt") local m=Material(MAT) if KNA.orig then m:SetTexture("$basetexture",KNA.orig) end end
function KNA.Dessiner()
if not KNA.img or not KNA.rt then return end
hook.Add("PostRender","kvn_noel_rt",function() hook.Remove("PostRender","kvn_noel_rt")
render.PushRenderTarget(KNA.rt) render.Clear(0,0,0,255,true,true) cam.Start2D()
surface.SetDrawColor(255,255,255,255) surface.SetMaterial(KNA.img) surface.DrawTexturedRect(0,0,1024,512)
cam.End2D() render.PopRenderTarget() Material(MAT):SetTexture("$basetexture",KNA.rt) end)
end
net.Receive("kvn_noel_affiche",function()
local i,n=net.ReadUInt(8),net.ReadUInt(8) local l=net.ReadUInt(32)
if i==0 then KNA.Retour() return end
KNA.p=KNA.p or {} KNA.p[i]=net.ReadData(l)
for k=1,n do if not KNA.p[k] then return end end
local d=table.concat(KNA.p,"",1,n) KNA.p=nil
file.Write("kvn_noel_affiche.jpg",d)
local img=Material("data/kvn_noel_affiche.jpg","smooth mips")
if img:IsError() then MsgN("[kvnnoel] image refusee") return end
KNA.img=img
KNA.rt=GetRenderTargetEx("kvn_noel_rt",1024,512,RT_SIZE_LITERAL,MATERIAL_RT_DEPTH_NONE,0,0,IMAGE_FORMAT_RGBA8888)
KNA.Dessiner()
timer.Create("kvn_noel_rt",60,0,KNA.Dessiner)
MsgN("[kvnnoel] affiche posee ("..#d.." octets)")
end)
