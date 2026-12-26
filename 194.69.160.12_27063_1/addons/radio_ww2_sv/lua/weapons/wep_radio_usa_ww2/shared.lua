-- oink.industries
-- lua source: addons/radio_ww2_sv/lua/weapons/wep_radio_usa_ww2/shared.lua
if(SERVER)then
	AddCSLuaFile()
	
	resource.AddFile("materials/panel/telephone.png")
	
	resource.AddFile( "materials/models/ww2radio/ger_fieldphone_a.vtf" )
	resource.AddFile( "materials/models/ww2radio/ger_fieldphone_d.vtf" )
	resource.AddFile( "materials/models/ww2radio/ger_fieldphone_n.vtf" )
	resource.AddFile( "materials/models/ww2radio/codww2_ger_fieldphone_spec.vtf" )
	resource.AddFile( "materials/models/ww2radio/codww2_ger_fieldphone.vmt" )
	
	resource.AddFile( "models/radio/c_radio_ww2.mdl" )
	resource.AddFile( "models/radio/w_radio_ww2.mdl" )
	
	resource.AddFile( "sound/snd_jack_job_radioswitch.wav" )
	resource.AddFile( "sound/snd_jack_job_radiotone.wav" )
end

SWEP.Base = "weapon_base"
SWEP.ViewModel = "models/radio/c_radio_ww2.mdl"
-- 05/11 : w_radio_ww2_us.mdl n'existe dans aucun pack (ERROR au sol et rangee sur le dos) -> modele de Military Stuff 1
SWEP.WorldModel = "models/radio/w_radio_ww2.mdl"
SWEP.PrintName = "Radio WW2"
SWEP.Instructions = "Clique gauche pour voir le channel"
SWEP.Author = "Neiremberg (UI PAR LIMULE)"
SWEP.Category = "Radio WW2"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.BobScale = 3
SWEP.SwayScale = 3
SWEP.Weight = 3
SWEP.AutoSwitchTo = true
SWEP.AutoSwitchFrom = false
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Primary.Delay = 0.5
SWEP.Primary.Recoil = 3
SWEP.Primary.Damage = 120
SWEP.Primary.NumShots = 1 
SWEP.Primary.Cone = 0.04
SWEP.Primary.ClipSize = -1
SWEP.Primary.Force = 900
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.Delay = 0.9
SWEP.Secondary.Recoil = 0
SWEP.Secondary.Damage = 0
SWEP.Secondary.NumShots = 1
SWEP.Secondary.Cone = 0
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DownAmt = 0
SWEP.VPos = Vector(15, -10, 0)
SWEP.VAng = Angle(0, -50, 0)
SWEP.ShowViewModel = true

