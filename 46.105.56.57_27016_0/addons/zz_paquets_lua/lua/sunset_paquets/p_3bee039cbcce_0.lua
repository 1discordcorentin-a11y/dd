-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_3bee039cbcce.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_meth/lua/","darkrp_modules/zmlab2/sh_zmlab2_darkrp.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

TEAM_ZMLAB2_COOK = DarkRP.createJob("Producteur de Meth", {
	color = Color(0, 128, 255, 255),
	model = {"models/player/kleiner.mdl"},
	description = [[Montez un vrai laboratoire de meth.
Achetez le « Kit de création de tente » et le « Coffre d'équipement » (1 000€ chacun) dans l'onglet Entités, puis installez vos machines dans la tente (1 000€ chacune) : ventilation, stockage, four, mixeur, filtre, remplisseur, congélateur, table d'emballage.
Les ingrédients (acide, méthylamine, aluminium, oxygène liquide...) s'achètent 10€ au stockage.
Pendant la production, des mini-jeux apparaissent : réagissez en 5 secondes (+15% de qualité si réussi, -10% sinon). Sur les recettes difficiles, un échec peut déclencher un incendie ou une explosion.
Recettes : de la meth classique (jusqu'à 25 000€ le lot) au Kalaxian Crystal et à la MDMA (jusqu'à 75 000€).
Vente : le PNJ « Acheteur de Meth » vous donne un point de livraison à atteindre en 2 minutes avec vos caisses. Vendre vous rend recherché, et la police touche 50% de la valeur des caisses qu'elle détruit.]],
	weapons = {},
	command = "zmlab2_methcook",
	max = 8,
	salary = 0,
	admin = 0,
	vote = false,
	category = "Gangsters",
	hasLicense = false
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

DarkRP.createCategory{
	name = "MethCook",
	categorises = "entities",
	startExpanded = true,
	color = Color(0, 125, 255, 255),
	canSee = function(ply) return true end,
	sortOrder = 103
}

DarkRP.createEntity("Kit de création de tente", {
	ent = "zmlab2_tent",
	model = "models/zerochain/props_methlab/zmlab2_tentkit.mdl",
	price = 1000,
	max = 1,
	cmd = "buytent",
	allowTools = true,
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

DarkRP.createEntity("Coffre d'équipement", {
	ent = "zmlab2_equipment",
	model = "models/zerochain/props_methlab/zmlab2_chest.mdl",
	price = 1000,
	max = 1,
	cmd = "buyequipment",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

// Below is all the other stuff that usally gets bought via the Equipment / Storage Entity

/*
DarkRP.createEntity("Palette", {
	ent = "zmlab2_item_palette",
	model = "models/zerochain/props_methlab/zmlab2_palette.mdl",
	price = 1000,
	max = 1,
	cmd = "buyPalette",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

DarkRP.createEntity("Automatic Icebreaker", {
	ent = "zmlab2_item_autobreaker",
	description = "Upgrades the packing table to automaticly cracks and packs ice.",
	model = "models/zerochain/props_methlab/zmlab2_autobreaker.mdl",
	price = 5000,
	max = 1,
	cmd = "buyautobreaker",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

DarkRP.createEntity("Acid", {
	ent = "zmlab2_item_acid",
	model = "models/zerochain/props_methlab/zmlab2_acid.mdl",
	price = 1000,
	max = 6,
	cmd = "buyAcid",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

DarkRP.createEntity("Aluminum", {
	ent = "zmlab2_item_aluminium",
	model = "models/zerochain/props_methlab/zmlab2_aluminium.mdl",
	price = 1000,
	max = 6,
	cmd = "buyAluminium",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

DarkRP.createEntity("Liquid Oxygen", {
	ent = "zmlab2_item_lox",
	model = "models/zerochain/props_methlab/zmlab2_lox.mdl",
	price = 1000,
	max = 6,
	cmd = "buylox",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

DarkRP.createEntity("Methylamine", {
	ent = "zmlab2_item_methylamine",
	model = "models/zerochain/props_methlab/zmlab2_methylamine.mdl",
	price = 1000,
	max = 6,
	cmd = "buyMethylamine",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

DarkRP.createEntity("Filler", {
	ent = "zmlab2_machine_filler",
	model = "models/zerochain/props_methlab/zmlab2_filler.mdl",
	price = 1000,
	max = 1,
	cmd = "buyfiller",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

DarkRP.createEntity("Filter", {
	ent = "zmlab2_machine_filter",
	model = "models/zerochain/props_methlab/zmlab2_filter.mdl",
	price = 1000,
	max = 1,
	cmd = "buyFilter",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

DarkRP.createEntity("Frezzer", {
	ent = "zmlab2_machine_frezzer",
	model = "models/zerochain/props_methlab/zmlab2_frezzer.mdl",
	price = 1000,
	max = 1,
	cmd = "buyFrezzer",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

DarkRP.createEntity("Furnace", {
	ent = "zmlab2_machine_furnace",
	model = "models/zerochain/props_methlab/zmlab2_furnance.mdl",
	price = 1000,
	max = 1,
	cmd = "buyFurnace",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

DarkRP.createEntity("Mixer", {
	ent = "zmlab2_machine_mixer",
	model = "models/zerochain/props_methlab/zmlab2_mixer.mdl",
	price = 1000,
	max = 1,
	cmd = "buyMixer",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

DarkRP.createEntity("Ventilation", {
	ent = "zmlab2_machine_ventilation",
	model = "models/zerochain/props_methlab/zmlab2_ventilation.mdl",
	price = 1000,
	max = 1,
	cmd = "buyVentilation",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

DarkRP.createEntity("Storage", {
	ent = "zmlab2_storage",
	model = "models/zerochain/props_methlab/zmlab2_storage.mdl",
	price = 1000,
	max = 1,
	cmd = "buyStorage",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})

DarkRP.createEntity("Packing Table", {
	ent = "zmlab2_table",
	model = "models/zerochain/props_methlab/zmlab2_table.mdl",
	price = 1000,
	max = 1,
	cmd = "buyTable",
	allowed = TEAM_ZMLAB2_COOK,
	category = "MethCook"
})
*/
]=])
A("addons/gms_zero_meth/lua/","itemstore/items/zmlab2_item_crate.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

ITEM.Name = "Crate"
ITEM.Description = "Some meth info."
ITEM.Model = "models/zerochain/props_methlab/zmlab2_crate.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false

function ITEM:GetName()
	local name = "Unkown"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

	local m_type = self:GetData("MethType")
	local m_qual = self:GetData("MethQuality")
	local m_amount = self:GetData("MethAmount")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	local MethData = zmlab2.config.MethTypes[m_type]
	if MethData then
		name = MethData.name .. " " .. (m_amount or 0) .. zmlab2.config.UoM .. " " .. (m_qual or 0) .. "%"
	end
	return self:GetData("Name", name)
end

function ITEM:GetDescription()

	local desc = "Unkown"
	local MethType = self:GetData("MethType")
	if zmlab2.config.MethTypes[MethType] then desc = zmlab2.config.MethTypes[MethType].desc end
	return self:GetData("Description", desc)
end

function ITEM:GetColor()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

	local col = Color(255,255,255,255)
	local MethType = self:GetData("MethType")
	local MethData = zmlab2.config.MethTypes[MethType]
	if MethData then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

		local m_qual = self:GetData("MethQuality")
		local qual_fract = (1 / 100) * m_qual
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

		col = MethData.color

		local h,s,v = ColorToHSV(col)
		s = s * qual_fract

		col = HSVToColor(h,s,v)
	end
	return self:GetData("Color", col)
end


// We save the uniqueid to be save should the ingredients config order or item count change
function ITEM:SaveData(ent)
	self:SetData("MethType", ent:GetMethType())
	self:SetData("MethQuality", ent:GetMethQuality())
	self:SetData("MethAmount", ent:GetMethAmount())
end

// Get the list id using the uniqueid and set it in the entity
function ITEM:LoadData(ent)
	local m_type = self:GetData("MethType")
	local m_qual = self:GetData("MethQuality")
	local m_amount = self:GetData("MethAmount")
	if m_type and m_qual and m_amount then
		ent:SetMethType(m_type)
		ent:SetMethQuality(m_qual)
		ent:SetMethAmount(m_amount)
	else
		SafeRemoveEntity(ent)
	end
end

function ITEM:Drop(ply,con,slot,ent)
	if not IsValid(ent) then return end
	zclib.Player.SetOwner(ent, ply)
end
]=])
A("addons/gms_zero_meth/lua/","itemstore/items/zmlab2_item_meth.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

ITEM.Name = "Meth"
ITEM.Description = "Some meth info."
ITEM.Model = "models/zerochain/props_methlab/zmlab2_bag.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false

function ITEM:GetName()
	local name = "Unkown"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	local m_type = self:GetData("MethType")
	local m_qual = self:GetData("MethQuality")
	local m_amount = self:GetData("MethAmount")

	local MethData = zmlab2.config.MethTypes[m_type]
	if MethData then
		name = MethData.name .. " " .. (m_amount or 0) .. zmlab2.config.UoM .. " " .. (m_qual or 0) .. "%"
	end
	return self:GetData("Name", name)
end

function ITEM:GetDescription()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

	local desc = "Unkown"
	local MethType = self:GetData("MethType")
	if zmlab2.config.MethTypes[MethType] then desc = zmlab2.config.MethTypes[MethType].desc end
	return self:GetData("Description", desc)
end

function ITEM:GetColor()

	local col = Color(255,255,255,255)
	local MethType = self:GetData("MethType")
	local MethData = zmlab2.config.MethTypes[MethType]
	if MethData then

		local m_qual = self:GetData("MethQuality")
		local qual_fract = (1 / 100) * m_qual

		col = MethData.color

		local h,s,v = ColorToHSV(col)
		s = s * qual_fract

		col = HSVToColor(h,s,v)
	end
	return self:GetData("Color", col)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

// We save the uniqueid to be save should the ingredients config order or item count change
function ITEM:SaveData(ent)
	self:SetData("MethType", ent:GetMethType())
	self:SetData("MethQuality", ent:GetMethQuality())
	self:SetData("MethAmount", ent:GetMethAmount())
end

// Get the list id using the uniqueid and set it in the entity
function ITEM:LoadData(ent)
	local m_type = self:GetData("MethType")
	local m_qual = self:GetData("MethQuality")
	local m_amount = self:GetData("MethAmount")
	if m_type and m_qual and m_amount then
		ent:SetMethType(m_type)
		ent:SetMethQuality(m_qual)
		ent:SetMethAmount(m_amount)
	else
		SafeRemoveEntity(ent)
	end
end

function ITEM:Drop(ply,con,slot,ent)
	if not IsValid(ent) then return end
	zclib.Player.SetOwner(ent, ply)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/gms_zero_meth/lua/","zmlab2/crate/cl_crate.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Crate = zmlab2.Crate or {}

function zmlab2.Crate.Initialize(Crate)
    timer.Simple(0.1,function()
        if not IsValid(Crate) then return end
        Crate.Initialized = true
    end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function zmlab2.Crate.Draw(Crate)

    if Crate.Initialized and zclib.util.InDistance(Crate:GetPos(), LocalPlayer():GetPos(), 500) then

        if zclib.Convar.Get("zmlab2_cl_drawui") == 1 then zmlab2.Meth.DrawHUD(Crate:GetPos() + Vector(0,0,25),0.1,Crate:GetMethType(),Crate:GetMethAmount(),Crate:GetMethQuality()) end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

        if Crate:GetMethAmount() ~= Crate.CurMethAmount then
            Crate.CurMethAmount = Crate:GetMethAmount()
            zmlab2.Crate.UpdateMethMaterial(Crate)
        end

        // Update the material once it gets drawn
        if Crate.LastDraw and CurTime() > (Crate.LastDraw + 0.1) then
            zmlab2.Crate.UpdateMethMaterial(Crate)
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

        Crate.LastDraw = CurTime()
    end
end

function zmlab2.Crate.UpdateMethMaterial(Crate)
    //zclib.Debug("zmlab2.Crate.UpdateMethMaterial")

    if Crate:GetMethAmount() <= 0 then return end
    if Crate:GetMethType() <= 0 then return end
    local MethMat = zmlab2.Meth.GetMaterial(Crate:GetMethType(),Crate:GetMethQuality())
    Crate:SetSubMaterial(0, "!" .. MethMat)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
]=])
A("addons/gms_zero_meth/lua/","zmlab2/dropoff/cl_dropoff.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Dropoff = zmlab2.Dropoff or {}
zmlab2.Dropoff.Stencils = zmlab2.Dropoff.Stencils or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

function zmlab2.Dropoff.Initialize(Dropoff)
    Dropoff.IsClosed = true
    Dropoff.RenderStencil = false
    Dropoff.SmoothAnim = 0
    zmlab2.Dropoff.Stencils[Dropoff:EntIndex()] = Dropoff
end

function zmlab2.Dropoff.Draw(Dropoff)
    Dropoff:DrawModel()
end

function zmlab2.Dropoff.OnRemove(Dropoff)
    if IsValid(Dropoff.csModel) then Dropoff.csModel:Remove() end
end

function zmlab2.Dropoff.Think(Dropoff)

    if Dropoff.IsClosed ~= Dropoff:GetIsClosed() then
        Dropoff.IsClosed = Dropoff:GetIsClosed()

        if Dropoff.IsClosed == true then
            zclib.Animation.Play(Dropoff, "close", 1)
            Dropoff:EmitSound("zmlab2_dropoff_door")
            timer.Simple(1, function()
                if not IsValid(Dropoff) then return end
                Dropoff.RenderStencil = false
            end)
        else
            Dropoff.RenderStencil = true
            zclib.Animation.Play(Dropoff, "open", 1)
            Dropoff:EmitSound("zmlab2_dropoff_door")
        end
    end

    if IsValid(Dropoff.csModel) then
        -- SUNSET PERF 22/12/2026 : le puits est attache a l'entite et n'est dessine que trappe ouverte, inutile de le replacer sinon
        if Dropoff.RenderStencil then
            Dropoff.csModel:SetPos(Dropoff:GetPos())
            Dropoff.csModel:SetAngles(Dropoff:GetAngles())
        end
    else
        Dropoff.csModel = zclib.ClientModel.Add("models/zerochain/props_methlab/zmlab2_dropoff_shaft.mdl",RENDERGROUP_OTHER)
        if IsValid(Dropoff.csModel) then
            Dropoff.csModel:SetPos(Dropoff:GetPos())
            Dropoff.csModel:SetAngles(Dropoff:GetAngles())
            Dropoff.csModel:SetParent(Dropoff)
            Dropoff.csModel:SetNoDraw(true)
        end
    end
end

zclib.Hook.Add("PreDrawTranslucentRenderables", "zmlab2_DropOff", function(depth, skybox)
    if zmlab2 and zmlab2.Dropoff and zmlab2.Dropoff.Stencils then
    	for k, s in pairs(zmlab2.Dropoff.Stencils) do
    		if not IsValid(s) then continue end
    		if (s.RenderStencil == false) then continue end
            -- SUNSET PERF 22/12/2026 : trappe hors du champ reseau : rien a dessiner
            if s:IsDormant() then continue end

            -- Reset everything to known good
        	render.SetStencilWriteMask( 0xFF )
        	render.SetStencilTestMask( 0xFF )
        	render.SetStencilReferenceValue( 0 )
        	render.SetStencilCompareFunction( STENCIL_ALWAYS )
        	render.SetStencilPassOperation( STENCIL_KEEP )
        	render.SetStencilFailOperation( STENCIL_KEEP )
        	render.SetStencilZFailOperation( STENCIL_KEEP )
        	render.ClearStencil()

    		render.SetStencilEnable(true)
    		render.SetStencilWriteMask(255)
    		render.SetStencilTestMask(255)
    		render.SetStencilReferenceValue(57)
    		render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
    		render.SetStencilPassOperation(STENCIL_REPLACE)
    		render.SetStencilFailOperation(STENCIL_ZERO)
    		render.SetStencilZFailOperation(STENCIL_KEEP)


            cam.Start3D2D(s:GetPos() + s:GetUp() * 1, s:GetAngles(), 0.5)
    			draw.RoundedBox(0, -75, -100, 150, 200, color_black)
    		cam.End3D2D()

    		render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

    		//render.SuppressEngineLighting(true)
    		render.DepthRange(0, 0.7)

    		if IsValid(s.csModel) then
    			s.csModel:DrawModel()
                if s.IsClosed then
                    s.SmoothAnim = Lerp(1 * FrameTime(),s.SmoothAnim,0)
                    s.csModel:SetPoseParameter("zmlab2_mover",s.SmoothAnim)
                else
                    s.SmoothAnim = Lerp(1 * FrameTime(),s.SmoothAnim,1)
                    s.csModel:SetPoseParameter("zmlab2_mover",s.SmoothAnim)
                end
    		end

    		//render.SuppressEngineLighting(false)
    		render.SetStencilEnable(false)
    		render.DepthRange(0, 1)
    	end
    end
end)


//zmlab2.Dropoff.Indicator = nil
local function AddHint(pos)
    zmlab2.Dropoff.Indicator = {
        pos = pos,
        created = CurTime()
    }
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

    zclib.Hook.Remove("HUDPaint", "zmlab2_Indicator")
    zclib.Hook.Add("HUDPaint", "zmlab2_Indicator", zmlab2.Dropoff.DrawIndicator)
end
net.Receive("zmlab2_DropOff_AddHint", function()
    local pos = net.ReadVector()
    if pos == nil then return end
    AddHint(pos)
end)

net.Receive("zmlab2_DropOff_RemoveHint", function()
    zclib.Hook.Remove("HUDPaint", "zmlab2_Indicator")
    zmlab2.Dropoff.Indicator = nil
end)

local function DrawBox(x,y,w,h,txt)
    draw.RoundedBox(0, x - (w / 2), y - (h / 2), w, h, zclib.colors["black_a100"])
    draw.SimpleText(txt, zclib.GetFont("zmlab2_font00"), x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    zclib.util.DrawOutlinedBox(x - (w / 2), y - (h / 2), w, h, 2, color_white)
end

function zmlab2.Dropoff.DrawIndicator()
    local ply = LocalPlayer()

    if IsValid(ply) and ply:Alive() and zmlab2.Dropoff and zmlab2.Dropoff.Indicator and zmlab2.Dropoff.Indicator.pos and zmlab2.Dropoff.Indicator.created then

        if CurTime() >= (zmlab2.Dropoff.Indicator.created + zmlab2.config.DropOffPoint.DeliverTime) then
            zmlab2.Dropoff.Indicator = nil
            zclib.Hook.Remove("HUDPaint", "zmlab2_Indicator")
            return
        end

        if zclib.util.InDistance(ply:GetPos(), zmlab2.Dropoff.Indicator.pos, 100) then return end

        local pos = zmlab2.Dropoff.Indicator.pos:ToScreen()

        if zmlab2.config.DropOffPoint.Draw_Time then
            local time = math.Round((zmlab2.Dropoff.Indicator.created + zmlab2.config.DropOffPoint.DeliverTime) - CurTime())
            DrawBox(pos.x, pos.y + 60,140,30,string.FormattedTime(time, "%02i:%02i"))
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        if zmlab2.config.DropOffPoint.Draw_Icon then
            surface.SetDrawColor(color_white )
            surface.SetMaterial(zclib.Materials.Get("icon_meth"))
            surface.DrawTexturedRectRotated(pos.x, pos.y, 100, 100, 0 )
        end
    end
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/equipment/cl_equipment.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Equipment = zmlab2.Equipment or {}

function zmlab2.Equipment.Initialize(Equipment) end
function zmlab2.Equipment.OnRemove(Equipment) end

function zmlab2.Equipment.DrawButton(Equipment,txt,y,IsHovered)

    local font = zclib.GetFont("zmlab2_font02")
    local txtSize = zclib.util.GetTextSize(txt,font)
    if txtSize > 220 then font = zclib.GetFont("zmlab2_font04") end


    draw.RoundedBox(0, -110, y-30, 220, 60, zclib.colors["black_a100"])

    if IsHovered then
        zclib.util.DrawOutlinedBox(-110, y-30, 220, 60, 4, zmlab2.colors["blue02"])
    else
        zclib.util.DrawOutlinedBox( -110, y-30, 220, 60, 4, color_white)
    end

    draw.SimpleText(txt,font,0,y,color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end

function zmlab2.Equipment.DrawUI(Equipment)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    if zclib.util.InDistance(Equipment:GetPos(), LocalPlayer():GetPos(), 500) and zclib.Convar.Get("zmlab2_cl_drawui") == 1 then
        cam.Start3D2D(Equipment:LocalToWorld(Vector(0,13.5,40)), Equipment:LocalToWorldAngles(Angle(0,180,90)), 0.1)
            if zmlab2.config.Equipment.RepairOnly == false then
                zmlab2.Equipment.DrawButton(Equipment,zmlab2.language["Equipment_Build"],-70,Equipment:OnBuild(LocalPlayer()))
                zmlab2.Equipment.DrawButton(Equipment,zmlab2.language["Equipment_Move"],0,Equipment:OnMove(LocalPlayer()))
                zmlab2.Equipment.DrawButton(Equipment,zmlab2.language["Equipment_Remove"],140,Equipment:OnRemoveButton(LocalPlayer()))
            end
            zmlab2.Equipment.DrawButton(Equipment,zmlab2.language["Equipment_Repair"],70,Equipment:OnRepair(LocalPlayer()))
        cam.End3D2D()
    end
end

// Takes in the HitEntity of the trace and returns the Tent entity and a valid and free build attachment point
local function GetPlacementPos(HitEntity)
    local Tent,AttachID
    if IsValid(HitEntity) and HitEntity:GetClass() == "zmlab2_tent" then

        Tent = HitEntity
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

        local EquipmentData = zmlab2.config.Equipment.List[zclib.PointerSystem.Data.EquipmentID]

        for k,v in pairs(Tent:GetAttachments()) do

            //debugoverlay.Sphere(Tent:GetAttachment(v.id).Pos,5, 0.1, Color( 255, 255, 255 ), false )

            // If the attachment point not for building, not a nowall build attach and not set to some class then stop
            local attach_name = v.name
            if (string.sub(attach_name,1,6) ~= "build_" and string.sub(attach_name,1,6) ~= "nowall") and string.sub(attach_name,1,#EquipmentData.class) ~= EquipmentData.class then continue end

            if EquipmentData.class == "zmlab2_machine_ventilation" and string.sub(attach_name,1,6) == "nowall" then continue end

            local attach = Tent:GetAttachment(v.id)
            if attach == nil then continue end

            local pos = attach.Pos

            local InDistance = pos:DistToSqr(zclib.PointerSystem.Data.Pos) < (25 * 25)

            if InDistance == false then
                continue
            end

            if zmlab2.Equipment.AreaOccupied(pos) == false then
                AttachID = v.id
                zclib.PointerSystem.Data.Pos = pos
                zclib.PointerSystem.Data.Ang = attach.Ang
                break
            end
        end
    end
    return Tent,AttachID
end

local function CanPlace(Tent,AttachID)
    if zmlab2.config.Equipment.RestrictToTent == true then
        if not IsValid(Tent) or AttachID == nil then
            return false
        end
    else
        if zclib.PointerSystem.Data.Pos == nil or zclib.PointerSystem.Data.Ang == nil then
            return false
        end
    end

    if zmlab2.Equipment.AreaOccupied(zclib.PointerSystem.Data.Pos,zclib.PointerSystem.Data.Target) then
        return false
    end

    if not IsValid(Tent) and zclib.PointerSystem.Data.Pos and zmlab2.config.Equipment.RestrictToTent == false then
        zclib.PointerSystem.Data.Ang = (LocalPlayer():GetPos() - zclib.PointerSystem.Data.Pos):Angle()
        zclib.PointerSystem.Data.Ang:RotateAroundAxis(zclib.PointerSystem.Data.Ang:Up(),-90)
    end

    local aUp = zclib.PointerSystem.Data.Ang:Up()
    if not IsValid(zclib.PointerSystem.Data.HitEntity) then
        if (math.abs(aUp.x) > 0.2 or math.abs(aUp.y) > 0.2 or aUp.z < 0.7) then return false end
    else
        if zclib.PointerSystem.Data.HitEntity:GetClass() ~= "zmlab2_tent" then
            if (math.abs(aUp.x) > 0.2 or math.abs(aUp.y) > 0.2 or aUp.z < 0.7) then return false end
        end
    end


    return true
end

function zmlab2.Equipment.Place(Equipment,EquipmentID)
    zclib.Debug("zmlab2.Equipment.Place")

    zclib.PointerSystem.Start(Equipment,function()

        // OnInit
        zclib.PointerSystem.Data.MainColor = zmlab2.colors["green01"]

        zclib.PointerSystem.Data.ActionName = zmlab2.language["Construct"]
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

        zclib.PointerSystem.Data.EquipmentID = EquipmentID

        // Overwride model if we got a EquipmentID
        local EquipmentData = zmlab2.config.Equipment.List[EquipmentID]
        zclib.PointerSystem.Data.ModelOverwrite = EquipmentData.model
    end,function()

        // OnLeftClick
        if not zclib.PointerSystem.Data.Target then return end

        // Can we build here?
        if CanPlace(zclib.PointerSystem.Data.Target.Tent,zclib.PointerSystem.Data.Target.AttachID) == false then return end

        //if not IsValid(zclib.PointerSystem.Data.Target.Tent) then return end
        //if zclib.PointerSystem.Data.Target.AttachID == nil then return end

        // Position detection done, send info to server and wait for further instructions
        net.Start("zmlab2_Equipment_Place")
        net.WriteEntity(zclib.PointerSystem.Data.From)
        net.WriteEntity(zclib.PointerSystem.Data.Target.Tent)
        net.WriteInt(zclib.PointerSystem.Data.Target.AttachID or -1,16)
        net.WriteVector(zclib.PointerSystem.Data.Pos)
        net.WriteAngle(zclib.PointerSystem.Data.Ang)
        net.WriteUInt(zclib.PointerSystem.Data.EquipmentID,16)
        net.SendToServer()

        zclib.PointerSystem.Stop()

        // Reopens the interface after we finished, if we wanna build something again
        zmlab2.Equipment.OpenInterface()
    end,function()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

        // MainLogic

        // Catch the Target Data
        // Lets search for the closest tent and AttachID
        local Tent , AttachID = GetPlacementPos(zclib.PointerSystem.Data.HitEntity)
        zclib.PointerSystem.Data.Target = {
            Tent = Tent,
            AttachID = AttachID,
        }

        // Change the main color depening if we found a valid building pos
        if CanPlace(Tent,AttachID) then
            zclib.PointerSystem.Data.MainColor = zmlab2.colors["green01"]
        else
            zclib.PointerSystem.Data.MainColor = zmlab2.colors["red01"]
        end

        // Update PreviewModel
        if IsValid(zclib.PointerSystem.Data.PreviewModel) then
            zclib.PointerSystem.Data.PreviewModel:SetModel(zclib.PointerSystem.Data.ModelOverwrite)
            zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Pos)
            zclib.PointerSystem.Data.PreviewModel:SetAngles(zclib.PointerSystem.Data.Ang)
            zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
        end
    end)
end

net.Receive("zmlab2_Equipment_Deconstruct", function(len,ply)
    zclib.Debug_Net("zmlab2_Equipment_Deconstruct",len)
    local Equipment = net.ReadEntity()
    if not IsValid(Equipment) then return end
    zmlab2.Equipment.Deconstruct(Equipment)
end)
function zmlab2.Equipment.Deconstruct(Equipment)
    zclib.PointerSystem.Start(Equipment,function()

        // OnInit
        zclib.PointerSystem.Data.MainColor = zmlab2.colors["red01"]

        zclib.PointerSystem.Data.ActionName = zmlab2.language["Deconstruct"]

    end,function()

        // OnLeftClick

        if not zclib.PointerSystem.Data.Target then return end

        net.Start("zmlab2_Equipment_Deconstruct")
        net.WriteEntity(zclib.PointerSystem.Data.Target)
        net.SendToServer()
    end,function()

        // MainLogic

        // Catch the Target Data
        if IsValid(zclib.PointerSystem.Data.HitEntity) and zmlab2.Equipment_Classes[zclib.PointerSystem.Data.HitEntity:GetClass()] then
            zclib.PointerSystem.Data.Target = zclib.PointerSystem.Data.HitEntity
        else
            zclib.PointerSystem.Data.Target = nil
        end

        // Update PreviewModel
        if IsValid(zclib.PointerSystem.Data.PreviewModel) then
            if IsValid(zclib.PointerSystem.Data.Target) then
                zclib.PointerSystem.Data.PreviewModel:SetModel(zclib.PointerSystem.Data.Target:GetModel())
                zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Target:GetPos())
                zclib.PointerSystem.Data.PreviewModel:SetAngles(zclib.PointerSystem.Data.Target:GetAngles())
            else
                zclib.PointerSystem.Data.PreviewModel:SetModel("models/hunter/misc/sphere025x025.mdl")
                zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Pos)
                zclib.PointerSystem.Data.PreviewModel:SetAngles(zclib.PointerSystem.Data.Ang)
            end
            zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
        end
    end)
end

net.Receive("zmlab2_Equipment_Move", function(len,ply)
    zclib.Debug_Net("zmlab2_Equipment_Move", len)
    local Equipment = net.ReadEntity()
    if not IsValid(Equipment) then return end
    zmlab2.Equipment.Move(Equipment)
end)
function zmlab2.Equipment.Move(Equipment)
    zclib.PointerSystem.Start(Equipment,function()

        // OnInit
        zclib.PointerSystem.Data.MainColor = zmlab2.colors["blue01"]
    end,function()

        // OnLeftClick

        if IsValid(zclib.PointerSystem.Data.Target) then

            // Lets search for the closest tent and AttachID
            local Tent , AttachID = GetPlacementPos(zclib.PointerSystem.Data.HitEntity)

            // Can we build here?
            if CanPlace(Tent,AttachID) == false then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

            net.Start("zmlab2_Equipment_Move")
            net.WriteEntity(zclib.PointerSystem.Data.Target)
            net.WriteEntity(Tent)
            net.WriteInt(AttachID or -1,16)
            net.WriteVector(zclib.PointerSystem.Data.Pos)
            net.WriteAngle(zclib.PointerSystem.Data.Ang)
            net.SendToServer()

            zclib.PointerSystem.Data.Target = nil
        else

            // Select the machine to move
            if not IsValid(zclib.PointerSystem.Data.HitEntity) then return end
            if zmlab2.Equipment_Classes[zclib.PointerSystem.Data.HitEntity:GetClass()] == nil then return end

            zclib.PointerSystem.Data.Target = zclib.PointerSystem.Data.HitEntity

            zclib.PointerSystem.Data.EquipmentID = zmlab2.Equipment_Classes[zclib.PointerSystem.Data.Target:GetClass()]

            zclib.Sound.EmitFromEntity("tray_drop", zclib.PointerSystem.Data.HitEntity)
        end
    end,function()

        // MainLogic

        // Update PreviewModel
        if IsValid(zclib.PointerSystem.Data.PreviewModel) then

            zclib.PointerSystem.Data.Ignore = zclib.PointerSystem.Data.Target

            if IsValid(zclib.PointerSystem.Data.Target) then
                zclib.PointerSystem.Data.PreviewModel:SetModel(zclib.PointerSystem.Data.Target:GetModel())

                // We just call this function so it sets the Pos/Ang of the preview model
                local Tent,AttachID = GetPlacementPos(zclib.PointerSystem.Data.HitEntity)

                // Change the main color depening if we found a valid building pos
                if CanPlace(Tent,AttachID) then
                    zclib.PointerSystem.Data.MainColor = zmlab2.colors["blue01"]
                else
                    zclib.PointerSystem.Data.MainColor = zmlab2.colors["red01"]
                end

                zclib.PointerSystem.Data.ActionName = zmlab2.language["Choosepostion"]
            else
                zclib.PointerSystem.Data.MainColor = zmlab2.colors["blue01"]
                zclib.PointerSystem.Data.ActionName = zmlab2.language["ChooseMachine"]

                // If we found a entity that we can move then get its pos and ang
                if IsValid(zclib.PointerSystem.Data.HitEntity) and zmlab2.Equipment_Classes[zclib.PointerSystem.Data.HitEntity:GetClass()] then
                    zclib.PointerSystem.Data.Pos = zclib.PointerSystem.Data.HitEntity:GetPos()
                    zclib.PointerSystem.Data.Ang = zclib.PointerSystem.Data.HitEntity:GetAngles()
                    zclib.PointerSystem.Data.PreviewModel:SetModel(zclib.PointerSystem.Data.HitEntity:GetModel())
                else
                    zclib.PointerSystem.Data.PreviewModel:SetModel("models/hunter/misc/sphere025x025.mdl")
                end
            end

            zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Pos)
            zclib.PointerSystem.Data.PreviewModel:SetAngles(zclib.PointerSystem.Data.Ang)
            zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
        end
    end)
end

net.Receive("zmlab2_Equipment_Repair", function(len,ply)
    zclib.Debug_Net("zmlab2_Equipment_Repair", len)
    local Equipment = net.ReadEntity()
    if not IsValid(Equipment) then return end
    zmlab2.Equipment.Repair(Equipment)
end)
function zmlab2.Equipment.Repair(Equipment)
    zclib.PointerSystem.Start(Equipment,function()

        // OnInit
        zclib.PointerSystem.Data.MainColor = zmlab2.colors["green01"]

        zclib.PointerSystem.Data.ActionName = zmlab2.language["Equipment_Repair"]
    end,function()

        // OnLeftClick

        if not zclib.PointerSystem.Data.Target then return end

        net.Start("zmlab2_Equipment_Repair")
        net.WriteEntity(zclib.PointerSystem.Data.Target)
        net.SendToServer()
    end,function()

        // MainLogic

        // Catch the Target Data
        if IsValid(zclib.PointerSystem.Data.HitEntity) and zmlab2.Equipment_Classes[zclib.PointerSystem.Data.HitEntity:GetClass()] then
            zclib.PointerSystem.Data.Target = zclib.PointerSystem.Data.HitEntity
        else
            zclib.PointerSystem.Data.Target = nil
        end

        // Update PreviewModel
        if IsValid(zclib.PointerSystem.Data.PreviewModel) then
            if IsValid(zclib.PointerSystem.Data.Target) then
                zclib.PointerSystem.Data.PreviewModel:SetModel(zclib.PointerSystem.Data.Target:GetModel())
                zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Target:GetPos())
                zclib.PointerSystem.Data.PreviewModel:SetAngles(zclib.PointerSystem.Data.Target:GetAngles())
            else
                zclib.PointerSystem.Data.PreviewModel:SetModel("models/hunter/misc/sphere025x025.mdl")
                zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Pos)
                zclib.PointerSystem.Data.PreviewModel:SetAngles(zclib.PointerSystem.Data.Ang)
            end

            if IsValid(zclib.PointerSystem.Data.Target) then
                local t = (1 / zmlab2.config.Damageable[zclib.PointerSystem.Data.Target:GetClass()]) * zclib.PointerSystem.Data.Target:Health()
                zclib.PointerSystem.Data.MainColor = zclib.util.LerpColor(t, zmlab2.colors["red02"], zmlab2.colors["green03"])
            else
                zclib.PointerSystem.Data.MainColor = zmlab2.colors["green01"]
            end
            zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
        end
    end,function()

        if IsValid(zclib.PointerSystem.Data.Target) then
            local pos = zclib.PointerSystem.Data.Target:GetPos() + Vector(0,0,50)
            local data2D = pos:ToScreen()
            local val = zclib.PointerSystem.Data.Target:Health()
            local max = zmlab2.config.Damageable[zclib.PointerSystem.Data.Target:GetClass()]
            draw.RoundedBox(0, data2D.x - 100, data2D.y - 25, 200, 50, zclib.colors["black_a200"])
            draw.SimpleText("[" .. val .. "/" .. max .. "]", zclib.GetFont("zclib_font_big"), data2D.x, data2D.y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            zclib.util.DrawOutlinedBox(data2D.x - 100, data2D.y - 25, 200, 50, 4, color_white)
        end
    end)
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/equipment/cl_equipment_vgui.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Equipment = zmlab2.Equipment or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

net.Receive("zmlab2_Equipment_OpenInterface", function(len)
    zclib.Debug_Net("zmlab2_Equipment_OpenInterface",len)

    LocalPlayer().zmlab2_Equipment = net.ReadEntity()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

    // If we currently removing / placing something then stop
    zclib.PointerSystem.Stop()

    zmlab2.Equipment.OpenInterface()
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

function zmlab2.Equipment.OpenInterface()
    zmlab2.Interface.Create(600,365,zmlab2.language["Equipment"],function(pnl)
        function pnl:Think()
            if input.IsMouseDown(MOUSE_RIGHT) == true then
                LocalPlayer().zmlab2_Equipment = nil
                pnl:Close()
            end
        end

        zmlab2.Interface.AddModelList(pnl,zmlab2.config.Equipment.List,function(id)
            // IsLocked
            return false
        end,
        function(id)
            // IsSelected
            return false
        end,
        function(id)
            // OnClick
            zmlab2.Equipment.Place(LocalPlayer().zmlab2_Equipment,id)
            pnl:Close()
        end,
        function(raw_data)
            return {model = raw_data.model,render = {FOV = 35}} , raw_data.name , zclib.Money.Display(raw_data.price)
        end)
    end)
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/equipment/sh_equipment.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.Equipment = zmlab2.Equipment or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

zmlab2.Equipment_Classes = {}
timer.Simple(2,function()
    for k,v in pairs(zmlab2.config.Equipment.List) do
        zmlab2.Equipment_Classes[v.class] = k
    end
end)

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

// Check if some player is in the way
function zmlab2.Equipment.AreaOccupied(pos,ignore)
    local IsOccupied = false
    for k,v in pairs(ents.FindInSphere(pos,15)) do
        if not IsValid(v) then continue end

        if ignore and v == ignore then continue end

        // We dont place a machine on top of another one
        if zmlab2.Equipment_Classes[v:GetClass()] then
            IsOccupied = true
            break
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

        // Dont place a machine on a player
        if v:IsPlayer() then
            IsOccupied = true
            break
        end
    end
    return IsOccupied
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/extinguisher/cl_extinguisher.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Extinguisher = zmlab2.Extinguisher or {}

net.Receive("zmlab2_Extinguisher_Use", function(len, ply)
    zclib.Debug_Net("zmlab2_Extinguisher_Use", len)
    local Tent = net.ReadEntity()
    if not IsValid(Tent) then return end
    //zmlab2.Extinguisher.EnablePointer(Machine)

    zclib.PointerSystem.Start(Tent,function()

        // OnInit
        zclib.PointerSystem.Data.MainColor = zmlab2.colors["blue01"]
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

        zclib.PointerSystem.Data.ActionName = zmlab2.language["Extinguish"]

    end,function()

        // OnLeftClick
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

        // Send the target to the SERVER
        net.Start("zmlab2_Extinguisher_Use")
        net.WriteEntity(zclib.PointerSystem.Data.Target)
        net.WriteEntity(Tent)
        net.SendToServer()

        zclib.PointerSystem.Stop()
    end,function()

        // MainLogic

        // Catch the Target
        if IsValid(zclib.PointerSystem.Data.HitEntity) and zclib.PointerSystem.Data.HitEntity:GetClass() ~= "zmlab2_tent" then
            zclib.PointerSystem.Data.Target = zclib.PointerSystem.Data.HitEntity
        else
            zclib.PointerSystem.Data.Target = nil
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

        // Update PreviewModel
        if IsValid(zclib.PointerSystem.Data.PreviewModel) then
            if IsValid(zclib.PointerSystem.Data.Target) then
                zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
                zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Target:GetPos())
                zclib.PointerSystem.Data.PreviewModel:SetAngles(zclib.PointerSystem.Data.Target:GetAngles())
                zclib.PointerSystem.Data.PreviewModel:SetModel(zclib.PointerSystem.Data.Target:GetModel())
                zclib.PointerSystem.Data.PreviewModel:SetNoDraw(false)
            else
                zclib.PointerSystem.Data.PreviewModel:SetNoDraw(true)
            end
        end
    end)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f
]=])
A("addons/gms_zero_meth/lua/","zmlab2/filler/cl_filler.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Filler = zmlab2.Filler or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

function zmlab2.Filler.Initialize(Filler)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

function zmlab2.Filler.Think(Filler)
	if Filler:GetProcessState() == 2 and (Filler.NextEffect == nil or Filler.NextEffect < CurTime()) and zclib.util.InDistance(LocalPlayer():GetPos(), Filler:GetPos(), 1000) then
		local attach = Filler:GetAttachment(2)

		if attach then
			zclib.Effect.ParticleEffect("zmlab2_methsludge_fill", attach.Pos + Filler:GetForward() * math.random(-5, 5), angle_zero, Filler)
		end

		Filler.NextEffect = CurTime() + 0.1
	end
end

function zmlab2.Filler.Draw(Filler)
	zclib.util.LoopedSound(Filler, "zmlab2_machine_pumping", Filler:GetProcessState() == 2)

	if zclib.util.InDistance(LocalPlayer():GetPos(), Filler:GetPos(), 1000) and zclib.Convar.Get("zmlab2_cl_drawui") == 1 then
		zmlab2.Filler.DrawUI(Filler)
	end
end

function zmlab2.Filler.OnRemove(Filler)
	Filler:StopSound("zmlab2_machine_pumping")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

function zmlab2.Filler.DrawUI_Liquid(Filler)
	if Filler.SmoothBar == nil then
		Filler.SmoothBar = 0
	end

	Filler.SmoothBar = Lerp(0.5 * FrameTime(), Filler.SmoothBar, Filler:GetMethAmount())
	local dat = zmlab2.config.MethTypes[Filler:GetMethType()]
	local turbulence = 0

	if Filler:GetProcessState() == 2 then
		turbulence = 0.5
	end

	cam.Start3D2D(Filler:LocalToWorld(Vector(17.8, 13.7, 18)), Filler:LocalToWorldAngles(Angle(0, 0, -90)), 0.1)
	zmlab2.Interface.DrawLiquid(Filler, -50, -20, 40, 260, (1 / dat.batch_size) * Filler.SmoothBar, dat.color, turbulence)
	cam.End3D2D()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

local ScreenData = {
	pos = Vector(-4.85, 12, 29.55),
	ang = Angle(0, 180, 90),
	x = 0,
	y = 0,
	w = 200,
	h = 220,
	pages = {
		[0] = function(Filler)
			zmlab2.Interface.DrawPipe(200, 200, zmlab2.colors["mixer_liquid01"])
		end,
		[1] = function(Filler)
			zmlab2.Interface.DrawIngredient(0, 0, 200, 210, zclib.Materials.Get("icon_tray"), 1, zclib.GetFont("zmlab2_font03"))
		end,
		[3] = function(Filler)
			surface.SetDrawColor(color_white)
			surface.SetMaterial(zclib.Materials.Get("icon_sponge"))
			surface.DrawTexturedRectRotated(0, 0, 140, 140, 0)
		end
	}
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function zmlab2.Filler.DrawUI(Filler)
	zmlab2.Filler.DrawUI_Liquid(Filler)
	zmlab2.Interface.Draw(Filler, ScreenData)
	zmlab2.Interface.DrawScalar(Filler, Vector(6, 1, 52), Angle(0, 0, -90), Filler:GetProcessState() == 2)
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/filter/cl_filter.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Filter = zmlab2.Filter or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f


function zmlab2.Filter.Initialize(Filter)

end

function zmlab2.Filter.Draw(Filter)
    zclib.util.LoopedSound(Filter, "zmlab2_machine_mixing", Filter:GetProcessState() == 2)

    if Filter:GetProcessState() == 2 and (Filter.NextEffect == nil or (Filter.NextEffect and CurTime() > Filter.NextEffect)) then
        zclib.Effect.ParticleEffect("zmlab2_filter_exhaust", Filter:LocalToWorld(Vector(25,0,46)), Filter:GetAngles(), Filter)
        Filter.NextEffect = CurTime() + 1
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    if zclib.util.InDistance(LocalPlayer():GetPos(),Filter:GetPos(), 1000) then
        if zclib.Convar.Get("zmlab2_cl_drawui") == 1 then zmlab2.Filter.DrawUI(Filter) end

        // Vibrates certain bones of the machine
        zclib.VibrationSystem.Run(Filter,Filter:GetProcessState() == 2,0.5)
    end
end

function zmlab2.Filter.OnRemove(Filter)
    Filter:StopSound("zmlab2_machine_mixing")
end

function zmlab2.Filter.DrawUI_Liquid(Filter)

    local _state = Filter:GetProcessState()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    local amount = 1000
    if _state == 0 or _state >= 5 then amount = 0 end

    local dat = zmlab2.config.MethTypes[Filter:GetMethType()]
    local color = zmlab2.colors["mixer_liquid05"]
    if dat and dat.color then
        color = zclib.util.LerpColor((1 / 100) * Filter:GetMethQuality(), zmlab2.colors["mixer_liquid01"], dat.color)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

    if Filter.SmoothBar == nil then Filter.SmoothBar = 0 end
    Filter.SmoothBar = Lerp(0.5 * FrameTime(),Filter.SmoothBar,amount)

    local turbulence = 0
    if _state > 1 then turbulence = 0.5 end

    cam.Start3D2D(Filter:LocalToWorld(Vector(-15, 10.2, 25)), Filter:LocalToWorldAngles(Angle(0, 0, -90)), 0.1)
        zmlab2.Interface.DrawLiquid(Filter, -50, -20, 40, 260, (1 / 1000) * Filter.SmoothBar, color, turbulence)
    cam.End3D2D()
end

local ScreenData = {
    pos = Vector(3.2, 12.1, 29.6),
    ang = Angle(0, 180, 90),
    x = 0,
    y = 0,
    w = 200,
    h = 220,
    pages = {
        [0] = function(Filter)
            zmlab2.Interface.DrawPipe(200,200,zmlab2.colors["mixer_liquid01"])
        end,
        [1] = function(Filter)
            zmlab2.Interface.DrawButton(0, 0, 180, 80, zmlab2.language["Start"], Filter:OnStart(LocalPlayer()))
        end,
        [2] = function(Filter)
            zmlab2.Interface.DrawProgress(zmlab2.Meth.GetFilterTime(Filter:GetMethType()),Filter:GetProgress(),-30)
            draw.SimpleText(Filter:GetMethQuality() .. "%", zclib.GetFont("zmlab2_font02"), 0, 45, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end,
        [4] = function(Filter)
            zmlab2.Interface.DrawButton(0, 0, 180, 80, zmlab2.language["Move Liquid"], Filter:OnStart(LocalPlayer()))
        end,
        [6] = function(Filter)
            surface.SetDrawColor(color_white )
            surface.SetMaterial(zclib.Materials.Get("icon_sponge"))
            surface.DrawTexturedRectRotated(0, 0, 140, 140, 0 )
        end
    }
}

function zmlab2.Filter.DrawUI(Filter)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

    local _state = Filter:GetProcessState()

    // Draw liquid
    zmlab2.Filter.DrawUI_Liquid(Filter)

    // Draws the current status
    zmlab2.Interface.Draw(Filter,ScreenData)

    // A little animated pointer
    zmlab2.Interface.DrawScalar(Filter,Vector(-18, 1, 63.2),Angle(0, 0, -90),_state > 1 and _state < 6)
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/frezzer/cl_frezzer.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Frezzer = zmlab2.Frezzer or {}


function zmlab2.Frezzer.Initialize(Frezzer)
    Frezzer.Initialize = true
    timer.Simple(1,function()
        if IsValid(Frezzer) then Frezzer.Initialize = false end
    end)
    Frezzer.NextFrezzeSound = 0
    Frezzer.NextFrezzeEffect = 0
end

function zmlab2.Frezzer.Think(Frezzer)
    if Frezzer.Initialize == true then return end
    if zclib.util.InDistance(LocalPlayer():GetPos(),Frezzer:GetPos(), 1000) then
        local _state = Frezzer:GetProcessState()

        if _state == 2 and CurTime() >= Frezzer.NextFrezzeSound then
            zclib.Sound.EmitFromEntity("frezzing_crack", Frezzer)
            Frezzer.NextFrezzeSound = CurTime() + math.random(1,3)
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

        /*
        if _state == 2 and CurTime() >= Frezzer.NextFrezzeEffect then
            Frezzer.NextFrezzeEffect = CurTime() + 1
            zclib.Effect.ParticleEffect("zmlab2_frozen_gas", Frezzer:LocalToWorld(Vector(17,0,41.5)), Frezzer:GetAngles(), Frezzer)
        end
        */

        if _state ~= Frezzer.LastState then

            if Frezzer.LastState ~= 0 then
                if _state >= 2 then
                    zclib.Animation.Play(Frezzer, "close", 1)
                else
                    zclib.Animation.Play(Frezzer, "open", 1)
                end
            end

            Frezzer.LastState = _state
        end
    else
        Frezzer.LastState = nil
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

function zmlab2.Frezzer.OnRemove(Frezzer)
    Frezzer:StopSound("zmlab2_machine_compressing")
end

function zmlab2.Frezzer.DrawLight(Frezzer)
    if zclib.Convar.Get("zmlab2_cl_vfx_dynamiclight") == 0 then return end
    local dlight = DynamicLight(Frezzer:EntIndex())
    if (dlight) then
        dlight.pos = Frezzer:LocalToWorld(Vector(17,-5,35))
        dlight.r = 126
        dlight.g = 181
        dlight.b = 239
        dlight.brightness = 1
        dlight.style = 0
        dlight.Decay = 1000
        dlight.Size = 128
        dlight.DieTime = CurTime() + 1
    end
end

local ScreenData = {
    pos = Vector(12.3, 10.66, 52.5),
    ang = Angle(0, 180, 90),
    x = 0,
    y = 0,
    w = 160,
    h = 140,
    pages = {
        [0] = function(Frezzer)
            zmlab2.Interface.DrawIngredient(0, 0, 160, 140, zclib.Materials.Get("icon_lox"),1,zclib.GetFont("zmlab2_font02"))
        end,
        [1] = function(Frezzer)
            zmlab2.Interface.DrawButton(0, -35, 150, 60, zmlab2.language["Start"], Frezzer:OnStart(LocalPlayer()))
            zmlab2.Interface.DrawButton(0, 35, 150, 60, zmlab2.language["Drop"], Frezzer:OnDropTray(LocalPlayer()))
        end,
        [2] = function(Frezzer)
            zmlab2.Interface.DrawProgress(zmlab2.config.Frezzer.Time,CurTime() - Frezzer:GetFrezzeStart())
        end
    }
}

function zmlab2.Frezzer.Draw(Frezzer)
    if Frezzer.Initialize == true then return end
    zclib.util.LoopedSound(Frezzer, "zmlab2_machine_compressing", Frezzer:GetProcessState() == 2)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    if zclib.util.InDistance(LocalPlayer():GetPos(),Frezzer:GetPos(), 1000) and zclib.Convar.Get("zmlab2_cl_drawui") == 1 then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

        zmlab2.Interface.Draw(Frezzer,ScreenData)

        if Frezzer:GetProcessState() == 2 then
            zmlab2.Frezzer.DrawLight(Frezzer)
        end
    end

    // Update the material once it gets drawn
    if Frezzer.LastDraw and CurTime() > (Frezzer.LastDraw + 0.1) then
        if Frezzer:GetProcessState() ~= 2 and Frezzer:GetSequence() ~= Frezzer:LookupSequence("open") then
            Frezzer.LastState = nil
        end
    end

    Frezzer.LastDraw = CurTime()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91
]=])
A("addons/gms_zero_meth/lua/","zmlab2/frezzer/cl_frezzertray.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.FrezzerTray = zmlab2.FrezzerTray or {}

/*
    ProcessState
    0 = Empty
    1 = Liquid
    2 = Frozen
*/

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

function zmlab2.FrezzerTray.Initialize(FrezzerTray)
    // Fixes the tray follwing the frezzer attachments correctly
	//FrezzerTray:SetPredictable(true) BUG Causes the entity while being moved to look like its lagging
end

function zmlab2.FrezzerTray.Draw(FrezzerTray)
    if zmlab2.config.Frezzer.Tray_DisplayState and zclib.util.InDistance(LocalPlayer():GetPos(),FrezzerTray:GetPos(), 1000) and zclib.Convar.Get("zmlab2_cl_drawui") == 1 then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

        cam.Start3D2D(FrezzerTray:LocalToWorld(Vector(0, 0, 0.5)), FrezzerTray:LocalToWorldAngles(Angle(0, 180, 0)), 0.5)
            local state = FrezzerTray:GetProcessState()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

            if state == 1 then
                surface.SetDrawColor(color_white)
                surface.SetMaterial(zclib.Materials.Get("icon_box01"))
                surface.DrawTexturedRectRotated(0, 0, 20, 20, 0)

                surface.SetDrawColor(color_white)
                surface.SetMaterial(zclib.Materials.Get("icon_cold"))
                surface.DrawTexturedRectRotated(0, 0, 15, 15, 0)
            elseif state == 2 then
                surface.SetDrawColor(color_white)
                surface.SetMaterial(zclib.Materials.Get("icon_box01"))
                surface.DrawTexturedRectRotated(0, 0, 20, 20, 0)

                surface.SetDrawColor(color_white)
                surface.SetMaterial(zclib.Materials.Get("icon_breaking"))
                surface.DrawTexturedRectRotated(0, 0, 15, 15, 0)
            end
        cam.End3D2D()
    end
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/furnace/cl_furnace.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Furnace = zmlab2.Furnace or {}

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

function zmlab2.Furnace.Initialize(Furnace)
    Furnace.SmoothBar = 0
    Furnace.SmoothDegree = 0
end

function zmlab2.Furnace.OnRemove(Furnace)
    Furnace:StopSound("zmlab2_boil01_loop")
    Furnace:StopSound("zmlab2_boil02_loop")
end

function zmlab2.Furnace.Draw(Furnace)
    if zclib.util.InDistance(LocalPlayer():GetPos(),Furnace:GetPos(), 1000) then

        // Draw ui
        if zclib.Convar.Get("zmlab2_cl_drawui") == 1 then zmlab2.Furnace.DrawUI(Furnace) end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

        // Draw light
        if Furnace:GetProcessState() == 2 then zmlab2.Furnace.DrawLight(Furnace) end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

        // Vibrates certain bones of the machine
        zclib.VibrationSystem.Run(Furnace,Furnace:GetProcessState() == 2,(1 / 100) * Furnace:GetTemperatur())
    end
    zclib.util.LoopedSound(Furnace, "zmlab2_boil01_loop", Furnace:GetProcessState() == 2)
    zclib.util.LoopedSound(Furnace, "zmlab2_boil02_loop", Furnace:GetProcessState() == 2 and Furnace:GetTemperatur() > 25)
end

function zmlab2.Furnace.DrawLight(Furnace)
    if zclib.Convar.Get("zmlab2_cl_vfx_dynamiclight") == 0 then return end
    local dlight = DynamicLight(Furnace:EntIndex())
    if (dlight) then
        dlight.pos = Furnace:LocalToWorld(Vector(-15,25,30))
        dlight.r = 150
        dlight.g = 190
        dlight.b = 71
        dlight.brightness = 1
        dlight.style = 0
        dlight.Decay = 1000
        dlight.Size = 128
        dlight.DieTime = CurTime() + 1
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

local function SimpleButton(x,y,icon,hover)
    surface.SetDrawColor( color_white )
    surface.SetMaterial(zclib.Materials.Get(icon))
    surface.DrawTexturedRectRotated(x, y, 50, 50, 0 )

    surface.SetDrawColor( color_white )
    surface.SetMaterial(zclib.Materials.Get("icon_box01"))
    surface.DrawTexturedRectRotated(x, y, 50, 50, 0 )

    if hover then
        draw.RoundedBox(5, x - 25, y - 25, 50,50, zmlab2.colors["white02"])
    end
end

local ScreenData = {
    pos = Vector(-17.5, 12.9, 54.3),
    ang = Angle(0, 180, 90),
    x = 0,
    y = 0,
    w = 340,
    h = 162,
    pages = {
        [0] = function(Furnace)
            zmlab2.Interface.DrawIngredient(0, 0, 340, 165, zclib.Materials.Get("icon_acid"),zmlab2.config.Furnace.Capacity - Furnace:GetAcidAmount(),zclib.GetFont("zmlab2_font03"))
        end,
        [1] = function(Furnace)
            zmlab2.Interface.DrawButton(0, 0, 200, 80, zmlab2.language["Start"], Furnace:OnStart(LocalPlayer()))
        end,
        [2] = function(Furnace)
            draw.RoundedBox(0, -110, -32, 220, 5, color_white)
            SimpleButton(-120, 10, "icon_cold", Furnace:OnDecrease(LocalPlayer()))
            SimpleButton(120, 10, "icon_hot", Furnace:OnIncrease(LocalPlayer()))
            draw.RoundedBox(10, -210 + ((300 / 3) * (Furnace:GetHeater() + 1)), -40, 20, 20, color_white)

            local heatTime = math.Clamp(CurTime() - Furnace:GetHeatingStart(), 0, zmlab2.config.Furnace.HeatingCylce_Duration)
            draw.RoundedBox(0, -140, 40, 280, 20, zclib.colors["black_a100"])
            draw.RoundedBox(0, -140, 40, (280 / zmlab2.config.Furnace.HeatingCylce_Duration) * heatTime, 20, color_white)
            zclib.util.DrawOutlinedBox(-140, 40, 280, 20, 1, color_white)
        end,
        [4] = function(Furnace)
            zmlab2.Interface.DrawButton(0, 0, 240, 80, zmlab2.language["Move Liquid"], Furnace:OnStart(LocalPlayer()))
        end,
        [6] = function(Furnace)
            surface.SetDrawColor(color_white )
            surface.SetMaterial(zclib.Materials.Get("icon_sponge"))
            surface.DrawTexturedRectRotated(0, 0, 140, 140, 0 )
        end
    }
}
function zmlab2.Furnace.DrawUI(Furnace)

    // Draw screen
    zmlab2.Interface.Draw(Furnace,ScreenData)

    // Draws how much acid we have
    cam.Start3D2D(Furnace:LocalToWorld(Vector(-30.5,10.5,16)), Furnace:LocalToWorldAngles(Angle(0,0,-90)), 0.1)

        local turbulence = 0
        if Furnace:GetProcessState() == 2 then
            if Furnace:GetTemperatur() > 50 then
                turbulence = 1.25
            elseif Furnace:GetTemperatur() > 25 then
                turbulence = 0.5
            end
        end

        local bar_size = (1 / zmlab2.config.Furnace.Capacity) * Furnace:GetAcidAmount()
        Furnace.SmoothBar = Lerp(FrameTime() * 0.5,Furnace.SmoothBar,bar_size)
        zmlab2.Interface.DrawLiquid(Furnace,130,35,40,170,Furnace.SmoothBar,zmlab2.colors["acid"],turbulence)
    cam.End3D2D()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    cam.Start3D2D(Furnace:LocalToWorld(Vector(-7.55,10.1,65.1)), Furnace:LocalToWorldAngles(Angle(0,180,90)),0.1)

        surface.SetDrawColor(color_white)
        surface.SetMaterial(zclib.Materials.Get("temp_bg"))
        surface.DrawTexturedRectRotated(-19, 20, 49 , 49 , 0)

        surface.SetDrawColor(color_white)
        surface.SetMaterial(zclib.Materials.Get("air_pressure_pointer"))
        surface.DrawTexturedRectRotated(-20, 20,40,40,Furnace.SmoothDegree)

        surface.SetDrawColor(zclib.colors["black_a200"])
        surface.SetMaterial(zclib.Materials.Get("radial_invert_glow"))
        surface.DrawTexturedRectRotated(-19, 20, 49 , 49 , 0)

        if Furnace:GetProcessState() == 2 then
            local temp = Furnace:GetTemperatur()

            if temp > 70 then
                local time_mul = 0.25 + math.abs(math.sin(CurTime() * 5))
                local col = Color(255, 0, 0, 200 * time_mul)
                surface.SetDrawColor(col)
                surface.SetMaterial(zclib.Materials.Get("radial_invert_glow"))
                surface.DrawTexturedRectRotated(-19.5, 20, 48 , 48 , 0)
                draw.SimpleText("!", zclib.GetFont("zmlab2_font02"), -20, 20, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            temp = 100 - temp
            local deg = (270 / 100) * temp
            deg = deg - 135
            Furnace.SmoothDegree = Lerp(1.5 * FrameTime(),Furnace.SmoothDegree,deg)
        else
            Furnace.SmoothDegree = Lerp(1.5 * FrameTime(),Furnace.SmoothDegree,140)
        end
    cam.End3D2D()
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/generic/cl_interface.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if SERVER then return end

zmlab2 = zmlab2 or {}
zmlab2.Interface = zmlab2.Interface or {}

function zmlab2.Interface.DrawIngredient(x, y, w, h, icon,amount,font)

    //draw.RoundedBox(0, -w/2, -h/2, w, h, zmlab2.colors["red02"])

    local rot = 15 * math.sin(CurTime() * 4)
    rot = zclib.util.SnapValue(15,rot)

    local icon_size =  math.Clamp(w * 0.7,0,h * 0.8)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(icon)
    surface.DrawTexturedRectRotated(x, y, icon_size, icon_size, rot)

    local tri_size = math.Clamp(w * 0.5,0,h * 0.75)
    local tri_x = x - w / 2
    surface.SetDrawColor(color_white)
    surface.SetMaterial(zclib.Materials.Get("icon_triangle"))
    surface.DrawTexturedRect(tri_x, y + ((h / 2) - tri_size), tri_size, tri_size)

    draw.SimpleText(amount .. "x", font, tri_x + 10,y + (h / 2) + 5, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

function zmlab2.Interface.DrawPipe(w, h, color)
    local rot = 10 * math.sin(CurTime() * 1)
    rot = zclib.util.SnapValue(15, rot)
    surface.SetDrawColor(color_white)
    if rot == 0 then
        surface.SetMaterial(zclib.Materials.Get("icon_pipe_on"))
    else
        surface.SetMaterial(zclib.Materials.Get("icon_pipe_off"))
    end
    surface.DrawTexturedRectRotated(0, h * 0.25, w, h, 0)

    surface.SetDrawColor(color)
    surface.SetMaterial(zclib.Materials.Get("icon_liquid"))
    surface.DrawTexturedRectRotated(0, -h * 0.25, w * 0.4, h * 0.4, 0)
end

function zmlab2.Interface.DrawButton(x, y, w, h, txt, hover)
    zclib.util.DrawOutlinedBox(x - (w / 2), y - (h / 2), w, h, 2, color_white)
    local font = zclib.GetFont("zmlab2_font02")
    local txtSize = zclib.util.GetTextSize(txt,font)
    if txtSize > w then
        // Does this slightly smaller font work?
        font = zclib.GetFont("zmlab2_font05")
        txtSize = zclib.util.GetTextSize(txt,font)
        if txtSize > w then
            // If not then use the really small one
            font = zclib.GetFont("zmlab2_font01")
        end
    end
    draw.SimpleText(txt, font, x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if hover then
        draw.RoundedBox(0, x - (w / 2), y - (h / 2), w, h, zmlab2.colors["white02"])
    end
end

function zmlab2.Interface.DrawProgress(Duration,TimePassed,YOffset)
    local time = (100 / Duration) * TimePassed
    draw.SimpleText(math.Clamp(math.Round(time), 0, 100) .. "%", zclib.GetFont("zmlab2_font03"), 0, 0 + (YOffset or 0), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local wave_res = 16
local cWhite = color_white
local mat = Material( "icon16/box.png", "noclamp" )

-- SUNSET PERF 22/12/2026 : sommets, fonction et couleur reutilises (une vingtaine de tables par cuve et par image avant)
local function Sommet(verts, i, x, y)
    local v = verts[i]
    if v then
        v.x, v.y = x, y
    else
        verts[i] = { x = x, y = y }
    end
end
local liq_color, liq_verts
local function LiquideAdditif()
    surface.SetDrawColor( liq_color )
    draw.NoTexture()
    surface.DrawPoly( liq_verts )
end

function zmlab2.Interface.DrawLiquid(Machine,ax,ay,w,h,size,color,turbulence)
    draw.RoundedBox(0, ax, ay, w, h, zmlab2.colors["black04"])

    // Change the wave according to turbulence
    local wave_height = 1 + 5 * turbulence
    local wave_length = 0.5 + 0.1 * turbulence
    local wave_speed = 2 + 8 * turbulence

    if Machine.Verts == nil then Machine.Verts = {} end
    local verts = Machine.Verts

    local BarSize = h * size

    Sommet(verts, 1, ax, math.Clamp(ay + BarSize - 50, ay, ay + h)) // Right Top
    Sommet(verts, 2, ax, ay) // Right Bottom
    Sommet(verts, 3, ax + w, ay) // Left Bottom
    Sommet(verts, 4, ax + w, math.Clamp(ay + BarSize - 50, ay, ay + h)) // Left Top

    for i = 1, wave_res do

        local xIncrease = ((w + 5) / wave_res) * (i - 1)
        local nx = ax - xIncrease + w
        nx = math.Clamp(nx, ax, ax + w)

        local yIncrease = math.sin((i * wave_length) + CurTime() * wave_speed)
        yIncrease = yIncrease * wave_height

        local ny = ay + BarSize + yIncrease - wave_height - h * 0.06
        ny = math.Clamp(ny, ay, ay + h)

        // Make it wavey
        Sommet(verts, 4 + i, nx, ny)
    end


    if size > 0.01 then
        local GlowPos = math.sin(wave_length + CurTime() * wave_speed)
        GlowPos = GlowPos * wave_height
        GlowPos = ay + BarSize + GlowPos - wave_height - h * 0.05
        GlowPos = math.Clamp(GlowPos, ay + w * 0.5, ay + h)

        surface.SetDrawColor(color)
        surface.SetMaterial(zclib.Materials.Get("liquid_glow_top"))
        surface.DrawTexturedRectRotated(ax + w / 2, GlowPos, w * 0.9, w * 0.8,180)
    end

    surface.SetDrawColor( color )
    draw.NoTexture()
    surface.DrawPoly( verts )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

	liq_color, liq_verts = color, verts
	zclib.Blendmodes.Blend("Additive", false, LiquideAdditif)

    // Colors the metal overlay depending on the baked / dynamic light
    -- SUNSET PERF 24/09/2026 : eclairage de la cuve recalcule toutes les 0,5 s par machine au lieu de chaque frame
    local light = Machine.zmlab2_LiquidLight
    if light == nil or Machine.zmlab2_LiquidCol == nil or RealTime() >= (Machine.zmlab2_LiquidLightNext or 0) then
        light = (render.ComputeDynamicLighting(Machine:GetPos(), Machine:GetUp()) + render.ComputeLighting(Machine:GetPos(), Machine:GetUp())) / 2 + Vector(0.25,0.25,0.25)
        Machine.zmlab2_LiquidLight = light
        Machine.zmlab2_LiquidCol = Color(cWhite.r * light.x, cWhite.g * light.y, cWhite.b * light.z)
        Machine.zmlab2_LiquidLightNext = RealTime() + 0.5
    end
	surface.SetDrawColor(Machine.zmlab2_LiquidCol)
    surface.SetMaterial(zclib.Materials.Get("tank_overlay"))
    surface.DrawTexturedRectRotated(ax + w / 2, ay + h / 2, w, h, 180)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

function zmlab2.Interface.DrawScalar(Machine,Pos,Ang,Active)
    cam.Start3D2D(Machine:LocalToWorld(Pos), Machine:LocalToWorldAngles(Ang), 1)
        local target = 52
        if Active then target = 180 + 10 * math.sin(CurTime() * 15) end
        Machine.PointerSmooth = Lerp(5 * FrameTime(),Machine.PointerSmooth or 0,target)

        surface.SetDrawColor( color_white )
        surface.SetMaterial(zclib.Materials.Get("air_pressure_pointer"))
        surface.DrawTexturedRectRotated(0, 0, 4, 4,  -Machine.PointerSmooth )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

        surface.SetDrawColor(zclib.colors["black_a200"])
        surface.SetMaterial(zclib.Materials.Get("radial_invert_glow"))
        surface.DrawTexturedRectRotated(0, 0, 5 , 5 , 0)
    cam.End3D2D()
end


local maxrange = 0
local s_ang = Angle(0, 0, 0)
function zmlab2.Interface.GetCursorPos(origin,angle)

    local normal = angle:Up()

    local p = util.IntersectRayWithPlane(LocalPlayer():EyePos(), LocalPlayer():GetAimVector(), origin, normal)

    // if there wasn't an intersection, don't calculate anything.
    if not p then return end

    // If we are too close then stop
    local hPos = WorldToLocal(LocalPlayer():GetShootPos(), s_ang, origin, angle)

    if hPos.z < 0 then
        return
    end

    if maxrange > 0 and p:Distance(LocalPlayer():EyePos()) > maxrange then return end

    local pos = WorldToLocal(p, s_ang, origin, angle)
    local _x = (pos.x or 0) / (0.05 or 1)
    local _y = (pos.y or 0) / (0.05 or 1)

    return _x, -_y
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

function zmlab2.Interface.Draw(Machine,data)
    local _state = Machine:GetProcessState()
    local e_pos, e_ang = Machine:LocalToWorld(data.pos), Machine:LocalToWorldAngles(data.ang)
    cam.Start3D2D(e_pos, e_ang, 0.05)

        if Machine.GetErrorStart == nil or Machine:GetErrorStart() < 0 then

            surface.SetDrawColor( data.OverwriteColor or zmlab2.colors["blue02"] )
            surface.SetMaterial(zclib.Materials.Get("item_bg"))
            surface.DrawTexturedRectRotated(data.x, data.y, data.w, data.h, 0 )

            if data.pages[_state] then
                data.pages[_state](Machine)
            else

                local rot = CurTime() * -700
                rot = zclib.util.SnapValue(36, rot)

                // If no ui data is specified for the current state then just display the loading symbol
                surface.SetDrawColor( color_white )
                surface.SetMaterial(zclib.Materials.Get("icon_loading"))
                surface.DrawTexturedRectRotated(0,0, 160, 160, rot )
            end
        else

			local GID = Machine.GameID
			if GID and zmlab2.MiniGame.List[GID] and zmlab2.MiniGame.List[GID].OverwriteErrorScreen then

				/*
					Display a custom error screen
				*/

				zmlab2.MiniGame.List[GID]:OverwriteErrorScreen(Machine)
			else

				/*
					Display the default red error screen
				*/

				surface.SetDrawColor( zmlab2.colors["red02"] )
				surface.SetMaterial(zclib.Materials.Get("item_bg"))
				surface.DrawTexturedRectRotated(data.x, data.y, data.w, data.h, 0 )

				local error_width = data.w * 0.5
				local error_height = math.Clamp(data.h * 0.3,80,150)

				if Machine:OnErrorButton(LocalPlayer()) then
					surface.SetDrawColor(color_white)
					surface.SetMaterial(zclib.Materials.Get("icon_E"))
					surface.DrawTexturedRectRotated(0, 0, error_width, error_width, 0)

					local hover_size = error_width * 0.9
					draw.RoundedBox(10, -hover_size / 2, -hover_size / 2, hover_size, hover_size, zmlab2.colors["white02"])

					Machine.Pulse = (Machine.Pulse or 0) + (1 * FrameTime())
					if Machine.Pulse > 1 then Machine.Pulse = 0 end


					local mul = 1 + math.abs(0.7 * Machine.Pulse)
					surface.SetDrawColor(Color(255, 255, 255, 200 - 200 * Machine.Pulse))
					surface.SetMaterial(zclib.Materials.Get("icon_box01"))
					surface.DrawTexturedRectRotated(0, 0, error_width * mul, error_width * mul, 0)
				else
					surface.SetDrawColor(color_white)
					surface.SetMaterial(zclib.Materials.Get("icon_error"))
					surface.DrawTexturedRectRotated(0, 0, error_width, error_width, 0)
				end

				draw.SimpleText(zmlab2.language["ERROR"], zclib.GetFont("zmlab2_font02"), 0, -80, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

				local barMax = data.w * 0.9
				local barSize = math.Clamp((barMax / zmlab2.config.MiniGame.RespondTime) * (CurTime() - Machine:GetErrorStart()),0,barMax)
				draw.RoundedBox(0, data.w * 0.05 - (data.w / 2), error_height * 0.8, barMax - barSize, 20, color_white)
			end
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

        // Draws the cursor if its inside the screen
        local cx,cy = zmlab2.Interface.GetCursorPos(e_pos, e_ang)
        if cx and cy and math.abs(cx) < (data.w / 2) and math.abs(cy) < (data.h / 2)  then
            draw.RoundedBox(4, cx - 4, cy - 4, 8, 8, color_white)
        end

        surface.SetDrawColor(zclib.colors["black_a100"])
        surface.SetMaterial(zclib.Materials.Get("scanlines"))
        surface.DrawTexturedRectRotated(data.x, data.y, data.w, data.h, 0)

    cam.End3D2D()

    data.OverwriteColor = nil
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/generic/cl_vgui.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if SERVER then return end

zmlab2 = zmlab2 or {}
zmlab2.Interface = zmlab2.Interface or {}


local VGUIItem = {}

local MainPanel

local Tooltip_pnl

function zmlab2.Interface.Create(w,h,title,AppendContent)
    if IsValid(MainPanel) then MainPanel:Remove() end

    local LastHovered
    zclib.Hook.Remove("Think", "zmlab2_Interface_Hover")
    zclib.Hook.Add("Think", "zmlab2_Interface_Hover", function()
        local pnl = vgui.GetHoveredPanel()

        if pnl ~= LastHovered then
            LastHovered = pnl
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

            // Delete old tooltip
            if IsValid(Tooltip_pnl) then Tooltip_pnl:Remove() end

            // If the new hovered panel has tooltip data then lets rebuild the tooltip
            if IsValid(pnl) and pnl.ToolTipData and (pnl.IsLocked == nil or pnl.IsLocked == false) then
                zmlab2.Interface.CreateTooltip(pnl.ToolTipData.t_mdldata,pnl.ToolTipData.s_name,pnl.ToolTipData.s_money,pnl.ToolTipData.data)
            end
        end
    end)

    MainPanel = vgui.Create("zmlab2_vgui_main")
    MainPanel:SetSize(w * zclib.wM, h * zclib.hM)
    MainPanel:Center()

    local font = zclib.GetFont("zclib_font_big")
    local txtSize = zclib.util.GetTextSize(title,font)
    if txtSize >= 200 * zclib.wM then font = zclib.GetFont("zclib_font_medium") end


    MainPanel.Title:SetFont(font)
    MainPanel.Title:SetText(title)
    MainPanel.Title:SizeToContentsX(15)

    pcall(AppendContent,MainPanel)
end

function VGUIItem:Init()
    self:SetSize(15 * zclib.wM, 15 * zclib.hM)
    self:Center()
    self:MakePopup()
    self:ShowCloseButton(false)
    self:SetTitle("")
    self:SetDraggable(true)
    self:SetSizable(false)

    self:DockMargin(0, 0, 0, 0)
    self:DockPadding( 10 * zclib.wM,10 * zclib.wM,10 * zclib.wM,10 * zclib.wM)

    local TopContainer = vgui.Create("DPanel", self)
    TopContainer:SetAutoDelete(true)
    TopContainer:SetSize(self:GetWide(), 50 * zclib.hM)
    TopContainer.Paint = function(s, w, h)
        zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w - 55 * zclib.wM, h, 2, color_white)
    end
    TopContainer:Dock(TOP)

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    local close_btn = vgui.Create("DButton", TopContainer)
    close_btn:SetPos(self:GetWide() - 49 * zclib.wM, 0)
    close_btn:SetSize(50 * zclib.wM, 50 * zclib.hM)
    close_btn:SetText("")
    close_btn.Paint = function(s, w, h)
        zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, color_white)
        surface.SetDrawColor(color_white)
        surface.SetMaterial(zclib.Materials.Get("close"))
        surface.DrawTexturedRect(0, 0, w, h)

        if s:IsHovered() then
            draw.RoundedBox(0, 0, 0, w, h, zclib.colors["white_a100"])
        end
    end
    close_btn.DoClick = function(s)
        zclib.vgui.PlaySound("UI/buttonclick.wav")
        s:SetEnabled(false)

        timer.Simple(0.25, function()
            if IsValid(s) then
                s:SetEnabled(true)
            end
        end)

        self:Close()
    end
    close_btn:Dock(RIGHT)

    local TitleBox = vgui.Create("DLabel", TopContainer)
    TitleBox:SetAutoDelete(true)
    TitleBox:SetSize(200 * zclib.wM, 50 * zclib.hM)
    TitleBox:SetPos(0 * zclib.wM, 0 * zclib.hM)
    TitleBox:Dock(LEFT)
    TitleBox:SetText("Test")
    TitleBox:SetTextColor(color_white)
    TitleBox:SetFont(zclib.GetFont("zclib_font_big"))
    TitleBox:SetContentAlignment(5)
    self.Title = TitleBox
end

function VGUIItem:Paint(w, h)
    surface.SetDrawColor(zmlab2.colors["blue02"])
    surface.SetMaterial(zclib.Materials.Get("item_bg"))
    surface.DrawTexturedRect(0 * zclib.wM, 0 * zclib.hM, w,h)

    zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, color_white)
end

function VGUIItem:Close()
    if IsValid(Tooltip_pnl) then
        Tooltip_pnl:Remove()
    end

    if IsValid(MainPanel) then
        MainPanel:Remove()
    end

    zclib.Hook.Remove("Think", "zmlab2_Interface_Hover")
end

vgui.Register("zmlab2_vgui_main", VGUIItem, "DFrame")

function zmlab2.Interface.CreateTooltip(t_mdldata, s_name, s_money, data)
    if IsValid(Tooltip_pnl) then
        Tooltip_pnl:Remove()
    end

    if not IsValid(MainPanel) then return end

    local ToolTipSize = MainPanel:GetTall()
    local x, y = MainPanel:GetPos()

    local main_pnl = vgui.Create("DPanel")
    main_pnl:ParentToHUD()
    main_pnl:SetSize(ToolTipSize, ToolTipSize)
    main_pnl:SetPos(x - ToolTipSize - 5 * zclib.wM, y)
    main_pnl.Paint = function(s, w, h)
        surface.SetDrawColor(zmlab2.colors["blue02"])
        surface.SetMaterial(zclib.Materials.Get("item_bg"))
        surface.DrawTexturedRect(0 * zclib.wM, 0 * zclib.hM, w, h)
    end
    Tooltip_pnl = main_pnl

    local tt_img = zclib.vgui.ModelPanel(t_mdldata)
    tt_img:SetSize(ToolTipSize, ToolTipSize)
    tt_img:SetParent(main_pnl)
    tt_img:DockPadding(10 * zclib.hM, 5 * zclib.hM, 10 * zclib.hM, 10 * zclib.hM)
    tt_img.PostDrawModel = function(s,ent)
        cam.Start2D()
            local desc_height = 1 * zclib.hM
            if tt_img.desc then desc_height = tt_img.desc:GetTall() + 10 * zclib.hM end

            local bg_h = desc_height + 50 * zclib.hM
            surface.SetDrawColor(zmlab2.colors["black04"])
            surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
            surface.DrawTexturedRectRotated(ToolTipSize / 2, bg_h / 2, ToolTipSize,bg_h, 180)

            zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, ToolTipSize, ToolTipSize, 2, color_white)
        cam.End2D()
    end
    tt_img.LayoutEntity = function(s,ent)
        ent:SetAngles(Angle(0,CurTime() * 7,0))
    end


    local function AddItem(txt01, font, _dock, align)
        local pnl = vgui.Create("DLabel", tt_img)
        pnl:SetAutoDelete(true)
        pnl:SetAutoStretchVertical(true)
        pnl:SetSize(ToolTipSize, ToolTipSize)
        pnl:Dock(_dock)
        pnl:SetText(txt01)
        pnl:SetTextColor(color_white)
        pnl:SetFont(font)
        pnl:SetContentAlignment(align or 4)
        pnl:SetWrap(true)
        pnl.Paint = function(s, w, h)

        end
        return pnl
    end

    if s_name then
        local font = zclib.GetFont("zclib_font_big")
        local txtSize = zclib.util.GetTextSize(s_name,font)
        if txtSize >  350 * zclib.hM then font = zclib.GetFont("zclib_font_medium") end
        AddItem(s_name, font, TOP, 7)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

    if data.desc then
        local pnl = AddItem(data.desc, zclib.GetFont("zclib_font_small_thin"), TOP)
        pnl:DockMargin(0 * zclib.hM, 5 * zclib.hM, 0 * zclib.hM, 5 * zclib.hM)
        tt_img.desc = pnl
    end

    local BoxSize = 40 * zclib.hM
    local function AddItemBox(txt01,txt02,txt02_color)

        local font = zclib.GetFont("zmlab2_vgui_font02")

        local pnl = vgui.Create("DPanel", tt_img)
        pnl:SetAutoDelete(true)
        pnl:SetSize(BoxSize, BoxSize)
        pnl:Dock(BOTTOM)
        pnl:DockMargin(0,5 * zclib.hM,0,0)
        pnl.Paint = function(s, w, h)
            draw.RoundedBox(0, 0 * zclib.wM, 0 * zclib.hM,w,h, zclib.colors["black_a200"])

            draw.SimpleText(txt01,font, 10 * zclib.wM, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            draw.SimpleText(txt02,font, w - 10 * zclib.wM, h / 2, txt02_color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        return pnl
    end

    if data.filter_time and data.mix_time and data.vent_time then
        local time = data.filter_time + (data.mix_time * 2) + data.vent_time
        AddItemBox(zmlab2.language["Duration"], zclib.util.FormatTime(time), color_white)
    end

    if data.batch_size then
        AddItemBox(zmlab2.language["Amount"], data.batch_size .. zmlab2.config.UoM, zmlab2.colors["orange01"])
    end

    if data.difficulty then

        local function GetDiffColor(a, b, c, t)
            if (t < 0.5) then
                return zclib.util.LerpColor(t / 0.5, a, b)
            else
                return zclib.util.LerpColor((t - 0.5) / 0.5, b, c)
            end
        end

        local fract = (1 / 10) * data.difficulty
        local diff_col = GetDiffColor(zmlab2.colors["green03"],zmlab2.colors["orange01"],zmlab2.colors["red02"],fract)

        local diff_str = ""
        if data.difficulty <= 3 then
            diff_str = zmlab2.language["Difficulty_Easy"]
        elseif data.difficulty <= 6 then
            diff_str = zmlab2.language["Difficulty_Medium"]
        elseif data.difficulty <= 9 then
            diff_str = zmlab2.language["Difficulty_Hard"]
        else
            diff_str = zmlab2.language["Difficulty_Expert"]
        end

        AddItemBox(zmlab2.language["Difficulty"], diff_str, diff_col)
    end

    if s_money then
        AddItemBox(zmlab2.language["Money"], s_money, zmlab2.colors["green03"])
    end
end

function zmlab2.Interface.AddColorList(pnl, list, isLocked, isSelected, onClick, prePopulate)
    local MainContainer = vgui.Create("DIconLayout", pnl)
    MainContainer:Dock(FILL)
    MainContainer:DockMargin(0 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0)
    MainContainer:SetSpaceX(10 * zclib.wM)
    MainContainer:SetSpaceY(10 * zclib.wM)
    MainContainer.Paint = function(s, w, h) end

    MainContainer:InvalidateParent(true)

    local item_size = MainContainer:GetWide() / 5
    item_size = item_size - (8 * zclib.wM)
    pcall(prePopulate, MainContainer, item_size)

    for k, v in ipairs(list) do
        local _, b_isLocked = pcall(isLocked, k)
        local itm = MainContainer:Add("DButton")
        itm:SetAutoDelete(true)
        itm:SetSize(item_size, item_size)
        itm:SetText("")

        itm.Paint = function(s, w, h)
            if b_isLocked == false then
                draw.RoundedBox(0, 0, 0, w, h, v)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

                if IsValid(LocalPlayer().zmlab2_Tent) and LocalPlayer().zmlab2_Tent:GetColorID() == k then
                    zclib.util.DrawOutlinedBox(0, 0, w, h, 2, color_white)
                end

                if s:IsHovered() then
                    draw.RoundedBox(0, 0, 0, w, h, zmlab2.colors["white02"])
                end
            else
                surface.SetDrawColor(zmlab2.colors["grey02"])
                surface.SetMaterial(zclib.Materials.Get("icon_locked"))
                surface.DrawTexturedRect(0 * zclib.wM, 0 * zclib.hM, w, h)
            end
        end

        itm.DoClick = function(s)
            zclib.vgui.PlaySound("UI/buttonclick.wav")
            if b_isLocked == true then return end
            pcall(onClick, k)
        end
    end

    MainContainer:Center()
end

function zmlab2.Interface.AddModelList(pnl,list,isLocked,isSelected,onClick,getData,prePopulate)

    // Add scrollbar if we got more items
    local MainContainer,SubSize
    if table.Count(list) > 8 then
        local MainScroll = vgui.Create( "DScrollPanel", pnl )
        MainScroll:Dock( FILL )
        MainScroll:DockMargin(0 * zclib.wM,10 * zclib.hM,0 * zclib.wM,0 * zclib.hM)
        MainScroll.Paint = function(s, w, h)
            draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a100"])
        end
        local sbar = MainScroll:GetVBar()
        SubSize = sbar:GetWide()
        sbar:SetHideButtons( true )
        function sbar:Paint(w, h)
            draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a100"])
        end
        function sbar.btnUp:Paint(w, h)
            draw.RoundedBox(0, 0, 0, w, h, zmlab2.colors["blue02"])
        end
        function sbar.btnDown:Paint(w, h)
            draw.RoundedBox(0, 0, 0, w, h, zmlab2.colors["blue02"])
        end
        function sbar.btnGrip:Paint(w, h)
            draw.RoundedBox(0, 0, 0, w, h, zmlab2.colors["blue02"])
        end

        MainContainer = vgui.Create("DIconLayout", MainScroll)
        MainContainer:Dock(FILL)
        MainContainer:SetSpaceX(10 * zclib.wM)
        MainContainer:SetSpaceY(10 * zclib.wM)
        MainContainer.Paint = function(s, w, h)
            //draw.RoundedBox(0, 0, 0, w, h, color_white)
        end
    else
        MainContainer = vgui.Create("DIconLayout", pnl)
        MainContainer:Dock(FILL)
        MainContainer:DockMargin(0 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0)
        MainContainer:SetSpaceX(10 * zclib.wM)
        MainContainer:SetSpaceY(10 * zclib.wM)
        MainContainer.Paint = function(s, w, h)
            //draw.RoundedBox(0, 0, 0, w, h, color_white)
        end

        SubSize = 13 * zclib.wM
    end


    pnl:InvalidateParent(true)
    local item_size = pnl:GetWide() / 4
    item_size = item_size - SubSize

    pcall(prePopulate,MainContainer,item_size)

    for k, v in ipairs(list) do
        local _,b_isLocked = pcall(isLocked,k)
        
        if b_isLocked == true then continue end

        local itm =  MainContainer:Add("DPanel")
        itm:SetAutoDelete(true)
        itm:SetSize(item_size, item_size)
        itm.Paint = function(s, w, h)
            surface.SetDrawColor(zmlab2.colors["blue02"])
            surface.SetMaterial(zclib.Materials.Get("item_bg"))
            surface.DrawTexturedRect(0 * zclib.wM, 0 * zclib.hM, w,h)

            draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a100"])
        end

        local _,t_mdldata,s_name,s_money = pcall(getData,v)

        local mdl = zclib.vgui.ModelPanel(t_mdldata)
        mdl:SetParent(itm)
        mdl:SetAutoDelete(true)
        mdl:Dock(FILL)
        mdl:DockMargin(5 * zclib.wM,5 * zclib.hM,5 * zclib.wM,5 * zclib.hM)

        local Button = vgui.Create("DButton", itm)
        Button:Dock(FILL)
        Button:SetText("")
        Button.IsLocked = b_isLocked

        local font = zclib.GetFont("zmlab2_vgui_font02")
        local txtSize = zclib.util.GetTextSize(s_name,font)
        if txtSize >= item_size then font = zclib.GetFont("zmlab2_vgui_font05") end

        Button.Paint = function(s, w, h)
            if s.IsLocked then
                zclib.util.DrawBlur(s, 1, 5)

                surface.SetDrawColor(color_white)
                surface.SetMaterial(zclib.Materials.Get("icon_locked"))
                surface.DrawTexturedRectRotated(w / 2, h / 2, w * 0.7, h * 0.7, 0)
            else
                surface.SetDrawColor(color_black)
                surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
                surface.DrawTexturedRectRotated(w / 2, 15 * zclib.hM, w, 30 * zclib.hM, 180)

                draw.SimpleText(s_name, font, 7 * zclib.wM,4 * zclib.hM, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end

            local _,b_isSelected = pcall(isSelected,k)
            if b_isSelected == true then
                zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, zmlab2.colors["orange01"])
            else
                zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, color_white)
            end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

            if s:IsHovered() then draw.RoundedBox(0, 0, 0, w, h, zmlab2.colors["white03"]) end
        end
        Button.DoClick = function(s)
            zclib.vgui.PlaySound("UI/buttonclick.wav")
            if s.IsLocked then

                return
            end
            pcall(onClick,k)
        end

        Button.ToolTipData = {
            t_mdldata = t_mdldata,
            s_name = s_name,
            s_money = s_money,
            data = v
        }
    end

    MainContainer:Center()
end
]=])

