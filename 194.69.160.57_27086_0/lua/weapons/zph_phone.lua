-- oink.industries
-- lua source: lua/weapons/zph_phone.lua
AddCSLuaFile()

SWEP.PrintName = "JFTPhone"
-- картинка в спавн-меню (materials/entities/zph_phone.png, генератор make_brand.py)
SWEP.IconOverride = "entities/zph_phone.png"
SWEP.Author = "Zhekich"
SWEP.Instructions = "Left click: wake phone. Alt: toggle cursor. Escape: back or close."
SWEP.Category = "Phone"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Slot = 1
SWEP.SlotPos = 9
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

-- телефон власника: 13 Pro або куплений (sv_phones)
local function OwnerPhone(self)
	local owner = self:GetOwner()
	if not IsValid(owner) or not ZPH or not ZPH.Phones then return nil end
	return ZPH.PhoneDef(owner:GetNW2String("zph_phone", "pro13")), owner:GetNW2Int("zph_phone_skin", 0), owner:GetNW2Bool("zph_fold")
end

-- перша існуюча модель рук
local arms = "models/weapons/c_arms_citizen.mdl"
if not file.Exists(arms, "GAME") then arms = "models/weapons/c_arms.mdl" end

SWEP.ViewModel = arms
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.BobScale = 0
SWEP.SwayScale = 0

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

-- Звичайне тримання: руки перед грудьми (passive). Селфі: рука витягнута вперед (pistol, як в аддоні Self-Portrait Camera).
-- Камера: обидві руки тримають телефон перед обличчям (revolver).
-- Тип утримання анімує кожен клієнт сам, тому його бачать усі без мережі.
local function SyncHold(self)
	local owner = self:GetOwner()
	local want = "passive"
	if IsValid(owner) then
		if owner:GetNW2Bool("zph_selfie") then
			want = "pistol"
		elseif owner:GetNW2Bool("zph_cam") then
			want = "revolver"
		end
	end
	if self.ZPH_Hold ~= want then
		self.ZPH_Hold = want
		self:SetHoldType(want)
	end
end

local function ClearCamera(self)
	if SERVER and ZPH and ZPH.CameraClear then ZPH.CameraClear(self:GetOwner()) end
end

function SWEP:Initialize()
	self.ZPH_Hold = "passive"
	self:SetHoldType("passive")
end

function SWEP:Think()
	SyncHold(self)
end

function SWEP:Deploy()
	if CLIENT and ZPH and ZPH.ResetVM then ZPH.ResetVM() end
	return true
end

function SWEP:Holster()
	ClearCamera(self)
	if CLIENT then
		if ZPH and ZPH.ResetHandPose then ZPH.ResetHandPose() end
		if ZPH and ZPH.RemoveFinger then ZPH.RemoveFinger() end
		if ZPH and ZPH.RemoveCM then ZPH.RemoveCM() end
		self:RemovePhone()
	end
	return true
end

function SWEP:OnRemove()
	ClearCamera(self)
	if CLIENT then
		if ZPH and ZPH.Close and IsValid(LocalPlayer()) and LocalPlayer():GetActiveWeapon() == self then ZPH.Close() end
		if ZPH and ZPH.ResetHandPose then ZPH.ResetHandPose() end
		if ZPH and ZPH.RemoveFinger then ZPH.RemoveFinger() end
		if ZPH and ZPH.RemoveCM then ZPH.RemoveCM() end
		self:RemovePhone()
	end
end

function SWEP:OnDrop()
	self:Remove()
end

function SWEP:Reload() end

-- Телефон у руці. Осі кисті: Forward - до пальців, Right - із долоні.
-- Телефон лежить на долоні екраном до очей, а пальці йдуть уліво-вгору, бо зап'ясток не стає прямо.
local GRIP_FORWARD, GRIP_RIGHT, GRIP_UP = 3.5, 2.4, 0.5
local GRIP_TILT = 55

local function PhoneFromBodyHand(pos, ang)
	pos = pos + ang:Forward() * GRIP_FORWARD + ang:Right() * GRIP_RIGHT + ang:Up() * GRIP_UP
	ang = Angle(ang)
	ang:RotateAroundAxis(ang:Right(), -90)
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), GRIP_TILT)
	return pos, ang
end

local function TryOpen()
	if not ZPH or not ZPH.Open then
		print("[ZPH] ПОМИЛКА: клієнтський код телефона не завантажився (ZPH.Open немає). Перевір консоль на помилки Lua вище.")
		return
	end
	local ok, err = pcall(ZPH.Open)
	if not ok then
		print("[ZPH] ПОМИЛКА при відкритті телефона: " .. tostring(err))
		ErrorNoHalt("[ZPH] " .. tostring(err) .. "\n")
	end
end
ZPH_TryOpen = TryOpen

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.4)
	if CLIENT and IsFirstTimePredicted() and not (ZPH and IsValid(ZPH.Phone)) then TryOpen() end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.4)
