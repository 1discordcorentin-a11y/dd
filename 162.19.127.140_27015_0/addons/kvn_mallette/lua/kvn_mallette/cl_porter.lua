-- oink.industries
-- lua source: addons/kvn_mallette/lua/kvn_mallette/cl_porter.lua


local M = KvnMallette
local C = (KAVEN and KAVEN.Charte) or {}
local ENCRE = C.Encre or Color(15, 42, 51)
local CRAIE = C.Craie or Color(244, 247, 243)
local TURQUOISE = C.Turquoise or Color(34, 201, 190)

M.Portees = M.Portees or {}
local portees = M.Portees
local balance = {}

local function modele(w)
	local c = M.Formats[w:GetFormat()] or M.Formats.longue
	local m = portees[w]
	if IsValid(m) and m:GetModel() == c.modele then return m, c end
	if IsValid(m) then m:Remove() end
	m = ClientsideModel(c.modele, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	portees[w] = m
	return m, c
end

function M.Rangement(w)
	local m = portees[w]
	if IsValid(m) then m:Remove() end
	portees[w] = nil
end

hook.Add("EntityRemoved", "kvn_mallette_portee", function(e)
	balance[e] = nil
	if portees[e] then M.Rangement(e) end
end)




local function depuisPoignee(c, pos, ang)
	local p = c.poignee
	local mp = Matrix()
	mp:SetTranslation(pos)
	mp:SetAngles(ang)
	local hl = Matrix()
	hl:SetTranslation(p.pos)
	hl:SetAngles(p.ang)
	local mc = mp * hl:GetInverse()
	return mc:GetTranslation(), mc:GetAngles()
end




M.Pendre = { bas = 1.6, avance = 0.6, cote = 0 }

function M.DessinerPortee(w, flags)
	local ply = w:GetOwner()
	if not IsValid(ply) then return end
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
	local b = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local mat = b and ply:GetBoneMatrix(b)
	if not mat then return end
	local m, c = modele(w)
	if not m then return end
	local lacet = ply:GetRenderAngles().y

	local v = ply:GetVelocity()
	local avant = Angle(0, lacet, 0):Forward()
	local cible = math.Clamp(-v:Dot(avant) / 30, -9, 9) + math.sin(CurTime() * 7.5) * math.min(v:Length2D() / 200, 1) * 3
	local s = balance[w] or 0
	s = Lerp(math.min(FrameTime() * 6, 1), s, cible)
	balance[w] = s
	local pos = mat:GetTranslation() - Vector(0, 0, M.Pendre.bas) + avant * M.Pendre.avance
	local ang = Angle(s, lacet, 0)
	local p, a = depuisPoignee(c, pos, ang)
	m:SetPos(p)
	m:SetAngles(a)
	M.Habiller(m, c)
	M.Couvercle(m, c, 0)
	m:SetupBones()
	M.DessinerCoque(m, c, flags)

	M.NoterEtiquette(w, pos.x, pos.y, pos.z + M.Etiquette.envol, pos.z, nil, M.Etiquette.avance)
end





M.Vue = {
	pos = Vector(6, -14, -2),
	ang = Angle(12, 8, -6),
	prise = { pos = Vector(4.5, -1.2, -1.5), ang = Angle(0, 90, 90) },
	doigts = { base = -10, milieu = -70, bout = -60 },
	pouce = Angle(-20, 25, 0),


	mains = false,
}

local VM_MODELE = "models/weapons/c_bugbait.mdl"
local manipules, vmManipule, armeManipule

local function doigts(vm)
	if vm:GetModel() ~= VM_MODELE then return end
	if manipules then return end
	manipules = {}
	for i = 0, vm:GetBoneCount() - 1 do
		local n = vm:GetBoneName(i) or ""
		if not string.find(n, "^ValveBiped%.Bip01") then
			vm:ManipulateBoneScale(i, Vector(0, 0, 0))
			manipules[i] = true
		end
	end
	local D = M.Vue.doigts
	for _, d in ipairs({ "1", "2", "3", "4" }) do
		for j, suffixe in ipairs({ "", "1", "2" }) do
			local b = vm:LookupBone("ValveBiped.Bip01_R_Finger" .. d .. suffixe)
			if b then
				vm:ManipulateBoneAngles(b, Angle(0, j == 1 and D.base or (j == 2 and D.milieu or D.bout), 0))
				manipules[b] = true
			end
		end
	end
	local p = vm:LookupBone("ValveBiped.Bip01_R_Finger0")
	if p then vm:ManipulateBoneAngles(p, M.Vue.pouce) manipules[p] = true end
end

local function relacher()
	local vm = vmManipule
	if IsValid(vm) and vm:GetModel() == VM_MODELE and manipules then
		for b in pairs(manipules) do
			vm:ManipulateBoneAngles(b, angle_zero)
			vm:ManipulateBoneScale(b, Vector(1, 1, 1))
		end
	end
	manipules, vmManipule, armeManipule = nil, nil, nil
end

local rangement = M.Rangement
function M.Rangement(w)
	rangement(w)
	if w == armeManipule then relacher() end
end

function M.PreVue(w, vm)
	if vmManipule ~= vm or armeManipule ~= w then relacher() end
	vmManipule, armeManipule = vm, w
	doigts(vm)
	if not M.Vue.mains then return true end
end

function M.PositionVue(w, pos, ang)
	local V = M.Vue
	local ply = LocalPlayer()

	local vit = math.min(ply:GetVelocity():Length2D() / 200, 1)
	local t = CurTime() * 8.5
	local bob = Vector(math.sin(t * 0.5) * 0.35, math.abs(math.sin(t * 0.5)) * -0.6, 0) * vit
	local o = V.pos + bob
	local F, R, U = ang:Forward(), ang:Right(), ang:Up()
	local p = pos + R * o.x + U * o.y + F * o.z
	local a = Angle(ang.p, ang.y, ang.r)
	a:RotateAroundAxis(R, -V.ang.p)
	a:RotateAroundAxis(U, V.ang.y)
	a:RotateAroundAxis(F, V.ang.r)
	return p, a
end

function M.PostVue(w, vm)
	local b = vm:LookupBone("ValveBiped.Bip01_R_Hand")
	local h = b and vm:GetBoneMatrix(b)
	if not h then return end
	local m, c = modele(w)
	if not m then return end
	local pr = Matrix()
	pr:SetTranslation(M.Vue.prise.pos)
	pr:SetAngles(M.Vue.prise.ang)
	local poignee = h * pr
	local p, a = depuisPoignee(c, poignee:GetTranslation(), poignee:GetAngles())
	m:SetPos(p)
	m:SetAngles(a)
	M.Habiller(m, c)
	M.Couvercle(m, c, 0)
	m:SetupBones()
	M.DessinerCoque(m, c)
end



concommand.Add("kvn_mallette_regler", function(_, _, args)
	local cle = args[1]
	local x, y, z = tonumber(args[2] or ""), tonumber(args[3] or ""), tonumber(args[4] or "")
	if x == nil then return end
	local trois = cle == "vue.pos" or cle == "vue.ang" or cle == "prise.pos" or cle == "prise.ang" or cle == "doigts"
	if trois and (y == nil or z == nil) then return end
	if cle == "vue.pos" then M.Vue.pos = Vector(x, y, z)
	elseif cle == "vue.ang" then M.Vue.ang = Angle(x, y, z)
	elseif cle == "prise.pos" then M.Vue.prise.pos = Vector(x, y, z)
	elseif cle == "prise.ang" then M.Vue.prise.ang = Angle(x, y, z)
	elseif cle == "pendre.bas" then M.Pendre.bas = x
	elseif cle == "pendre.avance" then M.Pendre.avance = x
	elseif cle == "doigts" then M.Vue.doigts = { base = x, milieu = y, bout = z } relacher()
	elseif cle == "mains" then M.Vue.mains = x == 1
	end
end)



function M.AideHUD(w)
	local nom = w:GetNom()
	local titre = nom ~= "" and ("Mallette · " .. nom) or "Mallette"
	local aide = "Clic gauche  Poser"
	surface.SetFont("KvnMallette.HUD")
	local l1 = surface.GetTextSize(titre)
	local l2 = surface.GetTextSize(aide)
	local l = math.max(l1, l2) + 36
	local h = 64
	local x, y = ScrW() / 2 - l / 2, ScrH() - h - 118
	surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 215)
	surface.DrawRect(x, y, l, h)
	surface.SetDrawColor(TURQUOISE)
	surface.DrawRect(x, y + h - 4, l, 4)
	draw.SimpleText(titre, "KvnMallette.HUD", ScrW() / 2, y + 18, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(aide, "KvnMallette.HUD", ScrW() / 2, y + 42, Color(CRAIE.r, CRAIE.g, CRAIE.b, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

