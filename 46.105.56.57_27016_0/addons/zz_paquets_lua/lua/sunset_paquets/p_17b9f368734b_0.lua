-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_17b9f368734b.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_meth/lua/","zmlab2/meth/cl_meth.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if SERVER then return end
zmlab2 = zmlab2 or {}
zmlab2.Meth = zmlab2.Meth or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

function zmlab2.Meth.Initialize(Meth)
    timer.Simple(0.1,function()
        if not IsValid(Meth) then return end
        Meth.Initialized = true
        zmlab2.Meth.UpdateMethMaterial(Meth)
    end)
end

function zmlab2.Meth.Draw(Meth)

    if Meth.Initialized and zclib.util.InDistance(Meth:GetPos(), LocalPlayer():GetPos(), 500) and zclib.Convar.Get("zmlab2_cl_drawui") == 1 then
        // Update the material once it gets drawn
        if Meth.LastDraw and CurTime() > (Meth.LastDraw + 0.1) then
            zmlab2.Meth.UpdateMethMaterial(Meth)
        end

        Meth.LastDraw = CurTime()

        zmlab2.Meth.DrawHUD(Meth:GetPos() + Vector(0,0,15),0.1,Meth:GetMethType(),Meth:GetMethAmount(),Meth:GetMethQuality())
    end
end

function zmlab2.Meth.UpdateMethMaterial(Meth)
    //zclib.Debug("zmlab2.Meth.UpdateMethMaterial")
    local MethMat = zmlab2.Meth.GetMaterial(Meth:GetMethType(),Meth:GetMethQuality())
    Meth:SetSubMaterial(0, "!" .. MethMat)
end



local Effect_Type = 1
local Effect_Quality = 1
local Effect_Duration = 0
local EffectStrength = 0
local AudioSwitch = true
local NextEffect = 0

//Starts our screeneffect
net.Receive("zmlab2_Meth_Consum", function(len)
    local newEffectType = net.ReadUInt(16)
    Effect_Quality = net.ReadUInt(16)
    Effect_Duration = net.ReadUInt(16)


    // Stop the current music
    if LocalPlayer().zmlab2_MethMusic and newEffectType ~= Effect_Type then
        LocalPlayer().zmlab2_MethMusic:Stop()
        LocalPlayer().zmlab2_MethMusic = nil
    end

    Effect_Type = newEffectType

    EffectStrength = (1 / zmlab2.config.Meth.MaxDuration) * Effect_Duration
    EffectStrength = EffectStrength * ((1 / 100) * Effect_Quality)

    if LocalPlayer().zmlab2_MethMusic then
        LocalPlayer().zmlab2_MethMusic:ChangeVolume(EffectStrength, 0)
    end

    zmlab2.Meth.ScreenEffect_Start()
end)

function zmlab2.Meth.ScreenEffect_Start()
    zclib.Hook.Remove("RenderScreenspaceEffects", "zmlab2_Meth")
    zclib.Hook.Add("RenderScreenspaceEffects", "zmlab2_Meth",zmlab2.Meth.ScreenEffect_Logic)
end

function zmlab2.Meth.ScreenEffect_Stop()
    LocalPlayer():SetDSP(0)
    Effect_Type = 1
    Effect_Quality = 1
    Effect_Duration = 0
    EffectStrength = 0
    AudioSwitch = true
    NextEffect = 0
    zclib.Hook.Remove("RenderScreenspaceEffects", "zmlab2_Meth")

    if LocalPlayer().zmlab2_MethMusic then LocalPlayer().zmlab2_MethMusic:Stop() end
end

local lastSoundStop
function zmlab2.Meth.Music()
    local ply = LocalPlayer()
    local MethData = zmlab2.config.MethTypes[Effect_Type]
    if MethData and MethData.visuals and MethData.visuals.music and Effect_Duration > 0 then

        if ply.zmlab2_MethMusic == nil then
            ply.zmlab2_MethMusic = CreateSound(ply, "zmlab2_meth_music_" .. Effect_Type)
        end

        if ply.zmlab2_MethMusic:IsPlaying() == false then
            ply.zmlab2_MethMusic:Play()
            ply.zmlab2_MethMusic:ChangeVolume(0, 0)
            ply.zmlab2_MethMusic:ChangeVolume(EffectStrength, 2)
        end
    else

        if IsValid(ply.zmlab2_MethMusic) and ply.zmlab2_MethMusic:IsPlaying() == true then
            ply.zmlab2_MethMusic:ChangeVolume(0, 2)
            if ((lastSoundStop or CurTime()) > CurTime()) then return end
            lastSoundStop = CurTime() + 3
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

            timer.Simple(2, function()
                if (IsValid(ply)) then
                    ply.zmlab2_MethMusic:Stop()
                end
            end)
        end
    end
end

function zmlab2.Meth.ScreenEffect_Logic()

    if IsValid(LocalPlayer()) and LocalPlayer():Alive() == false then
        zmlab2.Meth.ScreenEffect_Stop()
        return
    end

    zmlab2.Meth.Music()

    if Effect_Duration > 0 then
        local methData = zmlab2.config.MethTypes[Effect_Type]

        Effect_Duration = math.Clamp(Effect_Duration - (1 * FrameTime()), 0, zmlab2.config.Meth.MaxDuration)

        local qual_fract = (1 / 100) * Effect_Quality
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        local alpha = (1 / zmlab2.config.Meth.MaxDuration) * Effect_Duration
        alpha = alpha * qual_fract
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

        EffectStrength = alpha

        if AudioSwitch == true then
            LocalPlayer():SetDSP(3)
            AudioSwitch = false
        end

        // We only create the effects every so often and only if Effect_Duration is above a certain value
        if methData.visuals and methData.visuals.effect and CurTime() > NextEffect and Effect_Duration > 5 then

            local count = math.Clamp(math.Round(10 * EffectStrength),1,3)

            for i = 1, count do
                zclib.Effect.ParticleEffectAttach(methData.visuals.effect,PATTACH_ABSORIGIN_FOLLOW,LocalPlayer(), 0)
            end

            local delay = math.Clamp(2 - (2 * EffectStrength), 1, 5)
            NextEffect = CurTime() + delay
        end

        local h,s,v = ColorToHSV(methData.color)
        v = 0.5
        s = math.Clamp(s,0.15,1)
        local col = HSVToColor(h,s,v)

        local r,g,b = ((1 / 255) * col.r) * alpha,((1 / 255) * col.g) * alpha,((1 / 255) * col.b) * alpha

        if methData.visuals and methData.visuals.Bloom then
            DrawBloom(alpha * 0.3, alpha * 2, alpha * 8, alpha * 8, 15, 1,r,g,b)
        end

        if methData.visuals and methData.visuals.MotionBlur then
            DrawMotionBlur(0.1 * alpha, alpha, 0)
        end

        if methData.visuals and methData.visuals.MaterialOverlay then
            DrawMaterialOverlay(methData.visuals.MaterialOverlay, -0.2 * alpha)
        end

        local tab = {}
        tab["$pp_colour_colour"] = 0.5
        tab["$pp_colour_contrast"] = math.Clamp(1 * alpha, 1, 2)
        tab["$pp_colour_brightness"] = math.Clamp(-0.3 * alpha, -1, 1)
        tab["$pp_colour_addr"] = r
        tab["$pp_colour_addg"] = g
        tab["$pp_colour_addb"] = b
        tab["$pp_colour_mulg"] = 0
        tab["$pp_colour_mulr"] = 0
        tab["$pp_colour_mulb"] = 0
        DrawColorModify(tab)
    else
        zmlab2.Meth.ScreenEffect_Stop()
    end
end