end

if SERVER then return end

function SWEP:DoDrawCrosshair() return true end

-- Меню вибору зброї: замість стандартного значка Lua напис JFTPhone
local wordmark = Material("zph/brand/wordmark.png", "smooth")
function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
	if wordmark:IsError() then return end
	local w = wide * 0.86
	local h = w * wordmark:Height() / wordmark:Width()
	if h > tall * 0.8 then
		h = tall * 0.8
		w = h * wordmark:Width() / wordmark:Height()
	end
	surface.SetMaterial(wordmark)
	surface.SetDrawColor(255, 255, 255, alpha)
	surface.DrawTexturedRect(x + (wide - w) / 2, y + (tall - h) / 2, w, h)
end

-- ===== Руки і телефон у руці =====
-- Позицію руки і телефона рахує ZPH.VMUpdate (cl_phone.lua): телефон тримається перед камерою
-- екраном до гравця, а рука підлаштовується так, щоб його тримати.
function SWEP:GetViewModelPosition(pos, ang)
	if ZPH and ZPH.VMUpdate then return ZPH.VMUpdate(pos, ang) end
	return pos, ang
end

-- Модель телефона для світу (інші гравці бачать його в правій руці)
function SWEP:GetPhone()
	local def, skin, open = OwnerPhone(self)
	def = def or ZPH.Phones.pro13
	if IsValid(self.PhoneCM) and self.PhoneCM:GetModel() ~= def.mdl then self:RemovePhone() end
	if not IsValid(self.PhoneCM) then
		self.PhoneCM = ClientsideModel(def.mdl, RENDERGROUP_OPAQUE)
		if IsValid(self.PhoneCM) then self.PhoneCM:SetNoDraw(true) end
	end
	local cm = self.PhoneCM
	if IsValid(cm) then
		if self:GetOwner() ~= LocalPlayer() or not IsValid(ZPH.Phone) then
			if def.offSkin then
				if cm:GetSkin() ~= def.offSkin then cm:SetSkin(def.offSkin) end
			else
				cm:SetSkin(skin or 0)
			end
		end
		if def.fold then
			local want = open and 1 or 0
			if self:GetOwner() == LocalPlayer() then
				-- лежачи власник дивиться на цю копію: вона рухається разом із його анімацією
				self.FoldK = ZPH.FoldK
			elseif self.FoldWant == nil then
				-- гравець щойно з'явився поруч: телефон уже в потрібному стані, без анімації
				self.FoldWant, self.FoldK = want, want
			else
				-- половинки в чужих руках рухаються так само, і чути шарнір
				if self.FoldWant ~= want then
					self.FoldWant, self.FoldFrom, self.FoldT0 = want, self.FoldK, RealTime()
				end
				if self.FoldT0 then
					local t = (RealTime() - self.FoldT0) / ZPH.FoldTime
					self.FoldK = Lerp(ZPH.FoldEase(t, want == 1), self.FoldFrom, want)
					if t >= 1 then self.FoldT0 = nil end
				end
			end
			ZPH.PosePhone(cm, def, self.FoldK)
		end
	end
	return cm
end

function SWEP:RemovePhone()
	if IsValid(self.PhoneCM) then self.PhoneCM:Remove() end
	self.PhoneCM = nil
end

-- В'юмодель c_arms_citizen - це кістки рук разом із власною сіткою рук громадянина. Видимі руки гравця малює
-- сутність hands (модель персонажа або Outfitter), прикріплена до цих кісток. Якщо малювати обидві,
-- з чужою моделлю (Outfitter, комбайн) дві пари рук лежать одна на одній. Тому сітку в'юмоделі вимикаємо,
-- поки hands справні, а без них лишаються руки громадянина, щоб гравець не лишився без рук.
local function HandsReady(ply)
	local hands = IsValid(ply) and ply:GetHands()
	return IsValid(hands) and IsValid(hands:GetParent())
end

function SWEP:ZPHRestoreVM()
	if not self.ZPH_HideVM then return end
	self.ZPH_HideVM = nil
	render.OverrideColorWriteEnable(false, true)
	render.OverrideAlphaWriteEnable(false, true)
	render.OverrideDepthEnable(false, true)
end

function SWEP:PreDrawViewModel(vm, wep, ply)
	if not HandsReady(ply) then return end
	self.ZPH_HideVM = true
	-- ні кольору, ні глибини: сітка не видна і не ховає руки, які малюються після неї
	render.OverrideColorWriteEnable(true, false)
	render.OverrideAlphaWriteEnable(true, false)
	render.OverrideDepthEnable(true, false)
end

function SWEP:ViewModelDrawn(vm)
	-- cl_zcity.lua: лічильник і кадр, коли в'юмодель намалював сам рушій
	self.ZPH_VMSeq = (self.ZPH_VMSeq or 0) + 1
	if ZPH and not ZPH.ManualVM then ZPH.VMEngineFrame = FrameNumber() end
	self:ZPHRestoreVM()
	if ZPH and ZPH.DrawPhone then ZPH.DrawPhone() end