SWEP.ViewModelBoneMods = {
    ["v_weapon.Flashbang_Parent"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}

SWEP.VElements = {
    ["radio"] = { 
        type = "Model", 
        model = "models/radio/c_radio_ww2.mdl", 
        bone = "v_weapon.Flashbang_Parent", 
        rel = "",
        pos = Vector(0, 0, 0), 
        angle = Angle(0, 0, 0), 
        size = Vector(0.5, 0.5, 0.5), 
        color = Color(255, 255, 255, 255), 
        surpresslightning = false, 
        material = "", 
        skin = 0, 
        bodygroup = {} 
    },
    ["light"] = { 
        type = "Sprite", 
        sprite = "sprites/blueflare1", 
        bone = "v_weapon.Flashbang_Parent", 
        rel = "", 
        pos = Vector(0, -0.3, 0.10), 
        size = { x = 2, y = 2 }, 
        color = Color(0, 0, 0, 0), 
        nocull = true, 
        additive = true, 
        vertexalpha = true, 
        vertexcolor = true, 
        ignorez = false
    }
}

function SWEP:Initialize()
    self:SetHoldType("melee2")
    self.DownAmt = 20
    self:SetActive(false)
    self:SetEarpiece(self.HasEarpiece or false)

    self:SCKInitialize()
    if(SERVER)then
        self:PhysicsInitBox(Vector(-5,-5,-5),Vector(5,5,5))
        self:SetCollisionBounds(Vector(-5,-5,-5),Vector(5,5,5))
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        local Phys = self:GetPhysicsObject()
        Phys:Wake()
        Phys:SetMass(10)
    end
end

function SWEP:SetupDataTables()
    self:NetworkVar("Bool",0,"Active")
    self:NetworkVar("Bool",1,"Earpiece")
    self:NetworkVar("Int",0,"Channel")
end

function SWEP:PrimaryAttack()
    self:SetActive(!self:GetActive())
    self:EmitSound("snd_jack_job_radioswitch.wav",60,110)
    if(self:GetActive())then
        self.VElements.light.color.a = 255
    else
        self.VElements.light.color.a = 0
    end
    self:SetNextPrimaryFire(CurTime()+.5)
end

function SWEP:Deploy()
    self:SetNextPrimaryFire(CurTime()+1)
    self.DownAmt = 20

	-- Récupérer la dernière fréquence utilisée ou utiliser la fréquence par défaut
    if SERVER then
        if IsValid(self.Owner) and self.Owner:GetPData("LastRadioChannel") then
            self:SetChannel(tonumber(self.Owner:GetPData("LastRadioChannel")))
        else
            self:SetChannel(1)
        end
    end

    return true
end

function SWEP:Holster()
    self:SCKHolster()
    return true
end

if(SERVER)then 
    util.AddNetworkString("jackjob_drp_radiochannelmenu") 
end

function SWEP:SecondaryAttack()
    if not(self:GetActive())then return end
    if(SERVER)then
        net.Start("jackjob_drp_radiochannelmenu")
        net.WriteEntity(self)
        net.Send(self.Owner)
    end
    self:SetNextSecondaryFire(CurTime()+.1)
end

if(CLIENT)then
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false
	SWEP.ViewModelFOV = 65
	SWEP.ViewModelFlip = true
	SWEP.Slot = 5
	SWEP.SlotPos = 3
	
	-- Police utilisée par le HUD et les menus radio
	surface.CreateFont("DegMenuText", {
		font = "Arial",
		size = math.max(16, math.floor(ScrH() * 0.018)),
		weight = 600,
	antialias = true
	})

	local RADIO_ICON = Material("panel/telephone.png", "smooth")
	
	killicon.AddFont("wep_radio_usa_ww2", "HL2MPTypeDeath", "5", Color(0, 0, 255, 255))
	
	function SWEP:Initialize()
	end
	
	function SWEP:DrawViewModel()
		return false
	end
	
	function SWEP:DrawHUD()
		local W, H = ScrW(), ScrH()
		if not(self:GetActive()) then return end
		
		local boxWidth = math.min(W * 0.15, 250)
		local boxHeight = math.min(H * 0.06, 60)
		local boxX = W - 10 - boxWidth
		local boxY = H - 10 - boxHeight
		
		self.pulseLerp = self.pulseLerp or 0
		self.pulseLerp = self.pulseLerp + FrameTime() * 2
		if self.pulseLerp > math.pi * 2 then
			self.pulseLerp = 0
		end
		
		local isTalking = self.Owner:IsSpeaking()
		
		self.currentColor = self.currentColor or {r = 91, g = 177, b = 89, a = 255}
		self.targetColor = isTalking and {r = 255, g = 50, b = 0, a = 255} or {r = 91, g = 177, b = 89, a = 255}
		
		self.currentColor.r = Lerp(FrameTime() * 8, self.currentColor.r, self.targetColor.r)
		self.currentColor.g = Lerp(FrameTime() * 8, self.currentColor.g, self.targetColor.g)
		self.currentColor.b = Lerp(FrameTime() * 8, self.currentColor.b, self.targetColor.b)
		self.currentColor.a = Lerp(FrameTime() * 8, self.currentColor.a, self.targetColor.a)
		
		local pulseAlpha = math.abs(math.sin(self.pulseLerp)) * (isTalking and 150 or 50)
		local borderColor = Color(
			self.currentColor.r,
			self.currentColor.g,
			self.currentColor.b,
			100 + pulseAlpha
		)

		draw.RoundedBox(0, boxX, boxY, boxWidth, boxHeight, Color(16, 16, 16, 225))
		
		
		local function drawRoundedCorner(x, y, startAngle, endAngle, segments)
			for i = 0, segments do
				local angle1 = math.rad(math.Remap(i, 0, segments, startAngle, endAngle))
				local angle2 = math.rad(math.Remap(i + 1, 0, segments, startAngle, endAngle))
				
				local x1 = x + math.cos(angle1)
				local y1 = y + math.sin(angle1)
				local x2 = x + math.cos(angle2)
				local y2 = y + math.sin(angle2)
				
				surface.DrawLine(x1, y1, x2, y2)
			end
		end
		
		surface.SetDrawColor(borderColor)
		
		drawRoundedCorner(boxX, boxY, 180, 270, 10)
		drawRoundedCorner(boxX + boxWidth, boxY, 270, 360, 10)
		drawRoundedCorner(boxX, boxY + boxHeight , 90, 180, 10)
		drawRoundedCorner(boxX + boxWidth, boxY + boxHeight , 0, 90, 10)
		
		surface.DrawLine(boxX, boxY, boxX + boxWidth, boxY)
		surface.DrawLine(boxX, boxY + boxHeight, boxX + boxWidth, boxY + boxHeight)
		surface.DrawLine(boxX, boxY, boxX, boxY + boxHeight)
		surface.DrawLine(boxX + boxWidth, boxY, boxX + boxWidth, boxY + boxHeight)
		
		local iconSize = math.min(boxHeight * 0.6, 30)
		local iconX = boxX + 15
		local iconY = boxY + boxHeight/2 - iconSize/2
		
		self.iconAlpha = self.iconAlpha or 0
		self.iconScale = self.iconScale or 1
		
		if isTalking then
			self.iconAlpha = Lerp(FrameTime() * 8, self.iconAlpha, 1)
			self.iconScale = Lerp(FrameTime() * 8, self.iconScale, 1.1)
		else
			self.iconAlpha = Lerp(FrameTime() * 8, self.iconAlpha, 0)
			self.iconScale = Lerp(FrameTime() * 8, self.iconScale, 1)
		end
		
		if self.iconAlpha > 0 then
			local scaledSize = iconSize * self.iconScale
			local offsetX = (scaledSize - iconSize) / 2
			local offsetY = (scaledSize - iconSize) / 2
			
			surface.SetMaterial(RADIO_ICON)
			surface.SetDrawColor(255, 50, 0, 150 * self.iconAlpha)
			surface.DrawTexturedRect(
				iconX - offsetX, 
				iconY - offsetY, 
				scaledSize, 
				scaledSize
			)
		end
		
		local waveStartX = iconX + iconSize + 10
		local waveWidth = 60
		local waveY = boxY + boxHeight/2
		
		local numWaves = 3
		local waveSpacing = 20
		local baseAmplitude = isTalking and 12 or 4
		local baseFrequency = isTalking and 4 or 2
		
		for i = 1, numWaves do
			local time = CurTime() * baseFrequency
			local opacity = 255 - (i-1) * 70
			local waveColor = Color(
				self.currentColor.r,
				self.currentColor.g,
				self.currentColor.b,
				opacity
			)
			
			local lastX, lastY = waveStartX + (i-1) * waveSpacing, waveY
			local points = {}
			
			for j = 0, waveWidth, 2 do
				local progress = j / waveWidth
				local x = waveStartX + (i-1) * waveSpacing + j
				
				local fadeMultiplier = math.sin(progress * math.pi)
				local talkingVariation = isTalking and (1 + math.sin(time * 3 + i) * 0.5) or 1
				local amplitude = baseAmplitude * fadeMultiplier * (1 + math.sin(time + i * 0.5) * 0.3) * talkingVariation
				
				local y = waveY + math.sin(time * 2 + progress * math.pi * 2 + i) * amplitude
				
				table.insert(points, {x = x, y = y})
			end
			
			surface.SetDrawColor(waveColor)
			for j = 1, #points - 1 do
				surface.DrawLine(points[j].x, points[j].y, points[j+1].x, points[j+1].y)
			end
		end
		
		local chanTxt = string.format("%.2f", 90 + self:GetChannel()/100)
		local textX = waveStartX + numWaves * waveSpacing + waveWidth + 10
		local textColor = Color(
			self.currentColor.r,
			self.currentColor.g,
			self.currentColor.b,
			255
		)
		draw.SimpleText("CANAL", "DegMenuText", textX, boxY + boxHeight/2 - 12, Color(255, 255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(chanTxt, "DegMenuText", textX, boxY + boxHeight/2 + 8, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	-- Fréquence tapée -> nombre (la virgule vaut un point), ou nil hors de 90.01 - 99.99.
	local function LireFrequence(text)
		local val = tonumber((string.gsub(string.Trim(tostring(text or "")), ",", ".")))
		if val and val >= 90.01 and val <= 99.99 then return val end
	end

	-- Menu de fréquence réutilisable utilisant l'interface LimuleLib.
	-- texte (facultatif) : la phrase sous le titre (la radio des véhicules Gredwitch passe la sienne).
	-- Avec LimuleLib v3 (pont lbdh_limule3) : champ à chasse fixe avec « MHz », une fréquence hors bornes laisse
	-- la fenêtre ouverte (bord rouge) ; les opts sont ignorées par la v2, qui garde sa fenêtre et sa notification.
	function OpenWW2RadioMenu(currentFreq, onConfirm, texte)
		currentFreq = tonumber(currentFreq) or 90.01

		-- Utilisation de la bibliothèque LimuleLib pour une interface responsive et premium
		if LimuleLib and LimuleLib.UI and LimuleLib.UI.CreateStringRequest then
			LimuleLib.UI.CreateStringRequest(
				"Fréquence radio",
				texte or "Règle la fréquence, de 90.01 à 99.99 MHz. Prends la même que les véhicules pour communiquer.",
				string.format("%.2f", currentFreq),
				function(text)
					local val = LireFrequence(text)
					if val then
						if onConfirm then onConfirm(val) end
					else
						LimuleLib.Notify(LocalPlayer(), "Fréquence invalide (90.01 - 99.99 MHz).", LIMULE_NOTIFY_ERROR, 3)
					end
				end,
				nil,
				{
					icone = "radio", mono = true, numerique = true, unite = "MHz", largeur = 400,
					aide = "Entrée pour valider",
					verifier = function(text)
						return LireFrequence(text) ~= nil or "Fréquence invalide : de 90.01 à 99.99 MHz."
					end,
				}
			)
			return
		end

		-- Repli standard Derma si la bibliothèque n'est pas chargée
		Derma_StringRequest(
			"Fréquence Radio",
			"Réglez la fréquence radio (90.01 - 99.99 MHz) :",
			string.format("%.2f", currentFreq),
			function(text)
				local val = tonumber(text)
				if val and val >= 90.01 and val <= 99.99 then
					if onConfirm then onConfirm(val) end
				else
					surface.PlaySound("buttons/button10.wav")
				end
			end
		)
	end

	-- Déclenchement par la SWEP : applique la fréquence choisie sur l'arme du joueur
	net.Receive("jackjob_drp_radiochannelmenu", function()
		local Wep = net.ReadEntity()
		if not IsValid(Wep) or not Wep.GetChannel then return end
		OpenWW2RadioMenu(90 + Wep:GetChannel() / 100, function(freq)
			RunConsoleCommand("jackjob_drpradio_setchannel", tostring(freq))
		end)
	end)
end
if(SERVER)then
    concommand.Add("jackjob_drpradio_setchannel",function(ply,txt,args)
        if not IsValid(ply) then return end
        ply.WW2Radio_NextSetChannel = ply.WW2Radio_NextSetChannel or 0
        if ply.WW2Radio_NextSetChannel > CurTime() then return end
        ply.WW2Radio_NextSetChannel = CurTime() + .1

        if(ply:HasWeapon("wep_radio_usa_ww2"))then
            local Wep=ply:GetWeapon("wep_radio_usa_ww2")

            if(Wep:GetActive())then
                local Chan=tonumber(args[1])

                if(Chan >= 90.01 and Chan <= 99.99) then -- Permet des valeurs comme 96.72
                    Wep:EmitSound("snd_jack_job_radioswitch.wav", 30, 90)

                    -- Enregistre la fréquence sans la modifier
					local Rounded = math.Clamp(math.Round((Chan - 90) * 100), 0, 9999)
                    ply:SetPData("LastRadioChannel", tostring(Rounded))
                    Wep:SetChannel(Rounded)
                end
            end
        end
    end)
end

-- LBDH : l'ancien bip quand on parlait (radiotone coupe a 0,1 s alors qu'il ne
-- commence qu'a 0,28 s) ne s'entendait jamais. Les sons de la radio quand on parle
-- sont maintenant joues par lbdh_radio_bruit, chez ceux qui ecoutent.
function SWEP:Reload()
	if(self:GetEarpiece())then
		self:SetEarpiece(false)
		if(CLIENT)then return end
		local Ea=ents.Create("ent_radio_usa_ww2")
		Ea:SetPos(self.Owner:GetShootPos()+self.Owner:GetAimVector()*20)
		Ea:Spawn()
		Ea:Activate()
	end
end
function SWEP:OnRemove()
	self:SCKOnRemove()
end
function SWEP:OnDrop()
	self.HasEarpiece=self:GetEarpiece()
end
if(CLIENT)then
	function SWEP:ViewModelDrawn()
		self:SCKViewModelDrawn()
	end
	function SWEP:PreDrawViewModel(vm,ply,wep)
		--
	end
	function SWEP:GetViewModelPosition(pos,ang)
		if not(self.DownAmt)then self.DownAmt=0 end
		if(self.Owner:KeyDown(IN_SPEED))then
			self.DownAmt=math.Clamp(self.DownAmt+.2,0,20)
		else
			self.DownAmt=math.Clamp(self.DownAmt-.2,0,20)
		end
		--pos=pos-ang:Up()*(self.DownAmt+47)
		pos=pos+ang:Forward()*self.VPos.x+ang:Right()*self.VPos.y+ang:Up()*self.VPos.z
		ang:RotateAroundAxis(ang:Up(),self.VAng.y)
		ang:RotateAroundAxis(ang:Right(),self.VAng.r)
		ang:RotateAroundAxis(ang:Forward(),self.VAng.p)
		return pos,ang
	end
	function SWEP:DrawWorldModel()
		if not(self.Owner:IsPlayer())then self:DrawModel() return end
		local DatBone=self.Owner:LookupBone("ValveBiped.Bip01_L_Hand")
		if(DatBone)then
			local Pos,Ang=self.Owner:GetBonePosition(DatBone)
			if(self.DatWorldModel)then
				if((Pos)and(Ang))then
					self.DatWorldModel:SetRenderOrigin(Pos-Ang:Up()*-11-Ang:Right()*-13+Ang:Forward()*4)
					Ang:RotateAroundAxis(Ang:Forward(),-19)
					Ang:RotateAroundAxis(Ang:Up(),120)
					Ang:RotateAroundAxis(Ang:Right(),0)
					
					self.DatWorldModel:SetRenderAngles(Ang)
					self.DatWorldModel:DrawModel()
				end
			else
				self.DatWorldModel=ClientsideModel("models/radio/c_radio_ww2.mdl")
				self.DatWorldModel:SetPos(self:GetPos())
				self.DatWorldModel:SetParent(self)
				self.DatWorldModel:SetNoDraw(true)
				self.DatWorldModel:SetModelScale(.9,0)
			end
		end
	end
end
--[[-------------------------------------------------------------------------
--                              Global Stuff                               --
---------------------------------------------------------------------------]]
local function Radioed(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false,false,false,0,false,false end

	-- Gredwitch vehicle radio (simfphys/lfs seats with HasRadio)
	if ply:InVehicle() then
		local seat = ply:GetVehicle()
		if IsValid(seat) and seat:GetNWBool("HasRadio") then
			return true, seat:GetNWBool("RadioActive"), true, seat:GetNWInt("Channel", 10), false, seat:GetNWBool("MicMuted")
		end
	end
	if(ply:Alive() and ply:HasWeapon("wep_radio_usa_ww2")) then
		local Wep=ply:GetWeapon("wep_radio_usa_ww2")
		if IsValid(Wep) then
			return true,Wep:GetActive(),ply:GetActiveWeapon()==Wep,Wep:GetChannel(),Wep:GetEarpiece(),false
		end
	end
	return false,false,false,0,false,false
end
local NextChat,LastPly=0,nil -- there's some double-bullshit that goes on created by the DRP manual hook-calling, what a bunch of assholes
hook.Add("PlayerSay","JackaJobRadioChatSayHook",function(ply,txt)
	local Time=CurTime()
	if not((NextChat>Time)and(LastPly==ply))then
		LastPly=ply
		NextChat=Time+.01
		local SRadio,SActive,SHeld,SChannel,SEarpiece,SMicMuted=Radioed(ply)
		if((SRadio)and(SActive)and((SHeld)or(SEarpiece))and not SMicMuted)then
			local Col,Col2=team.GetColor(ply:Team()),color_white
			ply:EmitSound("snd_jack_job_radiotone.wav",60,110)
			for key,listener in pairs(player.GetAll())do
				if not(listener==ply)then
					local LRadio,LActive,LHeld,LChannel,LEarpiece=Radioed(listener)
					if((LRadio)and(LActive)and(SChannel==LChannel))then
						listener:EmitSound("snd_jack_job_radiotone.wav",60,90)
						DarkRP.talkToPerson(listener,Col,"Radio: "..ply:Name(),Col2,txt,ply)
					else
						for key,playah in pairs(ents.FindInSphere(listener:GetPos(),100))do
							local PRadio,PActive,PHeld,PChannel,PEarpiece,PMicMuted=Radioed(playah)
							if((PRadio)and(PActive)and(PChannel==SChannel)and not(PEarpiece) and not PMicMuted)then
								DarkRP.talkToPerson(listener,Col,"Radio: "..ply:Name(),Col2,txt,ply)
							end
						end
					end
				end
			end
		end
	end
end)
-- LBDH: cache par auditeur du "une radio active proche est-elle sur ce canal ?".
-- Sans ca, ents.FindInSphere tourne pour chaque (auditeur x locuteur) a CHAQUE tick
-- pendant une transmission -> ~O(joueurs^2) traces/tick. Rafraichi toutes les 0.5 s.
local function JackNearbyRadioOnChannel(listener,channel)
	local c=listener.JackNearRadioCache
	local now=CurTime()
	if c and c.ch==channel and c.exp>now then return c.res end
	local res=false
	for _,playah in pairs(ents.FindInSphere(listener:GetPos(),100))do
		local PRadio,PActive,PHeld,PChannel,PEarpiece,PMicMuted=Radioed(playah)
		if((PRadio)and(PActive)and(PChannel==channel)and not(PEarpiece) and not PMicMuted)then
			res=true
			break
		end
	end
	listener.JackNearRadioCache={ch=channel,res=res,exp=now+0.5}
	return res
end
hook.Add("PlayerCanHearPlayersVoice","JackaDRPRadioVoice",function(listener,speaker)
	local Result=nil
	local SRadio,SActive,SHeld,SChannel,SEarpiece,SMicMuted=Radioed(speaker)
	if((SRadio)and(SActive)and((SHeld)or(SEarpiece))and not SMicMuted)then
		local LRadio,LActive,LHeld,LChannel,LEarpiece=Radioed(listener)
		if((LRadio)and(LActive)and(SChannel==LChannel))then
			Result=true
		elseif JackNearbyRadioOnChannel(listener,SChannel) then
			Result=true
		end
	end
	-- Le second retour (false) desactive la voix 3D : une transmission radio doit
	-- s'entendre a volume plein quelle que soit la distance entre les deux joueurs.
	if(Result)then
		-- LBDH : clic et gresillement chez l'auditeur (lbdh_radio_bruit)
		if LBDH_RadioBruit and LBDH_RadioBruit.Marquer then LBDH_RadioBruit.Marquer(listener,speaker) end
		return Result,false
	end
end)
--[[--------------------------------------------------------------------------
--                              SCK Code                                    --
----------------------------------------------------------------------------]]
function SWEP:SCKInitialize()
	if CLIENT then
	
		// Create a new table for every weapon instance
		self.VElements = table.FullCopy( self.VElements )
		self.WElements = table.FullCopy( self.WElements )
		self.ViewModelBoneMods = table.FullCopy( self.ViewModelBoneMods )

		self:CreateModels(self.VElements) // create viewmodels
		self:CreateModels(self.WElements) // create worldmodels
		
		// init view model bone build function
		if IsValid(self.Owner) then
			local vm = self.Owner:GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)
				
				// Init viewmodel visibility
				if (self.ShowViewModel == nil or self.ShowViewModel) then
					vm:SetColor(Color(255,255,255,255))
				else
					// we set the alpha to 1 instead of 0 because else ViewModelDrawn stops being called
					vm:SetColor(Color(255,255,255,1))
					// ^ stopped working in GMod 13 because you have to do Entity:SetRenderMode(1) for translucency to kick in
					// however for some reason the view model resets to render mode 0 every frame so we just apply a debug material to prevent it from drawing
					vm:SetMaterial("Debug/hsv")			
				end
			end
		end
		
	end

end
function SWEP:SCKHolster()
	if CLIENT and IsValid(self.Owner) then
		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			self:ResetBonePositions(vm)
		end
	end
	
	return true
end
function SWEP:SCKOnRemove()
	self:Holster()
end
if CLIENT then
	SWEP.vRenderOrder = nil
	function SWEP:SCKViewModelDrawn()
		
		local vm = self.Owner:GetViewModel()
		if !IsValid(vm) then return end
		
		if (!self.VElements) then return end
		
		self:UpdateBonePositions(vm)

		if (!self.vRenderOrder) then
			
			// we build a render order because sprites need to be drawn after models
			self.vRenderOrder = {}

			for k, v in pairs( self.VElements ) do
				if (v.type == "Model") then
					table.insert(self.vRenderOrder, 1, k)
				elseif (v.type == "Sprite" or v.type == "Quad") then
					table.insert(self.vRenderOrder, k)
				end
			end
			
		end

		for k, name in ipairs( self.vRenderOrder ) do
		
			local v = self.VElements[name]
			if (!v) then self.vRenderOrder = nil break end
			if (v.hide) then continue end
			
			local model = v.modelEnt
			local sprite = v.spriteMaterial
			
			if (!v.bone) then continue end
			
			local pos, ang = self:GetBoneOrientation( self.VElements, v, vm )
			
			if (!pos) then continue end
			
			if (v.type == "Model" and IsValid(model)) then

				model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z )
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)

				model:SetAngles(ang)
				//model:SetModelScale(v.size)
				local matrix = Matrix()
				matrix:Scale(v.size)
				model:EnableMatrix( "RenderMultiply", matrix )
				
				if (v.material == "") then
					model:SetMaterial("")
				elseif (model:GetMaterial() != v.material) then
					model:SetMaterial( v.material )
				end
				
				if (v.skin and v.skin != model:GetSkin()) then
					model:SetSkin(v.skin)
				end
				
				if (v.bodygroup) then
					for k, v in pairs( v.bodygroup ) do
						if (model:GetBodygroup(k) != v) then
							model:SetBodygroup(k, v)
						end
					end
				end
				
				if (v.surpresslightning) then
					render.SuppressEngineLighting(true)
				end
				
				render.SetColorModulation(v.color.r/255, v.color.g/255, v.color.b/255)
				render.SetBlend(v.color.a/255)
				model:DrawModel()
				render.SetBlend(1)
				render.SetColorModulation(1, 1, 1)
				
				if (v.surpresslightning) then
					render.SuppressEngineLighting(false)
				end
				
			elseif (v.type == "Sprite" and sprite) then
				
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				render.SetMaterial(sprite)
				render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)
				
			elseif (v.type == "Quad" and v.draw_func) then
				
				local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)
				
				cam.Start3D2D(drawpos, ang, v.size)
					v.draw_func( self )
				cam.End3D2D()

			end
			
		end
		
	end
	function SWEP:GetBoneOrientation( basetab, tab, ent, bone_override )
		
		local bone, pos, ang
		if (tab.rel and tab.rel != "") then
			
			local v = basetab[tab.rel]
			
			if (!v) then return end
			
			// Technically, if there exists an element with the same name as a bone
			// you can get in an infinite loop. Let's just hope nobody's that stupid.
			pos, ang = self:GetBoneOrientation( basetab, v, ent )
			
			if (!pos) then return end
			
			pos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
			ang:RotateAroundAxis(ang:Up(), v.angle.y)
			ang:RotateAroundAxis(ang:Right(), v.angle.p)
			ang:RotateAroundAxis(ang:Forward(), v.angle.r)
				
		else
		
			bone = ent:LookupBone(bone_override or tab.bone)

			if (!bone) then return end
			
			pos, ang = Vector(0,0,0), Angle(0,0,0)
			local m = ent:GetBoneMatrix(bone)
			if (m) then
				pos, ang = m:GetTranslation(), m:GetAngles()
			end
			
			if (IsValid(self.Owner) and self.Owner:IsPlayer() and 
				ent == self.Owner:GetViewModel() and self.ViewModelFlip) then
				ang.r = -ang.r // Fixes mirrored models
			end
		
		end
		
		return pos, ang
	end

	function SWEP:CreateModels( tab )

		if (!tab) then return end

		// Create the clientside models here because Garry says we can't do it in the render hook
		for k, v in pairs( tab ) do
			if (v.type == "Model" and v.model and v.model != "" and (!IsValid(v.modelEnt) or v.createdModel != v.model) and 
					string.find(v.model, ".mdl") and file.Exists (v.model, "GAME") ) then
				
				v.modelEnt = ClientsideModel(v.model, RENDER_GROUP_VIEW_MODEL_OPAQUE)
				if (IsValid(v.modelEnt)) then
					v.modelEnt:SetPos(self:GetPos())
					v.modelEnt:SetAngles(self:GetAngles())
					v.modelEnt:SetParent(self)
					v.modelEnt:SetNoDraw(true)
					v.createdModel = v.model
				else
					v.modelEnt = nil
				end
				
			elseif (v.type == "Sprite" and v.sprite and v.sprite != "" and (!v.spriteMaterial or v.createdSprite != v.sprite) 
				and file.Exists ("materials/"..v.sprite..".vmt", "GAME")) then
				
				local name = v.sprite.."-"
				local params = { ["$basetexture"] = v.sprite }
				// make sure we create a unique name based on the selected options
				local tocheck = { "nocull", "additive", "vertexalpha", "vertexcolor", "ignorez" }
				for i, j in pairs( tocheck ) do
					if (v[j]) then
						params["$"..j] = 1
						name = name.."1"
					else
						name = name.."0"
					end
				end

				v.createdSprite = v.sprite
				v.spriteMaterial = CreateMaterial(name,"UnlitGeneric",params)
				
			end
		end
		
	end
	
	local allbones
	local hasGarryFixedBoneScalingYet = false

	function SWEP:UpdateBonePositions(vm)
		
		if self.ViewModelBoneMods then
			
			if (!vm:GetBoneCount()) then return end
			
			// !! WORKAROUND !! //
			// We need to check all model names :/
			local loopthrough = self.ViewModelBoneMods
			if (!hasGarryFixedBoneScalingYet) then
				allbones = {}
				for i=0, vm:GetBoneCount() do
					local bonename = vm:GetBoneName(i)
					if (self.ViewModelBoneMods[bonename]) then 
						allbones[bonename] = self.ViewModelBoneMods[bonename]
					else
						allbones[bonename] = { 
							scale = Vector(1,1,1),
							pos = Vector(0,0,0),
							angle = Angle(0,0,0)
						}
					end
				end
				
				loopthrough = allbones
			end
			// !! ----------- !! //
			
			for k, v in pairs( loopthrough ) do
				local bone = vm:LookupBone(k)
				if (!bone) then continue end
				
				// !! WORKAROUND !! //
				local s = Vector(v.scale.x,v.scale.y,v.scale.z)
				local p = Vector(v.pos.x,v.pos.y,v.pos.z)
				local ms = Vector(1,1,1)
				if (!hasGarryFixedBoneScalingYet) then
					local cur = vm:GetBoneParent(bone)
					while(cur >= 0) do
						local pscale = loopthrough[vm:GetBoneName(cur)].scale
						ms = ms * pscale
						cur = vm:GetBoneParent(cur)
					end
				end
				
				s = s * ms
				// !! ----------- !! //
				
				if vm:GetManipulateBoneScale(bone) != s then
					vm:ManipulateBoneScale( bone, s )
				end
				if vm:GetManipulateBoneAngles(bone) != v.angle then
					vm:ManipulateBoneAngles( bone, v.angle )
				end
				if vm:GetManipulateBonePosition(bone) != p then
					vm:ManipulateBonePosition( bone, p )
				end
			end
		else
			self:ResetBonePositions(vm)
		end
		   
	end
	 
	function SWEP:ResetBonePositions(vm)
		
		if (!vm:GetBoneCount()) then return end
		for i=0, vm:GetBoneCount() do
			vm:ManipulateBoneScale( i, Vector(1, 1, 1) )
			vm:ManipulateBoneAngles( i, Angle(0, 0, 0) )
			vm:ManipulateBonePosition( i, Vector(0, 0, 0) )
		end
		
	end

	/**************************
		Global utility code
	**************************/

	// Fully copies the table, meaning all tables inside this table are copied too and so on (normal table.Copy copies only their reference).
	// Does not copy entities of course, only copies their reference.
	// WARNING: do not use on tables that contain themselves somewhere down the line or you'll get an infinite loop
	function table.FullCopy( tab )

		if (!tab) then return nil end
		
		local res = {}
		for k, v in pairs( tab ) do
			if (type(v) == "table") then
				res[k] = table.FullCopy(v) // recursion ho!
			elseif (type(v) == "Vector") then
				res[k] = Vector(v.x, v.y, v.z)
			elseif (type(v) == "Angle") then
				res[k] = Angle(v.p, v.y, v.r)
			else
				res[k] = v
			end
		end
		
		return res
		
	end
	
end