zmlab2.Meth.Colors = {}
function zmlab2.Meth.DrawHUD(pos,scale,m_type,m_amount,m_quality)
    local methData = zmlab2.config.MethTypes[m_type]
    if methData == nil then return end

    // Creates a slightly darker version of the meth color
    if zmlab2.Meth.Colors[m_type] == nil then
        local h,s,v = ColorToHSV(methData.color)
        v = 0.4
        local col = HSVToColor(h,s,v)
        zmlab2.Meth.Colors[m_type] = col
    end

    cam.Start3D2D(pos, Angle(0, LocalPlayer():EyeAngles().y - 90, 90), scale)
        draw.RoundedBox(0, -100, -30, 200, 100, zclib.colors["black_a200"])

        if not isstring(methData.name) then return end

        local font = zclib.GetFont("zmlab2_font02")
        if not font then return end
        
        local txtSize = zclib.util.GetTextSize(methData.name, font)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

        if txtSize > 200 then font = zclib.GetFont("zmlab2_font01") end
        draw.SimpleText(methData.name, font, 0, 0, methData.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        zclib.util.DrawOutlinedBox(-100, -30, 200, 100, 2, methData.color)

        draw.SimpleText(m_amount .. zmlab2.config.UoM, zclib.GetFont("zmlab2_font01"), -50, 50, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        zclib.util.DrawOutlinedBox(-100, 30, 100, 40, 2, methData.color)

        draw.SimpleText(m_quality .. "%", zclib.GetFont("zmlab2_font01"), 50, 50, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        zclib.util.DrawOutlinedBox(0, 30, 100, 40, 2, methData.color)
    cam.End3D2D()
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/meth/sh_meth.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.Meth = zmlab2.Meth or {}

zmlab2.Meth.Materials = zmlab2.Meth.Materials or {}

// Creates / returns a meth material which matches the specified parameters
function zmlab2.Meth.GetMaterial(MethType,MethQuality)

    local quality_step = math.Round((5 / 100) * MethQuality)

    local mat_name = "zmlab2_material_meth_" .. MethType .. "_" .. quality_step

    if zmlab2.Meth.Materials[mat_name] then
        return mat_name
    end


    local MethData = zmlab2.Meth.GetData(MethType)

	// NOTE We need to return something otherwhise it could cause a error
    if MethData == nil then return "" end
    // This is a big OOF but for some reason phong wont work for materials created with LUA
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

    local mat_params = {
    	["$basetexture"] = "$basetexture","zerochain/props_methlab/meth/zmlab2_meth_cracked_diff",
    	["$bumpMap"] = "$bumpMap","zerochain/props_methlab/meth/zmlab2_meth_cracked_nrm",
        ["$normalmapalphaenvmapmask"] = 1,

        ["$halflambert"] = 1,
        ["$model"] = 1,
        ["$selfillum"] = 1,
        ["$selfillummaskscale"] = 0.5,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        ["$envmap"] = "env_cubemap",
        ["$envmaptint"] = Vector(1,1,1),
        ["$envmapfresnel"] = 1,

        ["$phong"] = 1,
        ["$phongexponent"] = 1,
        ["$phongboost"] = 1,
        ["$phongfresnelranges"] = Vector(1, 1, 1),
        ["$phongtint"] = Vector(1, 1, 1),

        ["$rimlight"] = 1,
        ["$rimlightexponent"] = 5,
        ["$rimlightboost"] = 1,
    }
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

    zclib.Debug("zmlab2.Meth.MethMaterial Created!")
    local mat = CreateMaterial(mat_name, "VertexLitGeneric", mat_params)

    mat:SetInt("$halflambert", 1)
    mat:SetInt("$model", 1)
    mat:SetInt("$normalmapalphaenvmapmask", 1)
    mat:SetInt("$phong", 1)
    mat:SetVector("$phongfresnelranges", Vector(1, 1, 1))
    mat:SetInt("$rimlight", 1)
    mat:SetFloat("$rimlightexponent", 2)
    mat:SetFloat("$rimlightboost", 1)

    // $model + $envmapmode + $normalmapalphaenvmapmask + $opaquetexture + $softwareskin + $halflambert + $selfillum
    mat:SetInt("$flags", 2048 + 33554432 + 4194304 + 16777216 + 8388608)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    if MethData.material then
        if MethData.material.diff then mat:SetTexture("$basetexture",MethData.material.diff) end
        if MethData.material.nrm then mat:SetTexture("$bumpMap",MethData.material.nrm) end
    else
        mat:SetTexture("$basetexture","zerochain/props_methlab/meth/zmlab2_meth_cracked_diff")
        mat:SetTexture("$bumpMap","zerochain/props_methlab/meth/zmlab2_meth_cracked_nrm")
    end
    //mat:SetInt("$flags",2048 + 4194304 + 134217728 + 512 ) // model + normalmapalphaenvmapmask + halflambert + $multipass

    local qual_fract = (1 / 100) * MethQuality

    local col = MethData.color

    mat:SetFloat("$phongexponent",5 * qual_fract) // DOES NOT WORK
    mat:SetFloat("$phongboost",1 * qual_fract) // DOES NOT WORK
    mat:SetFloat("$envmapfresnel",1 * qual_fract)

    local h,s,v = ColorToHSV(col)
    s = s * qual_fract

    local reflect_strength = 0.25

    local col_vec = zclib.util.ColorToVector(HSVToColor(h,s,v))
    mat:SetVector("$phongtint",zclib.util.ColorToVector(col)) // DOES NOT WORK
    mat:SetVector("$envmaptint",Vector(col_vec.x * qual_fract * reflect_strength,col_vec.y * qual_fract * reflect_strength,col_vec.z * qual_fract * reflect_strength))
    mat:SetVector("$color2",col_vec)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    mat:Recompute()

    zmlab2.Meth.Materials[mat_name] = mat

    return mat_name
end

function zmlab2.Meth.GetData(id)
	if id == nil then return end

	return zmlab2.config.MethTypes[id]
end

function zmlab2.Meth.GetValue(MethType, MethAmount, MethQuality)
	local dat = zmlab2.Meth.GetData(MethType)

	if MethType and MethAmount and MethQuality and dat and dat.price then
		return (dat.price * MethAmount) * ((1 / 100) * MethQuality)
	else
		return 0
	end
end

function zmlab2.Meth.GetMixTime(MethType)
	local dat = zmlab2.Meth.GetData(MethType)

	return dat and dat.mix_time or 60
end

function zmlab2.Meth.GetVentTime(MethType)
	local dat = zmlab2.Meth.GetData(MethType)

	return dat and dat.vent_time or 60
end

function zmlab2.Meth.GetFilterTime(MethType)
	local dat = zmlab2.Meth.GetData(MethType)

	return dat and dat.filter_time or 60
end

function zmlab2.Meth.GetColor(MethType)
	local dat = zmlab2.Meth.GetData(MethType)

	return dat and dat.color or Color(255, 255, 255, 255)
end

function zmlab2.Meth.GetDifficulty(MethType)
	local dat = zmlab2.Meth.GetData(MethType)

	return dat and math.Clamp(dat.difficulty or 1, 1, 10)
end

function zmlab2.Meth.GetName(MethType)
	local dat = zmlab2.Meth.GetData(MethType)

	return dat and dat.name
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/minigame/cl_minigame.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.MiniGame = zmlab2.MiniGame or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Called from the SERVER to tell the Client about the minigame id
*/
net.Receive("zmlab2.MiniGame.GameID", function(len)
    zclib.Debug_Net("zmlab2.MiniGame.GameID",len)

	local MiniGame_Ent = net.ReadEntity()
	local GameID = net.ReadString()
	if MiniGame_Ent and IsValid(MiniGame_Ent) and MiniGame_Ent:IsValid() and GameID then
		MiniGame_Ent.GameID = GameID
	end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

/*
	Called from the SERVER to start a minigame
*/
net.Receive("zmlab2_MiniGame", function(len)
    zclib.Debug_Net("zmlab2_MiniGame",len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

	local GameID = net.ReadString()
    local MiniGame_Ent = net.ReadEntity()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

	zmlab2.MiniGame.List[GameID]:OnStart(MiniGame_Ent,ply)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

	zmlab2.MiniGame.List[GameID]:Interface(MiniGame_Ent,ply)
end)

/*
	Called from the MiniGame to send the game result to the SERVER
*/
function zmlab2.MiniGame.Finish(GameID,Machine,Result)

	zmlab2.MiniGame.List[ GameID ]:OnFinish(Machine, LocalPlayer(), Result)

	net.Start("zmlab2_MiniGame")
	net.WriteString(GameID)
	net.WriteEntity(Machine)
	net.WriteBool(Result)
	net.SendToServer()
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/minigame/games/sh_callback.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

local Game = {}

/*
	Called once the minigame starts
*/
function Game:OnStart(Machine,ply)
	// Once someone responds to the minigame we remove the default fail.
	// NOTE We wanna give the player as much time as possible for it but we need to make sure the machien doesent softlock one the player disconnects or dies
	if SERVER then

		// Remove fail timer
		zclib.Timer.Remove("zmlab2_MiniGame_" .. Machine:EntIndex())

		// If the minigame was not completed in 50 seconds then we consider this a fail
		local timerid = "zmlab2_Fallback_" .. Machine:EntIndex()
		zclib.Timer.Remove(timerid)
		zclib.Timer.Create(timerid,50,1,function()
			if IsValid(Machine) then
				zmlab2.MiniGame.Reset(Machine)
				zmlab2.MiniGame.Punishment(Machine,Machine:GetMethType())
			end
		end)
	end
end

/*
	Creates the interface
*/
function Game:Interface(Machine,ply)

	local difficulty = zmlab2.Meth.GetDifficulty(Machine:GetMethType())
	local duration = 30
	local MiniGameStart = CurTime()
	local GameDuration = Lerp((1/10) * difficulty,duration,duration * 0.3)
	local DeathTime = MiniGameStart + GameDuration

	local Symbols = {
		[ 1 ] = "zerochain/zmlab2/ui/callback_symbols/symbol01.png",
		[ 2 ] = "zerochain/zmlab2/ui/callback_symbols/symbol02.png",
		[ 3 ] = "zerochain/zmlab2/ui/callback_symbols/symbol03.png",
		[ 4 ] = "zerochain/zmlab2/ui/callback_symbols/symbol04.png",
		[ 5 ] = "zerochain/zmlab2/ui/callback_symbols/symbol05.png",
		[ 6 ] = "zerochain/zmlab2/ui/callback_symbols/symbol06.png",
		[ 7 ] = "zerochain/zmlab2/ui/callback_symbols/symbol07.png",
		[ 8 ] = "zerochain/zmlab2/ui/callback_symbols/symbol08.png",
		[ 9 ] = "zerochain/zmlab2/ui/callback_symbols/symbol09.png",
		[ 10 ] = "zerochain/zmlab2/ui/callback_symbols/symbol10.png",
	}

	local main = vgui.Create("DFrame")
	main:SetSize(800 * zclib.wM, 840 * zclib.hM)
	main:Center()
	main:MakePopup()
	main:ShowCloseButton(false)
	main:SetTitle("")
	main:SetDraggable(true)
	main:SetSizable(false)
	main:DockPadding(20 * zclib.wM, 20 * zclib.hM, 20 * zclib.wM, 20 * zclib.hM)

	main.MinigameSuccess = false

	main.Paint = function(s, w, h)
		surface.SetDrawColor(zmlab2.colors[ "blue02" ])
		surface.SetMaterial(zclib.Materials.Get("item_bg"))
		surface.DrawTexturedRect(0 * zclib.wM, 0 * zclib.hM, w, h)
		zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, color_white)
	end


	local SymbolTypes = {}

	for k, v in pairs(Symbols) do
		table.insert(SymbolTypes, {
			id = k,
			img = v,
			mat = Material("materials/" .. v, "noclamp")
		})
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	local CurrentSymbolStage = 1

	-- Generate list of Symbol ids we need to click on
	local SymbolsToClick = {}

	for i = 1, 5 do
		local dat = table.Random(SymbolTypes)
		table.insert(SymbolsToClick, dat)
	end

	local code_over_pnl = vgui.Create("DPanel", main)
	code_over_pnl:Dock(TOP)
	code_over_pnl:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 10 * zclib.hM)
	code_over_pnl:SetHeight(155 * zclib.hM)
	code_over_pnl.Paint = function(s, w, h)

		if input.IsKeyDown(KEY_ESCAPE) then
			main:Remove()
		end

		draw.RoundedBox(0, 0, 0, w, h, zclib.colors[ "black_a100" ])
		zclib.util.DrawOutlinedBox(0 * zclib.wM, 0, w, h, 2, zclib.colors[ "black_a100" ])

		if CurrentSymbolStage >= 6 then
			draw.SimpleText(zmlab2.language["Won"],zclib.GetFont("zclib_font_big"), w / 2, h / 2, zclib.colors[ "text01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

			main.MinigameSuccess = true
			
			if s.Fading == nil then

				zmlab2.MiniGame.Finish(self.GameID,Machine,true)

				if IsValid(main) then
					main:Remove()
				end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

				s.Fading = true
			end
		end

		local size = (w * 0.9) / 5

		for k, v in pairs(SymbolsToClick) do

			surface.SetDrawColor(CurrentSymbolStage <= k and zclib.colors[ "black_a100" ] or color_white)
			surface.SetMaterial(v.mat)
			surface.DrawTexturedRect(w * 0.055 + k * size * 0.99 - size, 10 * zclib.hM, size, size)

			if k == CurrentSymbolStage then
				surface.SetDrawColor(Color(255,255,255,math.abs(math.sin(CurTime() * 4)) * 25))
				surface.SetMaterial(v.mat)
				surface.DrawTexturedRect(w * 0.055 + k * size * 0.99 - size, 10 * zclib.hM, size, size)
			end
		end
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

	local time_pnl = vgui.Create("DPanel", main)
	time_pnl:Dock(TOP)
	time_pnl:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 10 * zclib.hM)
	time_pnl:SetHeight(8 * zclib.hM)
	time_pnl.GameDuration = GameDuration
	time_pnl.DeathTime = DeathTime
	time_pnl.Paint = function(s, w, h)

		local time = math.Clamp(s.DeathTime - CurTime(), 0, s.GameDuration)

		if CurrentSymbolStage < 6 and time <= 0 and IsValid(main) then
			main:Close()
			zmlab2.MiniGame.Finish(self.GameID,Machine,false)
		end

		draw.RoundedBox(0, w / 2 - w / 2, 0, w, h , zclib.colors[ "black_a100" ])

		local newW = w / s.GameDuration * time
		draw.RoundedBox(0, w / 2 - newW / 2, 0, newW, h, zmlab2.colors["orange01"])
	end

	local button_over_container = vgui.Create("DPanel", main)
	button_over_container:Dock(TOP)
	button_over_container:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
	button_over_container:SetHeight(300 * zclib.hM)
	button_over_container.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, zclib.colors[ "black_a100" ])
		zclib.util.DrawOutlinedBox(0 * zclib.wM, 0, w, h, 2, zclib.colors[ "black_a100" ])
	end

	local button_container = vgui.Create("DIconLayout", button_over_container)
	button_container:SetSize(750 * zclib.wM, 410 * zclib.hM)
	button_container:SetSpaceY(15 * zclib.hM)
	button_container:SetSpaceX(0 * zclib.wM)
	button_container:SetPos(10 * zclib.wM, 10 * zclib.hM)
	button_container.Paint = function(s, w, h)
		//draw.RoundedBox(0, 0, 0, w, h, zclib.colors[ "green01" ])
	end

	for k, v in ipairs(zclib.table.randomize(SymbolTypes)) do
		local btn_pnl = button_container:Add("DImageButton")
		btn_pnl:SetImage(v.img)
		btn_pnl:SetSize(149 * zclib.wM, 135 * zclib.hM)

		btn_pnl.Paint = function(s, w, h)
			s.Alpha = Lerp(FrameTime() * 10,s.Alpha or 0,s:IsHovered() and 1 or 0)
			s:SetColor(zclib.util.LerpColor(s.Alpha, color_white, zmlab2.colors["orange01"]))
		end

		btn_pnl.DoClick = function(s)
			zclib.vgui.PlaySound("UI/buttonclick.wav")

			if v.id == SymbolsToClick[ CurrentSymbolStage ].id then
				CurrentSymbolStage = CurrentSymbolStage + 1
			end
		end
	end

	main:InvalidateLayout(true)
	main:SizeToChildren(false, true)
	main:Center()

	main.OnRemove = function(s)
		
		if not main.MinigameSuccess then
			zmlab2.MiniGame.Finish(self.GameID, Machine, false)
		end
	end
end

/*
	Called once the minigame finishes
*/
function Game:OnFinish(Machine,ply,DidWin)
	if SERVER then
		// Fallback fail timer
		zclib.Timer.Remove("zmlab2_Fallback_" .. Machine:EntIndex())
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

zmlab2.MiniGame.Register("callback",Game)
]=])
A("addons/gms_zero_meth/lua/","zmlab2/minigame/games/sh_hoseon.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

local Game = {}

/*

	This MiniGame will only be used for the Mixer to add the Ventilation hose and wont show up in the random minigames

*/

// We dont want this minigame to appear in the random selection
Game.IgnoreRandom = true

// Prevents a fail timer from being created
Game.SkipFailTimer = true


/*
	Called once the minigame starts
*/
function Game:OnStart(Machine,ply)
end

/*
	Creates the interface
*/
function Game:Interface(Machine,ply)

	local window = vgui.Create("DFrame")
	window:SetSize(600 * zclib.wM, 750 * zclib.hM)
    window:Center()
    window:MakePopup()
    window:ShowCloseButton(false)
    window:SetTitle("")
    window:SetDraggable(true)
    window:SetSizable(false)
    window:DockPadding(0, 0, 0, 0)

    // The allowed deviation from the center point
    window.ErrorMargin = 0.2

    // The default distance to the goal
    window.DistanceToGoal = 0.25

    if IsValid(Machine) and Machine:GetClass() == "zmlab2_machine_mixer" then
        local difficulty = zmlab2.Meth.GetDifficulty(Machine:GetMethType())

        local DiffChange = (1 / 10) * (10 - difficulty)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        window.ErrorMargin = window.ErrorMargin + (0.2 * DiffChange)

        window.DistanceToGoal = window.DistanceToGoal - (0.25 * DiffChange)
    end

    window.StartTime = CurTime()
    window.PosX = 0
    window.PosY = 0
    window.IsFalling = false
    window.IsAnimating = false
    window.FallValue = 0
    window.PlayMusic = true
	window.MinigameSuccess = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	window.Paint = function(s,w, h)
	    surface.SetDrawColor(zmlab2.colors["blue02"])
	    surface.SetMaterial(zclib.Materials.Get("item_bg"))
	    surface.DrawTexturedRect(0 * zclib.wM, 0 * zclib.hM, w, h)
	    local size = h * 1.2
	    local newX = (w * 0.5) + (w * 0.4) * window.PosX

	    if window.IsFalling or window.IsAnimating then
	        window.PosY = (-size * window.DistanceToGoal) + ((size * (0.325 + window.DistanceToGoal)) * window.FallValue)
	    else
	        window.PosY = -size * window.DistanceToGoal
	    end

	    surface.SetDrawColor(color_white)
	    surface.SetMaterial(zclib.Materials.Get("long_pipe"))
	    surface.DrawTexturedRectRotated(newX, window.PosY, size, size, 0)

	    if window.IsAnimating == false then
	        surface.SetDrawColor(color_white)
	        local rot = 15 * math.sin(CurTime() * 6)
	        rot = zclib.util.SnapValue(15, rot)

	        if rot == 15 then
	            surface.SetMaterial(zclib.Materials.Get("pipe_smoke02"))
	        elseif rot == 0 then
	            surface.SetMaterial(zclib.Materials.Get("pipe_smoke01"))
	        elseif rot == -15 then
	            surface.SetMaterial(zclib.Materials.Get("pipe_smoke03"))
	        end

	        surface.DrawTexturedRectRotated(w / 2, h - 110 * zclib.hM, 220 * zclib.wM, 220 * zclib.hM, 0)
	    end

	    if window.IsAnimating == false and window.IsFalling == false then
	        draw.SimpleText(zmlab2.language["SPACE"], zclib.GetFont("zclib_font_big"), w / 2, h * 0.75, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	        local barSize = w * window.ErrorMargin
	        if math.abs(window.PosX) < window.ErrorMargin then
	            draw.RoundedBox(5, w / 2 - barSize / 2, h - 165 * zclib.hM, barSize, 10 * zclib.hM, color_white)
	        else
	            draw.RoundedBox(5, w / 2 - barSize / 2, h - 165 * zclib.hM, barSize, 10 * zclib.hM, zclib.colors["black_a200"])
	        end
	    else
	        surface.SetDrawColor(color_white)
	        surface.SetMaterial(zclib.Materials.Get("pipe_connect"))
	        surface.DrawTexturedRectRotated(w / 2, h - 110 * zclib.hM, 220 * zclib.wM, 220 * zclib.hM, 0)
	    end

	    zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, color_white)
	end

	window.ShowResult = function(s, WeWon)

	    window.IsAnimating = true

	    // Snap to center so it fits better
	    if WeWon then
	        window.PosX = 0
	    end

	    if WeWon then
	        surface.PlaySound("zmlab2/minigame_won.wav")
	    else
	        surface.PlaySound("zmlab2/minigame_lost.wav")
	    end

	    local MainContainer = vgui.Create("DPanel", window)
	    MainContainer:SetAlpha(0)
	    MainContainer:Dock(FILL)

	    MainContainer.Paint = function(s, w, h)
	        draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a200"])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

	        if WeWon then
	            draw.SimpleText(zmlab2.language["Connected"], zclib.GetFont("zclib_font_large"), w / 2, h / 2, zmlab2.colors["green03"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	        else
	            draw.SimpleText(zmlab2.language["Missed"], zclib.GetFont("zclib_font_large"), w / 2, h / 2, zmlab2.colors["red02"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	        end
	    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

		window.MinigameSuccess = WeWon

	    MainContainer:AlphaTo(255, 0.25, 0, function()
	        timer.Simple(1, function()
	            if not IsValid(window) then return end

				zmlab2.MiniGame.Finish(self.GameID, Machine, WeWon)

	            window:Close()
	        end)
	    end)
	end

	window.Think = function()
	    if window.IsFalling == false and window.IsAnimating == false and input.IsKeyDown(KEY_ESCAPE) then
	        window:Close()
	    end

	    if window.PlayMusic == true then
	        if window.Sound == nil then
				if not IsValid(Machine) then return end
	            window.Sound = CreateSound(Machine, "zmlab2_minigame_loop")
	        else
	            if window.Sound:IsPlaying() == false then
	                window.Sound:Play()
	                window.Sound:ChangeVolume(1, 1)
	            end
	        end
	    else
	        if window.Sound and window.Sound:IsPlaying() == true then
	            window.Sound:Stop()
	        end
	    end

	    if window.IsAnimating == true then return end

	    if window.IsFalling then
	        local passed = CurTime() - window.StartTime
	        window.FallValue = math.Clamp((1 / 0.5) * passed, 0, 1)
	        window.FallValue = math.EaseInOut(window.FallValue, 1, 0)

	        // If we reached the endpipe lets check if the value was correct
	        if window.FallValue >= 1 then
	            window.IsFalling = false

	            if math.abs(window.PosX) < window.ErrorMargin then
	                // We won!
	                window:ShowResult(true)
	            else
	                // We missed!
	                window:ShowResult(false)
	            end
	        end
	    else
	        window.PosX = math.sin(CurTime() * 2)
	    end

	    if window.IsAnimating == false and input.IsKeyDown(KEY_SPACE) then
	        window.StartTime = CurTime()
	        window.IsFalling = true
	        surface.PlaySound("zmlab2/minigame_hit.wav")
	        window.PlayMusic = false
	    end
	end

	window.Close = function()
	    window.PlayMusic = false
	    if window.Sound and window.Sound:IsPlaying() == true then window.Sound:Stop() end

	    if IsValid(window) then
	        window:Remove()
	    end

	    if window.Sound and window.Sound:IsPlaying() == true then
	        window.Sound:Stop()
	    end
	end

	window.OnRemove = function(s)
		
		if not window.MinigameSuccess then
			zmlab2.MiniGame.Finish(self.GameID, Machine, false)
		end
	end
end

/*
	Called once the minigame finishes
*/
function Game:OnFinish(Machine,ply,DidWin)

	if SERVER then
	    if not DidWin then 
			zmlab2.MiniGame.Punishment(Machine, Machine:GetMethType())
		end

	    zmlab2.Mixer.VentGame_Completed(Machine)
	end
end

/*
	Can be used to overwrite the error screen
*/
function Game:OverwriteErrorScreen(Machine)

	surface.SetDrawColor(zmlab2.colors[ "blue02" ])
	surface.SetMaterial(zclib.Materials.Get("item_bg"))
	surface.DrawTexturedRectRotated(0, 0, 220, 280, 0)

	local rot = 10 * math.sin(CurTime() * 1)
	rot = zclib.util.SnapValue(15,rot)

	surface.SetDrawColor(color_white )
	if rot == 0 then
		surface.SetMaterial(zclib.Materials.Get("icon_pipe"))
	else
		surface.SetMaterial(zclib.Materials.Get("icon_pipe_smoke"))
	end
	surface.DrawTexturedRectRotated(0, 10, 260, 260, 0 )

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

	local e_width,e_y = 100,-45
	surface.SetDrawColor(color_white)
	surface.SetMaterial(zclib.Materials.Get("icon_E"))
	surface.DrawTexturedRectRotated(0, e_y, e_width, e_width, 0)

	if Machine:OnCenterButton(LocalPlayer()) then
		draw.RoundedBox(10, -45, -90, 90, 90, zmlab2.colors["white02"])
	end

	Machine.Pulse = (Machine.Pulse or 0) + (1 * FrameTime())
	if Machine.Pulse > 1 then Machine.Pulse = 0 end

	local mul = 1 + math.abs(0.7 * Machine.Pulse)
	surface.SetDrawColor(Color(255, 255, 255, 200 - 200 * Machine.Pulse))
	surface.SetMaterial(zclib.Materials.Get("icon_box01"))
	surface.DrawTexturedRectRotated(0, e_y, e_width * mul, e_width * mul, 0)
end

zmlab2.MiniGame.Register("hoseon",Game)
]=])
A("addons/gms_zero_meth/lua/","zmlab2/minigame/games/sh_memorize.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

local Game = {}

/*
	Called once the minigame starts
*/
function Game:OnStart(Machine,ply)

	// Once someone responds to the minigame we remove the default fail.
	// NOTE We wanna give the player as much time as possible for it but we need to make sure the machien doesent softlock one the player disconnects or dies
	if SERVER then

		// Remove fail timer
		zclib.Timer.Remove("zmlab2_MiniGame_" .. Machine:EntIndex())

		// If the minigame was not completed in 50 seconds then we consider this a fail
		local timerid = "zmlab2_Fallback_" .. Machine:EntIndex()
	    zclib.Timer.Remove(timerid)
	    zclib.Timer.Create(timerid,50,1,function()
	        if IsValid(Machine) then
				zmlab2.MiniGame.Reset(Machine)
				zmlab2.MiniGame.Punishment(Machine,Machine:GetMethType())
	        end
	    end)
	end
end

/*
	Creates the interface
*/
function Game:Interface(Machine,ply)

	local window = vgui.Create("DFrame")
	window:SetSize(600 * zclib.wM, 300 * zclib.hM)
    window:Center()
    window:MakePopup()
    window:ShowCloseButton(false)
    window:SetTitle("")
    window:SetDraggable(true)
    window:SetSizable(false)
    window:DockPadding(0, 0, 0, 0)

	/*
        0 = Wait
        1 = PreviewSequence
        2 = Player repeats the sequence
    */
    window.GamePhase = 0

    window.StartTime = CurTime()
    window.PlayMusic = true
    window.ActiveSequenceID = 1
	window.MinigameSuccess = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

    // Generate the button sequence
    window.Sequence_Length = 4
    if IsValid(Machine) and Machine:GetClass() == "zmlab2_machine_filter" then
        local difficulty = zmlab2.Meth.GetDifficulty(Machine:GetMethType())
        local extraCount = (3 / 10) * difficulty
        window.Sequence_Length = 2 + math.Round(extraCount)
    end
    window.ButtonSequence = {}
    for i = 1, window.Sequence_Length do table.insert(window.ButtonSequence, math.random(1, 3)) end

    // Lets create the buttons
    window.ActionButtons = {}
    local ButtonCount = 3
    local size = 580 / 3
    local BtnContainer = vgui.Create("DPanel", window)
    BtnContainer:Dock(FILL)
    BtnContainer:DockMargin(10 * zclib.wM,120 * zclib.hM,10 * zclib.wM,10 * zclib.hM)
    BtnContainer.Paint = function(s, w, h) end
    window.BtnContainer = BtnContainer

    local function AddButton(id,color)
        local btn = vgui.Create("DButton", BtnContainer)
        btn:SetAutoDelete(true)
        btn:SetSize(size * zclib.wM, size * zclib.hM)
        btn:SetText("")
        btn.Paint = function(s, w, h)
            //draw.RoundedBox(0, 0, 0, w, h, color)

            surface.SetDrawColor(color)
            surface.SetMaterial(zclib.Materials.Get("item_bg"))
            surface.DrawTexturedRect(0 * zclib.wM, 0 * zclib.hM, w, h)

            if btn.Preview then
                local Pulse = 1 - math.Clamp((1 / 0.5) * (btn.Preview - CurTime()),0,1)
                surface.SetDrawColor(255,255,255,255 * (1-Pulse))
                surface.SetMaterial(zclib.Materials.Get("radial_shadow"))
                surface.DrawTexturedRectRotated(w / 2, h / 2, w * Pulse, h * Pulse, 0)
                zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 6, zmlab2.colors["orange01"])

                if btn.Preview - CurTime() <= 0 then
                    btn.Preview = nil
                end
            else
                zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 6, color_white)
                if window.GamePhase < 2 then
                    draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a200"])
                else
                    if s:IsHovered() then
                        draw.RoundedBox(0, 0, 0, w, h, zmlab2.colors["white02"])
                    end
                end
            end
        end
        btn.DoClick = function(s)
            if window.GamePhase < 2 then return end
            window:OnButtonPress(s.ButtonID)
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

        if id == 1 then
            btn:Dock(LEFT)
        elseif id == 2 then
            btn:Dock(FILL)
            btn:DockMargin(10 * zclib.wM, 0 * zclib.hM, 10 * zclib.wM, 0 * zclib.hM)
        else
            btn:Dock(RIGHT)
        end

        btn.ButtonID = id
        window.ActionButtons[id] = btn
    end
    for i = 1, ButtonCount do AddButton(i, HSVToColor((360 / ButtonCount) * i, 1, 1)) end

    timer.Simple(3,function()
        if not IsValid(window) then return end
        window:PreviewSequence()
    end)


	// Shows the player which button to press and in which order
	window.PreviewSequence = function(s)
	    window.GamePhase = 1
	    local timerid = "zmlab2_Filter_MiniGame_PreviewSequence_Timer"
	    zclib.Timer.Remove(timerid)

	    local PreviewID = 1
	    zclib.Timer.Create(timerid,1,0,function()
	        if PreviewID > table.Count(window.ButtonSequence) then
	            zclib.Timer.Remove(timerid)
	            window:StartGame()
	        end

	        local NextButtonID = window.ButtonSequence[PreviewID]
	        if IsValid(window.ActionButtons[NextButtonID]) then
	            window:PlayButtonSound(NextButtonID)
	        end

	        PreviewID = PreviewID + 1
	    end)
	end

	window.StartGame = function(s)
	    window.GamePhase = 2
	end

	window.PlayButtonSound = function(s,ButtonID)
	    window.ActionButtons[ButtonID].Preview = CurTime() + 0.5
	    if ButtonID == 1 then
	        surface.PlaySound("zmlab2/minigame_filter_button01.wav")
	    elseif ButtonID == 2 then
	        surface.PlaySound("zmlab2/minigame_filter_button02.wav")
	    elseif ButtonID == 3 then
	        surface.PlaySound("zmlab2/minigame_filter_button03.wav")
	    end
	end

	window.OnButtonPress = function(s,ButtonID)
	    local WantedID = window.ButtonSequence[window.ActiveSequenceID]

	    window:PlayButtonSound(ButtonID)

	    if WantedID == ButtonID then

	        // Next!
	        window.ActiveSequenceID = window.ActiveSequenceID + 1

	        if window.ActiveSequenceID > table.Count(window.ButtonSequence) then
	            // We are done here, you won!
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

				window.MinigameSuccess = true
	            window:OnGameWon()
	        end
	    else
	        // Abort, You failed!
	        window:OnGameFailed()
	    end
	end

	window.OnGameWon = function(s)
	    window:EndGame(true)
	end

	window.OnGameFailed = function(s)
	    window:EndGame(false)
	end

	window.EndGame = function(s,result)
	    window.GamePhase = 3
	    if IsValid(window.BtnContainer) then
	        window.BtnContainer:Remove()
	    end

	    if result then
	        surface.PlaySound("zmlab2/minigame_won.wav")
	    else
	        surface.PlaySound("zmlab2/minigame_lost.wav")
	    end

	    local MainContainer = vgui.Create("DPanel", window)
	    MainContainer:SetAlpha(0)
	    MainContainer:Dock(FILL)
	    MainContainer.Paint = function(s, w, h)
	        draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a200"])

	        if result then
	            draw.SimpleText(zmlab2.language["Won"], zclib.GetFont("zclib_font_large"), w / 2, h / 2, zmlab2.colors["green03"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	        else
	            draw.SimpleText(zmlab2.language["Lost"], zclib.GetFont("zclib_font_large"), w / 2, h / 2, zmlab2.colors["red02"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	        end
	    end

	    MainContainer:AlphaTo(255, 0.25, 0, function()
	        timer.Simple(1, function()
	            if not IsValid(window) then return end

				zmlab2.MiniGame.Finish(self.GameID,Machine,result)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

	            window:Close()
	        end)
	    end)
	end

	window.Paint = function(s,w, h)
	    surface.SetDrawColor(zmlab2.colors["blue02"])
	    surface.SetMaterial(zclib.Materials.Get("item_bg"))
	    surface.DrawTexturedRect(0 * zclib.wM, 0 * zclib.hM, w, h)

	    local CountDown = math.Clamp((window.StartTime + 3) - CurTime(),0,3)
	    if CountDown <= 0 then
	        if window.GamePhase == 1 then
	            draw.SimpleText(zmlab2.language["Remember"], zclib.GetFont("zclib_font_big"), w / 2, 60 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	        elseif window.GamePhase == 2 then
	            draw.SimpleText(zmlab2.language["Repeat"], zclib.GetFont("zclib_font_big"), w / 2, 60 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	        end
	    else
	        draw.SimpleText(math.Round(CountDown), zclib.GetFont("zclib_font_big"), w / 2, 60 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	    end

	    zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, color_white)
	end

	window.Think = function(s)
	    if window.GamePhase == 2 and input.IsKeyDown(KEY_ESCAPE) then
	        window:Close()
	    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

	    if window.PlayMusic == true then
	        if window.Sound == nil then
	            window.Sound = CreateSound(Machine, "zmlab2_minigame_loop")
	        else
	            if window.Sound:IsPlaying() == false then
	                window.Sound:Play()
	                window.Sound:ChangeVolume(1, 1)
	            end
	        end
	    else
	        if window.Sound and window.Sound:IsPlaying() == true then
	            window.Sound:Stop()
	        end
	    end
	end

	window.Close = function(s)
	    zclib.Timer.Remove("zmlab2_Filter_MiniGame_PreviewSequence_Timer")

	    window.PlayMusic = false
	    if window.Sound and window.Sound:IsPlaying() == true then window.Sound:Stop() end

	    if IsValid(window) then
	        window:Remove()
	    end

	    if window.Sound and window.Sound:IsPlaying() == true then
	        window.Sound:Stop()
	    end
	end

	window.OnRemove = function(s)
		
		if not window.MinigameSuccess then
			zmlab2.MiniGame.Finish(self.GameID, Machine, false)
		end
	end
end

/*
	Called once the minigame finishes
*/
function Game:OnFinish(Machine,ply,DidWin)
	if SERVER then
		// Fallback fail timer
		zclib.Timer.Remove("zmlab2_Fallback_" .. Machine:EntIndex())
	end
end

zmlab2.MiniGame.Register("memorize",Game)
]=])
A("addons/gms_zero_meth/lua/","zmlab2/minigame/games/sh_quicktime.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

local Game = {}

/*
	Called once the minigame starts
*/
function Game:OnStart(Machine,ply)
end

/*
	Creates the interface
*/
function Game:Interface(Machine,ply)

	local window = vgui.Create("DFrame")
	window:SetSize(600 * zclib.wM, 200 * zclib.hM)
    window:Center()
    window:SetPos((ScrW() / 2) - 300 * zclib.wM,(ScrH() / 2) + 150 * zclib.wM)
    window:MakePopup()
    window:ShowCloseButton(false)
    window:SetTitle("")
    window:SetDraggable(true)
    window:SetSizable(false)

    window:DockMargin(0, 0, 0, 0)
    window:DockPadding( 10 * zclib.wM,10 * zclib.wM,10 * zclib.wM,10 * zclib.wM)

	window.Paint = function(s, w, h)
		surface.SetDrawColor(zmlab2.colors[ "blue02" ])
		surface.SetMaterial(zclib.Materials.Get("item_bg"))
		surface.DrawTexturedRect(0 * zclib.wM, 0 * zclib.hM, w, h)
		draw.SimpleText(zmlab2.language[ "SPACE" ], zclib.GetFont("zclib_font_big"), w / 2, 35, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2, color_white)
	end

    window.PlayMusic = true
    window.MinigameSuccess = false

    local difficulty = 1
    if Machine.GetMethType then
        local dat = zmlab2.config.MethTypes[Machine:GetMethType()]
        difficulty = dat.difficulty
    end

	local MiniGame_Time = math.random(4,8)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

    // At which part of the bar is the safe area
    local safe_pos = (1 / 10) * MiniGame_Time
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    // The size of the safe area
    local safe_size = 1 - ((1 / 10) * difficulty)

    // The time in seconds
    local game_time = 1.5


    local safe_start = game_time * safe_pos
    local safe_mul = 0.1 + (0.1 * safe_size)
    local safe_end = safe_start + (game_time * safe_mul)

    local MainContainer = vgui.Create("DPanel", window)
    MainContainer:Dock(FILL)
    MainContainer:DockMargin(5,50,5,5)
    MainContainer.Paint = function(s, w, h)

        // The Size of the whole bar
        local max_length = w-10

        // The Size of the safe area, its 10% of the whole bar
        local safe_length = max_length * safe_mul

        local diff = CurTime() - MainContainer.CreationTime
        local pointer_pos = (max_length / game_time) * diff
        pointer_pos = math.Clamp(pointer_pos, 0, max_length)

        local CanWin = false
        if diff >= safe_start and diff < safe_end then
            CanWin = true
        end

        draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a100"])

        draw.RoundedBox(0, 5, 5, w-10, h-10, zmlab2.colors["red02"])

        draw.RoundedBox(0, (max_length / game_time) * safe_start, 5 , safe_length, h - 10, zmlab2.colors["green03"])

        if CanWin then draw.RoundedBox(0, (max_length / game_time) * safe_start, 5, safe_length, h - 10, zmlab2.colors["white02"]) end

        draw.RoundedBox(0, 3 + pointer_pos, 5,6, h - 10, color_black)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

        surface.SetDrawColor(color_white)
        surface.SetMaterial(zclib.Materials.Get("errorgame_overlay"))
        surface.DrawTexturedRect(0 * zclib.wM, 0 * zclib.hM, w,h)
    end
    MainContainer.CreationTime = CurTime()
    MainContainer.DidAction = false
    MainContainer.Think = function(s)
        if input.IsKeyDown(KEY_ESCAPE) then
	        window:Close()
	        return
	    end
        
        if MainContainer.DidAction == false then

            // Safe area is 10%
            local f_WinArea = game_time * safe_mul
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

            local f_WinTime = game_time * safe_pos

            local f_CurTime = CurTime() - MainContainer.CreationTime

            // Did we win?
            local result = false
            if f_CurTime >= f_WinTime and f_CurTime < (f_WinTime + f_WinArea) then
                result = true
            end

            if input.IsKeyDown(KEY_SPACE) == true or f_CurTime > game_time then

                MainContainer.DidAction = true

                window.MinigameSuccess = result
				zmlab2.MiniGame.Finish(self.GameID,Machine,result)

				window.PlayMusic = false
			    if window.Sound and window.Sound:IsPlaying() == true then
			        window.Sound:Stop()
			    end
				window:Remove()
            end
        end

        if window.PlayMusic == true then
            if window.Sound == nil then
                window.Sound = CreateSound(Machine, "zmlab2_errorgame_loop")
            else
                if window.Sound:IsPlaying() == false then
                    window.Sound:Play()
                    window.Sound:ChangeVolume(1, 1)
                end
            end
        end
    end

    window.OnRemove = function(s)
		-- SUNSET 22/12/2026 : ferme avec Echap, le son en boucle n'etait pas arrete
		window.PlayMusic = false
		if window.Sound then window.Sound:Stop() end
		
		if not window.MinigameSuccess then
			zmlab2.MiniGame.Finish(self.GameID, Machine, false)
		end
	end
end

/*
	Called once the minigame finishes
*/
function Game:OnFinish(Machine,ply,DidWin)
end

zmlab2.MiniGame.Register("quicktime",Game)
]=])
A("addons/gms_zero_meth/lua/","zmlab2/minigame/sh_minigame.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.MiniGame = zmlab2.MiniGame or {}
zmlab2.MiniGame.List = zmlab2.MiniGame.List or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Registers a new minigame
*/
function zmlab2.MiniGame.Register(id,data)
	data.GameID = id
	zmlab2.MiniGame.List[id] = data
end

function zmlab2.MiniGame.GetPenalty(Machine)
    return math.Round(zmlab2.config.MiniGame.Quality_Penalty)
end

function zmlab2.MiniGame.GetReward(Machine)
    return math.Round(zmlab2.config.MiniGame.Quality_Reward)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176
]=])
A("addons/gms_zero_meth/lua/","zmlab2/mixer/cl_mixer.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Mixer = zmlab2.Mixer or {}

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

function zmlab2.Mixer.Initialize(Mixer)
    Mixer.SmoothAnim = 0
end

function zmlab2.Mixer.OnRemove(Mixer)
    Mixer:StopSound("zmlab2_machine_pumping")
    Mixer:StopSound("zmlab2_machine_venting")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

function zmlab2.Mixer.Think(Mixer)

    if zclib.util.InDistance(LocalPlayer():GetPos(),Mixer:GetPos(), 1000) then
        local _state = Mixer:GetProcessState()

        zclib.util.LoopedSound(Mixer, "zmlab2_machine_pumping", _state == 3 or _state == 6)
        zclib.util.LoopedSound(Mixer, "zmlab2_machine_venting", _state == 7 or _state == 8 or _state == 4 )

        // Smoke effect when tank is open
        if _state == 4 and (Mixer.NextEffect == nil or (Mixer.NextEffect and CurTime() > Mixer.NextEffect)) then

            local m_data = zmlab2.config.MethTypes[Mixer:GetMethType()]
            if m_data and m_data.visuals and m_data.visuals.effect_mixer_liquid then
                zclib.Effect.ParticleEffect(m_data.visuals.effect_mixer_liquid, Mixer:LocalToWorld(Vector(15,0,45)), Mixer:GetAngles(), Mixer)
            end
            Mixer.NextEffect = CurTime() + 1
        end

        // Smoke effect when Exhaust connection is open
        if _state == 7 and (Mixer.NextEffect == nil or (Mixer.NextEffect and CurTime() > Mixer.NextEffect)) then

            local m_data = zmlab2.config.MethTypes[Mixer:GetMethType()]
            if m_data and m_data.visuals and m_data.visuals.effect_mixer_exhaust then
                zclib.Effect.ParticleEffect(m_data.visuals.effect_mixer_exhaust, Mixer:LocalToWorld(Vector(23.1,0,55)), Mixer:GetAngles(), Mixer)
            end
            Mixer.NextEffect = CurTime() + 1
        end

        if _state == 0 or _state == 4 or _state == 11 then
            Mixer.SmoothAnim = Lerp(2 * FrameTime(),Mixer.SmoothAnim,0.6)
        else
            Mixer.SmoothAnim = Lerp(2 * FrameTime(),Mixer.SmoothAnim,0)
        end
        -- SUNSET PERF 22/12/2026 : os recalcules seulement si le couvercle bouge (et toutes les 0,5 s, ou au retour dans le champ)
        local ct = CurTime()
        if math.abs(Mixer.SmoothAnim - (Mixer.SunsetPose or -1)) > 0.001 or ct > (Mixer.SunsetPoseProchaine or 0) or ct > (Mixer.SunsetPoseVue or 0) + 0.3 then
            Mixer.SunsetPose = Mixer.SmoothAnim
            Mixer.SunsetPoseProchaine = ct + 0.5
            Mixer:SetPoseParameter("zmlab2_deckel_move",Mixer.SmoothAnim)
            Mixer:InvalidateBoneCache()
        end
        Mixer.SunsetPoseVue = ct
    end
end

function zmlab2.Mixer.Draw(Mixer)
    if zclib.util.InDistance(LocalPlayer():GetPos(),Mixer:GetPos(), 1000) then
        if zclib.Convar.Get("zmlab2_cl_drawui") == 1 then zmlab2.Mixer.DrawUI(Mixer) end

        // Vibrates certain bones of the machine
        local _state = Mixer:GetProcessState()
        zclib.VibrationSystem.Run(Mixer,_state == 3 or _state == 6,0.5)
    end
end

local ScreenData = {
    pos = Vector(-5,13.69,31.7),
    ang = Angle(0, 180, 90),
    x = 0,
    y = 0,
    w = 220,
    h = 280,
    pages = {
        [-1] = function(Mixer)
            local MethData = zmlab2.config.MethTypes[Mixer:GetMethType()]
            zmlab2.Interface.DrawButton(0, -50, 180, 80, MethData.name, Mixer:OnMethType(LocalPlayer()))
            zmlab2.Interface.DrawButton(0, 50, 180, 80, zmlab2.language["Start"], Mixer:OnStart(LocalPlayer()))
        end,
        [0] = function(Mixer)
            zmlab2.Interface.DrawIngredient(0, 0, 220, 280, zclib.Materials.Get("icon_bee"),Mixer:GetNeedAmount(),zclib.GetFont("zmlab2_font03"))
        end,
        [1] = function(Mixer)
            zmlab2.Interface.DrawPipe(220,220,zmlab2.colors["acid"])
        end,
        [2] = function(Mixer)
            zmlab2.Interface.DrawButton(0, 0, 200, 80, zmlab2.language["Start"], Mixer:OnCenterButton(LocalPlayer()))
        end,
        [3] = function(Mixer)
            zmlab2.Interface.DrawProgress(zmlab2.Meth.GetMixTime(Mixer:GetMethType()),CurTime() - Mixer:GetProcessStart())
        end,
        [4] = function(Mixer)
            zmlab2.Interface.DrawIngredient(0, 0, 220, 280, zclib.Materials.Get("icon_alu"),Mixer:GetNeedAmount(),zclib.GetFont("zmlab2_font03"))
        end,
        [5] = function(Mixer)
            zmlab2.Interface.DrawButton(0, 0, 200, 80, zmlab2.language["Start"], Mixer:OnCenterButton(LocalPlayer()))
        end,
        [6] = function(Mixer)
            zmlab2.Interface.DrawProgress(zmlab2.Meth.GetMixTime(Mixer:GetMethType()),CurTime() - Mixer:GetProcessStart())
        end,
        [7] = function(Mixer)
            local rot = 10 * math.sin(CurTime() * 1)
            rot = zclib.util.SnapValue(15,rot)

            surface.SetDrawColor(color_white )
            if rot == 0 then
                surface.SetMaterial(zclib.Materials.Get("icon_pipe"))
            else
                surface.SetMaterial(zclib.Materials.Get("icon_pipe_smoke"))
            end
            surface.DrawTexturedRectRotated(0, 10, 260, 260, 0 )


            local e_width,e_y = 100,-45
            surface.SetDrawColor(color_white)
            surface.SetMaterial(zclib.Materials.Get("icon_E"))
            surface.DrawTexturedRectRotated(0, e_y, e_width, e_width, 0)

            if Mixer:OnCenterButton(LocalPlayer()) then
                draw.RoundedBox(10, -45, -90, 90, 90, zmlab2.colors["white02"])
            end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

            Mixer.Pulse = (Mixer.Pulse or 0) + (1 * FrameTime())
            if Mixer.Pulse > 1 then Mixer.Pulse = 0 end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f


            local mul = 1 + math.abs(0.7 * Mixer.Pulse)
            surface.SetDrawColor(Color(255, 255, 255, 200 - 200 * Mixer.Pulse))
            surface.SetMaterial(zclib.Materials.Get("icon_box01"))
            surface.DrawTexturedRectRotated(0, e_y, e_width * mul, e_width * mul, 0)
        end,
        [8] = function(Mixer)
            zmlab2.Interface.DrawProgress(zmlab2.Meth.GetVentTime(Mixer:GetMethType()),CurTime() - Mixer:GetProcessStart())
        end,
        [9] = function(Mixer)
            zmlab2.Interface.DrawButton(0, 0, 200, 80, zmlab2.language["Move Liquid"], Mixer:OnCenterButton(LocalPlayer()))
        end,
        [11] = function(Mixer)
            surface.SetDrawColor(color_white )
            surface.SetMaterial(zclib.Materials.Get("icon_sponge"))
            surface.DrawTexturedRectRotated(0, 0, 200, 200, 0 )
        end
    }
}

function zmlab2.Mixer.DrawUI_Liquid(Mixer)
    local _state = Mixer:GetProcessState()

    local col = zmlab2.Mixer.GetLiquidColor(Mixer)

    local amount = 0
    if (_state >= 1 and _state <= 9) or Mixer:GetBodygroup(4) == 1 then amount = 0.95 end

    if Mixer.SmoothBar == nil then Mixer.SmoothBar = 0 end
    Mixer.SmoothBar = Lerp(0.5 * FrameTime(),Mixer.SmoothBar,amount)

    if Mixer:GetBodygroup(4) == 0 and _state <= 0 or _state >= 11 then Mixer.SmoothBar = 0 end

    local turbulence = 0
    if _state == 3 or _state == 6 or _state == 8 then turbulence = 0.5 end

    cam.Start3D2D(Mixer:LocalToWorld(Vector(17.8,13.7,25)), Mixer:LocalToWorldAngles(Angle(0,0,-90)), 0.1)
        zmlab2.Interface.DrawLiquid(Mixer,-50, -20, 40, 275,Mixer.SmoothBar,col,turbulence)
    cam.End3D2D()
end

function zmlab2.Mixer.DrawUI(Mixer)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

    local _state = Mixer:GetProcessState()

    // Draws the liquid indicator
    zmlab2.Mixer.DrawUI_Liquid(Mixer)

    local MethData = zmlab2.config.MethTypes[Mixer:GetMethType()]
    if _state == -1 then
        ScreenData.OverwriteColor = MethData.color
    end

    // Draws the current status
    zmlab2.Interface.Draw(Mixer,ScreenData)
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/mixer/cl_mixer_vgui.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

net.Receive("zmlab2_Mixer_OpenInterface", function(len)
    zclib.Debug_Net("zmlab2_Mixer_OpenInterface", len)

    LocalPlayer().zmlab2_Mixer = net.ReadEntity()

    zmlab2.Interface.Create(600,365,zmlab2.language["SelectMethType"],function(pnl)

        zmlab2.Interface.AddModelList(pnl,zmlab2.config.MethTypes,function(id)
            // IsLocked
            return zmlab2.Mixer.MethTypeCheck(LocalPlayer(),id) == false
        end,
        function(id)
            // IsSelected
            return IsValid(LocalPlayer().zmlab2_Mixer) and LocalPlayer().zmlab2_Mixer:GetMethType() == id
        end,
        function(id)
            // OnClick
            net.Start("zmlab2_Mixer_SetMethType")
            net.WriteEntity(LocalPlayer().zmlab2_Mixer)
            net.WriteUInt(id, 16)
            net.SendToServer()
        end,
        function(raw_data)
            return {model = raw_data.crystal_mdl,render = {FOV = 35},color = raw_data.color} , raw_data.name , zclib.Money.Display(raw_data.price * ( zmlab2.config.NPC.SellRanks[zclib.Player.GetRank(LocalPlayer())] or zmlab2.config.NPC.SellRanks["default"]))
        end)
    end)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262
]=])
A("addons/gms_zero_meth/lua/","zmlab2/mixer/sh_mixer.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.Mixer = zmlab2.Mixer or {}

// Checks if the player is allowed to create this methtype
function zmlab2.Mixer.MethTypeCheck(ply,methtype)
    local MethData = zmlab2.config.MethTypes[methtype]
    if MethData == nil then return false end
    if MethData.rank and istable(MethData.rank) and table.Count(MethData.rank) > 0 and zclib.Player.RankCheck(ply,MethData.rank) == false then return false end
    if MethData.job and istable(MethData.job) and table.Count(MethData.job) > 0 and MethData.job[zclib.Player.GetJob(ply)] == nil then return false end
    if MethData.customcheck and MethData.customcheck(ply) == false then return false end

    return true
end

function zmlab2.Mixer.GetLiquidColor(Mixer)
    local col
    local state = Mixer:GetProcessState()
    local MethType = Mixer:GetMethType()
    /*
        < 2 = Yellow
        2 = Acid Yellow
        2 - 3 > Acid Yellow to meth color half way
        8 > 9 half color to final color
    */
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

    if state < 2 then
        col = zmlab2.colors["mixer_liquid01"]
    elseif state == 2 then

        col = zmlab2.colors["mixer_liquid02"]

    elseif state == 3 then

        local mix_start = Mixer:GetProcessStart()
        local time_fract = (1 / zmlab2.Meth.GetMixTime(MethType)) * (CurTime() - mix_start)

        local midColor = zclib.util.LerpColor(0.5, zmlab2.colors["mixer_liquid02"], zmlab2.Meth.GetColor(MethType))

        col = zclib.util.LerpColor(time_fract, zmlab2.colors["mixer_liquid02"], midColor)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

    elseif state > 3 and state < 8 then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

        col = zclib.util.LerpColor(0.5, zmlab2.colors["mixer_liquid02"], zmlab2.Meth.GetColor(MethType))

    else
        local midColor = zclib.util.LerpColor(0.5, zmlab2.colors["mixer_liquid02"], zmlab2.Meth.GetColor(MethType))

        local vent_start = Mixer:GetProcessStart()
        local time_fract = (1 / zmlab2.Meth.GetVentTime(MethType)) * (CurTime() - vent_start)
        col = zclib.util.LerpColor(time_fract, midColor, zmlab2.Meth.GetColor(MethType))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

        local qual_fact = (1 / 100) * Mixer:GetMethQuality()
        local h, s, v = ColorToHSV(col)
        col = HSVToColor(h, s * qual_fact, v)

        local fract = (1 / 4) * (state - 3)
        col = zclib.util.LerpColor(fract, midColor, col)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

    return col
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/npc/cl_npc.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.NPC = zmlab2.NPC or {}

function zmlab2.NPC.Initialize(NPC)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

-- SUNSET PERF 22/12/2026 : le modele est deja dessine par ENT:Draw (il l'etait 4 fois par image)
local vPanneau = Vector(0, 0, 80)
function zmlab2.NPC.Draw(NPC)

    if zmlab2 and zclib and zclib.util and zclib.util.InDistance(NPC:GetPos(), LocalPlayer():GetPos(), 500) and zclib.Convar.Get("zmlab2_cl_drawui") == 1 then
        cam.Start3D2D(NPC:LocalToWorld(vPanneau), Angle(0, LocalPlayer():EyeAngles().y - 90, 90), 0.1)
            draw.RoundedBox(0, -150, -30, 300, 60, zclib.colors["black_a100"])
            draw.SimpleText(zmlab2.config.NPC.Name, zclib.GetFont("zmlab2_font02"), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            zclib.util.DrawOutlinedBox(-150, -30, 300, 60, 4, color_white)
        cam.End3D2D()
    end
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/packing/cl_packing.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Table = zmlab2.Table or {}

function zmlab2.Table.Initialize(Table)
    Table.IsAutobreaking = false
end

local function DrawButton(x, y,w,h, txt, hover)
    draw.SimpleText(txt, zclib.GetFont("zmlab2_font02"), x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    zclib.util.DrawOutlinedBox(x - w / 2, y - h / 2, w, h, 4, color_white)
    if hover then
        draw.RoundedBox(0, x - w / 2, y - h / 2, w, h, zmlab2.colors["white02"])
    end
end

function zmlab2.Table.Draw(Table)
    if zclib.util.InDistance(LocalPlayer():GetPos(), Table:GetPos(), 1000) and Table.IsAutobreaking == false and zclib.Convar.Get("zmlab2_cl_drawui") == 1 then
        cam.Start3D2D(Table:LocalToWorld(Vector(0, 0, 36.3)), Table:LocalToWorldAngles(Angle(0, 180, 0)), 0.05)

            if IsValid(Table:GetCrate()) then
                DrawButton(-255, 210, 300, 80, zmlab2.language["Drop"], Table:OnDrop_Crate(LocalPlayer()))
            else
                local txtSize = zclib.util.GetTextSize(zmlab2.language["MissingCrate"], zclib.GetFont("zmlab2_font02"))
                local barSize = math.Clamp(txtSize * 1.1, 400, 700)
                zclib.util.DrawOutlinedBox((-barSize / 2) - 260, -140, barSize, 280, 8, zmlab2.colors["white02"])
                draw.SimpleText(zmlab2.language["MissingCrate"], zclib.GetFont("zmlab2_font02"), -260, 0, color_red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            if IsValid(Table:GetTray()) then
                DrawButton(245, 210, 300, 80, zmlab2.language["Drop"], Table:OnDrop_Tray(LocalPlayer()))
            end
        cam.End3D2D()
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

function zmlab2.Table.Think(Table)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

    zclib.util.LoopedSound(Table, "zmlab2_machine_icebreaker_loop", Table.IsAutobreaking == true)

    if zclib.util.InDistance(LocalPlayer():GetPos(),Table:GetPos(), 1000) then
        if Table:GetIsAutobreaking() ~= Table.IsAutobreaking then
            Table.IsAutobreaking = Table:GetIsAutobreaking()

            if Table.IsAutobreaking then
                zclib.Animation.Play(Table,"run", 1)
            else
                zclib.Animation.Play(Table,"idle", 1)
            end
        end
    else
        Table.IsAutobreaking = nil
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

function zmlab2.Table.OnRemove(Table)
    Table:StopSound("zmlab2_machine_icebreaker_loop")
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/palette/cl_palette.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if not CLIENT then return end
zmlab2 = zmlab2 or {}
zmlab2.Palette = zmlab2.Palette or {}

net.Receive("zmlab2_Palette_Update", function(len)
    zclib.Debug_Net("zmlab2_Palette_Update", len)
    local Palette = net.ReadEntity()

    local dataLength = net.ReadUInt(16)
    local dataDecompressed = util.Decompress(net.ReadData(dataLength))
    local MethList = util.JSONToTable(dataDecompressed)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262


    if MethList and istable(MethList) and IsValid(Palette) then
        if Palette.MethList == nil then
            Palette.MethList = {}
        end

        Palette.MethList = table.Copy(MethList)

        Palette.UpdateClientProps = true
    end
end)

function zmlab2.Palette.Initialize(Palette)
    Palette.MethList = {}

    Palette.Count_Y = 0
    Palette.Count_X = 0
    Palette.Count_Z = 0

    Palette.UpdateClientProps = false

    Palette.Money = zclib.Money.Display(0)
end

function zmlab2.Palette.Draw(Palette)
    if zclib.util.InDistance(Palette:GetPos(), LocalPlayer():GetPos(), 500) and zclib.Convar.Get("zmlab2_cl_drawui") == 1  then
        cam.Start3D2D(Palette:LocalToWorld(Vector(0, 0, 50 + 5 * Palette.Count_Z)), Angle(0, LocalPlayer():EyeAngles().y - 90, 90), 0.1)
            local boxSize = zclib.util.GetTextSize(Palette.Money, zclib.GetFont("zmlab2_font02")) * 1.5
            draw.RoundedBox(0, -boxSize / 2, -30, boxSize, 60, zclib.colors["black_a100"])
            draw.SimpleText(Palette.Money, zclib.GetFont("zmlab2_font02"), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            zclib.util.DrawOutlinedBox(-boxSize / 2, -30, boxSize, 60, 4, color_white)
        cam.End3D2D()
    end
end

function zmlab2.Palette.OnRemove(Palette)
    zmlab2.Palette.RemoveClientModels(Palette)
end

function zmlab2.Palette.Think(Palette)
    if zclib.util.InDistance(LocalPlayer():GetPos(), Palette:GetPos(), 1500) then
        if Palette.UpdateClientProps == true then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

            // Calculates new money value
            local money = 0
            for k,v in pairs(Palette.MethList) do
                if v == nil then continue end
                money = money + zmlab2.Meth.GetValue(v.t,v.a,v.q)
            end

            // Multiply by rank
            Palette.Money = money * (zmlab2.config.NPC.SellRanks[zclib.Player.GetRank(LocalPlayer())] or zmlab2.config.NPC.SellRanks["default"])

            Palette.Money = zclib.Money.Display(Palette.Money)

            zmlab2.Palette.UpdateClientProps(Palette)
            Palette.UpdateClientProps = false
        end
    else
        -- SUNSET PERF 22/12/2026 : seulement s'il reste des caisses a retirer (une table neuve par image avant)
        if Palette.ClientProps == nil or next(Palette.ClientProps) ~= nil then
            zmlab2.Palette.RemoveClientModels(Palette)
        end
        Palette.UpdateClientProps = true
    end
end

function zmlab2.Palette.UpdateClientProps(Palette)
    zmlab2.Palette.RemoveClientModels(Palette)
    Palette.ClientProps = {}

    for k, v in pairs(Palette.MethList) do
        if not IsValid(Palette) then continue end
        if k == nil then continue end
        if v == nil then continue end
        if v.t == nil then continue end
        if v.a == nil then continue end
        if v.q == nil then continue end
        zmlab2.Palette.CreateClientProp(Palette, k, v.t,v.a, v.q)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5c1a4e90560494c2e7e9ea9095d3036db8dbcfd6114ec69a571f05ad2b0d4176

function zmlab2.Palette.CreateClientProp(Palette, id, meth_type, meth_amount,meth_quality)

	if zmlab2.Meth.GetData(meth_type) == nil then return end

    local pos = Palette:GetPos() - Palette:GetRight() * 25 - Palette:GetForward() * 36 + Palette:GetUp() * 8
    local ang = Palette:GetAngles()

    if Palette.Count_X >= 2 then
        Palette.Count_X = 1
        Palette.Count_Y = Palette.Count_Y + 1
    else
        Palette.Count_X = Palette.Count_X + 1
    end

    if Palette.Count_Y >= 4 then
        Palette.Count_Y = 0
        Palette.Count_Z = Palette.Count_Z + 1
    end

    pos = pos + Palette:GetForward() * 24 * Palette.Count_X
    pos = pos + Palette:GetRight() * 17 * Palette.Count_Y
    pos = pos + Palette:GetUp() * 12 * Palette.Count_Z

    local crate = zclib.ClientModel.AddProp()
    if not IsValid(crate) then return end
    crate:SetAngles(ang)
    crate:SetModel("models/zerochain/props_methlab/zmlab2_crate.mdl")
    crate:SetPos(pos)

    crate:Spawn()
    crate:Activate()

    crate:SetRenderMode(RENDERMODE_NORMAL)
    crate:SetParent(Palette)

    local MethMat = zmlab2.Meth.GetMaterial(meth_type, meth_quality)
	if MethMat then
    	crate:SetSubMaterial(0, "!" .. MethMat)
	end

    local cur_amount = meth_amount
    if cur_amount <= 0 then
        crate:SetBodygroup(0,5)
    else
        local bg = math.Clamp(5 - math.Round((5 / zmlab2.config.Crate.Capacity) * cur_amount),1,5)
        crate:SetBodygroup(0,bg)
    end

    Palette.ClientProps[id] = crate
end

function zmlab2.Palette.RemoveClientModels(Palette)
    Palette.Count_Y = 0
    Palette.Count_X = 0
    Palette.Count_Z = 0
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    if (Palette.ClientProps and table.Count(Palette.ClientProps) > 0) then
        for k, v in pairs(Palette.ClientProps) do
            if IsValid(v) then
                -- SUNSET PERF 22/12/2026 : passe par zclib, sinon les caisses restaient dans sa liste
                zclib.ClientModel.Remove(v)
            end
        end
    end

    Palette.ClientProps = {}
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/pollutionsystem/cl_pollutionsystem.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if SERVER then return end
zmlab2 = zmlab2 or {}
zmlab2.PollutionSystem = zmlab2.PollutionSystem or {}
zmlab2.PollutionSystem.PolutedAreas = zmlab2.PollutionSystem.PolutedAreas or {}

net.Receive("zmlab2_PollutionSystem_Update", function(len, ply)
    //zclib.Debug_Net("zmlab2_PollutionSystem_AddPollution", len)
	local id = net.ReadUInt(32)
    local pos = net.ReadVector()
    local amount = net.ReadUInt(16)
    if pos == nil then return end
    if amount == nil then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

	zmlab2.PollutionSystem.Update(id,pos,amount)
end)
function zmlab2.PollutionSystem.Update(id,pos,amount)

	if amount > 0 then
		zmlab2.PollutionSystem.PolutedAreas[id] = {
			pos = pos,
            amount = amount
		}
	else
		zmlab2.PollutionSystem.PolutedAreas[id] = nil
	end

    zmlab2.PollutionSystem.TimeCheck()
end

function zmlab2.PollutionSystem.TimeCheck()
    local timerid = "zmlab2_PollutionSystem_timer"
    if timer.Exists(timerid) == true then return end
    zclib.Timer.Remove(timerid)

    zclib.Timer.Create(timerid,1,0,function()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

        if zmlab2.PollutionSystem.PolutedAreas == nil or table.Count(zmlab2.PollutionSystem.PolutedAreas) <= 0 then
            zclib.Debug("Pollution Timer Removed")
            zclib.Timer.Remove(timerid)
        else
            for area_id,pollution_amount in pairs(zmlab2.PollutionSystem.PolutedAreas) do

                local area_data = zmlab2.PollutionSystem.PolutedAreas[area_id]

                area_data.amount = math.Clamp(area_data.amount - zmlab2.config.PollutionSystem.EvaporationAmount,0,9999999)

                if area_data.amount <= 0 then
                    zmlab2.PollutionSystem.PolutedAreas[area_id] = nil
                else
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

                    if zclib.util.InDistance(LocalPlayer():GetPos(), area_data.pos, 2000) then
                        zmlab2.PollutionSystem.Visualize(area_data)
                    end
                end
            end
        end
    end)
    zclib.Debug("Pollution Timer Created")
end

// Keeps track on when the player last was inside a pollution area
function zmlab2.PollutionSystem.Visualize(polution_data)
    local count = math.Clamp(math.Round(polution_data.amount / 10),1,10)
    local rad = 30 * count
    local impact_dist = zmlab2.PollutionSystem.GetSize() + rad

    for i = 0, count-1 do
        local ang = (360 / count) * i
        local circlePos = Vector(math.cos(ang) * rad, math.sin(ang) * rad, 1)

        if zmlab2.config.PollutionSystem.UseTraces == true then
            local c_trace = zclib.util.TraceLine({
                start = polution_data.pos + circlePos + Vector(0,0,50),
                endpos = polution_data.pos + circlePos - Vector(0,0,5000),
                mask = MASK_SOLID_BRUSHONLY,
            }, "PollutionSystem")

            if c_trace and c_trace.Hit and c_trace.HitPos then
                zclib.Effect.ParticleEffect("zmlab2_poison_gas", c_trace.HitPos, angle_zero)
            end
        else
            zclib.Effect.ParticleEffect("zmlab2_poison_gas", polution_data.pos + circlePos, angle_zero)
        end
    end

    zclib.Effect.ParticleEffect("zmlab2_poison_gas", polution_data.pos, angle_zero)

    if zclib.util.InDistance(LocalPlayer():GetPos(), polution_data.pos, impact_dist) and zmlab2.config.PollutionSystem.ImmunityCheck(LocalPlayer()) ~= true then

        if zmlab2.config.PollutionSystem.UseTraces == true then
            local c_trace = zclib.util.TraceLine({
                start = polution_data.pos + Vector(0,0,50),
                endpos = LocalPlayer():GetPos() + Vector(0,0,10),
                mask = MASK_SOLID_BRUSHONLY,
            }, "PollutionSystem")

            if c_trace and c_trace.Fraction >= 0.9 then
                zmlab2.PollutionSystem.ScreenEffect_Add()
            end
        else
            zmlab2.PollutionSystem.ScreenEffect_Add()
        end
    end
end

local LastImpact = 0
local ScreenEffectAmount = 0
function zmlab2.PollutionSystem.ScreenEffect()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

    if not IsValid(LocalPlayer()) or LocalPlayer():Alive() == false then
        zmlab2.PollutionSystem.ScreenEffect_Remove()
        return
    end

    if CurTime() <= (LastImpact + 1.1) then
        ScreenEffectAmount = math.Clamp(ScreenEffectAmount + (100 * FrameTime()),0,100)
    else
        ScreenEffectAmount = math.Clamp(ScreenEffectAmount - (100 * FrameTime()),0,100)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

    if ScreenEffectAmount > 0 then

        local alpha = (1 / 100) * ScreenEffectAmount

        DrawBloom(0.2, 2 * alpha, alpha * 8, alpha * 8, 15, 1, 0, 0.5, 0.3)

        DrawMotionBlur(0.05, alpha, 0)

        DrawMaterialOverlay("effects/tp_eyefx/tpeye3", 1 * alpha)
        DrawMaterialOverlay("effects/water_warp01", 0.01 * alpha)

        local tab = {}
        tab["$pp_colour_colour"] = 1
        tab["$pp_colour_contrast"] = 0.5
        tab["$pp_colour_brightness"] = 0.1

        tab["$pp_colour_addg"] = 0.1 * alpha
        tab["$pp_colour_addr"] = 0
        tab["$pp_colour_addb"] = 0

        tab["$pp_colour_mulg"] = 1 * alpha
        tab["$pp_colour_mulr"] = 0
        tab["$pp_colour_mulb"] = 0
        DrawColorModify(tab)
    else
        zmlab2.PollutionSystem.ScreenEffect_Remove()
    end
end
function zmlab2.PollutionSystem.ScreenEffect_Add()
    LocalPlayer():SetDSP(3)
    LastImpact = CurTime()
    LocalPlayer():EmitSound("zmlab2_gas_indicator")
    // Creates the hook if it doesent exists yet
    zclib.Hook.Add("RenderScreenspaceEffects", "zmlab2_PollutionSystem", zmlab2.PollutionSystem.ScreenEffect)
end
function zmlab2.PollutionSystem.ScreenEffect_Remove()
    ScreenEffectAmount = 0
    LastImpact = 0
    LocalPlayer():SetDSP(0)
    zclib.Hook.Remove("RenderScreenspaceEffects", "zmlab2_PollutionSystem")
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/pollutionsystem/sh_pollutionsystem.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.PollutionSystem = zmlab2.PollutionSystem or {}

zmlab2.PollutionSystem.PolutedAreas = zmlab2.PollutionSystem.PolutedAreas or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

function zmlab2.PollutionSystem.GetSize()
    return 100
end

// Returns the Pump Duration
function zmlab2.PollutionSystem.GetPosition(raw_pos)
    local size = zmlab2.PollutionSystem.GetSize()
    return Vector(math.Round(zclib.util.SnapValue(size,raw_pos.x)),math.Round(zclib.util.SnapValue(size,raw_pos.y)),math.Round(zclib.util.SnapValue(size,raw_pos.z)))
end

function zmlab2.PollutionSystem.FindNearest(pos,dist)
    local id
    if zmlab2.PollutionSystem.PolutedAreas and #zmlab2.PollutionSystem.PolutedAreas > 0 then
        for k,v in pairs(zmlab2.PollutionSystem.PolutedAreas) do
            if v == nil then continue end
            if v.pos == nil then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

            //debugoverlay.Sphere(v.pos,10,1,Color( 255, 255, 255 ,50),true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

            if zclib.util.InDistance(v.pos, pos, dist) then
                //debugoverlay.Sphere(v.pos,25,1,Color( 0, 255, 0 ,50),true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058

                id = k
                break
            end
        end
    end
    return id
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/pumpsystem/cl_pumpsystem.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

if SERVER then return end
zmlab2 = zmlab2 or {}
zmlab2.PumpSystem = zmlab2.PumpSystem or {}

net.Receive("zmlab2_PumpSystem_EnablePointer", function(len, ply)
    zclib.Debug_Net("zmlab2_PumpSystem_EnablePointer", len)
    local Machine = net.ReadEntity()
    if not IsValid(Machine) then return end

    zclib.PointerSystem.Start(Machine,function()

        // OnInit
        zclib.PointerSystem.Data.MainColor = zmlab2.colors["blue01"]

        zclib.PointerSystem.Data.ActionName = zmlab2.language["PumpTo"]
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    end,function()

        // OnLeftClick

        if not IsValid(zclib.PointerSystem.Data.Target) then return end

        net.Start("zmlab2_PumpSystem_Start")
        net.WriteEntity(zclib.PointerSystem.Data.From)
        net.WriteEntity(zclib.PointerSystem.Data.Target)
        net.SendToServer()

        zclib.PointerSystem.Stop()
    end,function()

        // MainLogic

        // Catch the Target
        if IsValid(zclib.PointerSystem.Data.HitEntity) and zmlab2.PumpSystem.AllowConnection(zclib.PointerSystem.Data.From,zclib.PointerSystem.Data.HitEntity) then
            zclib.PointerSystem.Data.Target = zclib.PointerSystem.Data.HitEntity
        else
            zclib.PointerSystem.Data.Target = nil
        end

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

zmlab2.PumpSystem.Hoses = zmlab2.PumpSystem.Hoses or {}

// Creates a new entry for a hose
net.Receive("zmlab2_PumpSystem_AddHose", function(len, ply)
    zclib.Debug_Net("zmlab2_PumpSystem_AddHose", len)
    local Machine_From = net.ReadEntity()
    local Machine_To = net.ReadEntity()
    if not IsValid(Machine_From) then return end
    if not IsValid(Machine_To) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

    if zclib.util.InDistance(LocalPlayer():GetPos(),Machine_From:GetPos(), 1000) == false then return end
    if zclib.util.InDistance(LocalPlayer():GetPos(),Machine_To:GetPos(), 1000) == false then return end

    zmlab2.PumpSystem.AddHose(Machine_From,Machine_To)
end)
function zmlab2.PumpSystem.AddHose(Machine_From,Machine_To)

    if Machine_From.GetHose_Out == nil then return end
    if Machine_To.GetHose_In == nil then return end

    local pos_start,dir_start = Machine_From:GetHose_Out()
    local pos_end,dir_end = Machine_To:GetHose_In()
    local time = zmlab2.PumpSystem.GetTime(Machine_From:GetPos(),Machine_To:GetPos())

    zclib.Debug("zmlab2.PumpSystem.AddHose[" .. tostring(Machine_From) .. "][" .. tostring(Machine_To) .. "][" .. time .. "]")

    //debugoverlay.Sphere(pos_start,2,3,Color( 255, 255, 255 ),true)
    //debugoverlay.Sphere(pos_end,2,3,Color( 255, 255, 255 ),true)

    table.insert(zmlab2.PumpSystem.Hoses,{
        time = CurTime() + time,
        pos_start = pos_start,
        pos_end = pos_end,
        dir_start = dir_start,
        dir_end = dir_end,
    })

    zclib.Hook.Remove("Think", "zmlab2_PumpSystem_Render")
    zclib.Hook.Add("Think", "zmlab2_PumpSystem_Render", function() zmlab2.PumpSystem.RenderHose() end)
end

local hose_gravity = Vector(0, 0, -3)
local hose_damping = 0.5
local hose_Length = 14
local hose_scale = Vector(0.3,0.3,0.3)
function zmlab2.PumpSystem.RenderHose()
    // If we dont have any hoses to calc anymore then lets remove the hook
    if table.Count(zmlab2.PumpSystem.Hoses) <= 0 then
        zclib.Hook.Remove("Think", "zmlab2_PumpSystem_Render")
        return
    end

    for k,v in pairs(zmlab2.PumpSystem.Hoses) do
        if v == nil then
            zmlab2.PumpSystem.Hoses[k] = nil
            continue
        end

        if CurTime() > v.time then
            zclib.Debug("zmlab2.PumpSystem.Hose Removed!")

            zmlab2.PumpSystem.Hoses[k] = nil

            if v.pipe then

                // Remove BuildBonePositions callback if existed
                if v.CallBackID then v.pipe:RemoveCallback( "BuildBonePositions", v.CallBackID ) end

                zclib.ClientModel.Remove(v.pipe)
                v.pipe = nil
            end

            continue
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fa9d9bdbac8546acd88620a5e598703ac30ae3905be6ed1f34aa01a664a5d262

        if zclib.util.InDistance(LocalPlayer():GetPos(), v.pos_start, 1000) == false then
            if v.pipe then

                // Remove BuildBonePositions callback if existed
                if v.CallBackID then v.pipe:RemoveCallback( "BuildBonePositions", v.CallBackID ) end

                zclib.ClientModel.Remove(v.pipe)
                v.pipe = nil
            end
            continue
        end

        if v.pipe == nil then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f

            // Create the client model pipe
            v.pipe = zclib.ClientModel.Add("models/zerochain/props_methlab/zmlab2_pipe.mdl", RENDERGROUP_OPAQUE)

            if IsValid(v.pipe) then
                // Hose skin
                v.pipe:SetSkin(1)

                // Remove BuildBonePositions callback if existed
                if v.CallBackID then v.pipe:RemoveCallback( "BuildBonePositions", v.CallBackID ) end

                // Add callback to adjust bones
                local CallBackID = v.pipe:AddCallback( "BuildBonePositions", function( pipe, numbones )
                    for i = 0, numbones - 1 do
                        local mat = pipe:GetBoneMatrix( i )
                        if not mat then continue end

                        if v.LineAngles and v.LineAngles[i + 1] and v.LinePoints and v.LinePoints[i + 1] then
                            mat:SetAngles(v.LineAngles[i + 1])
                            mat:SetTranslation(v.LinePoints[i + 1].position)
                            mat:SetScale(hose_scale)

                            pipe:SetBoneMatrix( i, mat )
                            //debugoverlay.Sphere(mat:GetTranslation(),5,0.1,Color( 255, 255, 255 ),true)
                        end

                    end
                end )

                v.CallBackID = CallBackID

                zclib.Debug("zmlab2.PumpSystem.Hose Created!")
            end
        else

            // Create rope points
            if v.LinePoints == nil then
                v.LinePoints = zclib.Rope.Setup(hose_Length, v.pos_start,v.pos_end)
            end

            // Updates the Rope points to move physicly
            if v.LinePoints and table.Count(v.LinePoints) > 0 then

                zclib.Rope.Update(v.LinePoints, v.pos_start, v.pos_end, hose_Length, hose_gravity, hose_damping)

                v.LinePoints[1].position = v.pos_start
                v.LinePoints[2].position = v.pos_start + v.dir_start:Up() * 1

                v.LinePoints[hose_Length - 1].position = v.pos_end - v.dir_end:Up() * 5
                v.LinePoints[hose_Length].position = v.pos_end
            end

            // Generates the Angles for the Pipe Bones
            for point = 0, hose_Length do

                if v.LineAngles == nil then
                    v.LineAngles = {}
                end

                if v.LinePoints[point] then
                    local pos = v.LinePoints[point].position
                    -- SUNSET PERF 22/12/2026 : debugoverlay retire (invisible, mais ses arguments etaient calcules a chaque image)
                    local ang


                    if v.LinePoints[point - 1] then
                        ang = (pos - v.LinePoints[point-1].position):Angle()
                        ang:RotateAroundAxis(ang:Right(),-90)
                    else
                        ang = (v.pos_start - v.pos_end):Angle()
                    end

                    v.LineAngles[point] = ang
                end
            end

            // Fixes the pipe rotation for the last 2 bones
            v.LineAngles[hose_Length - 1] = v.dir_end
            v.LineAngles[hose_Length] = v.dir_end

            v.pipe:SetPos(LocalPlayer():EyePos())
        end
    end
end
]=])
A("addons/gms_zero_meth/lua/","zmlab2/pumpsystem/sh_pumpsystem.lua",[=[
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.7 (stable)
*/

zmlab2 = zmlab2 or {}
zmlab2.PumpSystem = zmlab2.PumpSystem or {}

// Returns the Pump Duration
function zmlab2.PumpSystem.GetTime(From,To)
    return 4
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

// Returns if the From entity can give its liquid to the To Entity
function zmlab2.PumpSystem.AllowConnection(From_ent,To_ent)
    //zclib.Debug("zmlab2.PumpSystem.AllowConnection")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 61ba6118a1531dde94fe006e997c800e3bbb3cb30443a443ff0becdc020b875f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d9b0fef5ebaa6ce05d47110919f5046d6f42e644304effe0be9b31b2db68ed91

    if To_ent.AllowConnection then
        return To_ent:AllowConnection(From_ent)
    else
        return false
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9f4fcbf5ac1121836f0c1b8cdae3450d5178089e2bffcc83f3ee16e562e6d058
]=])

