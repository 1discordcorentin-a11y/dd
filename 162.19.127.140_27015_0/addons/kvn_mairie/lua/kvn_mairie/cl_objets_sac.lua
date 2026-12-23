-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_objets_sac.lua









local O = KvnMairie.Objets
local C = O.C
local V = KvnMairie.Modeles.Visuels

local R = {}
KvnMairie.RenduSac = R

local HAUT_SAC = 17.2



local function balancement(ply)
	local v = ply:GetVelocity()
	local vit = math.min(v:Length2D() / 200, 1)
	local t = CurTime() * 7.5
	return math.sin(t) * 6 * vit, math.cos(t * 0.5) * 3 * vit
end

function R.PoseMonde(ply)
	local os = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	if not os then return end
	local m = ply:GetBoneMatrix(os)
	if not m then return end
	local main = m:GetTranslation()
	local yaw = ply:GetRenderAngles().y
	local tangage, roulis = balancement(ply)
	local ang = Angle(tangage, yaw - 90, roulis)

	local haut = main + ang:Up() * -1.5 + Angle(0, yaw, 0):Right() * 1.2
	local pos = haut - ang:Up() * HAUT_SAC
	return pos, ang
end

function R.DrawWorldModel(swep, flags)
	local ply = swep:GetOwner()
	if not IsValid(ply) then swep:DrawModel(flags) return end
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
	local pos, ang = R.PoseMonde(ply)
	if not pos then swep:DrawModel(flags) return end
	local e = O.ModeleClient(V.Sac)
	if not IsValid(e) then return end
	e:DisableMatrix("RenderMultiply")
	e:SetPos(pos)
	e:SetAngles(ang)
	e:SetupBones()
	e:DrawModel()
end





function R.PreDrawViewModel(swep, vm, arme, ply)
	return true
end

hook.Add("PreDrawPlayerHands", "KvnMairie_SacMains", function(mains, vm, ply, arme)
	if IsValid(arme) and arme:GetClass() == "kvn_mairie_sac" then return true end
end)

function R.PoseHanche(ply)
	local yaw = ply:EyeAngles().y
	local plat = Angle(0, yaw, 0)
	local tangage, roulis = balancement(ply)
	local ang = Angle(tangage, yaw - 90, roulis)
	local haut = ply:GetPos() + plat:Forward() * 4 + plat:Right() * 10 + Vector(0, 0, ply:Crouching() and 22 or 36)
	return haut - ang:Up() * HAUT_SAC, ang
end

hook.Add("PostDrawOpaqueRenderables", "KvnMairie_SacPremiere", function(profondeur, ciel, ciel3d)
	if ciel3d then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or ply:ShouldDrawLocalPlayer() or not ply:Alive() then return end
	local w = ply:GetActiveWeapon()
	if not IsValid(w) or w:GetClass() ~= "kvn_mairie_sac" then return end
	local e = O.ModeleClient(V.Sac)
	if not IsValid(e) then return end
	local pos, ang = R.PoseHanche(ply)
	e:DisableMatrix("RenderMultiply")
	e:SetPos(pos)
	e:SetAngles(ang)
	e:SetupBones()
	e:DrawModel()
end)


function R.DrawHUD(swep) end



function R.DessinerAuSol(ent)
	ent:DrawModel()
	local d2 = EyePos():DistToSqr(ent:GetPos())
	if d2 > 220 * 220 then return end
	local alpha = math.Clamp((220 - math.sqrt(d2)) / 60, 0, 1)
	local montant = ent.GetMontant and ent:GetMontant() or 0
	local origine = ent.GetOrigine and ent:GetOrigine() or 1
	local haut = ent:LocalToWorld(ent:OBBCenter()) + Vector(0, 0, 16)
	local ang = Angle(0, EyeAngles().y - 90, 90)
	cam.Start3D2D(haut, ang, 0.05)
		local titre = O.Euros(montant)

		local sous = origine == 2 and "BUTIN DU COFFRE" or origine == 3 and "BUTIN DE LA BANQUE" or "TRÉSOR DE LA MAIRIE"
		local fT, fS = O.Police("titre", 64), O.Police("gras", 22)
		surface.SetFont(fT)
		local tw = surface.GetTextSize(titre)
		local l = math.max(tw + 80, 360)
		draw.RoundedBox(28, -l / 2, -58, l, 124, Color(10, 31, 38, 225 * alpha))
		surface.SetDrawColor(34, 201, 190, 255 * alpha)
		surface.DrawRect(-l / 2 + 28, 60, l - 56, 4)
		local cs = (origine == 2 or origine == 3) and C.rouge or C.menthe
		surface.SetFont(fS)
		local sw = 0
		for ch in string.gmatch(sous, "[%z\1-\127\194-\244][\128-\191]*") do sw = sw + surface.GetTextSize(ch) + 3 end
		O.TexteEspace(sous, fS, -sw / 2, -46, Color(cs.r, cs.g, cs.b, 255 * alpha), 3)
		draw.SimpleText(titre, fT, 0, -18, Color(255, 209, 102, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	cam.End3D2D()
end