end

function SWEP:PostDrawViewModel(vm, wep, ply)
	self:ZPHRestoreVM()
end

-- на зйомці руки стискають нижню частину телефона
local CAM_ABOVE_HANDS = 4.4
local STAND_LIFT = 0.9

local recGlow = Material("sprites/light_glow02_add")
local REC_COLOR = Color(255, 30, 30)
local REC_SIGN_BG = Color(0, 0, 0, 190)
local REC_SIGN_DIST = 1500

-- Вигляд для інших гравців: телефон у правій руці
function SWEP:DrawWorldModel()
	SyncHold(self) -- Think на чужих клієнтах не викликається
	local ply = self:GetOwner()
	-- камера селфі стоїть біля телефона: у власному кадрі він лише закривав би огляд
	if ZPH and ZPH.CameraRendering and ply == LocalPlayer() then return end
	-- камера малює тіло власника (третя особа): телефон уже перед очима (cl_zcity.lua), другий у руці тіла зайвий
	if ZPH and ply == LocalPlayer() and ZPH.ManualVMActive and ZPH.ManualVMActive() then return end
	local cm = self:GetPhone()
	if not IsValid(cm) then return end
	local pos, ang, framed
	local selfie = IsValid(ply) and ply:GetNW2Bool("zph_selfie")
	if IsValid(ply) then
		local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
		if not bone then return end
		local m = ply:GetBoneMatrix(bone)
		if not m then return end
		pos, ang = m:GetTranslation(), m:GetAngles()
		if selfie then
			-- екран моделі дивиться в її -X, тому Forward = напрямок від голови: екран до обличчя
			pos = pos + ang:Forward() * 5 + ang:Right() * 1 - ang:Up() * 3
			ang = (pos - ply:EyePos()):Angle()
		elseif ply:GetNW2Bool("zph_cam") then
			-- зйомка: телефон стоїть над руками, спинкою від власника, тож другий екран видно людям навпроти
			pos = pos + Vector(0, 0, CAM_ABOVE_HANDS)
			ang = (pos - ply:EyePos()):AngleEx(vector_up)
			framed = true
		else
			-- телефон лежить на пальцях, як у рагдола, і трохи піднятий над долонею: сітка пальців не вилазить крізь екран
			pos, ang = PhoneFromBodyHand(pos, ang)
			pos = pos - ang:Forward() * STAND_LIFT
		end
	else
		pos, ang = self:GetPos(), self:GetAngles()
	end
	local holdDef, _, holdOpen = OwnerPhone(self)
	-- Duo тримаємо за праву половину, але на зйомці відкритий стоїть рівно по центру двох рук
	if holdDef and holdDef.gripY ~= 0 and not (framed and holdOpen) then pos = pos - ang:Right() * holdDef.gripY end
	cm:SetPos(pos)
	cm:SetAngles(ang)
	-- кадр другого екрана Duo рахує cl_dualview за цим положенням
	self.ZPH_WPos, self.ZPH_WAng, self.ZPH_WDrawn = pos, Angle(ang), RealTime()
	if ply ~= LocalPlayer() and holdDef and ZPH.DualApply then ZPH.DualApply(self, cm, holdDef) end
	cm:SetupBones()
	cm:DrawModel()
	-- брелок на куті телефона (cl_charms.lua): у чужій руці і лежачи
	if ZPH and ZPH.DrawCharmWorld then
		local scr = ZPH.PhoneScreen(holdDef or ZPH.Phones.pro13, holdOpen)
		local F, R, U = ang:Forward(), ang:Right(), ang:Up()
		ZPH.DrawCharmWorld(self, ply, pos + F * scr.x - R * scr.y + U * scr.z, F, R, U, scr.w, scr.h)
	end

	-- йде запис: вогник на телефоні і табличка над головою, щоб усі бачили, що гравець знімає
	if IsValid(ply) and ply:GetNW2Bool("zph_rec") then
		local blink = math.sin(RealTime() * 6) > -0.4
		if blink then
			local lightPos = selfie and (pos + ang:Forward() * 0.6) or pos
			render.SetMaterial(recGlow)
			render.DrawSprite(lightPos, 10, 10, REC_COLOR)
		end
		local signPos = ply:EyePos() + Vector(0, 0, 14)
		if EyePos():DistToSqr(signPos) < REC_SIGN_DIST * REC_SIGN_DIST then
			cam.Start3D2D(signPos, Angle(0, EyeAngles().y - 90, 90), 0.12)
				draw.RoundedBox(12, -75, -26, 150, 52, REC_SIGN_BG)
				if blink then draw.RoundedBox(10, -58, -10, 20, 20, REC_COLOR) end
				draw.SimpleText("REC", "DermaLarge", -28, 0, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
end

