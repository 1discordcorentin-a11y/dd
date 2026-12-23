-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_d00f91656ea8.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_ashop/lua/","ashop/code/ui/item_shop_effects/sh_matrix.lua",[=[
ashop.itemShopEffects = ashop.itemShopEffects or {}
ashop.itemShopEffects[2] = ashop.itemShopEffects[2] or {}

// ty to https://wiki.facepunch.com/gmod/string.char
local function randStr( length )
	local length = tonumber( length )
    if length < 1 then return end

    local result = {}

    for i = 1, length do
        result[i] = string.char( math.random(32, 126) )
    end
    return table.concat(result)
end

ashop.itemShopEffects[2].preDraw = function(pnl, w, h, equipped, clr)
    pnl.rarity_clr10 = pnl.rarity_clr10 or ColorAlpha(clr, 10)
    surface.SetDrawColor(pnl.rarity_clr10)
    surface.DrawRect(0, 0, w, h)

    local split = math.ceil(w/16)
    if !pnl.unpackedClrR then
        local c = Color(clr.r, clr.g, clr.b)
        local h, s, v = ColorToHSV(c)
        s = s + 0.1
        v = v + 0.1

        c = HSVToColor(h, s, v)

        pnl.unpackedClrR, pnl.unpackedClrG, pnl.unpackedClrB = c.r, c.g, c.b
        pnl.textList = {}
        pnl.lastTick = 0
    end

    local frameTime = UnPredictedCurTime()*10
    local c = math.floor(frameTime, 2)

    if pnl.lastTick < c then
        pnl.lastTick = c+1

        // spawn a text
        // We don't want to try a lot, if there no free slots, np
        for i=1, 5 do
            local r = math.random(1, split)

            if !pnl.textList[r] then
                local rT = math.random(6, 20)
                pnl.textList[r] = {randStr(rT), 255 / (rT - 4), frameTime}
                break
            end
        end
    end

    for k, v in pairs(pnl.textList) do
        surface.SetFont("ashop_16")
        for i=1, #v[1] do
            local hY = (frameTime - v[3])*16 - i*16
            surface.SetTextPos(k * split, hY)

            if i == 1 then
                surface.SetTextColor(255, 255, 255)
            else
                surface.SetTextColor(pnl.unpackedClrR, pnl.unpackedClrG, pnl.unpackedClrB, 255 - (i * v[2]))
            end

            surface.DrawText(v[1][i])
        end

        local _, hT = surface.GetTextPos()
        if hT > h then
            pnl.textList[k] = nil
        end
    end
end]=])
A("addons/gms_ashop/lua/","ashop/code/ui/item_shop_effects/sh_pixelrain.lua",[=[
ashop.itemShopEffects = ashop.itemShopEffects or {}
ashop.itemShopEffects[3] = ashop.itemShopEffects[3] or {}

local grad = Material('akulla/gradient-d')
local l = {
    Material('akulla/pixel_1.png', 'smooth'),
    Material('akulla/pixel_2.png', 'smooth'),
    Material('akulla/pixel_3.png', 'smooth'),
    Material('akulla/pixel_4.png', 'smooth'),
}

local eyePos = Vector()
local ang = Angle()
local grav = Vector( 0, 0, 0.2 )

ashop.itemShopEffects[3].preDraw = function(pnl, w, h, equipped, clr)
    pnl.rarityClr25 = pnl.rarityClr25 or ColorAlpha(clr, 255*0.25)

    surface.SetMaterial(grad)
    surface.SetDrawColor(pnl.rarityClr25)
    surface.DrawTexturedRect(0, h*0.6, w, h*0.4 )

    pnl.lastSpawn = {}

    local xS, yS = pnl:LocalToScreen(0, 0)
    cam.Start3D(eyePos, ang, nil, xS, yS, w, h)
        local p = eyePos + ang:Forward()*5 + ang:Up()*15
        local c = CurTime()

        if !pnl.particleEmitter then
            pnl.particleEmitter = ParticleEmitter(p)
            pnl.particleEmitter:SetNoDraw(true)
        end

        local randomY = math.Round(math.random(-6, 6))

        if pnl.lastSpawn[randomY] and pnl.lastSpawn[randomY]+0.2 > c then return end

        pnl.lastSpawn[randomY] = c
        local hV, s, v = ColorToHSV(clr)
        hV = hV + math.random(-45, 45)
        v = math.max(v - 0.1, 0)

        local cM = HSVToColor(hV, v, s)

        local part = pnl.particleEmitter:Add( l[math.random(1, 4)], p + Vector(0, randomY, -25) )
        if ( part ) then
            part:SetDieTime( 3 ) -- How long the particle should "live"
        
            part:SetStartAlpha( 255 ) -- Starting alpha of the particle
            part:SetEndAlpha( 0 ) -- Particle size at the end if its lifetime

            part:SetStartSize( math.Rand(0.3, 0.5) * (w >= h and 0.75 or 1) ) -- Starting size
            part:SetEndSize( part:GetStartSize() ) -- Size when removed
            part:SetColor(cM.r, cM.g, cM.b)
        
            part:SetGravity( grav ) -- Gravity of the particle

            local vec = VectorRand(-5, 5)
            vec.z = 10
            vec.x = 0
            vec.y = 0
            part:SetVelocity( vec ) -- Initial velocity of the particle
        end

        pnl.particleEmitter:Draw()
    cam.End3D()

    surface.SetDrawColor(clr)
    surface.DrawRect(0, h-2, w, 2)

    return true
end]=])
A("addons/gms_ashop/lua/","ashop/code/ui/item_shop_effects/sh_prestige.lua",[=[
ashop.itemShopEffects = ashop.itemShopEffects or {}
ashop.itemShopEffects[1] = ashop.itemShopEffects[1] or {}

local matCircle = Material('akulla/circle.png', 'smooth')
local grad = Material('akulla/gradient-d')

local eyePos = Vector()
local ang = Angle(0, 0, 0)
local grav = Vector( 0, 0, 0.2 )

ashop.itemShopEffects[1].preDraw = function(pnl, w, h, equipped, clr)
    if !pnl.clrEffect then
        local hue, sat, val = ColorToHSV(clr)
        sat = math.max(sat/2, 0)
        val = 0.8

        pnl.clrEffect = HSVToColor(hue, sat, val)
    end

    pnl.rarityClr25 = pnl.rarityClr25 or ColorAlpha(clr, 255*0.10)

    local curTime = (CurTime()/1.5)%2

    if curTime < 1 then
        pnl.rarityClr25.a = math.ease.InBounce(curTime)*30 + 60
    else
        pnl.rarityClr25.a = math.ease.InElastic(2 - curTime)*30 + 60
    end

    surface.SetMaterial(grad)
    surface.SetDrawColor(pnl.rarityClr25)
    surface.DrawTexturedRect(0, h*0.6, w, h*0.4 )

    local xS, yS = pnl:LocalToScreen(0, 0)
    cam.Start3D(eyePos, ang, nil, xS, yS, w, h)
        local p = eyePos + ang:Forward()*5 + ang:Up()*15

        if !pnl.particleEmitter then
            pnl.particleEmitter = ParticleEmitter(p)
            pnl.particleEmitter:SetNoDraw(true)
        end

        for i = 1, 5 do -- Do 100 particles
            local part = pnl.particleEmitter:Add( matCircle, p + Vector(0, math.random(-10, 15), -25) ) -- Create a new particle at pos
            if ( part ) then
                part:SetDieTime( 3 ) -- How long the particle should "live"
        
                part:SetStartAlpha( math.Rand(20, 170) ) -- Starting alpha of the particle
                part:SetEndAlpha( 0 ) -- Particle size at the end if its lifetime
        
                part:SetStartSize( math.Rand(0.2, 0.5) ) -- Starting size
                part:SetEndSize( 0 ) -- Size when removed
                part:SetColor(pnl.clrEffect.r, pnl.clrEffect.g, pnl.clrEffect.b)
        
                part:SetGravity( grav ) -- Gravity of the particle

                local vec = VectorRand(-5, 5)
                vec.z = math.Rand(2, 10)
                vec.y = -5
                part:SetVelocity( vec ) -- Initial velocity of the particle
            end
        end

        pnl.particleEmitter:Draw()
    cam.End3D()

    surface.SetDrawColor(clr)
    surface.DrawRect(0, h-2, w, 2)

    return true
end]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_adjustablemodelpanel.lua",[=[
local PANEL = {}

local vec40 = Vector( 0, 0, 40 )
local clr50 = Color( 50, 50, 50 )

function PANEL:Init()
	self.Entity = nil

	self.LastPaint = 0
	self.DirectionalLight = {}
	self.FarZ = 4096*10

	self:SetLookAt( vec40 )
	self:SetFOV( 70 )

	self:SetText( "" )
	self:SetAnimSpeed( 0.5 )
	self:SetAnimated( false )

	self:SetAmbientLight( clr50 )

	self:SetDirectionalLight( BOX_TOP, color_white )
	self:SetDirectionalLight( BOX_FRONT, color_white )

	self:SetColor( color_white )

    self:DoClick()

    local marginVertical = ashop.GetSize(20)
    local hFont = ashop.GetFontHeight('ashop_icon_20')
    local modeltoolbox = vgui.Create('EditablePanel', self)
    modeltoolbox:Dock(TOP)
    modeltoolbox:SetTall(hFont)
    modeltoolbox:SetMouseInputEnabled(true)
    modeltoolbox:DockMargin(modeltoolbox:GetTall()/4, modeltoolbox:GetTall()/4, 0, 0)

    -- local modelBG = vgui.Create('DButton', modeltoolbox)
    -- modelBG:Dock(LEFT)
    -- modelBG:SetFont('ashop_icon_16')
    -- modelBG:SetTextColor(color_white)
    -- modelBG:SetText("*")
    -- modelBG:SetWide(modeltoolbox:GetTall())

    local stateOn = ashop.GetColor('StateOn')
    local stateOff = ashop.GetColor('blurpleBg')
    local blurpleBg = ashop.GetColor('blurpleBg')

    -- function modelBG:Paint(w, h)
    --     draw.RoundedBox(4, 0, 0, w, h, self.toggled and stateOn or stateOff)
    -- end

    -- modelBG.DoClick = function()
    --     self.colorBgOverride = !self.colorBgOverride and Color(200, 200, 200) or nil
    --     modelBG.toggled = !modelBG.toggled
    -- end

    local modelHeadFocus = vgui.Create('DButton', modeltoolbox)
    modelHeadFocus:Dock(LEFT)
    modelHeadFocus:SetFont('ashop_icon_16')
    modelHeadFocus:SetTextColor(color_white)
    modelHeadFocus:SetText(",")
    modelHeadFocus:SetWide(modeltoolbox:GetTall())
    -- modelHeadFocus:DockMargin(modeltoolbox:GetTall()/4, 0, 0, 0)

    function modelHeadFocus:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, self.toggled and stateOn or blurpleBg)
    end

    modelHeadFocus.DoClick = function(s)
        s.toggled = !s.toggled

        if s.toggled then
            self:BoneFocus('ValveBiped.Bip01_Head1', 0.33)
        else
            self:BoneFocus('ValveBiped.Bip01_Spine2')
        end
    end
end

local mdlpnlBg = ashop.GetColor('Grad2_0')
local blurpleOutline = ashop.GetColor('blurple')
local blurpleOutlineR, blurpleOutlineG, blurpleOutlineB = blurpleOutline:Unpack()

local mdlpnlGradBg = ashop.GetColor('Grad2_1')
local mdlpnlGradBgR, mdlpnlGradBgG, mdlpnlGradBgB = mdlpnlGradBg:Unpack()
local grad = Material('akulla/gradient-d')

function PANEL:Paint(w, h)
    if !self.displayerContainerPaint then
        self.displayerContainerPaint, self.polyPaint = ashop.ui.RoundedBoxOutlined(ashop.Config.round, 0, 0, w, h, mdlpnlBg, blurpleOutline, 2, function()
            surface.SetMaterial(grad)
            surface.SetDrawColor(mdlpnlGradBgR, mdlpnlGradBgG, mdlpnlGradBgB)
            surface.DrawTexturedRectRotated( w/2, h/2, w*1.5, h*1.05, 5 )
        end, true)
    end

	if ( !IsValid( self.Entity ) ) then
        ashop.EndStencil()
        return
    end

    render.SetStencilPassOperation( STENCIL_KEEP )
    self.displayerContainerPaint(nil, self.colorBgOverride)

	local x, y = self:LocalToScreen( 0, 0 )

	self:LayoutEntity( self.Entity )

	local ang = self.aLookAngle
	if ( !ang ) then
		ang = ( self.vLookatPos - self.vCamPos ):Angle()
	end

	cam.Start3D( self.vCamPos, ang, self.fFOV, x, y, w, h, 5, self.FarZ )
        local blend = render.GetBlend()
        local old_r, old_g, old_b = render.GetColorModulation()

        render.SuppressEngineLighting( true )
        render.SetColorModulation( self.colColor.r / 255, self.colColor.g / 255, self.colColor.b / 255 )
        render.SetBlend( ( self:GetAlpha() / 255 ) * ( self.colColor.a / 255 ) ) -- * surface.GetAlphaMultiplier()

        for i = 0, 6 do
            local col = self.DirectionalLight[ i ]
            if ( col ) then
                render.SetModelLighting( i, col.r / 255, col.g / 255, col.b / 255 )
            end
        end

        self:DrawModel()

        render.SuppressEngineLighting( false )
        render.SetColorModulation( old_r, old_g, old_b )
        render.SetBlend( blend )
	cam.End3D()

    // Redraw the bar

    surface.SetDrawColor(blurpleOutlineR, blurpleOutlineG, blurpleOutlineB)
    surface.DrawRect(0, h-2, w, 2)
    ashop.EndStencil()

	self.LastPaint = RealTime()
end

function PANEL:CreateUserEntry(plyItem, itemParamTable, itemParamID)
    local oldValue = (plyItem.metadata or {})[itemParamID]

    if oldValue then
        if itemParamTable.type == TYPE_VECTOR then
            oldValue = Vector(oldValue)
        elseif itemParamTable.type == TYPE_ANGLE then
            oldValue = Angle(oldValue)
        end
    end

    if IsValid(self.bonusPanel) then
        self.bonusPanel:Remove()
    end

    local realItem = ashop.items[plyItem.item_id]
    local object_data = ashop.object_types[realItem.object_types]

    local p = vgui.Create('AShop_Entry', self)
    p:Dock(BOTTOM)
    p.SmallVersion = true
    p:SetTall(0)
    p:DockMargin(ashop.GetSize(ashop.Config.round*2), 0, ashop.GetSize(ashop.Config.round*2), ashop.GetSize(ashop.Config.round*2))
    p:SetInput(itemParamTable.name, itemParamTable.type, oldValue, itemParamTable.options)

    local c = ashop.GetColor('entryColor')
    function p:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, c)
    end

    p.OnValueChanged = function(_, newVal)
        local tbl = self.Entity.ashop_data.items[plyItem.id].metadata
        if itemParamTable.type == TYPE_VECTOR or itemParamTable.type == TYPE_ANGLE then
            local cpy = tbl[itemParamID] and Vector(tbl[itemParamID]) or nil
            tbl[itemParamID] = newVal

            object_data.OnMetadataUpdate(self.Entity, self.Entity.ashop_data.items[plyItem.id],
                realItem, itemParamID, cpy, tbl[itemParamID])
        else
            object_data.OnMetadataUpdate(self.Entity, self.Entity.ashop_data.items[plyItem.id],
                realItem, itemParamID, tbl[itemParamID], tbl[itemParamID])
        end
    end

    p.OnSave = function(_, value)
        p:Remove()

        net.Start('ashop_PlayerItem_MetaDataUpdate')
            net.WriteUInt(plyItem.id, ashop.Config.BitsPlyItemID)
            net.WriteUInt(itemParamID, 8)

            ashop.Network.GetWriteFunction(itemParamTable.type,
                value, p.options)
        net.SendToServer()
    end

    p.OnCancel = function()
        p:Remove()
    
        self.Entity.ashop_data.items[plyItem.id].metadata = self.Entity.ashop_data.items[plyItem.id].metadata or {}
        self.Entity.ashop_data.items[plyItem.id].metadata[itemParamID] = oldValue
    
        object_data.OnMetadataUpdate(self.Entity, self.Entity.ashop_data.items[plyItem.id],
            realItem, itemParamID, cpy, self.Entity.ashop_data.items[plyItem.id].metadata)
    end

    self.bonusPanel = p
end

function PANEL:LayoutEntity( ent )
    local c = self.progressCam

    if !c or c >= 1 then return end

    c = c + (FrameTime() * 1.5)
    c = c > 1 and 1 or c

    self.progressCam = c

    oldCamPos(self, LerpVector(c, self.oldPos, self.targetPos))
    oldLookAt(self, LerpVector(c, self.oldLook, self.targetLook))
end

function PANEL:BoneFocus(bone, ratio, offset)
    local b = self.Entity:LookupBone(bone)
    local r = (self.Entity:GetModelRadius()  * (ratio or 1)) * 0.75

    if !b then return end

    self:SetCamPos(self.Entity:GetBonePosition(b) + Vector(r, r, 5))
    self:SetLookAt(self.Entity:GetBonePosition(b))
end

function PANEL:InitItems(c)
    local lp = LocalPlayer()
    self.Entity.ashop_oldmodel = lp.ashop_oldmodel
    self.Entity.ashop_data = {items = c and c.items or {}, equipped = {}}
    self.Entity.DModelPanel = self

    for object_type, v in pairs((c or lp.ashop_data or {}).equipped or {}) do
        for sub_type, data in pairs(v) do
            for slot, plyItemID in pairs(data) do
                self:EquipItem(plyItemID, slot)
            end
        end
    end
end

function PANEL:PreDrawModel(ent)
    local ang = self.aLookAngle
    if ( !ang ) then
        ang = ( self.vLookatPos - self.vCamPos ):Angle()
    end

    local ent = self:GetEntity()

    if ent.RemovePACPart then
        pac.ForceRendering(true)
        pac.ShowEntityParts(ent)
    end

    ent:DrawModel()

    if self.WeaponModel then
        self.WeaponModel:DrawModel()

        if self.WeaponModel.WMAng && self.WeaponModel.WMPos then
            local b = ent:LookupBone("ValveBiped.Bip01_R_Hand")

            if !b then return end
            pos, ang = ent:GetBonePosition(b)
        
            if pos and ang then
                ang:RotateAroundAxis(ang:Right(), self.WeaponModel.WMAng[1])
                ang:RotateAroundAxis(ang:Up(), self.WeaponModel.WMAng[2])
                ang:RotateAroundAxis(ang:Forward(), self.WeaponModel.WMAng[3])

                pos = pos + self.WeaponModel.WMPos[1] * ang:Right() 
                pos = pos + self.WeaponModel.WMPos[2] * ang:Forward()
                pos = pos + self.WeaponModel.WMPos[3] * ang:Up()
                
                self.WeaponModel:SetRenderOrigin(pos)
                self.WeaponModel:SetRenderAngles(ang)
                self.WeaponModel:DrawModel()
            end
        end
    end

    ashop.PostPlayerDraw(ent, nil, self)

    if ent.RemovePACPart then
        pac.RenderOverride(ent, "opaque")
        pac.RenderOverride(ent, "translucent")
        pac.ForceRendering(false)
    end

    return true
end

local uid = -1
function PANEL:EquipItem(plyItem, slot, itemID)
    local is_remove = false
    local plyItemTable = self.Entity.ashop_data.items[plyItem]
    local returnValue

    if !plyItemTable then
        local lp = LocalPlayer()
        if lp.ashop_data.items[plyItem] then
            local t = lp.ashop_data.items[plyItem]

            // Since some object_types hold variable inside the plyItem, we need to recreate a clean one
            self.Entity.ashop_data.items[plyItem] = {
                id = t.id,
                item_id = t.item_id,
                metadata = t.metadata,
                premium_buy = t.premium_buy,
                price_buy = t.price_buy,
                when = t.when
            }
        else
            self.Entity.ashop_data.items[uid] = {
                id = uid,
                item_id = itemID or plyItem,
            }

            plyItem = uid
            returnValue = uid
            uid = uid - 1
        end
    else
        local itemTable = ashop.items[plyItemTable.item_id]

        if itemTable and (self.Entity.ashop_data.equipped[itemTable.object_types] or {})[itemTable.sub_types or 0] then
            for key, v in ipairs(self.Entity.ashop_data.equipped[itemTable.object_types][itemTable.sub_types or 0] or {}) do
                if plyItem == v then
                    slot = key
                    is_remove = true
                    break
                end
            end
        end
    end

    ashop.EquipChange(self.Entity, plyItem, slot, is_remove)
    return returnValue, uid
end

function PANEL:OnRemove()
    ashop.UnequipAll(self.Entity)

    if IsValid(self.WeaponModel) then
        self.WeaponModel:Remove()
    end

    if IsValid(self.Entity) then
        self.Entity:Remove()
    end
end

function PANEL:EquipWeapon(wepClass)
    if IsValid(self.WeaponModel) then
        self.WeaponModel:Remove()
    end

    local wep
    local stored = weapons.Get(wepClass or ashop.Config.modelPanelDisplayWeapon)
    if stored then
        wep = stored.WorldModel
    end

    if !wep then
        wep = "models/weapons/w_357.mdl"
    end

    local wep = ClientsideModel(wep)

    wep:Spawn()
    wep:SetNoDraw(true)
    wep:SetParent(self:GetEntity(), self:GetEntity():LookupAttachment("anim_attachment_RH"))
    wep:AddEffects(EF_BONEMERGE)

    if stored then
        wep.WMAng = stored.WMAng
        wep.WMPos = stored.WMPos
    end

    self.WeaponModel = wep
    self.Entity.Weapon = wep
    wep.ashop_WepClass = ashop.Config.modelPanelDisplayWeapon
end

function PANEL:SetModel( strModelName )

	-- Note - there's no real need to delete the old
	-- entity, it will get garbage collected, but this is nicer.

    local c = IsValid(self.Entity) and self.Entity.ashop_data or nil

	if ( IsValid( self.Entity ) ) then
        ashop.UnequipAll(self.Entity)
		self.Entity:Remove()
		self.Entity = nil
	end

	-- Note: Not in menu dll
	if ( !ClientsideModel ) then return end

	self.Entity = ClientsideModel( strModelName, RENDERGROUP_OTHER )
	if ( !IsValid( self.Entity ) ) then return end

	self.Entity:SetNoDraw( true )
	self.Entity:SetIK( false )

	-- Try to find a nice sequence to play
	local iSeq = self.Entity:LookupSequence( "walk_all" )
	if ( iSeq <= 0 ) then iSeq = self.Entity:LookupSequence( "WalkUnarmed_all" ) end
	if ( iSeq <= 0 ) then iSeq = self.Entity:LookupSequence( "walk_all_moderate" ) end

	if ( iSeq > 0 ) then self.Entity:ResetSequence( iSeq ) end

    self:InitItems(c)

    if self.WeaponModel then
        self.Entity.Weapon = self.WeaponModel
        self.WeaponModel:SetParent(self:GetEntity(), self:GetEntity():LookupAttachment("anim_attachment_RH"))
        self.WeaponModel:AddEffects(EF_BONEMERGE)
    end

    self.Entity:SetSequence("idle_passive")
end

local startFov, startAng, StartPosX
function PANEL:OnMousePressed(mousecode)
    ashop.menu.noquit = true
end

function PANEL:OnMouseReleased(mousecode)
    ashop.menu.noquit = false
end

function PANEL:Think()
    if not self:IsHovered() and not isnumber(startFov) and not isnumber(startAng) then return end

    local CurX, CurY = self:ScreenToLocal(gui.MouseX(), gui.MouseY())
    
    if input.IsMouseDown(MOUSE_RIGHT) then
        if not isnumber(startFov) then startFov = CurY end
        
        local newFov = self:GetFOV() - (((startFov - CurY)/self:GetTall())*1.5)
        if newFov >= 20 and newFov <= 50 then
            self:SetFOV(newFov)
        end
    else
        startFov = nil
    end

    if input.IsMouseDown(MOUSE_LEFT) then 
        if not isnumber(startAng) then startAng = CurX end
        if not isnumber(startY) then startY = CurY end
        
        local newAng = self.Entity:GetAngles().yaw - (((startAng - CurX)/self:GetWide())*4)
        local newY = (startY - CurY)*0.001
        
        local currentLook = self:GetLookAt()

        local newLookAt = (currentLook.z-newY)
        if newLookAt > -20 && newLookAt < 70 then
            self:SetLookAt(Vector(0, 0, newLookAt))
        end
        
        self.Entity:SetAngles(Angle(0, newAng, 0))
    else
        startAng = nil
        startY = nil
    end
end

derma.DefineControl( "AShop_DModelPanel", "", PANEL, "DModelPanel")]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_askbox.lua",[=[

local IsValid = IsValid
local ScrW = ScrW
local ScrH = ScrH
local vgui = vgui
local select = select
local draw = draw

local PANEL = {}
local oldAskBox
local black

function PANEL:Init()
    black = ashop.GetColor('entryColor')
    if oldAskBox and IsValid(oldAskBox) then
        oldAskBox:Remove()
    end

    local w = ScrW()*0.35

    self:SetSize(w, ScrH()*0.13)
    self:Center()
    self:DockPadding(w * 0.03, w * 0.03, w * 0.03, w * 0.03)

    local title = vgui.Create("DLabel", self)
    title:SetFont("ashop_30_600")
    title:SetText("Sans titre")
    title:Dock(TOP)
    title:SetTall(select(2, title:GetContentSize()))
    title:SetContentAlignment(5)
    title:SetTextColor(color_white)

    self.title = title

    local title2 = vgui.Create("DLabel", self)
    title2:SetFont("ashop_16")
    title2:SetText("")
    title2:SetContentAlignment(5)
    title2:Dock(TOP)
    title2:SetTall(select(2, title:GetContentSize()))
    title2:SetTextColor(color_white)
    self.desc = title2

    local container = vgui.Create("EditablePanel", self)
    container:Dock(BOTTOM)
    container:SetTall(draw.GetFontHeight("ashop_14_600") + 20)

    local buttonValid = vgui.Create("DButton", container)
    buttonValid:Dock(RIGHT)
    buttonValid:DockMargin(10, 0, 0, 0)
    buttonValid:SetWide(self:GetWide()/2 - RX(25))
    buttonValid:SetFont("ashop_14_600")
    buttonValid:SetText("Accepter")
    buttonValid.oldPaint = buttonValid.Paint
    buttonValid.color = Color(17, 158, 104, 200)
    ashop.ui.WhiteHover(buttonValid, 200)

    function buttonValid:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, buttonValid.color)
    end

    self.acceptButton = buttonValid

    local buttonCancel = vgui.Create("DButton", container)
    buttonCancel:Dock(LEFT)
    buttonCancel:SetWide(self:GetWide()/2 - RX(25))
    buttonCancel:SetFont("ashop_14_600")
    buttonCancel:SetText("Annuler")
    ashop.ui.WhiteHover(buttonCancel, 200)
    
    function buttonCancel:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(168, 19, 19, 200))
    end

    local oldSelf = self
    function buttonCancel:DoClick()
        local a = oldSelf.OnRefuse
        ashop.menu:PopFocus()
        oldSelf.cleanedFocus = true
        oldSelf:Remove()

        if a then
            a()
        end
    end

    self.cancelButton = buttonCancel
    
    function buttonValid:DoClick()
        local a = oldSelf.OnAccept
        ashop.menu:PopFocus()
        oldSelf.cleanedFocus = true
        oldSelf:Remove()

        if a then
            a()
        end
    end

    oldAskBox = self
    ashop.menu:PushFocus(self)
end

function PANEL:Paint(w, h)
    draw.RoundedBox(ashop.Config.round, 0, 0, w, h, black)
end

function PANEL:OnRemove()
    if !self.cleanedFocus then
        ashop.menu:PopFocus()
    end
end

function PANEL:OnAccept()
end

vgui.Register("ashop_AskBox", PANEL, "EditablePanel")]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_avatartooltip.lua",[=[
local vgui = vgui
local IsValid = IsValid
local Color = Color
local draw = draw
local surface = surface
local derma = derma


--
-- The delay before a tooltip appears
--
local PANEL = {}
local clr = ashop.GetColor('Grad2_1')

function PANEL:Paint( w, h )
	self:PositionTooltip()
	draw.RoundedBox(4, 0, 0, w, h, self.bgclr or clr)
end

function PANEL:PositionTooltip()
	if ( !IsValid( self.TargetPanel ) ) then
		self:Close()
		return
	end

	self:InvalidateLayout( true )

	local x, y = input.GetCursorPos()
	local w, h = self:GetSize()

	local lx, ly = self.TargetPanel:LocalToScreen( 0, 0 )

	y = math.min( y, ly - h - 20 )
	if ( y < 2 ) then y = 2 end

	-- Fixes being able to be drawn off screen
	self:SetPos( math.Clamp( x - w * 0.5, 0, ScrW() - self:GetWide() ), math.Clamp( y, 0, ScrH() - self:GetTall() ))

end

function PANEL:SetContents( panel, bDelete )
	panel:SetParent( self )

	self.Contents = panel
	self.DeleteContentsOnClose = bDelete or false
	self.Contents:SizeToContents()
	self.Contents:SetVisible( false )
	self.bgclr = panel.tooltipColor
end

-- Register the new control so that we can use it by doing vgui.Create("panel_example");
derma.DefineControl( "ashop_TooltipAvatar", "", PANEL, "DTooltip" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_config.lua",[=[
ashop.UIOptions = ashop.UIOptions or {}
ashop.UIUserOptions = ashop.UIUserOptions or {}

local stateOn = ashop.GetColor('StateOn')
local stateOnR, stateOnG, stateOnB = ashop.GetColor('StateOn'):Unpack()
local stateOffR, stateOffG, stateOffB = ashop.GetColor('StateOff'):Unpack()
local Grad2_0 = ashop.GetColor('Grad2_0')
local white50 = ashop.GetColor('White50')
local white25 = ashop.GetColor('White25')
local white = ashop.GetColor('White')

local PANEL = {}

function ashop.registerParameter(name, getOptionsFunc, interior, createButton, afterCreation)
    ashop.UIOptions[name] = {getOptionsFunc, interior, createButton, afterCreation}
end

function ashop.registerUserParameter(name, getOptionsFunc, interior, createButton, afterCreation, shouldBeDrawn)
    ashop.UIUserOptions[name] = {getOptionsFunc, interior, createButton, afterCreation}
end

function PANEL:Init()
end

function PANEL:TableFill(tableFill)
    self:SetPaintBackground(false)
    local horizontalMargin = ashop.GetSize(64)
    local marginVertical = ashop.GetSize(20)

    self:SetMouseInputEnabled(true)
    self:SetKeyboardInputEnabled(true)
    
    // setting Init
    local setting = vgui.Create("DPanel", self)
    setting:Dock(LEFT)
    setting:SetWide(ashop.GetSize(220))
    setting:DockMargin(0, 0, 0, 0)
    setting:SetPaintBackground(false)

    local settingContainer = vgui.Create("DScrollPanel", setting)
    settingContainer:Dock(FILL)
    ashop.ui.SkinScrollPanel(settingContainer, stateOn)

    function settingContainer:Paint(w, h)
        surface.SetDrawColor(Grad2_0)
        surface.DrawRect(w-2, 0, 2, h)
    end

    local settingSingle = vgui.Create("EditablePanel", self)
    settingSingle:Dock(FILL)
    settingSingle:DockMargin(horizontalMargin, 0, horizontalMargin, 0)

    local holder = {}

    local but

    local function initChilds(childContainer, name, lbl, p, oldID, refresh)
        childContainer:SetTall(0)
        local v = tableFill[name]
        if v[2] then
            for i, j in SortedPairs(v[2]()) do
                local settingTitle = vgui.Create("DButton", childContainer)
                settingTitle:Dock(TOP)
                settingTitle:SetText(j[1])
                settingTitle:SetFont("ashop_14_600")
                settingTitle:SetTall(select(2, settingTitle:GetContentSize())*1.75)
                settingTitle:SetTextColor(white50)
                settingTitle:DockMargin(0, i != 1 and 0 or marginVertical, 0, 0)
                settingTitle:SetContentAlignment(4)
                settingTitle:SetPaintBackground(false)
                settingTitle:SetTextInset(16, 0)
                settingTitle.id = i
                settingTitle.settingName = name

                function settingTitle:Paint(w, h)
                    if but == self then
                        surface.SetDrawColor(stateOnR, stateOnG, stateOnB)
                    else
                        surface.SetDrawColor(stateOffR, stateOffG, stateOffB)
                    end

                    surface.DrawRect(8, 0, 2, h)
                end
                
                function settingTitle:DoClick()
                    settingSingle:Clear()
                    v[1](settingSingle, j[2], j[3], settingTitle)
                    if IsValid(but) then
                        but:SetTextColor(white50)
                    end
                    settingTitle:SetTextColor(stateOn)
                    but = settingTitle
                end

                if oldID and i == oldID then
                    timer.Simple(0, function()
                        settingTitle:DoClick()
                    end)
                end

                childContainer:SetTall(settingTitle:GetTall() + childContainer:GetTall() + (i != 1 and 0 or marginVertical))

                if v[4] then
                    v[4](settingTitle, tableFill[name], j[3], j)
                end
            end
        end

        if !refresh and v[3] then
            local add = vgui.Create('DButton', p)
            add:Dock(RIGHT)
            add:SetText('+')
            add:SetFont('ashop_20_600')
            add:SetTextColor(white25)
            add:DockMargin(0, 0, marginVertical, 0)
            add:SetPaintBackground(false)
            add:SetMouseInputEnabled(true)

            // Not doing OnEnterd/exited since there also childs
            function add:Think()
                local b = (lbl:IsChildHovered() or lbl:IsHovered())
                add:SetTextColor(b and white25 or color_transparent)
            end

            function add:DoClick()
                v[3]()
            end
        end
    end

    for k, v in SortedPairs(tableFill) do
        local function cb()
            local lbl = vgui.Create("DLabel", settingContainer)
            lbl:SetFont('ashop_20_600')
            lbl:SetText(k)
            lbl:SetContentAlignment(4)
            lbl:Dock(TOP)
            lbl:SetTall(select(2, lbl:GetContentSize()))
            lbl:SetTextColor(white50)
            lbl:SetPaintBackground(false)
            lbl:DockMargin(0, marginVertical/2, 0, 0)
            lbl:SetContentAlignment(7)
            lbl:SetMouseInputEnabled(true)

            local realTall = select(2, lbl:GetContentSize())

            local p = vgui.Create('DButton', lbl)
            p:Dock(TOP)
            p:SetTall(realTall)
            p:SetText('')
            p:SetPaintBackground(false)
            lbl.p = p
        
            function p:DoClick()
                if lbl:GetTall() == realTall then
                    lbl:SizeTo(-1, select(2, lbl:ChildrenSize()) + realTall, 0.5, 0, 0.5)
                    lbl:SetTextColor(white)
                    lbl.deployed = true
                else
                    lbl:SetTextColor(white50)
                    lbl:SizeTo(-1, realTall, 0.5, 0, 0.5)
                    lbl.deployed = false
                end
            end

            // Ghetto trick for below
            function lbl:DoClick()
                p:DoClick()
            end

            if v[2] then
                local childContainer = vgui.Create("EditablePanel", lbl)
                childContainer:Dock(TOP)
                childContainer:SetTall(0)
                holder[k] = childContainer

                initChilds(childContainer, k, lbl, p)
            else
                function p:DoClick()
                    settingSingle:SetMouseInputEnabled(true)
                    settingSingle:Clear()
                    v[1](settingSingle)
                    if IsValid(but) then
                        but:SetTextColor(white50)
                    end
                    lbl:SetTextColor(stateOn)
                    but = lbl
                end
            end

            lbl.realtall = realTall
        end

        // This is a weird pattern, should think about that before
        if k == 'Logs' then
            CAMI.PlayerHasAccess(LocalPlayer(), 'ashop_logs', function(b, str)
                if b then
                    cb()
                end
            end)
        else
            cb()
        end
    end

    hook.Add("ashop_refreshSettingsUI", "ACoolUI", function(name)
        if !IsValid(self) then return end

        local lbl = holder[name]:GetParent()
        local id

        if (IsValid(but) and but.settingName == name) then
            id = but.id
        end

        holder[name]:Clear()

        initChilds(holder[name], name, lbl, lbl.p, id, true)

        if lbl.deployed then
            lbl:SetTall(select(2, lbl:ChildrenSize()) + lbl.realtall)
        end
    end)
end

derma.DefineControl( "AShop_ConfigDisplay", "", PANEL, "DPanel" )
]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_dcheckboxlabel.lua",[=[
local PANEL = {}

function PANEL:Init()
    self:SetMouseInputEnabled(true)
    self.state = false

    local p = vgui.Create("EditablePanel", self)
    p:Dock(LEFT)
    p:SetWide(16)
    p:SetMouseInputEnabled(false)

    self.Button = p

    local stateOn = ashop.GetColor('StateOn')
    local stateOff = ashop.GetColor('StateOff')

    p.Paint = function(_, w, h)
        draw.RoundedBox(4, 0, 0, w, h, self.state and stateOn or stateOff)
    end

    local l = vgui.Create("DLabel", self)
    l:SetFont('ashop_16')
    l:SetText('Un texte')
    l:DockMargin(ashop.GetFontHeight('ashop_16')/2, 0, 0, 0)
    l:Dock(FILL)
    l:SetMouseInputEnabled(false)
    l:SetTextColor(color_white)

    self.Label = l
end

function PANEL:SetValue( val )
	self.state = val
end

function PANEL:GetChecked()
	return self.state
end

function PANEL:Toggle()
    self:SetValue(!self:GetChecked())
    self:OnChange(self:GetChecked())
end

function PANEL:PerformLayout(w, h)
    self.Label:DockMargin(ashop.GetFontHeight(self.Label:GetFont())/2, 0, 0, 0)
    self.Button:SetWide(h)
end

function PANEL:SetTextColor( color )
	self.Label:SetTextColor( color )
end

function PANEL:SetText( text )
	self.Label:SetText( text )
end

function PANEL:SetFont( font )
	self.Label:SetFont( font )
    self.Label:DockMargin(ashop.GetFontHeight(font)/2, 0, 0, 0)
end

function PANEL:GetText()
	return self.Label:GetText()
end

function PANEL:Paint()
end

function PANEL:OnChange( bVal )
end

function PANEL:OnMousePressed()
    self:DoClick()
end

function PANEL:DoClick()
    self:Toggle()
end

derma.DefineControl( "AShop_DCheckBoxLabel", "", PANEL, "EditablePanel" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_dcombobox.lua",[=[
local PANEL = {}

Derma_Hook( PANEL, "Paint", "Paint", "ComboBox" )

Derma_Install_Convar_Functions( PANEL )

AccessorFunc( PANEL, "m_bDoSort", "SortItems", FORCE_BOOL )

function PANEL:Init()

	self.DropButton = vgui.Create( "DPanel", self )
	self.DropButton.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "ComboDownArrow", panel, w, h ) end
	self.DropButton:SetMouseInputEnabled( false )
	self.DropButton.ComboBox = self

	self:SetTall( 22 )
	self:Clear()

	self:SetContentAlignment( 4 )
	self:SetTextInset( 8, 0 )
	self:SetIsMenu( true )
	self:SetSortItems( true )
	self:SetTextColor(ashop.GetColor('White'))
	self:SetFont('ashop_14')
	self:SetTall(ashop.GetFontHeight(self:GetFont()) * 1.5)
end

local focusColor = ashop.GetColor('Grad1_0')
local lockedColor = ashop.GetColor('Grad1_1')

function PANEL:Paint( w, h )
	local c = focusColor
	
	if ( self:GetDisabled() ) then
		c = lockedColor
	end
	draw.RoundedBox(ashop.Config.round/2, 0, 0, w, h, c)
end

function PANEL:Clear()

	self:SetText( "" )
	self.Choices = {}
	self.Data = {}
	self.ChoiceIcons = {}
	self.Spacers = {}
	self.selected = nil

	if ( self.Menu ) then
		self.Menu:Remove()
		self.Menu = nil
	end

end

function PANEL:GetOptionText( id )

	return self.Choices[ id ]

end

function PANEL:GetOptionData( id )

	return self.Data[ id ]

end

function PANEL:GetOptionTextByData( data )

	for id, dat in pairs( self.Data ) do
		if ( dat == data ) then
			return self:GetOptionText( id )
		end
	end

	-- Try interpreting it as a number
	for id, dat in pairs( self.Data ) do
		if ( dat == tonumber( data ) ) then
			return self:GetOptionText( id )
		end
	end

	-- In case we fail
	return data

end

function PANEL:PerformLayout()

	self.DropButton:SetSize( 15, 15 )
	self.DropButton:AlignRight( 4 )
	self.DropButton:CenterVertical()

	-- Make sure the text color is updated
	DButton.PerformLayout( self, w, h )

end

function PANEL:ChooseOption( value, index )

	if ( self.Menu ) then
		self.Menu:Remove()
		self.Menu = nil
	end

	self:SetText( value )

	-- This should really be the here, but it is too late now and convar changes are handled differently by different child elements
	--self:ConVarChanged( self.Data[ index ] )

	self.selected = index
	self:OnSelect( index, value, self.Data[ index ] )

end

function PANEL:ChooseOptionID( index )

	local value = self:GetOptionText( index )
	self:ChooseOption( value, index )

end

function PANEL:GetSelectedID()

	return self.selected

end

function PANEL:GetSelected()

	if ( !self.selected ) then return end

	return self:GetOptionText( self.selected ), self:GetOptionData( self.selected )

end

function PANEL:OnSelect( index, value, data )

	-- For override

end

function PANEL:OnMenuOpened( menu )

	-- For override

end

function PANEL:AddSpacer()

	self.Spacers[ #self.Choices ] = true

end

function PANEL:AddChoice( value, data, select, icon )

	local i = table.insert( self.Choices, value )

	if ( data ) then
		self.Data[ i ] = data
	end
	
	if ( icon ) then
		self.ChoiceIcons[ i ] = icon
	end

	if ( select ) then

		self:ChooseOption( value, i )

	end

	return i

end

function PANEL:IsMenuOpen()

	return IsValid( self.Menu ) && self.Menu:IsVisible()

end

function PANEL:OpenMenu( pControlOpener )

	if ( pControlOpener && pControlOpener == self.TextEntry ) then
		return
	end

	-- Don't do anything if there aren't any options..
	if ( #self.Choices == 0 ) then return end

	-- If the menu still exists and hasn't been deleted
	-- then just close it and don't open a new one.
	if ( IsValid( self.Menu ) ) then
		self.Menu:Remove()
		self.Menu = nil
	end

	-- If we have a modal parent at some level, we gotta parent to that or our menu items are not gonna be selectable
	local parent = self
	while ( IsValid( parent ) && !parent:IsModal() ) do
		parent = parent:GetParent()
	end
	if ( !IsValid( parent ) ) then parent = self end

	self.Menu = DermaMenu( false, parent )

	if ( self:GetSortItems() ) then
		local sorted = {}
		for k, v in pairs( self.Choices ) do
			local val = tostring( v ) --tonumber( v ) || v -- This would make nicer number sorting, but SortedPairsByMemberValue doesn't seem to like number-string mixing
			if ( string.len( val ) > 1 && !tonumber( val ) && val:StartWith( "#" ) ) then val = language.GetPhrase( val:sub( 2 ) ) end
			table.insert( sorted, { id = k, data = v, label = val } )
		end
		for k, v in SortedPairsByMemberValue( sorted, "label" ) do
			local option = self.Menu:AddOption( v.data, function() self:ChooseOption( v.data, v.id ) end )
			if ( self.ChoiceIcons[ v.id ] ) then
				option:SetIcon( self.ChoiceIcons[ v.id ] )
			end
			if ( self.Spacers[ v.id ] ) then
				self.Menu:AddSpacer()
			end
		end
	else
		for k, v in pairs( self.Choices ) do
			local option = self.Menu:AddOption( v, function() self:ChooseOption( v, k ) end )
			if ( self.ChoiceIcons[ k ] ) then
				option:SetIcon( self.ChoiceIcons[ k ] )
			end
			if ( self.Spacers[ k ] ) then
				self.Menu:AddSpacer()
			end
		end
	end

	local x, y = self:LocalToScreen( 0, self:GetTall() )

	self.Menu:SetMinimumWidth( self:GetWide() )
	self.Menu:Open( x, y, false, self )

	self:OnMenuOpened( self.Menu )

end

function PANEL:CloseMenu()

	if ( IsValid( self.Menu ) ) then
		self.Menu:Remove()
	end

end

-- This really should use a convar change hook
function PANEL:CheckConVarChanges()

	if ( !self.m_strConVar ) then return end

	local strValue = GetConVarString( self.m_strConVar )
	if ( self.m_strConVarValue == strValue ) then return end

	self.m_strConVarValue = strValue

	self:SetValue( self:GetOptionTextByData( self.m_strConVarValue ) )

end

function PANEL:Think()

	self:CheckConVarChanges()

end

function PANEL:SetValue( strValue )

	self:SetText( strValue )

end

function PANEL:DoClick()

	if ( self:IsMenuOpen() ) then
		return self:CloseMenu()
	end

	self:OpenMenu()

end

derma.DefineControl( "AShop_DComboBox", "A simple TextEntry control", PANEL, "DButton" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_dmenu.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "m_bBorder",			"DrawBorder" )
AccessorFunc( PANEL, "m_bDeleteSelf",		"DeleteSelf" )
AccessorFunc( PANEL, "m_iMinimumWidth",		"MinimumWidth" )
AccessorFunc( PANEL, "m_bDrawColumn",		"DrawColumn" )
AccessorFunc( PANEL, "m_iMaxHeight",		"MaxHeight" )

AccessorFunc( PANEL, "m_pOpenSubMenu",		"OpenSubMenu" )

function PANEL:Init()

	self:SetIsMenu( true )
	self:SetDrawBorder( true )
	self:SetPaintBackground( true )
	self:SetMinimumWidth( 100 )
	self:SetDrawOnTop( true )
	self:SetMaxHeight( ScrH() * 0.9 )
	self:SetDeleteSelf( true )

	self:SetPadding( 0 )

	-- Automatically remove this panel when menus are to be closed
	RegisterDermaMenuForClose( self )
    self:DockPadding(5, 5, 5, 5)

end

function PANEL:AddPanel( pnl )

	self:AddItem( pnl )
	pnl.ParentMenu = self

end

function PANEL:AddOption( strText, funcFunction )
	local pnl = vgui.Create( "Ashop_DMenuOption", self )
	pnl:SetMenu( self )
	pnl:SetText( strText )
	if ( funcFunction ) then pnl.DoClick = funcFunction end

    pnl:SetTextInset(10, 0)

	self:AddPanel( pnl )
	
	return pnl

end

function PANEL:AddCVar( strText, convar, on, off, funcFunction )

	local pnl = vgui.Create( "DMenuOptionCVar", self )
	pnl:SetMenu( self )
	pnl:SetText( strText )
	if ( funcFunction ) then pnl.DoClick = funcFunction end

	pnl:SetConVar( convar )
	pnl:SetValueOn( on )
	pnl:SetValueOff( off )

	self:AddPanel( pnl )

	return pnl

end

function PANEL:AddSpacer( strText, funcFunction )

	local pnl = vgui.Create( "DPanel", self )
	pnl.Paint = function( p, w, h )
		derma.SkinHook( "Paint", "MenuSpacer", p, w, h )
	end

	pnl:SetTall( 1 )
	self:AddPanel( pnl )

	return pnl

end

function PANEL:AddSubMenu( strText, funcFunction )

	local pnl = vgui.Create( "Ashop_DMenuOption", self )
	local SubMenu = pnl:AddSubMenu( strText, funcFunction )

	pnl:SetText( strText )
	if ( funcFunction ) then pnl.DoClick = funcFunction end

	self:AddPanel( pnl )

	return SubMenu, pnl

end

function PANEL:Hide()

	local openmenu = self:GetOpenSubMenu()
	if ( openmenu ) then
		openmenu:Hide()
	end

	self:SetVisible( false )
	self:SetOpenSubMenu( nil )

end

function PANEL:OpenSubMenu( item, menu )

	-- Do we already have a menu open?
	local openmenu = self:GetOpenSubMenu()
	if ( IsValid( openmenu ) && openmenu:IsVisible() ) then

		-- Don't open it again!
		if ( menu && openmenu == menu ) then return end

		-- Close it!
		self:CloseSubMenu( openmenu )

	end

	if ( !IsValid( menu ) ) then return end

	local x, y = item:LocalToScreen( self:GetWide(), 0 )
	menu:Open( x - 3, y, false, item )

	self:SetOpenSubMenu( menu )

end

function PANEL:CloseSubMenu( menu )

	menu:Hide()
	self:SetOpenSubMenu( nil )

end

local bg = ashop.GetColor("StateOff")
function PANEL:Paint( w, h )
	if ( !self:GetPaintBackground() ) then return end

	draw.RoundedBox(4, 0, 0, w, h, bg)
	return true
end

function PANEL:ChildCount()
	return #self:GetCanvas():GetChildren()
end

function PANEL:GetChild( num )
	return self:GetCanvas():GetChildren()[ num ]
end

function PANEL:PerformLayout( w, h )

	local w = self:GetMinimumWidth()

	-- Find the widest one
	for k, pnl in ipairs( self:GetCanvas():GetChildren() ) do

		pnl:InvalidateLayout( true )
		w = math.max( w, pnl:GetWide() )

	end

	self:SetWide( w )

	local y = 0 -- for padding

	for k, pnl in ipairs( self:GetCanvas():GetChildren() ) do

		pnl:SetWide( w )
		pnl:SetPos( 0, y )
		pnl:InvalidateLayout( true )

		y = y + pnl:GetTall()

	end

	y = math.min( y, self:GetMaxHeight() )

	self:SetTall( y )

	derma.SkinHook( "Layout", "Menu", self )

	DScrollPanel.PerformLayout( self, w, h )

end

--[[---------------------------------------------------------
	Open - Opens the menu.
	x and y are optional, if they're not provided the menu
		will appear at the cursor.
-----------------------------------------------------------]]
function PANEL:Open( x, y, skipanimation, ownerpanel )

	RegisterDermaMenuForClose( self )

	local maunal = x && y

	x = x or gui.MouseX()
	y = y or gui.MouseY()

	local OwnerHeight = 0
	local OwnerWidth = 0

	if ( ownerpanel ) then
		OwnerWidth, OwnerHeight = ownerpanel:GetSize()
	end

	self:InvalidateLayout( true )

	local w = self:GetWide()
	local h = self:GetTall()

	self:SetSize( w, h )

	if ( y + h > ScrH() ) then y = ( ( maunal && ScrH() ) or ( y + OwnerHeight ) ) - h end
	if ( x + w > ScrW() ) then x = ( ( maunal && ScrW() ) or x ) - w end
	if ( y < 1 ) then y = 1 end
	if ( x < 1 ) then x = 1 end

	local p = self:GetParent()
	if ( IsValid( p ) && p:IsModal() ) then
		-- Can't popup while we are parented to a modal panel
		-- We will end up behind the modal panel in that case

		x, y = p:ScreenToLocal( x, y )

		-- We have to reclamp the values
		if ( y + h > p:GetTall() ) then y = p:GetTall() - h end
		if ( x + w > p:GetWide() ) then x = p:GetWide() - w end
		if ( y < 1 ) then y = 1 end
		if ( x < 1 ) then x = 1 end

		self:SetPos( x, y )
	else
		self:SetPos( x, y )

		-- Popup!
		self:MakePopup()
	end

	-- Make sure it's visible!
	self:SetVisible( true )

	-- Keep the mouse active while the menu is visible.
	self:SetKeyboardInputEnabled( false )

end

--
-- Called by DMenuOption
--
function PANEL:OptionSelectedInternal( option )

	self:OptionSelected( option, option:GetText() )

end

function PANEL:OptionSelected( option, text )

	-- For override

end

function PANEL:ClearHighlights()

	for k, pnl in ipairs( self:GetCanvas():GetChildren() ) do
		pnl.Highlight = nil
	end

end

function PANEL:HighlightItem( item )

	for k, pnl in ipairs( self:GetCanvas():GetChildren() ) do
		if ( pnl == item ) then
			pnl.Highlight = true
		end
	end

end

function PANEL:GenerateExample( ClassName, PropertySheet, Width, Height )

	local MenuItemSelected = function()
		Derma_Message( "Choosing a menu item worked!" )
	end

	local ctrl = vgui.Create( "Button" )
	ctrl:SetText( "Test Me!" )
	ctrl.DoClick = function()
		local menu = DermaMenu()

		menu:AddOption( "Option One", MenuItemSelected )
		menu:AddOption( "Option 2", MenuItemSelected )

		local submenu = menu:AddSubMenu( "Option Free" )
		submenu:AddOption( "Submenu 1", MenuItemSelected )
		submenu:AddOption( "Submenu 2", MenuItemSelected )

		menu:AddOption( "Option For", MenuItemSelected )

		menu:Open()
	end

	PropertySheet:AddSheet( ClassName, ctrl, nil, true, true )

end

derma.DefineControl( "AShop_DMenu", "A Menu", PANEL, "DScrollPanel" )
]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_dmenuoption.lua",[=[

local PANEL = {}

AccessorFunc( PANEL, "m_pMenu", "Menu" )
AccessorFunc( PANEL, "m_bChecked", "Checked" )
AccessorFunc( PANEL, "m_bCheckable", "IsCheckable" )

function PANEL:Init()

	self:SetContentAlignment( 4 )
	self:SetTextInset( 32, 0 ) -- Room for icon on left
	self:SetChecked( false )

	self:SetFont("ashop_12")
	self:SetTextColor(ashop.GetColor('White'))
end

function PANEL:GetRadio() return false end
function PANEL:SetRadio() end

function PANEL:SetSubMenu( menu )

	self.SubMenu = menu

	if ( !IsValid( self.SubMenuArrow ) ) then

		self.SubMenuArrow = vgui.Create( "DPanel", self )
		self.SubMenuArrow.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "MenuRightArrow", panel, w, h ) end

	end

end

function PANEL:AddSubMenu()

	local SubMenu = DermaMenu( true, self )
	SubMenu:SetVisible( false )
	SubMenu:SetParent( self )

	self:SetSubMenu( SubMenu )

	return SubMenu

end

function PANEL:OnCursorEntered()

	if ( IsValid( self.ParentMenu ) ) then
		self.ParentMenu:OpenSubMenu( self, self.SubMenu )
		return
	end

	self:GetParent():OpenSubMenu( self, self.SubMenu )

end

function PANEL:OnCursorExited()
end

function PANEL:Paint( w, h )

	derma.SkinHook( "Paint", "MenuOption", self, w, h )

	--
	-- Draw the button text
	--
	return false

end

function PANEL:OnMousePressed( mousecode )

	self.m_MenuClicking = true

	DButton.OnMousePressed( self, mousecode )

end

function PANEL:OnMouseReleased( mousecode )

	DButton.OnMouseReleased( self, mousecode )

	if ( self.m_MenuClicking && mousecode == MOUSE_LEFT ) then

		self.m_MenuClicking = false
		CloseDermaMenus()

	end

end

function PANEL:DoRightClick()

	if ( self:GetIsCheckable() ) then
		self:ToggleCheck()
	end

end

function PANEL:DoClickInternal()

	if ( self:GetIsCheckable() ) then
		self:ToggleCheck()
	end

	if ( self.m_pMenu ) then

		self.m_pMenu:OptionSelectedInternal( self )

	end

end

function PANEL:ToggleCheck()

	self:SetChecked( !self:GetChecked() )
	self:OnChecked( self:GetChecked() )

end

function PANEL:OnChecked( b )
end

function PANEL:PerformLayout( w, h )

	self:SizeToContents()
	self:SetWide( self:GetWide() + 30 )

	local w = math.max( self:GetParent():GetWide(), self:GetWide() )

	self:SetSize( w, 22 )

	if ( IsValid( self.SubMenuArrow ) ) then

		self.SubMenuArrow:SetSize( 15, 15 )
		self.SubMenuArrow:CenterVertical()
		self.SubMenuArrow:AlignRight( 4 )

	end

	DButton.PerformLayout( self, w, h )

end

function PANEL:GenerateExample()

	-- Do nothing!

end

derma.DefineControl( "Ashop_DMenuOption", "Menu Option Line", PANEL, "DButton" )
]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_dtextentry.lua",[=[

local PANEL = {}

local strAllowedNumericCharacters = "1234567890.-"

AccessorFunc( PANEL, "m_bAllowEnter", "EnterAllowed", FORCE_BOOL )
AccessorFunc( PANEL, "m_bUpdateOnType", "UpdateOnType", FORCE_BOOL ) -- Update the convar as we type
AccessorFunc( PANEL, "m_bNumeric", "Numeric", FORCE_BOOL )
AccessorFunc( PANEL, "m_bHistory", "HistoryEnabled", FORCE_BOOL )
AccessorFunc( PANEL, "m_bDisableTabbing", "TabbingDisabled", FORCE_BOOL )

AccessorFunc( PANEL, "m_FontName", "Font" )
AccessorFunc( PANEL, "m_bBorder", "DrawBorder" )
AccessorFunc( PANEL, "m_bBackground", "PaintBackground" )
AccessorFunc( PANEL, "m_bBackground", "DrawBackground" ) -- Deprecated

AccessorFunc( PANEL, "m_colText", "TextColor" )
AccessorFunc( PANEL, "m_colHighlight", "HighlightColor" )
AccessorFunc( PANEL, "m_colCursor", "CursorColor" )

AccessorFunc( PANEL, "m_colPlaceholder", "PlaceholderColor" )
AccessorFunc( PANEL, "m_txtPlaceholder", "PlaceholderText" )

Derma_Install_Convar_Functions( PANEL )

function PANEL:Init()

	self:SetHistoryEnabled( false )
	self.History = {}
	self.HistoryPos = 0

	--
	-- We're going to draw these ourselves in
	-- the skin system - so disable them here.
	-- This will leave it only drawing text.
	--
	self:SetPaintBorderEnabled( false )
	self:SetPaintBackgroundEnabled( false )

	--
	-- These are Lua side commands
	-- Defined above using AccessorFunc
	--
	self:SetDrawBorder( true )
	self:SetPaintBackground( true )
	self:SetEnterAllowed( true )
	self:SetUpdateOnType( false )
	self:SetNumeric( false )
	self:SetAllowNonAsciiCharacters( true )

	-- Nicer default height
	self:SetTall( 20 )

	-- Clear keyboard focus when we click away
	self.m_bLoseFocusOnClickAway = true

	-- Beam Me Up Scotty
	self:SetCursor( "beam" )

	self:SetFont( "ashop_12" )
    self:SetDrawLanguageID(false)
    self:SetDrawLanguageIDAtLeft(false)
	self:SetHighlightColor(ashop.GetColor('StateOn'))
	self:SetCursorColor(ashop.GetColor('White'))

end

local focusOutline = ashop.GetColor('StateOn')
local normalOutline = ashop.GetColor('StateOff')
local lockedOutline = ashop.GetColor('StateOff')

local focusColor = ashop.GetColor('Grad1_0')
local normalColor = focusColor
local lockedColor = ashop.GetColor('Grad1_1')

function PANEL:Paint( w, h )
	if self:HasFocus() then
		draw.RoundedBox(ashop.Config.round/2, 0, 0, w, h, self.focusOutline or focusOutline)
		draw.RoundedBox(ashop.Config.round/2, 1, 1, w-2, h-2, self.focusColor or focusColor)
	elseif self:GetDisabled() then
		draw.RoundedBox(ashop.Config.round/2, 0, 0, w, h, lockedOutline)
		draw.RoundedBox(ashop.Config.round/2, 1, 1, w-2, h-2, lockedColor)
	else
		draw.RoundedBox(ashop.Config.round/2, 0, 0, w, h, self.normalOutline or normalOutline)
		draw.RoundedBox(ashop.Config.round/2, 1, 1, w-2, h-2, self.normalColor or normalColor)
	end
    local panel = self
    
    -- Hack on a hack, but this produces the most close appearance to what it will actually look if text was actually there
    if ( panel.GetPlaceholderText && panel.GetPlaceholderColor && panel:GetPlaceholderText() && panel:GetPlaceholderText():Trim() != "" && panel:GetPlaceholderColor() && ( !panel:GetText() || panel:GetText() == "" ) ) then
        local oldText = panel:GetText()
        
        local str = panel:GetPlaceholderText()
        if ( str:StartWith( "#" ) ) then str = str:sub( 2 ) end
        str = language.GetPhrase( str )
        
        panel:SetText( str )
        panel:DrawTextEntryText( panel:GetPlaceholderColor(), panel:GetHighlightColor(), panel:GetCursorColor() )
        panel:SetText( oldText )
        
        return
    end
    
    panel:DrawTextEntryText( panel:GetTextColor(), panel:GetHighlightColor(), panel:GetCursorColor() )
    
	return false
end

derma.DefineControl( "AShop_DTextEntry", "A simple TextEntry control", PANEL, "DTextEntry" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_entry.lua",[=[
local c = ashop.GetColor('entryColor')
local r = ashop.Config.round

local stateOn2 = ashop.GetColor('StateOn')
local stateOn2R, stateOn2G, stateOn2B = stateOn2:Unpack()

local stateOn = ashop.GetColor('StateOff')
local stateOnR, stateOnG, stateOnB = stateOn:Unpack()

local stateOff = ashop.GetColor('Grad1_0')
local stateOffR, stateOffG, stateOffB = stateOff:Unpack()

local invalidClr = ashop.GetColor('badInput')
local invalidClrBg = ashop.GetColor('badInputBg')

local PANEL = {}

function PANEL:Init()
end

function PANEL:IsRequired(b)
    self.isRequired = b

    self.options = self.options or {}
    self.options.required = b
    return self
end

function PANEL:GetRequired()
    return self.isRequired
end

function PANEL:ValidInput()
    local good, msg = ashop.VerifyInput(self.currentValue, self.type,
        self.options)

    self.invalidAlert = msg

    if msg then
        self.errDisplayer:SetText(msg)
        self.errDisplayer:SetWide(self.errDisplayer:GetContentSize() + ashop.GetSize(20))
    else
        self.errDisplayer:SetWide(0)
    end

    return good
end

local function getDaysInMonth(month, year)
    local isLeapYear = !((year % 4) or ((year % 100 == 0) and (year % 400 != 0))) and 1 or 0
    return 31 - ((month == 2) and (3 - isLeapYear) or ((month - 1) % 7 % 2))
end

function PANEL:SetInput(name, type, currentInput, options)
    self:InvalidateLayout(true)
    self:InvalidateParent(true)

    options = options or {}
    local m = ashop.GetSize(16)
    self:DockPadding(m, m, m, m)
    self.type = type

    self.options = options

    local bonusPanelName = vgui.Create("DLabel", self)
    bonusPanelName:Dock(TOP)
    bonusPanelName:DockMargin(0, 0, 0, m/2)
    bonusPanelName:SetText(name .. (self.isRequired and "*" or ""))
    bonusPanelName:SetFont("ashop_14_600")
    bonusPanelName:SetMouseInputEnabled(true)
    bonusPanelName:SetKeyboardInputEnabled(true)
    bonusPanelName:SetTall(select(2, bonusPanelName:GetContentSize()) * 1.5)
    bonusPanelName:SetContentAlignment(4)
    bonusPanelName:SetTextColor(color_white)

    local inputContainer = vgui.Create('EditablePanel', self)
    inputContainer:Dock(TOP)
    inputContainer:SetTall(0)

    local buttonsContainer = vgui.Create("EditablePanel", bonusPanelName)
    buttonsContainer:Dock(TOP)
    buttonsContainer:SetTall(bonusPanelName:GetTall())
    local saveButton, nullButton

    if !options.locked and !options.hideSave then
        saveButton = vgui.Create('DButton', buttonsContainer)
        saveButton:Dock(RIGHT)
        saveButton:SetText(ashop.L('Save'))
        saveButton:SetFont('ashop_14')
        saveButton:SetPaintBackground(false)
        saveButton:SetWide(saveButton:GetContentSize() + ashop.GetSize(20))
        saveButton:SetTextColor(color_white)
        //ashop.ui.WhiteHover(saveButton, 40)
        
        saveButton.DoClick = function()
            if !self.OnSave then return end
            if IsValid(nullButton) and !nullButton.toggled then
                self:OnSave()
            else
                self:OnSave(self.currentValue)
            end
        end
        
        function saveButton:Paint(w, h)
            draw.RoundedBox(4, 0, 0, w, h, self:IsHovered() and stateOn2 or stateOn)
        end
    end

    if (!options or !options.required) and !self:GetRequired() then
        nullButton = vgui.Create('DButton', buttonsContainer)
        nullButton:Dock(RIGHT)
        nullButton:SetText('')
        nullButton:SetFont('ashop_14')
        nullButton:SetPaintBackground(false)
        nullButton:SetWide(buttonsContainer:GetTall())
        nullButton:SetTextColor(color_white)
        nullButton:DockMargin(0, 0, m/2, 0)
        nullButton.toggled = tobool(currentInput)
        nullButton.oldHeight = 0

        nullButton.DoClick = function(s)
            local curHeight = inputContainer:GetTall()
            inputContainer:SetTall(s.oldHeight)
            s.oldHeight = curHeight
            s.toggled = !s.toggled

            if !s.toggled then
                self:OnValueChanged()
            else
                if istable(self.currentValue) then
                    self:OnValueChanged(unpack(self.currentValue))
                else
                    self:OnValueChanged(self.currentValue)
                end
            end
            self:SetTall(self:GetTall() + (inputContainer:GetTall() - s.oldHeight))
        end

        function nullButton:Paint(w, h)
            draw.RoundedBox(4, 0, 0, w, h, self.toggled and stateOn2 or stateOn)
        end

        self.nullButton = nullButton
    end

    local errDisplayer = vgui.Create('DButton', buttonsContainer)
    errDisplayer:Dock(RIGHT)
    errDisplayer:DockMargin(0, 0, m/2, 0)
    errDisplayer:SetWide(0)
    errDisplayer:SetFont("ashop_14")
    errDisplayer:SetTextColor(color_white)
    self.errDisplayer = errDisplayer

    function errDisplayer:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, invalidClr)
    end

    // Hard one
    self.typeAct = type

    if type == 'DATE' then
        self.currentValue = currentInput

        inputContainer:SetTall(ashop.GetFontHeight('ashop_14') * 1.5)

        // Date
        local empty = vgui.Create("DButton", inputContainer)
        empty:SetText(ashop.L('Reset'))
        empty:SetFont('ashop_14')
        empty:SetWide(empty:GetContentSize() + ashop.GetSize(20))
        empty:SetTextColor(color_white)
        empty:Dock(RIGHT)
        empty:DockMargin(0, 0, 0, 0)

        function empty:Paint(w, h)
            draw.RoundedBox(4, 0, 0, w, h, self:IsHovered() and stateOn2 or stateOn)
        end

        local year = vgui.Create('AShop_DComboBox', inputContainer)
        year:Dock(RIGHT)
        year:SetSortItems(false)
        year:DockMargin(0, 0, m/2, 0)
        for i=0, 2 do year:AddChoice(2023 + i) end
        year:ChooseOptionID(1)

        local month = vgui.Create('AShop_DComboBox', inputContainer)
        month:Dock(RIGHT)
        month:SetSortItems(false)
        month:DockMargin(0, 0, m/2, 0)
        for i=1, 12 do month:AddChoice(i) end
        month:ChooseOptionID(1)

        local day = vgui.Create('AShop_DComboBox', inputContainer)
        day:Dock(RIGHT)
        day:SetSortItems(false)
        day:DockMargin(0, 0, m/2, 0)
        for i=1, getDaysInMonth(1, 2023) do day:AddChoice(i) end
        day:ChooseOptionID(1)

        // Hour
        local hour = vgui.Create('AShop_DComboBox', inputContainer)
        hour:Dock(RIGHT)
        hour:DockMargin(0, 0, m*2, 0)
        hour:SetSortItems(false)
        for i=0, 23 do hour:AddChoice(i) end

        local function refreshCurrentValue()
            self.currentValue = os.time({
                day = tonumber(day:GetValue()) or 1,
                hour = tonumber(hour:GetValue()) or 0,
                month = tonumber(month:GetValue()) or 1,
                year = tonumber(year:GetValue()) or 2023,
            })
        end

        function month:OnSelect()
            local days = getDaysInMonth(tonumber(month:GetValue()), tonumber(year:GetValue()))
            local daySelected = tonumber(day:GetValue())

            // Refresh it, anyway, since numbers would change
            if daySelected and daySelected > days then
                daySelected = days
            end

            day:Clear()

            for i = 1, days do
                day:AddChoice(i)
            end

            if daySelected then
                day:ChooseOptionID(daySelected)
            end

            refreshCurrentValue()
        end
        year.OnSelect = month.OnSelect

        function hour:OnSelect() refreshCurrentValue() end
        function day:OnSelect() refreshCurrentValue() end

        function empty:DoClick()
            day:SetValue('1')
            month:SetValue('1')
            year:SetValue('2023')
            hour:SetValue('1')
            self.currentValue = nil
        end

        if self.currentValue then
            local t = os.date("*t", self.currentValue)
            year:ChooseOptionID(t.year - 2023 + 1)
            month:ChooseOptionID(t.month)
            day:ChooseOptionID(t.day)

            hour:ChooseOptionID(t.hour + 1)
        end
    elseif type == 'LIST' then
        self.currentValue = currentInput or {}

        assert(options.listObjects, 'No listObjects for a LIST entry type')
        local l = vgui.Create("DListView", inputContainer)
        l:SetTall(draw.GetFontHeight('ashop_16_600') * 10)
        l:DockMargin(0, m/2, 0, 0)
        l:Dock(FILL)

        inputContainer:SetTall(inputContainer:GetTall() + l:GetTall())

        function l:Paint(w, h)
            surface.SetDrawColor(stateOffR, stateOffG, stateOffB)
            surface.DrawRect(0, 0, w, h)

            surface.SetDrawColor(stateOnR, stateOnG, stateOnB)
            surface.DrawOutlinedRect(0, 0, w, h)
        end

        local vbar = l.VBar
        ashop.ui.SkinScrollPanel(l)
        l.VBar.Enabled = false

        // This is so dumb
        function l:PerformLayout()
            local Wide = self:GetWide()
            local YPos = 0
        
            if ( IsValid( self.VBar ) ) then
                self.VBar:SetPos( self:GetWide() - 16, self:GetHeaderHeight() )
                self.VBar:SetSize( 4, self:GetTall() - self:GetHeaderHeight() )
                self.VBar:SetUp( self.VBar:GetTall() - self:GetHeaderHeight()*2, self.pnlCanvas:GetTall() - self:GetHeaderHeight() )
                YPos = self.VBar:GetOffset()
            end
        
            if ( self.m_bHideHeaders ) then
                self.pnlCanvas:SetPos( 0, YPos )
            else
                self.pnlCanvas:SetPos( 0, YPos + self:GetHeaderHeight() )
            end

            self.pnlCanvas:SetSize( Wide, self.pnlCanvas:GetTall() )

            self:FixColumnsLayout()

            if ( self:GetDirty() ) then
                self:SetDirty( false )
                local y = self:DataLayout()
                self.pnlCanvas:SetTall( y )
                self:InvalidateLayout( true )
            end
        end

        local clrw = ColorAlpha(color_white, 40)
        function vbar:Paint(w, h)
            draw.RoundedBox(2, w - 2, 8, 2, h-16, clrw)
        end

        local addButton = vgui.Create('DButton', buttonsContainer)
        addButton:Dock(RIGHT)
        addButton:SetText(ashop.L('AddNewValue'))
        addButton:SetFont('ashop_14')
        addButton:SetPaintBackground(false)
        addButton:SetWide(addButton:GetContentSize() + ashop.GetSize(20))
        addButton:DockMargin(m/2, 0, 0, 0)
        addButton:SetTextColor(color_white)
        //ashop.ui.WhiteHover(saveButton, 40)

        for k, v in pairs(options.listObjects) do
            local c = l:AddColumn(v[2])
            c.Header:SetPaintBackground(false)
            c.Header:SetTextColor(color_white)
            c.Header:SetFont('ashop_14')

            function c:Paint(w, h)
                surface.SetDrawColor(stateOnR, stateOnG, stateOnB)
                surface.DrawRect(0, 0, w, h)
            end
        end

        local s = self
        function l:OnRowRightClick(id, pnl)
            local menu = vgui.Create( "AShop_DMenu", pnl )

            menu:AddOption( ashop.L('RemoveThisValue'), function()
                //table.RemoveByValue(s.currentValue, realData)
                l:RemoveLine(id)
                table.remove(s.currentValue, id)
            end)

            menu:Open()
        end

        local function addToDListView(data)
            local postTreatment = {}

            for k, v in pairs(options.listObjects) do
                if !data[k] then
                    table.insert(postTreatment, "")
                else
                    if v[1] == "ITEMID" then
                        table.insert(postTreatment, ashop.items[data[k]].name)
                    else
                        table.insert(postTreatment, data[k])
                    end
                end
            end

            local p = l:AddLine(unpack(postTreatment))
            
            for k, v in ipairs(p.Columns) do
                v:SetTextColor(color_white)
            end
            p.realData = data
        end
        
        addButton.DoClick = function()
            local a = vgui.Create('AShop_Form', ashop.menu)
            a:SetTitle(ashop.L('AddNewValue'))
            a:Center()
            for k, v in ipairs(options.listObjects) do
                a:CreateEntry(v[3] == nil and true or v[3], v[2], v[1], v[4])
            end

            a.OnSend = function(_, ...)
                table.insert(self.currentValue, {...})
                addToDListView({...})
            end
        end
        
        function addButton:Paint(w, h)
            draw.RoundedBox(4, 0, 0, w, h, self:IsHovered() and stateOn2 or stateOn)
        end

        for k, v in pairs(self.currentValue) do
            addToDListView(v)
        end
    elseif type == TYPE_VECTOR or type == TYPE_ANGLE then
        if type == TYPE_VECTOR then
            assert(options.maxVar, "Missing maxVar for Vector input: " .. name)
        end

        local copyCurrentValue = (type == TYPE_ANGLE) and Angle(currentInput) or Vector(currentInput)
        self.currentValue = copyCurrentValue

        for i = 1, 3 do
            local container = vgui.Create("EditablePanel", inputContainer)
            container:Dock(TOP)
            container:DockMargin(0, 0, 0, i == 3 and 0 or m/4)

            local currentNumber = vgui.Create("DLabel", container)
            currentNumber:Dock(RIGHT)
            currentNumber:SetText("-00.000")
            currentNumber:SetFont('ashop_14')
            currentNumber:SetContentAlignment(6)
            currentNumber:SetWide(currentNumber:GetContentSize())
            currentNumber:DockMargin(m, 0, 0, 0)
            currentNumber:SetTextColor(color_white)

            local text = vgui.Create("DLabel", container)
            text:Dock(LEFT)
            text:SetFont('ashop_14')
            text:DockMargin(0, 0, m, 0)
            text:SetTextColor(color_white)

            if i == 1 then
                text:SetText('Axe X')
            elseif i == 2 then
                text:SetText('Axe Y')
            elseif i == 3 then
                text:SetText('Axe Z')
            end

            text:SetWide(text:GetContentSize())

            local slider = vgui.Create("AShop_DSlider", container)
            slider:Dock(FILL)

            local diff = options.maxVar - (options.minVar or -options.maxVar)

            currentNumber:SetText(math.Round(self.currentValue[i], 3))
            slider:SetSlideX((self.currentValue[i] - (options.minVar or -options.maxVar)) / diff)

            container:SetTall(select(2, text:GetContentSize()))
            inputContainer:SetTall(inputContainer:GetTall() + container:GetTall() + m/4)

            slider.OnValueChanged = function(_, x, y)
                local amt = (diff * x) + (options.minVar or -options.maxVar)
                self.currentValue = self.currentValue or self.currentValue
                self.currentValue[i] = amt

                currentNumber:SetText(math.Round(amt, (type == TYPE_VECTOR and 3 or 0)))
                self.wasEdited = true
                self:OnValueChanged(self.currentValue)
            end
        end
    elseif type == TYPE_COLOR then
        local copyCurrentValue = ColorAlpha((currentInput and Color(currentInput:Unpack()) or color_white), 255)

        self.currentValue = copyCurrentValue
        self:InvalidateParent(true)
        self:InvalidateLayout(true)
        inputContainer:InvalidateLayout(true)
        inputContainer:InvalidateParent(true)
        inputContainer:SetTall(inputContainer:GetTall() + ashop.GetFontHeight('ashop_14')*1.5)

        local sliderSize = self:GetWide()/6
        local holder = vgui.Create("EditablePanel", inputContainer)
        holder:Dock(RIGHT)
        holder:SetWide(sliderSize*3 + m*4)

        for k, v in ipairs({"r", "g", "b"}) do
            local container = vgui.Create("EditablePanel", holder)
            container:Dock(LEFT)
            container:SetWide(sliderSize)
            container:DockMargin(0, 0, m*2, 0)

            local text = vgui.Create("DLabel", container)
            text:Dock(LEFT)
            text:SetFont('ashop_14')
            text:DockMargin(0, 0, m/2, 0)
            text:SetText(string.upper(v))
            text:SetWide(text:GetContentSize())
            text:SetTextColor(color_white)

            local slider = vgui.Create("AShop_DSlider", container)
            slider:Dock(FILL)
            slider:SetSlideX(self.currentValue[v] / 255)

            slider.OnValueChanged = function(_, x, y)
                self.currentValue = self.currentValue
                self.currentValue[v] = 255 * x
                self.wasEdited = true
                self:OnValueChanged(self.currentValue)
            end

            slider.Paint = function(_, w, h)
                draw.RoundedBox(2, 0, h/2-2, w, 4, self.currentValue)
            end
        end
    elseif type == TYPE_STRING or string.find(type, 'UInt') or type == "FLOAT" then
        self.currentValue = TYPE_STRING != type and tonumber(currentInput) or currentInput

        inputContainer:SetTall(ashop.GetFontHeight('ashop_14') * 1.5)

        local t = vgui.Create('AShop_DTextEntry', inputContainer)
        t:Dock(((options.lineMultiplySize and options.lineMultiplySize > 1) or self.SmallVersion) and TOP or RIGHT)
        t:SetFont('ashop_14')
        t:SetTextColor(ashop.GetColor('White'))
        t:SetText(self.currentValue or "")
        t.boxcolor = stateOff
        t.outlineColor = stateOn
        t:SetNumeric(type != TYPE_STRING)
        t:SetMultiline(options.lineMultiplySize and options.lineMultiplySize > 1)
        t:SetContentAlignment(6)

        if options.locked then
            t:SetDisabled(true)
            t.boxcolor = ashop.GetColor('Grad1_1')
            t:SetEditable(false)
        end

        t.OnChange = function()
            local text = t:GetText() or ""

            if options.maxLength and string.len(text) > options.maxLength then
                t:SetText(self.currentValue or "")
                return
            end

            self.wasEdited = true
            self.currentValue = TYPE_STRING != type and (tonumber(text) or 0) or text
            self:OnValueChanged(self.currentValue)

            if !self:ValidInput() then
                t.normalOutline = invalidClr
                t.normalColor = invalidClrBg
                t.focusOutline = invalidClr
                t.focusColor = invalidClrBg
            else
                t.normalOutline = nil
                t.normalColor = nil
                t.focusOutline = nil
                t.focusColor = nil
            end
        end

        if options.lineMultiplySize then
            t:Dock(TOP)
            t:SetTall((options.lineMultiplySize + 1) * ashop.GetFontHeight('ashop_14'))
            inputContainer:SetTall(t:GetTall())
        else
            t:SetWide(ashop.GetSize(300))
        end
    elseif type == TYPE_BOOL then
        self.currentValue = currentInput or false

        local t

        if IsValid(nullButton) then
            t = nullButton
        else
            t = vgui.Create("DButton", buttonsContainer)
        end

        t.toggled = true

        t:Dock(RIGHT)
        t:SetWide(bonusPanelName:GetTall())
        t:SetText('')

        local stateOn = ashop.GetColor('StateOn')
        local stateOff = ashop.GetColor('StateOff')

        t.DoClick = function()
            self.currentValue = !self.currentValue
            self.wasEdited = true
            self:OnValueChanged(self.currentValue)
        end

        if options.locked then
            t:SetDisabled(true)
            stateOn = ashop.GetColor('premiumMoneyLogo')
            stateOff = ashop.GetColor('pink')
        end

        t.Paint = function (_, w, h)
            draw.RoundedBox(r/2, 0, 0, w, h, self.currentValue and stateOn or stateOff)
        end
    elseif type == "SELECT" or type == "ITEMID" then
        if type == "ITEMID" then
            options.selects = {}
            for k, v in pairs(ashop.items) do
                table.insert(options.selects, {v.name, k})
            end
        end

        assert(options and options.selects, "Missing select for Select Type entry: " .. name)
        self.currentValue = options.default or currentInput or (options.selects[1] and options.selects[1][2] or nil)
        inputContainer:SetTall(ashop.GetFontHeight('ashop_14') * 1.5)
        local t = vgui.Create("DComboBox", inputContainer)
        t:Dock(RIGHT)
        t:SetFont('ashop_14')
        t:SetTextColor(ashop.GetColor('White'))

        for k, v in pairs(options.selects) do
            if isnumber(k) and isnumber(currentInput) then
                t:AddChoice(v[1], v[2], options.default and v[2] == options.default or (!options.default and (k == 1 or k == currentInput)))
            else
                t:AddChoice(v[1], v[2], options.default and v[2] == options.default or (!options.default and (k == 1 or v[1] == currentInput)))
            end
        end

        t.OnSelect = function(_, index, value, data)
            self.currentValue = data
            self.wasEdited = true
            self:OnValueChanged(data, value)
        end

        if options.locked then
            t:SetDisabled(true)
            stateOn = ashop.GetColor('premiumMoneyLogo')
            stateOff = ashop.GetColor('pink')
        end

        t:SetWide(ashop.GetSize(200))

        t.Paint = function (_, w, h)
            draw.RoundedBox(r/2, 0, 0, w, h, self.currentValue and stateOn or stateOff)
        end
    end

    if self.SmallVersion then
        buttonsContainer:SetParent()
        buttonsContainer:SetParent(self)
    end

    self:InvalidateLayout(true)
    self:SizeToChildren(false, true)

    if IsValid(nullButton) and !nullButton.toggled then
        nullButton.oldHeight = inputContainer:GetTall()
        inputContainer:SetTall(0)
        self:SetTall(self:GetTall() + (inputContainer:GetTall() - nullButton.oldHeight))
    end

    return bonusPanel
end

function PANEL:Paint(w, h)
    if self:IsHovered() or self:IsChildHovered() then
        surface.SetDrawColor(stateOn2R, stateOn2G, stateOn2B)
        surface.DrawRect(0, 0, w, h)

        surface.SetDrawColor(self.boxcolor or c)
        surface.DrawRect(1, 1, w-2, h-2)
    end
end

function PANEL:GetValue()
    return self.currentValue
end

function PANEL:OnValueChanged()
end

local sepR, sepG, sepB = ashop.GetColor('Separator', 125):Unpack()
function PANEL:AddSeparator()
    local p = vgui.Create('EditablePanel', self:GetParent())
    p:Dock(TOP)
    p:SetTall(1)

    local m = ashop.GetSize(16)

    function p:Paint(w, h)
        surface.SetDrawColor(sepR, sepG, sepB)
        surface.DrawLine(m/2, 0, w - m/2, 0)
    end
end

derma.DefineControl( "AShop_Entry", "", PANEL, "EditablePanel" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_form.lua",[=[
local stateOff = ashop.GetColor('StateOff')
local white = ashop.GetColor('White')

local clr = ashop.GetColor('Grad1_1')
local r = ashop.Config.round
local c1R, c1G, c1B = ashop.GetColor('Grad1_0'):Unpack()
local c2R, c2G, c2B = ashop.GetColor('Grad1_1'):Unpack()
local grad = Material('akulla/gradient-d')

local PANEL = {}

function PANEL:Init()
    self:SetMouseInputEnabled(true)
    self:SetKeyboardInputEnabled(true)
end

function PANEL:CrossClose()
    self.buttons:Remove()

    local close = vgui.Create('DButton', self.title)
    close:Dock(RIGHT)
    close:SetFont('ashop_16_600')
    close:SetText('x')
    close:SetPaintBackground(false)
    close:SetTextColor(color_white)
    close:SetWide(self.title:GetTall())

    close.DoClick = function(s)
        self:Remove()
    end
end

function PANEL:Init()
    self:SetSize(ScrW()/2, ScrH()/2)
    local marginVertical = ashop.GetSize(20)
    self:DockPadding(marginVertical/2, marginVertical/2, marginVertical/2, marginVertical/2)
    
    local title = vgui.Create('DLabel', self)
    title:SetFont('ashop_14_600')
    title:SetTall(ashop.GetFontHeight('ashop_14_600'))
    title:Dock(TOP)
    title:SetContentAlignment(4)
    title:SetMouseInputEnabled(true)
    title:SetTextColor(color_white)
    self.title = title

    local top = ashop.GetFontHeight('ashop_14_600')
    local buttons = vgui.Create('EditablePanel', self)
    buttons:Dock(BOTTOM)
    buttons:SetTall(top * 1.5)
    buttons:DockMargin(0, marginVertical/2, 0, 0)
    self.buttons = buttons

    local cancel = vgui.Create("DButton", buttons)
    cancel:Dock(LEFT)
    cancel:SetFont('ashop_14_600')
    cancel:SetWide((self:GetWide() - marginVertical)/2 - marginVertical/4)
    cancel:SetText(ashop.L('Cancel'))
    cancel:SetTextColor(white)

    function cancel:Paint(w, h)
        draw.RoundedBox(r/2, 0, 0, w, h, stateOff)
    end

    local send = vgui.Create("DButton", buttons)
    send:Dock(RIGHT)
    send:SetFont('ashop_14_600')
    send:SetWide((self:GetWide() - marginVertical)/2 - marginVertical/4)
    send:SetText(ashop.L('Send'))
    send:SetTextColor(white)

    function send:Paint(w, h)
        draw.RoundedBox(r/2, 0, 0, w, h, stateOff)
    end

    local scroll = vgui.Create('DScrollPanel', self)
    scroll:Dock(FILL)

    send.DoClick = function()
        local keys = {}
        for k, v in ipairs(self.entries) do
            if !v or (!v.ValidInput) or (!v:ValidInput()) then
                return
            end

            if !IsValid(v.nullButton) or v.nullButton.toggled then
                keys[k] = v.currentValue
            end
        end

        self:OnSend(unpack(keys, 1, #self.entries))
        self:Remove()
    end

    cancel.DoClick = function()
        self:Remove()
    end

    ashop.ui.SkinScrollPanel(scroll)
    self.scroll = scroll
    self.entries = {}

    if IsValid(ashop.menu) then
        ashop.menu:PushFocus(self)
    end
end

function PANEL:OnRemove()
    if IsValid(ashop.menu) then
        ashop.menu:PopFocus()
    end
end

function PANEL:ClearAccept()
    self.buttons:Clear()
    local cancel = vgui.Create("DButton", self.buttons)
    cancel:Dock(FILL)
    cancel:SetFont('ashop_14_600')
    cancel:SetText(ashop.L('Cancel'))
    cancel:SetTextColor(white)

    function cancel:Paint(w, h)
        draw.RoundedBox(r/2, 0, 0, w, h, stateOff)
    end
end

function PANEL:OnSend(values)
end

function PANEL:CreateEntry(required, name, type, options, defaultValue)
    local c = vgui.Create('AShop_Entry', self.scroll)
    c:Dock(TOP)
    c:SetTall(0)
    c:DockMargin(0, ashop.GetSize(20), 0, 0)
    c:IsRequired(required)
    c:AddSeparator()

    options = options or {}

    if options.hideSave == nil then
        options.hideSave = true
    end

    if options.nullable == nil then
        options.nullable = !required
    end

    c:SetInput(name, type, defaultValue, options)
    c.boxcolor = ashop.GetColor('Grad2_0')

    table.insert(self.entries, c)

    self:InvalidateLayout( true )
    self:SizeToChildren(false, true)

    return c
end

function PANEL:Paint(w, h)
    draw.RoundedBox(r, 0, 0, w, h, clr)
end

function PANEL:SetTitle(t)
    self.title:SetText(t)
end

function PANEL:Paint(w, h)
    self.boxPoly = self.boxPoly or ashop.ui.RoundedBox(r, 0, 0, w, h)

    ashop.StartStencil()
        draw.NoTexture()
        surface.SetDrawColor(c1R, c1G, c1B)
        surface.DrawPoly(self.boxPoly)
    ashop.ReplaceStencil(1)
        surface.SetDrawColor(c2R, c2G, c2B)
        surface.SetMaterial(grad)
        surface.DrawTexturedRect(0, 0, w, h)
    ashop.EndStencil()
end

derma.DefineControl( "AShop_Form", "", PANEL, "EditablePanel" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_main.lua",[=[
local PANEL = {}

local r = ashop.Config.round
local grad = Material('akulla/gradient-d')
local c1R, c1G, c1B = ashop.GetColor('Grad1_0'):Unpack()
local c2R, c2G, c2B = ashop.GetColor('Grad1_1'):Unpack()

function PANEL:Init()
    local sideMargin = ashop.GetSize(64)
    local marginVertical = ashop.GetSize(20)

    self.formAlpha = 0

    self.notifications = {}
    self:MakePopup()
    self:SetSize(ashop.GetSize(1536), ashop.GetSize(864))
    self:Center()
    self:SetMouseInputEnabled(true)
    self:SetKeyboardInputEnabled(true)

    ashop.ui.QuitOnClick(self)

    local navbar = vgui.Create("AShop_Navbar", self)
    navbar:Dock(TOP)
    navbar:SetTall(ashop.GetSize(80))
    navbar:DockMargin(0, 0, sideMargin, 0)

    local separator = vgui.Create("DPanel", self)
    separator:SetTall(2)
    separator:Dock(TOP)
    separator:SetBackgroundColor(ashop.GetColor("Separator"))

    local rightPartVerticalMargin = ashop.GetSize(20)
    local container = vgui.Create("EditablePanel", self)
    container:DockMargin(sideMargin, rightPartVerticalMargin, sideMargin, rightPartVerticalMargin)
    container:Dock(FILL)

    local t = {}

    table.insert(t, {"Armes permanentes", function(p)

        net.Start("SBuy:StoreActions")
            net.WriteUInt(2, 8)
        net.SendToServer()

        local a = vgui.Create("EditablePanel", p)
        a:Dock(FILL)

        -- Inventaire d'armes perms en Lua (SBuy, opti_sunset_f1menu) : affiché
        -- quand la réponse à la demande ci-dessus arrive (cl_network.lua lance
        -- le hook). Le hook disparaît tout seul avec le panel.
        if SBuy and isfunction(SBuy.ShowWeaponMenu) then
            hook.Add("SBuy_WeaponsInventoryUpdated", a, function(self)
                if not istable(SBuy.tWeaponsInventory) then return end
                self:Clear()
                SBuy:ShowWeaponMenu(self)
            end)
        end

    end})

    -- Reroll (addon sunseteasy_ameliorations) : le même panneau Lua que dans le menu HTML
    if SunsetAmelio and SunsetAmelio.CreerPanneau then
        table.insert(t, {SunsetAmelio.NomOnglet or "Reroll", function(p)
            local a = SunsetAmelio.CreerPanneau(p)
            if IsValid(a) then a:Dock(FILL) end
        end})
    end

    for k, v in pairs(ashop.render) do

        if v.name == "Titre" then continue end

        table.insert(t, {v.name, function(p)
            local a = vgui.Create('AShop_ShopDisplay', p)
            a:Dock(FILL)
            a:Fill(k)
        end})

    end

    if (ashop.Config.fullEdit and ashop.Config.fullEdit[LocalPlayer():GetUserGroup()]) or LocalPlayer():IsSuperAdmin() then

        table.insert(t, {ashop.L('Actions'), function(p)
            local a = vgui.Create("AShop_ConfigDisplay", p)
            a:Dock(FILL)
            a:DockMargin(0, 0, 0, marginVertical)
            a:TableFill(ashop.UIUserOptions)
        end})

        table.insert(t, {ashop.L('Parameters'), function(p)
            local a = vgui.Create("AShop_ConfigDisplay", p)
            a:Dock(FILL)
            a:DockMargin(0, 0, 0, marginVertical)
            a:TableFill(ashop.UIOptions)
        end})

    end

    local pnls = navbar:Fill(t, container)
    local r = math.random(table.Count(ashop.render))

    pnls[r]:DoClick()
end

function PANEL:Paint(w, h)
    self.boxPoly = self.boxPoly or ashop.ui.RoundedBox(r, 0, 0, w, h)

    ashop.StartStencil()
        draw.NoTexture()
        surface.SetDrawColor(c1R, c1G, c1B)
        surface.DrawPoly(self.boxPoly)
    ashop.ReplaceStencil(1)
        surface.SetDrawColor(c2R, c2G, c2B)
        surface.SetMaterial(grad)
        surface.DrawTexturedRect(0, 0, w, h)
    ashop.EndStencil()
end

function PANEL:PushFocus(pnl)
    if !self.form then
        self.blockClicks = vgui.Create('EditablePanel', self)
        self.blockClicks:SetSize(self:GetSize())
        self.blockClicks:SetMouseInputEnabled(true)
        self.blockClicks:SetZPos(10)

        function self.blockClicks:Paint(w, h)
            draw.NoTexture()
            surface.SetDrawColor(0, 0, 0, math.ease.OutQuint(self:GetParent().formAlpha)*230)
            surface.DrawPoly(self:GetParent().boxPoly)

            render.ClearDepth(true)
        end

        self.form = util.Stack()
    else
        self.form:Top():SetMouseInputEnabled(false)
    end

    self.form:Push(pnl)
    pnl:SetZPos(self.form:Size() + 15)
end

function PANEL:PopFocus()
    --if not IsValid(self.form) then return end
    self.form:Pop()

    if self.form:Size() == 0 then
        self.form = nil
        self.blockClicks:Remove()
    else
        self.form:Top():SetMouseInputEnabled(true)
    end
end

local ft = FrameTime
function PANEL:PaintOver()
    if self.form then
        if self.formAlpha < 220 then
            local b = ft()
            self.formAlpha = math.min(self.formAlpha + b, 1)
        end
    else
        self.formAlpha = 0
    end

    self.notifications = self.notifications or {}
    if !table.IsEmpty(self.notifications) then
        for k, v in ipairs(self.notifications) do
            v:PaintManual()
        end
    end
end

function PANEL:OnRemove()
    net.Start('ashop_openUI')
    net.SendToServer()
end

derma.DefineControl( "AShop_Main", "", PANEL, "EditablePanel" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_navbar.lua",[=[
local PANEL = {}

local blurpleClr = ashop.GetColor('blurple')
local blurpleClrR, blurpleClrG, blurpleClrB = ashop.GetColor('blurple'):Unpack()
local bg = ashop.GetColor('Grad1_0')
local white = ashop.GetColor('White')

function PANEL:Init()
    local sH = ashop.GetSize(80)
    local rightPartVerticalMargin = ashop.GetSize(20)
    local moneyTextHorizontalMargin = ashop.GetSize(12)
    local moneyTextInnerHorizontalMargin = ashop.GetSize(10)

    local roundValue = ashop.Config.round
    local lp = LocalPlayer()

    // Left
    surface.SetFont("ashop_logo_top48")

    local s = string.char(65, 83, 104, 111, 112)
    local logoW = surface.GetTextSize(s)
    local logoPanel = vgui.Create("EditablePanel", self)
    logoPanel:Dock(LEFT)
    logoPanel:SetWide(logoW + 5)

    function logoPanel:Paint(w, h)
        // this is on purpose

        WasiedImgur:GetMaterial(SEchap.Config.Logo, function(mIcon)

            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(w/2 + 10, h/2, h/1.8, h/1.8, math.sin(CurTime()) * 20)

        end)

    end
    
    self.leftSpace = logoPanel:GetWide() * 2 + rightPartVerticalMargin

    // Right, avatar + money
    local close = vgui.Create("DButton", self)
    close:DockMargin(rightPartVerticalMargin/2, rightPartVerticalMargin, 0, rightPartVerticalMargin)
    close:SetWide(sH - rightPartVerticalMargin*2)
    close:Dock(RIGHT)
    close:SetText(":")
    close:SetFont("ashop_icon_20")
    close:SetTextColor(ColorAlpha(color_white, 60))

    local c = ashop.GetColor('Grad2_0')
    function close:Paint(w, h)
        draw.RoundedBox(roundValue, 0, 0, w, h, c)
    end

    function close:DoClick()
        self:GetParent():GetParent():Remove()
    end

    ashop.ui.WhiteHover(close, 30)

    // Right, avatar + money
    -- local avatar = vgui.Create("AShop_RoundedAvatar", self)
    -- avatar:DockMargin(rightPartVerticalMargin, rightPartVerticalMargin, 0, rightPartVerticalMargin)
    -- avatar:SetWide(sH - rightPartVerticalMargin*2)
    -- avatar:Dock(RIGHT)

    // Loop, so I make the 2 panels at the same moment
    local moneyObjects = {}
    for k, v in ipairs({
        {
            ashop.GetColor('pink'),
            ashop.GetColor('premiumMoneyLogo'),
            lp:ashopMoneyGet(true),
            "!",
        }
    }) do
        surface.SetFont('ashop_16')
        local tW, tH = surface.GetTextSize(v[3])
        local font = 'ashop_icon_20'

        surface.SetFont(font)
        local iW, iH = surface.GetTextSize(v[4])

        local m = vgui.Create("EditablePanel", self)
        m:Dock(RIGHT)
        m:DockMargin(rightPartVerticalMargin/2, rightPartVerticalMargin, 0, rightPartVerticalMargin)
        m:DockPadding(moneyTextHorizontalMargin, 0, moneyTextHorizontalMargin, 0)

        m.minWide = iW + moneyTextHorizontalMargin*2 + moneyTextInnerHorizontalMargin
        m:SetWide(tW + m.minWide)
        moneyObjects[k] = m

        function m:Paint(w, h)
            draw.RoundedBox(roundValue, 0, 0, w, h, v[1])
        end

        local logo = vgui.Create("DLabel", m)
        logo:Dock(LEFT)
        logo:SetFont(font)
        logo:SetText(v[4])
        logo:SetTextColor(v[2])
        logo:SetWide(iW)

        local text = vgui.Create("DLabel", m)
        text:Dock(FILL)
        text:SetFont('ashop_16')
        text:SetText(v[3])
        text:SetTextColor(white)
        text:SetContentAlignment(6)
        m.moneyText = text

        self['moneyPanel_' .. k] = m
    end

    local store = vgui.Create("DButton", self)
    store:DockMargin(rightPartVerticalMargin, rightPartVerticalMargin, 0, rightPartVerticalMargin)
    store:SetWide(sH*2)
    store:Dock(RIGHT)
    store:SetText("")
    function store:Paint(w, h)
        draw.RoundedBox(roundValue, 0, 0, w, h, Color(231, 121, 7))
        draw.SimpleText("Acheter des suncoins", "ashop_16_600", w/2, h/2, color_black, 1, 1)
    end
    function store:DoClick()
        gui.OpenURL(ashop.Config.StoreLink)
    end

    hook.Add('ashop_moneyChanged', 'RefreshMoneyNavbar', function(id, amt)
        local p = moneyObjects[id == "money_premium" and 1 or 2]
        if !IsValid(p) then return end

        p.moneyText:SetText(amt)

        surface.SetFont('ashop_16')
        local tW, tH = surface.GetTextSize(amt)
        p:SetWide(p.minWide + tW)
    end)
end

function PANEL:CenterCategories(holder)
    // Refresh margin
    local rightPartVerticalMargin = ashop.GetSize(20)
    local left = self.leftSpace
    local right = 0

    for i = 1, 1 do
        local p = self['moneyPanel_' .. i]
        right = right + p:GetWide() + rightPartVerticalMargin
    end

    right = right + rightPartVerticalMargin + (self:GetTall() - rightPartVerticalMargin*2)

    // Center it now
    local sW = ashop.GetSize(1536) - ashop.GetSize(64)*2
    local lastChild = holder:GetChild(holder:ChildCount()-1)

    // (X + W) of last child - X of the first child
    lastChild:InvalidateParent(true)
    local childSize = (holder:GetChildPosition(lastChild) - holder:GetChildPosition(holder:GetChild(0))) + lastChild:GetWide()
    sW = sW - right - left - childSize

    // Can we atleast put some extra margin at left ?
    local diff = right - left

    if diff > sW then
        holder:DockMargin(0, 0, 0, 0)
    else
        sW = math.floor((sW - diff) / 2)

        holder:DockPadding(sW - diff, 0, sW, 0)
        holder:InvalidateLayout()
    end
end

function PANEL:Fill(tbl, container)
    assert(tbl, "Navbar table shouldn't be empty")

    if self.holder then
        self.holder:Remove()
    end

    local panels = {}
    local holder = vgui.Create("EditablePanel", self)
    holder:Dock(FILL)
    holder:SetMouseInputEnabled(true)

    /*
        1: Name
        2: Callback to create the UI
    */
    local lastSelected
    local rightPartVerticalMargin = ashop.GetSize(20)

    for k, v in ipairs(tbl) do
        local w25 = ashop.GetColor('White25')

        local l = vgui.Create("DButton", holder)
        l:Dock(LEFT)
        l:SetFont('ashop_16_600')
        l:SetTextColor(w25)
        l:SetText(v[1])
        l:SetWide(l:GetContentSize())
        l:SetContentAlignment(5)
        l:DockMargin(rightPartVerticalMargin/2, 0, rightPartVerticalMargin/2, 0)

        function l:Paint(w, h)
            if self.perc > 0 then
                l:SetTextColor(ashop.GetColor('White25', (255 - w25.a) * self.perc + w25.a))

                if self.forceanim then
                    surface.SetDrawColor(blurpleClrR, blurpleClrG, blurpleClrB)
                    draw.RoundedBox(999, w/2 - 4, h/4*3, 8, 8, blurpleClr)
                end
            end
        end

        local navbar = self
        function l:DoClick()
            if lastSelected then
                lastSelected:SetFont('ashop_18')
                lastSelected.forceanim = false
                lastSelected.perc = 0
                lastSelected:SetTextColor(ashop.GetColor('White25'))
                lastSelected:SetWide(lastSelected:GetContentSize())
            end

            self.forceanim = true
            self.perc = 1
            self:SetFont('ashop_24_600')
            self:SetWide(self:GetContentSize())
            lastSelected = self

            navbar:CenterCategories(holder)
            container:Clear()
            v[2](container)
        end

        ashop.ui.AddHoverTimer(l, 8)

        table.insert(panels, l)
    end

    // Need to, since else it would imply to make 2 branchs of code, for CenterCategories
    holder:InvalidateLayout(true)
    self:CenterCategories(holder)

    return panels
end

derma.DefineControl( "AShop_Navbar", "", PANEL, "EditablePanel" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_radialmenu.lua",[=[
local PANEL = {}

function PANEL:Init()
	self:MakePopup()
    self:SetSize(ScrW()/2, ScrH()/2)
    self:Center()

	self.c2 = CurTime()
end

function PANEL:CallbackItem(data)
end

function PANEL:DrawItem(data)
end

function PANEL:SetContents(count, tbl)
	assert(count > 0, "Count must be greater than 0")
	local diff = 360 / count
	self.CachedCircle = {}
	self.CachedPos = {}

	local acc = -180 + diff
	local w, h = self:GetSize()
	local externRadius = h/3*1.33

	for i = 0, count-1 do
		table.insert(self.CachedCircle, ashop.ui.CachedCircle(w/2, h/2, externRadius, diff/2, acc, acc + diff))

		local rad = math.rad(acc + diff/2)
		local diffRad = (h/3*1.33 - h/4)/2 + h/4

		// 220
		if tbl[i+1] then
			table.insert(self.CachedPos, { x = -math.sin(rad) * diffRad + w/2, y = math.cos(rad) * diffRad + h/2})
		end
		acc = acc + diff
	end

	self.tbl = tbl
	self.diff = diff
end

function PANEL:OnMousePressed(key)
	if key == MOUSE_LEFT and self.lastHover and self.tbl[self.lastHover] then
		self:CallbackItem(self.tbl[self.lastHover].data)
	end
end

function PANEL:Think()
	//if t then
	//	t(self)
	//end

	if input.IsMouseDown(107) and !self.lastHover and CurTime() - self.c2 > 1 then
		self:Remove()
	end
end

local clrHover = ashop.GetColor('StateOn')
local clrBg = ashop.GetColor('Grad1_1', 220)
local clrOutline = ashop.GetColor('StateOff', 100)
local clrCircle = ashop.GetColor('Grad1_12')

function PANEL:Paint(w, h)
	if !self.CachedCircle then return end

	local innerRadius, externRadius = h / 4, h / 3 * 1.33
	local diff = self.diff
	local centerX, centerY = ScrW() / 2, ScrH() / 2
	local mouseX, mouseY = input.GetCursorPos()
	local ang = math.deg(math.atan2(centerY - mouseY, mouseX - centerX))
	local d = math.Distance( mouseX, mouseY, centerX, centerY )
	local inRadius = d > innerRadius && d < externRadius
	local correctedAngle = -ang + 30 + 180
	local boxSize = ashop.GetSize(32)

	if !self.innerCircle then
		self.innerCircle = ashop.ui.CachedCircle(w / 2, h / 2, innerRadius, 30)
		self.innerCircle2 = ashop.ui.CachedCircle(w / 2, h / 2, externRadius - 4, diff)
	end

	draw.NoTexture()
	for k, v in ipairs(self.CachedCircle) do
		local currentCheckedAng = k * -diff
		surface.SetDrawColor(clrOutline)
		surface.DrawLine(w/2, h/2, externRadius * math.sin(math.rad(currentCheckedAng)) + w/2, externRadius * math.cos(math.rad(currentCheckedAng)) + h/2)
	end

	local lastHover

	for k, v in ipairs(self.CachedCircle) do
		local ang = (-ang + 90) % 360
		local currentCheckedAng = (diff * k) % 360
		local maxCurrentCheckedAng = (currentCheckedAng + diff)
		if inRadius and currentCheckedAng < ang and maxCurrentCheckedAng > ang then
			surface.SetDrawColor(clrHover)
			lastHover = k
		else
			surface.SetDrawColor(clrBg)
		end

		surface.DrawPoly(v)

		if self.tbl[k] and self.CachedPos[k] then
			local cachedPos = self.CachedPos[k]
			self:DrawItem(self.tbl[k].data, cachedPos.x - boxSize, cachedPos.y - boxSize, boxSize*2, boxSize*2, k)
		end
	end

	self.lastHover = lastHover

	surface.SetDrawColor(clrCircle)
	surface.DrawPoly(self.innerCircle)

	if lastHover and self.tbl[lastHover] then
		local _, tH = draw.SimpleText(self.tbl[self.lastHover].name, "ashop_24_600", w/2, h/2, color_white, 1, 1)
		draw.SimpleText(self.desc or "", "ashop_16", w/2, h/2 + tH, color_white, 1, 1)
	end

	ashop.StartStencil()
		surface.SetDrawColor(1, 1, 1, 1)
		surface.DrawPoly(self.innerCircle2)
	ashop.ReplaceStencil(0)
		surface.SetDrawColor(255, 255, 255)
		ashop.ui.DrawCircle(w/2, h/2, externRadius, 30, correctedAngle+40, correctedAngle + 80)
	ashop.EndStencil()
end

derma.DefineControl( "AShop_RadialMenu", "", PANEL, "EditablePanel" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_roundedavatar.lua",[=[
local PANEL = {}

function PANEL:Init()
end

function PANEL:OnSizeChanged()
    self:Clear()
    self.maskAvatar = nil

    local a = vgui.Create("AvatarImage", self)
    a:Dock(FILL)
    a:SetPlayer(self.player or LocalPlayer(), 184)
    a:SetPaintedManually(true)

    self.avatar = a
end

function PANEL:Paint(w, h)
    if !self.maskAvatar then
        self.maskAvatar = ashop.ui.RoundedBox(8, 0, 0, w, h)
    end

    ashop.StartStencil()
        surface.SetDrawColor(1, 1, 1, 1)
        surface.DrawPoly(self.maskAvatar)
    ashop.ReplaceStencil(1)
        self.avatar:PaintManual()
    ashop.EndStencil()
end

derma.DefineControl( "AShop_RoundedAvatar", "", PANEL, "EditablePanel" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_shopdisplayer.lua",[=[
local PANEL = {}

function PANEL:Init()
    self:SetMouseInputEnabled(true)
    self:SetKeyboardInputEnabled(true)
end

local i_maxPerRow = 6

function PANEL:RemoveOwned(itemTbl)
    for k, v in ipairs(self.owned:GetChildren()) do
        if v.plyItem.id == itemTbl.id then
            v:Remove()
            break
        end
    end
end

function PANEL:AddOwned(plyItemTable, itemID)
    local lp = LocalPlayer()
    local marginVertical = ashop.GetSize(20)
    local mIcons = ashop.GetSize(10)
    if self.buyableText:GetTall() == 0 then
        self.buyableText:SetTall(select(2, self.buyableText:GetContentSize()))
        self.buyableText:DockMargin(0, marginVertical, 0, marginVertical/2)
    end

    local itemTable = ashop.items[plyItemTable.item_id]
    assert(itemTable, "ItemTable is not valid: " .. plyItemTable.item_id)
    if !self:GetRenderTable().cat[itemTable.object_types] then return end
    local object_type = ashop.object_types[itemTable.object_types]

    local p = vgui.Create("AShop_ShopItem", self.owned)
    p:SetSize(self.itemWidth, ashop.GetSize(189) - ashop.GetFontHeight('ashop_icon_25'))
    p.RealSizeW = p:GetWide()
    p.RealSizeH = p:GetTall()
    p.RealParent = self.owned
    p.HoldItemObjectType = itemTable.object_types
    p.HoldItemSubObjectType = itemTable.sub_types or 0

    local displayer = self.displayer

    function p:Paint()
        self:SetItem(plyItemTable, plyItemTable.item_id, false)
    end

    p.DoClick = function()
        displayer:EquipItem(itemID)

        // Force refresh
        p.isEquipped = true
        self:RefreshEquipped(itemTable.object_types, itemTable.sub_types)
    end

    function p:IsEquippedCheck()
        local eq = displayer.Entity.ashop_data.equipped[itemTable.object_types]
        if !eq then return false end
        if !eq[itemTable.sub_types or 0] then return false end

        for key, v in pairs(eq[itemTable.sub_types or 0]) do
            if v == itemID then
                return true
            end
        end

        return false
    end

    p.isEquipped = p:IsEquippedCheck()

    local s = self

    local function equipIfNeeded(p)
        if !displayer.Entity.ashop_data or !displayer.Entity.ashop_data.equipped or
            !displayer.Entity.ashop_data.equipped[itemTable.object_types] or
            !displayer.Entity.ashop_data.equipped[itemTable.object_types][itemTable.sub_types or 0] then
            displayer:EquipItem(itemID)
        else
            local isEquipped = p:IsEquippedCheck()

            if !isEquipped then
                displayer:EquipItem(itemID)
            end

            p.isEquipped = true

            // Refresh painting
            s:RefreshEquipped(itemTable.object_types)
        end
    end

    p.DoRightClick = function()
        CloseDermaMenus()
        local menu = vgui.Create( "AShop_DMenu", p )

        if object_type.SlotDefault then
            local tbl, c = lp:AShop_SlotStateGet(itemTable.object_types, itemTable.sub_types)
            local isAlreadyEquipped, slot = false

            for k, v in pairs(tbl) do
                if v == itemID then
                    isAlreadyEquipped = true
                    slot = k
                    break
                end
            end

            if isAlreadyEquipped then
                menu:AddOption( ashop.L('Unequip'), function()
                    net.Start('ashop_PlayerEquippedItem')
                        net.WriteUInt(plyItemTable.id, ashop.Config.BitsPlyItemID)
                        net.WriteBool(true)
                        net.WriteUInt(slot, math.ceil(math.log(c, 2)))
                    net.SendToServer()

                    // Force refresh
                    p.isEquipped = false
                    ashop.EquipChange(displayer.Entity, itemID, slot, true)
                    s:RefreshEquipped(itemTable.object_types)
                end)
            else
                menu:AddOption( ashop.L('Equip'), function()
                    if itemTable.group_restrained and ashop.groupranks[itemTable.group_restrained] and !ashop.groupranks[itemTable.group_restrained].ranks[lp:GetUserGroup()] then
                        ashop.DermaNotify(ashop.L('WrongEquipRank'), NOTIFY_ERROR, 5)
                        return
                    end

                    local tbl2, count = displayer.Entity:AShop_SlotStateGet(itemTable.object_types, itemTable.sub_types)

                    if count <= 1 then
                        net.Start('ashop_PlayerEquippedItem')
                            net.WriteUInt(plyItemTable.id, ashop.Config.BitsPlyItemID)
                            net.WriteBool(false)
                        net.SendToServer()

                        local b = true
                        for k, v in pairs(tbl2) do
                            if v == itemID then
                                b = false
                                break
                            end
                        end
    
                        if b then
                            displayer:EquipItem(itemID)
                            p.isEquipped = true
                            s:RefreshEquipped(itemTable.object_types)
                        end

                        return
                    end

                    local w = math.min(count, i_maxPerRow)
                    local h = 1

                    if count > i_maxPerRow then
                        h = math.ceil(count / i_maxPerRow)
                    end

                    local clampedH = math.min(h, 4)

                    local selectSlot = vgui.Create('DPanel', ashop.menu)
                    selectSlot:SetSize(
                        w * p:GetWide() +
                        (mIcons * (w - 1)) + mIcons * 2,
                        
                        clampedH * p:GetTall() +
                        (mIcons * (clampedH - 1)) + mIcons * 2)
                    selectSlot:Center()

                    function selectSlot:Paint(w, h)
                        draw.RoundedBox(ashop.Config.round, 0, 0, w, h, ashop.GetColor('Grad2_0'))
                    end

                    local scroll = vgui.Create('DScrollPanel', selectSlot)
                    scroll:Dock(FILL)
                    scroll:DockMargin(mIcons, mIcons, mIcons, mIcons)

                    ashop.menu:PushFocus(selectSlot)
                    local iconList = vgui.Create('DIconLayout', scroll)
                    iconList:Dock(FILL)
                    iconList:SetSpaceX(mIcons/2, mIcons/2, mIcons/2, mIcons/2)
                    iconList:SetSpaceY(mIcons/2, mIcons/2, mIcons/2, mIcons/2)

                    local b = false
                    local c1 = ashop.GetColor('Grad1_0')
                    local c11 = ashop.GetColor('Grad2_0')

                    for a = 0, h-1 do
                        for b = 0, w-1 do
                            if a * i_maxPerRow + b + 1 > count then
                                b = true
                                break
                            end

                            local button = vgui.Create('DButton', iconList)
                            button:SetTextColor(c11)
                            button:SetText(a * i_maxPerRow + b + 1)
                            button:SetSize(p:GetSize())
                            button:SetFont('ashop_60_600')

                            function button:Paint(w, h)
                                draw.RoundedBox(ashop.Config.round, 0, 0, w, h, c1)
                            end

                            function button:OnCursorEntered() self:SetTextColor(color_white) end
                            function button:OnCursorExited() self:SetTextColor(c11) end

                            if tbl2[a * i_maxPerRow + b + 1] then
                                local p = vgui.Create("AShop_ShopItem", button)
                                p:SetSize(button:GetSize())
                                p.RealSizeW = p:GetWide()
                                p.RealSizeH = p:GetTall()

                                function p:Paint()
                                    self:SetItem(displayer.Entity.ashop_data.items[tbl2[a * i_maxPerRow + b + 1]],
                                                displayer.Entity.ashop_data.items[tbl2[a * i_maxPerRow + b + 1]].item_id, false)
                                end

                                p:SetMouseInputEnabled(false)
                            end

                            function button:DoClick()
                                ashop.menu:PopFocus()
                                selectSlot:Remove()

                                net.Start('ashop_PlayerEquippedItem')
                                    net.WriteUInt(plyItemTable.id, ashop.Config.BitsPlyItemID)
                                    net.WriteBool(true)
                                    net.WriteUInt(a*i_maxPerRow + b + 1, math.ceil(math.log(count, 2)))
                                net.SendToServer()

                                displayer:EquipItem(itemID, a * i_maxPerRow + b + 1)
                                p.isEquipped = true
                                s:RefreshEquipped(itemTable.object_types)
                            end
                        end

                        if b then break end
                    end
                end)
            end
        elseif !object_type.HideOnUse then
            menu:AddOption( ashop.L('Use'), function()
                net.Start('ashop_PlayerEquippedItem')
                    net.WriteUInt(plyItemTable.id, ashop.Config.BitsPlyItemID)
                    net.WriteBool(false)
                net.SendToServer()
            end)
        end

        for itemParamID, itemParamTable in pairs(object_type.ItemParameters) do
            if !itemParamTable.userEditable then continue end

            menu:AddOption(itemParamTable.name, function()
                equipIfNeeded(p)
                displayer:CreateUserEntry(plyItemTable, itemParamTable, itemParamID)
            end)
        end

        for k, v in pairs(object_type.ExtraMenuOptions or {}) do
            menu:AddOption(k, function()
                v(plyItemTable, itemTable, displayer, p)
            end)
        end

        if ashop.Config.SellPrice and ashop.Config.SellPrice > 0 and ashop.Config.SellPrice <= 1 then
            menu:AddOption(ashop.L("SellThisItemFor", plyItemTable.price_buy * ashop.Config.SellPrice) .. " " .. ashop.L(plyItemTable.premium_buy and "ACoinsPremium" or "ACoinsClassic"), function()
                ashop.ui.popAskbox(ashop.L("AreYouSureToSellThis"), ashop.L('ThisItemCost', plyItemTable.price_buy), function()
                    net.Start('ashop_SellOwnItem')
                        net.WriteUInt(plyItemTable.id, ashop.Config.BitsPlyItemID)
                    net.SendToServer()
                end)
            end)
        end

        menu:Open()
    end

    local rarity = ashop.rarity[itemTable.rarity]
    local catFilter = itemTable.sub_types and ashop.object_types[itemTable.object_types].sub_cat[itemTable.sub_types].name or ashop.object_types[itemTable.object_types].Name
    self.filteredItems.cat[catFilter] = self.filteredItems.cat[catFilter] or {}
    table.insert(self.filteredItems.cat[catFilter], p)

    self.filteredItems.rarity[rarity.name] = self.filteredItems.rarity[rarity.name] or {}
    table.insert(self.filteredItems.rarity[rarity.name], p)

    table.insert(self.filteredItems.itemWithPanel, {p, itemTable})
end

function PANEL:RefreshEquipped(object_type, subType)
    for _, pnl in pairs({self.owned, self.buyableItems}) do
        for k, child in ipairs(pnl:GetChildren()) do
            // Same object_type, and was equipped at some point
            if child.HoldItemObjectType == object_type then
                child.isEquipped = child:IsEquippedCheck()
            end
        end
    end
end

function PANEL:GetRenderTable()
    return ashop.render[self.renderID]
end

// rarityFilter
// textFilter
// filterCategories
function PANEL:ApplyFilter()
    local marginVertical = ashop.GetSize(20)
    local filter = self.textFilter

    local toParent = {}
    for k, v in ipairs(self.filteredItems.itemWithPanel) do
        if !IsValid(v[1]) then continue end

        local item = v[2]
        local b = filter == "" or string.find(string.lower(v[2].name), filter)
        
        if b then
            local catFilter = item.sub_types and ashop.object_types[item.object_types].sub_cat[item.sub_types].name or ashop.object_types[item.object_types].Name
            b = table.IsEmpty(self.filterCategories) or self.filterCategories[catFilter]

            if b then
                b = table.IsEmpty(self.rarityFilter) or self.rarityFilter[ashop.rarity[item.rarity].name]

                if b and !table.IsEmpty(self.othersFilter) then
                    if self.othersFilter['onlypromo'] and !(item.promotion_start and item.promotion_end and item.promotion_amount and
                        item.promotion_start < os.time() and os.time() - 20 < item.promotion_end and item.promotion_amount > 0) then
                        b = false
                    end
                end
            end
        end

        // Reset the parent anyway, to have the last, same order
        v[1]:SetParent(nil)
        v[1]:SetTall(b and v[1].RealSizeH or 0)
        v[1]:SetWide(b and v[1].RealSizeW or 0)

        if b then
            table.insert(toParent, v)
        end
    end

    if self.sort then
        table.sort(toParent, self.sort)
    end

    for k, v in ipairs(toParent) do
        v[1]:SetParent(v[1].RealParent)
    end

    self.buyableItems:Layout()
    self.owned:Layout()
    self.buyableItems:InvalidateLayout(true)
    self.owned:InvalidateLayout(true)
    self.itemList:InvalidateLayout(true)

    self.buyableItems:SizeToContentsY()
    self.owned:SizeToContentsY()

    if self.buyableItems:GetTall() == 0 then
        self.buyableText:SetTall(0)
        self.buyableText:DockMargin(0, 0, 0, 0)
    elseif self.owned:GetTall() == 0 then
        self.buyableText:DockMargin(0, 0, 0, marginVertical/2)
    else
        self.buyableText:SetTall(select(2, self.buyableText:GetContentSize()))
        self.buyableText:DockMargin(0, marginVertical, 0, marginVertical/2)
    end
end

local stateOff = ashop.GetColor('StateOff')
local white = ashop.GetColor('White')

function PANEL:Fill(renderID)
    local horizontalMargin = ashop.GetSize(64)
    local sW = ashop.GetSize(1536) - ashop.GetSize(64)*2 - ashop.Config.round*2
    local marginVertical = ashop.GetSize(20)
    local ply = LocalPlayer()
    self.renderID = renderID
    self:Clear()

    // Filter Init
    local filter = vgui.Create("DScrollPanel", self)
    filter:Dock(LEFT)
    filter:SetWide(ashop.GetSize(155))
    filter:DockMargin(0, 0, horizontalMargin, 0)
    ashop.ui.SkinScrollPanel(filter)

    local vbar = filter:GetVBar()
    vbar:SetWide(0)
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    function vbar:Paint(w, h) end

    function filter:Paint(w, h)
        if self:GetTall() >= self.pnlCanvas:GetTall() then return end

        local _, y = vbar.btnGrip:GetPos()
        local h = vbar.btnGrip:GetTall()

        DisableClipping(true)
        draw.RoundedBox(2, w+20, y, 2, h, stateOff)
        DisableClipping(false)
    end
    
    local filteredItems = {
        cat = {},
        rarity = {},
        priceMin = math.huge,
        priceMax = -math.huge,
        pricePremiumMin = math.huge,
        pricePremiumMax = -math.huge,

        itemWithPanel = {},
    }
    self.filteredItems = filteredItems

    // Displayer
    local displayer = vgui.Create( "AShop_DModelPanel", self )
    displayer:Dock(RIGHT)
    displayer:SetWide(ashop.GetSize(369))
    displayer:DockMargin(horizontalMargin, 0, 0, 0)
    displayer:SetLookAt( Vector( 0, 0, 0 ) )
    displayer:SetModel(ply:GetModel())
    displayer:EquipWeapon()
    displayer:DoClick()
    displayer:SetFOV( 45 )
    displayer.Entity:SetSequence("idle_passive")
    function displayer:LayoutEntity( ent ) end
    displayer:BoneFocus('ValveBiped.Bip01_Spine2')
    self.displayer = displayer

    local itemList = vgui.Create("DScrollPanel", self)
    itemList:Dock(FILL)
    ashop.ui.SkinScrollPanel(itemList, stateOff)
    self.itemList = itemList

    local owned = vgui.Create("DIconLayout", itemList)
    owned:Dock(TOP)
    owned:SetSpaceY(marginVertical)
    owned:SetSpaceX(marginVertical)
    self.owned = owned

    local buyableText = vgui.Create("DLabel", itemList)
    buyableText:Dock(TOP)
    buyableText:SetFont("ashop_18")
    buyableText:SetText(ashop.L('Buyable'))
    buyableText:SetTextColor(white)
    buyableText:SetTall(select(2, buyableText:GetContentSize()))
    buyableText:DockMargin(0, marginVertical, 0, marginVertical/2)
    self.buyableText = buyableText

    local buyable = vgui.Create("DIconLayout", itemList)
    buyable:Dock(TOP)
    buyable:SetSpaceY(marginVertical)
    buyable:SetSpaceX(marginVertical)
    self.buyableItems = buyable

    local itemListWidth = sW - displayer:GetWide() - horizontalMargin * 2 - filter:GetWide()
    self.itemWidth = math.floor((itemListWidth - marginVertical*4) / 5)

    for k, v in pairs((ply.ashop_data or {}).items or {}) do
        self:AddOwned(v, k)
    end
    owned:SizeToContentsY()

    hook.Add('Ashop_PlayerNewItem', 'RefreshUI', function(k, v)
        if IsValid(self) then
            self:AddOwned(v, k)
            self:ApplyFilter()
        end
    end)

    hook.Add('Ashop_PlayerRemoveItem', 'RefreshUI', function(k, v)
        if IsValid(self) then
            self:RemoveOwned(v, k)
            self:ApplyFilter()
        end
    end)

    for k, v in pairs(ashop.items) do
        if !self:GetRenderTable().cat[v.object_types] then continue end
        if !v.price and !v.premium_price then continue end

        local tOwned = (ply.ashop_data or {}).items or {}
        local tRemoved = {}

        for i, t in pairs(tOwned) do
            if t.item_id == k then
                tRemoved[k] = t
            end
        end

        // Derma
        local p = vgui.Create("AShop_ShopItem", buyable)
        p:SetSize(self.itemWidth, ashop.GetSize(189))

        local newPanel = self
        function p:Paint()
            
            self:SetItem(nil, k, true)
            self:CreateBuyButton(k, self)

            if tRemoved[k] and renderID ~= 8 then
                self:Remove()
            end

        end

        p.RealSizeW = p:GetWide()
        p.RealSizeH = p:GetTall()
        p.RealParent = buyable
        p.HoldItemObjectType = v.object_types
        p.HoldItemSubObjectType = v.sub_types or 0

        // Filter
        local rarity = ashop.rarity[v.rarity]
        if !rarity then
            ErrorNoHaltWithStack("An item has a non-existing rarity, rarity count: " .. #ashop.rarity .. ". Use first found rarity")
            rarity = select(2, next(ashop.rarity))
        end

        local catFilter = v.sub_types and ashop.object_types[v.object_types].sub_cat[v.sub_types].name or ashop.object_types[v.object_types].Name
        filteredItems.cat[catFilter] = filteredItems.cat[catFilter] or {}
        table.insert(filteredItems.cat[catFilter], p)

        filteredItems.rarity[rarity.name] = filteredItems.rarity[rarity.name] or {}
        table.insert(filteredItems.rarity[rarity.name], p)

        if v.premium_price then
            filteredItems.pricePremiumMax = math.max(filteredItems.pricePremiumMax, v.premium_price)
            filteredItems.pricePremiumMin = math.min(filteredItems.pricePremiumMin, v.premium_price)
        end

        if v.price then
            filteredItems.priceMax = math.max(filteredItems.priceMax, v.price)
            filteredItems.priceMin = math.min(filteredItems.priceMin, v.price)
        end

        table.insert(filteredItems.itemWithPanel, {p, v})

        function p:IsEquippedCheck()
            if !self.temporaryItemID then return end

            local data = IsValid(displayer.Entity) and displayer.Entity or ply
            if !data.ashop_data.equipped[v.object_types] or !data.ashop_data.equipped[v.object_types][v.sub_types or 0] then return false end

            for key, v in ipairs(data.ashop_data.equipped[v.object_types][v.sub_types or 0] or {}) do
                if data.ashop_data.items[v].item_id == k then
                    return true
                end
            end

            return false
        end

        p.DoClick = function()
            if !p.temporaryItemID then
                p.temporaryItemID = displayer:EquipItem(nil, nil, k)
            else
                displayer:EquipItem(p.temporaryItemID)
            end

            p.isEquipped = true
            self:RefreshEquipped(v.object_types, v.sub_types or 0)
        end

        p.DoRightClick = function()
            // ashop.ui.popAskbox(title, desc, onValid, onCancel)
            CloseDermaMenus()
            local menu = vgui.Create( "AShop_DMenu", p )

            if !v.group_restrained or !ashop.groupranks[v.group_restrained] or ashop.groupranks[v.group_restrained].ranks[ply:GetUserGroup()] then
                local mult = (1 - (ashop.rankpromo[ply:GetUserGroup()] or 0) / 100)
                if v.premium_price then
                    menu:AddOption(ashop.L('BuyWithPremiumMoney'), function()

                        local bHaveEnough = ply:ashopMoneyAfford(v.premium_price * mult, true)

                        ashop.ui.popAskbox((bHaveEnough and ashop.L('BuyFormat', v.name) or "Vous n'avez pas assez de suncoins"), (bHaveEnough and ("Cet objet coûte %i Suncoins"):format(v.premium_price) or ("Vous devez en acheter dans la boutique")), function()

                            local mult = (1 - (ashop.rankpromo[ply:GetUserGroup()] or 0) / 100)
                            if not ply:ashopMoneyAfford(v.premium_price * mult, true) then
                                return gui.OpenURL(ashop.Config.StoreLink)
                            end
                
                            net.Start('ashop_buy')
                                net.WriteUInt(k, ashop.Config.BitsItemID)
                                net.WriteBool(true)
                            net.SendToServer()
                
                        end, nil, bHaveEnough, "Acheter des suncoins")

                    end)
                end
    
                if v.price then
                    menu:AddOption(ashop.L('BuyWithClassicMoney'), function()
                        if ply:ashopMoneyAfford(v.price * mult, false) then
                            ashop.ui.popAskbox(ashop.L('BuyFormat', v.name), ashop.L('ThisItemCost', p.price[1]), function()
                                net.Start('ashop_buy')
                                    net.WriteUInt(k, ashop.Config.BitsItemID)
                                    net.WriteBool(false)
                                net.SendToServer()
                            end)
                        else
                            ashop.DermaNotify(ashop.L('YouCantAfford'), NOTIFY_ERROR, 5)
                        end
                    end)
                end
    
                for k, extraOption in pairs(ashop.object_types[v.object_types].ExtraMenuOptions or {}) do
                    menu:AddOption(k, function()
                        extraOption(nil, v, displayer, p)
                    end)
                end
    
                menu:Open()
            end
        end


        p.isEquipped = false
    end

    if (#buyable:GetChildren()) == 0 then
        buyableText:SetTall(0)
        buyableText:DockMargin(0, 0, 0, 0)
    elseif (#owned:GetChildren()) == 0 then
        buyableText:DockMargin(0, 0, 0, marginVertical/2)
    else
        buyableText:SetTall(select(2, buyableText:GetContentSize()))
        buyableText:DockMargin(0, marginVertical, 0, marginVertical/2)
    end

    // Filter
    local filterTitle = vgui.Create("DLabel", filter)
    filterTitle:SetFont('ashop_24_600')
    filterTitle:SetTextColor(white)
    filterTitle:SetText(ashop.L('FilterBy'))
    filterTitle:Dock(TOP)
    filterTitle:SetTall(select(2, filterTitle:GetContentSize()))

    local filterName = vgui.Create("DLabel", filter)
    filterName:SetFont('ashop_14_600')
    filterName:SetTextColor(white)
    filterName:SetText(ashop.L('Name'))
    filterName:Dock(TOP)
    filterName:SetTall(select(2, filterName:GetContentSize()))
    filterName:DockMargin(0, marginVertical, 0, 0)

    local filterNameEntry = vgui.Create("AShop_DTextEntry", filter)
    filterNameEntry:Dock(TOP)
    filterNameEntry:SetFont('ashop_14')
    filterNameEntry:SetTextColor(white)
    filterNameEntry:GetPlaceholderText("Hi")
    filterNameEntry:DockMargin(0, marginVertical/4, 0, 0)
    filterNameEntry.boxcolor = stateOff
    self.textFilter = ""

    filterNameEntry.OnChange = function()
        self.textFilter = string.lower(filterNameEntry:GetText())
        self:ApplyFilter()
    end

    local filterCat = vgui.Create("DLabel", filter)
    filterCat:SetFont('ashop_14_600')
    filterCat:SetTextColor(white)
    filterCat:SetText(ashop.L('SubCategory'))
    filterCat:Dock(TOP)
    filterCat:SetTall(select(2, filterCat:GetContentSize()))
    filterCat:DockMargin(0, marginVertical, 0, 0)

    self.filterCategories = {}

    for k, v in pairs(filteredItems.cat) do
        local filterCatButton = vgui.Create("AShop_DCheckBoxLabel", filter)
        filterCatButton:SetFont('ashop_16')
        filterCatButton:SetTextColor(white)
        filterCatButton:SetText(k)
        filterCatButton:Dock(TOP)
        filterCatButton:SetTall(select(2, filterCatButton.Label:GetContentSize()))
        filterCatButton:DockMargin(0, marginVertical/4, 0, 0)

        filterCatButton.OnChange = function(_, v)
            self.filterCategories[k] = v and true or nil
            self:ApplyFilter()
        end
    end

    // Rarity
    local rarityCat = vgui.Create("DLabel", filter)
    rarityCat:SetFont('ashop_14_600')
    rarityCat:SetTextColor(white)
    rarityCat:SetText(ashop.L('Rarity'))
    rarityCat:Dock(TOP)
    rarityCat:SetTall(select(2, filterCat:GetContentSize()))
    rarityCat:DockMargin(0, marginVertical, 0, 0)

    self.rarityFilter = {}
    local tTable = {
        [1] = "Common",
        [2] = "Rare",
        [3] = "Fabuleux",
        [4] = "Mythique",
        [5] = "Legendaire",
        [6] = "Glitch",
    }
    
    for i, sId in pairs(tTable) do
        local v = filteredItems.rarity[i]
        local rarityCatButton = vgui.Create("AShop_DCheckBoxLabel", filter)
        rarityCatButton:SetFont('ashop_16')
        rarityCatButton:SetTextColor(white)
        rarityCatButton:SetText(sId)
        rarityCatButton:Dock(TOP)
        rarityCatButton:SetTall(select(2, rarityCatButton.Label:GetContentSize()))
        rarityCatButton:DockMargin(0, marginVertical/4, 0, 0)

        rarityCatButton.OnChange = function(_, v)
            self.rarityFilter[sId] = v and true or nil
            self:ApplyFilter()
        end
    end

    local paneltext = vgui.Create("DLabel", filter)
    paneltext:SetFont('ashop_14_600')
    paneltext:SetTextColor(white)
    paneltext:SetText("Bienvenue sur la boutique !\n\nIci tu peux acheter tout ce qui est accessoires, skin d'armes ou voitures, animations, animaux et même des caisses mystères pour obtenir peut être un lot super rare beaucoup moins cher !\n\n Si tu veux t'acheter autre chose visite notre boutique web et tu y trouveras\n- VIP\n- Abonnements\n- Armes permanentes\n- Voitures\n- Avantages et Packs\n- Argents\n\nVisite notre boutique en cliquant juste en dessous")
    paneltext:Dock(TOP)
    paneltext:SetContentAlignment(7) -- Align text to the left
    paneltext:DockMargin(0, marginVertical, 0, 0)
    paneltext:SetTall(ashop.GetSize(360))
    paneltext:SetWrap(true) -- Enable word wrapping

    local buystore = vgui.Create("DButton", filter)
    buystore:SetText("")
    buystore:SetTall(ashop.GetSize(35))
    buystore:Dock(TOP)
    buystore:DockMargin(0, marginVertical/6, 0, 0)
    function buystore:Paint(w, h)
        draw.RoundedBox(ashop.Config.round, 0, 0, w, h, Color(231, 121, 7))
        draw.SimpleText("Boutique", "ashop_16_600", w/2, h/2, color_black, 1, 1)
    end
    function buystore:DoClick()
        gui.OpenURL(ashop.Config.StoreLink)
    end

end

derma.DefineControl( "AShop_ShopDisplay", "", PANEL, "EditablePanel" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_shopitem.lua",[=[

local PANEL = {}

function PANEL:Init()
	self:SetText('')
end

local itemBgClr = ashop.GetColor('ItemBg')
local itemBgClrR, itemBgClrG, itemBgClrB = ashop.GetColor('ItemBg'):Unpack()
local white = ashop.GetColor('White')

local grad = Material('akulla/gradient-d')
local circle = Material('akulla/circle.png', 'smooth')

ashop.RunningShopItemPanels = ashop.RunningShopItemPanels or {}

hook.Add('ashop_itemedit', 'refreshShopItems', function(item, itemTable)
	for k, v in pairs(ashop.RunningShopItemPanels) do
		if k.itemID == item then
			k:Refresh()
		end
	end
end)

hook.Add('ashop_refreshSettingsUI', 'refreshRarityShopItems', function(n, rarityID)
	if n == ashop.L('Rarity') then
		for k, v in pairs(ashop.RunningShopItemPanels) do
			if ashop.items[k.itemID] and ashop.items[k.itemID].rarity == rarityID then
				k:Refresh()
			end
		end
	end
end)

function PANEL:Refresh()
	self:SetItem(self.plyItem, self.itemID, self.drawPrice, self.wasiedOnly)
end

function PANEL:SetItem(plyItem, itemID, drawPrice, wasiedOnly)
	ashop.RunningShopItemPanels[self] = true
	self.outlinedItemBox = nil
	self:Clear()

	local item = isnumber(itemID) and ashop.items[itemID] or itemID
	local object_type = ashop.object_types[item.object_types]
	local lp = LocalPlayer()

	local rarity = ashop.rarity[item.rarity]

	if !rarity then
		ErrorNoHaltWithStack("An item has a non-existing rarity, rarity count: " .. #ashop.rarity .. ". Use first found rarity")
		rarity = select(2, next(ashop.rarity))
	end

	local rarityStyle = ashop.itemShopEffects[rarity.style]

	// Unpacked
	local ModelDrawTable
	self.plyItem = plyItem
	self.itemID = itemID
	self.drawPrice = drawPrice
	self.wasiedOnly = wasiedOnly

	function self:Paint(w, h)
		if !self.outlinedItemBox then
			self.outlinedItemBox, self.polyshape = ashop.ui.RoundedBoxOutlined(self.OutlineOverride or ashop.Config.round, 0, 0, w, h, itemBgClr, rarity.clr, 2, function()
				surface.SetMaterial(grad)
				surface.SetDrawColor(rarity.r, rarity.g, rarity.b, 25)
				surface.DrawTexturedRect(0, h*0.6, w, h*0.4 )
			end)
		end

		if self.isEquipped then
			self.outlinedItemBoxInt = self.outlinedItemBoxInt or ashop.ui.RoundedBox(self.OutlineOverride or ashop.Config.round, 1, 1, w-2, h-2)
			self.outlinedItemBoxExt = self.outlinedItemBoxExt or ashop.ui.RoundedBox(self.OutlineOverride or ashop.Config.round, 0, 0, w, h)

			// Draw roundedbox is ugly
			surface.SetDrawColor(rarity.r, rarity.g, rarity.b)
			draw.NoTexture()
			surface.DrawPoly(self.outlinedItemBoxExt)

			ashop.StartStencil()
				draw.NoTexture()
				surface.SetDrawColor(itemBgClrR, itemBgClrG, itemBgClrB)
				surface.DrawPoly(self.outlinedItemBoxInt)
		end

		// Create a stencil, anyway
		if (rarityStyle and rarityStyle.preDraw) or ModelDrawTable then
			if !self.isEquipped then
				ashop.StartStencil()
					draw.NoTexture()
					surface.SetDrawColor(itemBgClrR, itemBgClrG, itemBgClrB)
					surface.DrawPoly(self.polyshape)
			end

			ashop.ReplaceStencil(1)

			local b
			if rarityStyle then
				rarityStyle.preDraw(self, w, h, self.isEquipped, rarity.clr)
			end

			surface.SetDrawColor(rarity.r, rarity.g, rarity.b, 20)
			surface.SetMaterial(circle)
			surface.DrawTexturedRect(w*0.1, h*0.1, w*0.8, w*0.8)

			if ModelDrawTable then
				for k, v in ipairs(ModelDrawTable) do
					v:PaintManual()
				end
			end

			if b then
				ashop.EndStencil()
				return
			end
		end

		self.outlinedItemBox(tobool(((rarityStyle and rarityStyle.preDraw) or ModelDrawTable) or self.isEquipped))
	end

	local price
	local font16 = ashop.GetFontHeight('ashop_16')
	self.price = {}
	if drawPrice then
		local isPromotionValid = item.promotion_start and item.promotion_end and item.promotion_amount and
			item.promotion_start < os.time() and os.time() - 20 < item.promotion_end and item.promotion_amount > 0

		local fontSize25 = ashop.GetFontHeight('ashop_icon_25')
		price = vgui.Create("EditablePanel", self)
		price:Dock(BOTTOM)
		price:SetTall(fontSize25*2)
		price:DockMargin(0, 0, 0, self:GetTall()*0.1 - fontSize25)
		price:SetMouseInputEnabled(false)
		price:SetZPos(4)

		local multiples = item.premium_price && item.price
		local usedWidth = 0
		local pnls = {}

		for a, b in ipairs({
			{"\"", item.price},
			{"!", item.premium_price},
		}) do
			if !b[2] then continue end
			local pnl = vgui.Create("EditablePanel", price)
			pnl:Dock(LEFT)

			local logo = vgui.Create("DLabel", pnl)
			logo:Dock(LEFT)
			logo:SetFont(a == 2 and 'ashop_icon_25' or 'ashop_icon_20')
			logo:SetTextColor(white)
			logo:SetText(b[1])
			logo:SetWide(logo:GetContentSize())
			logo:SetContentAlignment(8)

			local priceAfterRank = math.floor(b[2] * (100 - (ashop.rankpromo[lp:GetUserGroup()] or 0))/100)
			local priceText = vgui.Create("DLabel", pnl)
			priceText:Dock(LEFT)
			priceText:SetFont('ashop_16')
			priceText:SetTextColor(white)
			priceText:SetText(priceAfterRank )
			priceText:DockMargin(5, (fontSize25 - ashop.GetFontHeight(priceText:GetFont()))/2, 0, 0)
			priceText:SetWide(priceText:GetContentSize())
			priceText:SetContentAlignment(8)

			self.price[a] = priceAfterRank
			if isPromotionValid then
				local rarityClr50 = ColorAlpha(rarity.clr, 255*0.5)
				priceText:SetTextColor(rarityClr50)

				local pricePromo = math.floor(priceAfterRank * (1 - item.promotion_amount/100))

				self.price[a] = pricePromo
				function priceText:Paint(w, h)
					surface.SetDrawColor(rarity)
					surface.DrawLine(0, font16/2, w, font16/2)

					draw.SimpleText(pricePromo, 'ashop_16', w/2, fontSize25, color_white, 1, 1)
				end
			end

			pnl:SetWide(logo:GetWide() + priceText:GetWide() + 5)
			usedWidth = usedWidth + pnl:GetWide()
			table.insert(pnls, pnl)
		end

        local space = math.floor((self:GetWide() - usedWidth) / (#pnls+1))

        for k, v in ipairs(pnls) do
            v:DockMargin(space, 0, 0, 0)
        end
	end

	local name = vgui.Create("DLabel", self)
	name:Dock(BOTTOM)
	name:SetText(wasiedOnly and "" or item.name)
	name:SetFont("ashop_12_600")
	name:SetTextColor(white)
	name:SetContentAlignment(5)
	name:SetTall(select(2, name:GetContentSize()))
	name:DockMargin(0, 0, 0, price and 0 or self:GetTall()*0.1)
	name:SetMouseInputEnabled(false)
	name:SetZPos(5)

	local container = vgui.Create("EditablePanel", self)
	container:Dock(FILL)
	container:SetMouseInputEnabled(false)
	container:SetZPos(6)

	if item.picture_link then
		local mat
		function container:Paint(w, h)
			local m = isfunction(mat) and mat() or mat

			if m and !m:IsError() then
				local mW = math.min(w*0.6, h*0.6)
				surface.SetDrawColor(255, 255, 255)
				surface.SetMaterial(m)
				surface.DrawTexturedRect((w - mW)/2, h*0.2, mW, mW)
			end
		end
			
		local removeFunc = ashop.ui.setMaterialByLink(item.picture_link, {
			["$translucent"] = 1,
			["$vertexalpha"] = 1,
			["$vertexcolor"] = 1
		}, function(m)
			mat = m
		end, 'UnlitGeneric')

		if removeFunc then
			function container:OnRemove()
				removeFunc()
			end
		end
	elseif object_type.UI_FILL then
		if wasiedOnly then
			_, ModelDrawTable = object_type.UI_FILL(plyItem, item, container, self, self:GetWide(),
				self:GetTall(), rarityStyle and rarityStyle.noCircle )
		else
			_, ModelDrawTable = object_type.UI_FILL(plyItem, item, container, self, self:GetWide(),
				self:GetTall() - (price and price:GetTall() or 0) -
					name:GetTall() - self:GetTall()*0.1, rarityStyle and rarityStyle.noCircle )
		end
		self.ModelDrawTable = ModelDrawTable
	end

	surface.SetFont('ashop_icon_20')
	local iW = surface.GetTextSize('(')
	local icons = vgui.Create('EditablePanel', self)
	local marginVertical = ashop.GetSize(16)
	icons:SetPos(self:GetWide() - iW - marginVertical / 2, marginVertical/2)
	icons:SetSize(iW, 0)
	icons:SetMouseInputEnabled(true)

	if item.group_restrained and ashop.groupranks[item.group_restrained] then
		local cantBuy = !ashop.groupranks[item.group_restrained].ranks[lp:GetUserGroup()]

		local h, s, v = ColorToHSV(rarity.clr)
		v = 0.75

		local cant = vgui.Create('DLabel', icons)
		cant:SetFont("ashop_icon_20")
		cant:SetText('(')
		cant:Dock(TOP)
		cant:SetTall(select(2, cant:GetContentSize()))
		cant:SetTextColor(cantBuy and HSVToColor(h, s, v) or rarity.clr)
		cant:SetMouseInputEnabled(true)

		if cantBuy then
			cant:SetTooltipPanelOverride("AShop_Tooltip")
			cant:SetTooltip(ashop.groupranks[item.group_restrained].desc or ashop.L('CantBuyRank'))
		end

		icons:SetTall(icons:GetTall() + cant:GetTall())
	end

	if item.expireTime then
		if plyItem then
			local h, s, v = ColorToHSV(rarity.clr)
			v = 0.75

			local time = vgui.Create('DLabel', icons)
			time:SetFont("ashop_icon_20")
			time:SetText('4')
			time:Dock(TOP)
			time:SetTall(select(2, time:GetContentSize()))
			time:SetTextColor(HSVToColor(h, s, v))
			time:SetMouseInputEnabled(true)
			time:SetTooltipPanelOverride("AShop_Tooltip")
			time:SetTooltip(ashop.L('ExpireItemIn', ashop.FormatDate(item.expireTime - (os.time() - plyItem.when), 99)))
			icons:SetTall(icons:GetTall() + time:GetTall())
		else
			local h, s, v = ColorToHSV(rarity.clr)
			s = 1
			v = 1

			local time = vgui.Create('DLabel', icons)
			time:SetFont("ashop_icon_20")
			time:SetText('2')
			time:Dock(TOP)
			time:SetTall(select(2, time:GetContentSize()))
			time:SetTextColor(HSVToColor(h, s, v))
			time:SetMouseInputEnabled(true)
			time:SetTooltipPanelOverride("AShop_Tooltip")
			time:SetTooltip(ashop.L('ExpireItem', ashop.FormatDate(item.expireTime, 99)))
			icons:SetTall(icons:GetTall() + time:GetTall())
		end
	end
end

function PANEL:CreateBuyButton(itemId, panel)

	if IsValid(panel.buyButton) then panel.buyButton:Remove() end

	local usedWidth = 0
	local item = isnumber(panel.itemID) and ashop.items[panel.itemID] or panel.itemID
	local fontSize25 = ashop.GetFontHeight('ashop_icon_25')
	local priceAfterRank = math.floor(item.premium_price * (100 - (ashop.rankpromo[LocalPlayer():GetUserGroup()] or 0))/100)

	local iPrice = priceAfterRank

	local pnl = vgui.Create("DButton", panel)
	pnl:Dock(BOTTOM)
	pnl:DockMargin(0, 0, 0, 0)
	pnl:SetText('')
	pnl:SetZPos(2)
	pnl:SetTall(fontSize25*2)
	function pnl:Paint(w, h)

		if pnl:IsHovered() then
			surface.SetDrawColor(15, 122, 56)
			surface.DrawRect(10, 10, w - 20, h - 20)
		end

		surface.SetFont("ashop_16")
		local iW = surface.GetTextSize(iPrice) + 3

		draw.SimpleText("!", 'ashop_icon_25', w/2 - iW/2, h/2, color_white, 1, 1)
		draw.SimpleText(iPrice, 'ashop_16', w/2 + iW/2, h/2, color_white, 1, 1)

	end
	function pnl:DoClick()

		local ply = panel.plyItem or LocalPlayer()
		local mult = (1 - (ashop.rankpromo[ply:GetUserGroup()] or 0) / 100)

		local bHaveEnough = ply:ashopMoneyAfford(item.premium_price * mult, true)
		ashop.ui.popAskbox((bHaveEnough and ashop.L('BuyFormat', item.name) or "Vous n'avez pas assez de suncoins"), (bHaveEnough and ("Cet objet coûte %i Suncoins"):format(item.premium_price) or ("Vous devez en acheter dans la boutique")), function()

			local mult = (1 - (ashop.rankpromo[ply:GetUserGroup()] or 0) / 100)
			if not ply:ashopMoneyAfford(item.premium_price * mult, true) then
				return gui.OpenURL(ashop.Config.StoreLink)
			end

			net.Start('ashop_buy')
				net.WriteUInt(panel.itemID, ashop.Config.BitsItemID)
				net.WriteBool(true)
			net.SendToServer()

		end, nil, bHaveEnough, "Acheter des suncoins")

	end

	if isPromotionValid then
		local rarityClr50 = ColorAlpha(rarity.clr, 255*0.5)
		priceText:SetTextColor(rarityClr50)

		local pricePromo = math.floor(priceAfterRank * (1 - item.promotion_amount/100))
		iPrice = pricePromo
	end


end

function PANEL:OnRemove()
	for k, v in ipairs(self.ModelDrawTable or {}) do
		if IsValid(v) then
			v:Remove()
		end
	end

	if self.particleEmitter then
		self.particleEmitter:Finish()
		self.particleEmitter = nil
	end

	if ashop.RunningShopItemPanels[self] then
		ashop.RunningShopItemPanels[self] = nil
	end
end

derma.DefineControl( "AShop_ShopItem", "Item drawer", PANEL, "DButton" )]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_slider.lua",[=[

local PANEL = {}


AccessorFunc( PANEL, "m_fSlideX", "SlideX" )
AccessorFunc( PANEL, "m_fSlideY", "SlideY" )

AccessorFunc( PANEL, "m_iLockX", "LockX" )
AccessorFunc( PANEL, "m_iLockY", "LockY" )

AccessorFunc( PANEL, "Dragging", "Dragging" )
AccessorFunc( PANEL, "m_bTrappedInside", "TrapInside" )

Derma_Hook( PANEL, "Paint", "Paint", "Slider" )

function PANEL:Init()

	self:SetMouseInputEnabled( true )

	self:SetSlideX( 0.5 )
	self:SetSlideY( 0.5 )

	self.Knob = vgui.Create( "DButton", self )
	self.Knob:SetText( "" )
	self.Knob:SetSize( 4, 15 )
	self.Knob:NoClipping( true )
	self.Knob.Paint = function( panel, w, h )
        draw.RoundedBox(16, 0, 0, w, h, color_white)
    end

	self.Knob.OnCursorMoved = function( panel, x, y )
		local x, y = panel:LocalToScreen( x, y )
		x, y = self:ScreenToLocal( x, y )
		self:OnCursorMoved( x, y )
	end

	self.Knob.OnMousePressed = function( panel, mcode )
		if ( mcode == MOUSE_MIDDLE ) then
			self:SetSlideX( 0.5 )
			self:SetSlideY( 0.5 )
			return
		end

		DButton.OnMousePressed( panel, mcode )
	end

	-- Why is this set by default?
	self:SetLockY( 0.5 )

end

function PANEL:SetSlideX( i )
	self.m_fSlideX = i
	self:OnValuesChangedInternal()
end

--
-- We we currently editing?
--
function PANEL:IsEditing()

	return self.Dragging || self.Knob.Depressed

end

function PANEL:OnCursorMoved( x, y )

	if ( !self.Dragging && !self.Knob.Depressed ) then return end

	local w, h = self:GetSize()
	local iw, ih = self.Knob:GetSize()

	if ( self.m_bTrappedInside ) then

		w = w - iw
		h = h - ih

		x = x - iw * 0.5
		y = y - ih * 0.5

	end

	x = math.Clamp( x, 0, w ) / w
	y = math.Clamp( y, 0, h ) / h

	if ( self.m_iLockX ) then x = self.m_iLockX end
	if ( self.m_iLockY ) then y = self.m_iLockY end

	x, y = self:TranslateValues( x, y )

	self:SetSlideX( x )
	self:SetSlideY( y )

	self:InvalidateLayout()

end

function PANEL:OnMousePressed( mcode )

	if ( !self:IsEnabled() ) then return true end

	-- When starting dragging with not pressing on the knob.
	self.Knob.Hovered = true

	self:SetDragging( true )
	self:MouseCapture( true )

	local x, y = self:CursorPos()
	self:OnCursorMoved( x, y )

end

function PANEL:OnMouseReleased( mcode )

	-- This is a hack. Panel.Hovered is not updated when dragging a panel (Source's dragging, not Lua Drag'n'drop)
	self.Knob.Hovered = vgui.GetHoveredPanel() == self.Knob

	self:SetDragging( false )
	self:MouseCapture( false )

end

function PANEL:PerformLayout()

	local w, h = self:GetSize()
	local iw, ih = self.Knob:GetSize()

	if ( self.m_bTrappedInside ) then

		w = w - iw
		h = h - ih
		self.Knob:SetPos( ( self.m_fSlideX || 0 ) * w, ( self.m_fSlideY || 0 ) * h )

	else

		self.Knob:SetPos( ( self.m_fSlideX || 0 ) * w - iw * 0.5, ( self.m_fSlideY || 0 ) * h - ih * 0.5 )

	end

	if ( self.BGImage ) then
		self.BGImage:StretchToParent( 0, 0, 0, 0 )
		self.BGImage:SetZPos( -10 )
	end

	-- In case m_fSlideX/m_fSlideY changed multiple times a frame, we do this here
	self:ConVarChanged( self.m_fSlideX, self.m_strConVarX )
	self:ConVarChanged( self.m_fSlideY, self.m_strConVarY )

end

function PANEL:Think()

	self:ConVarXNumberThink()
	self:ConVarYNumberThink()

end

function PANEL:SetSlideX( i )
	self.m_fSlideX = i
	self:OnValuesChangedInternal()
end

function PANEL:SetSlideY( i )
	self.m_fSlideY = i
	self:OnValuesChangedInternal()
end

function PANEL:GetDragging()
	return self.Dragging || self.Knob.Depressed
end

function PANEL:OnValueChanged( x, y )

	-- For override

end

function PANEL:OnValuesChangedInternal()

	self:OnValueChanged( self.m_fSlideX, self.m_fSlideY )
	self:InvalidateLayout()

end

function PANEL:TranslateValues( x, y )

	-- Give children the chance to manipulate the values..
	return x, y

end

-- ConVars
function PANEL:SetConVarX( strConVar )
	self.m_strConVarX = strConVar
end
function PANEL:SetConVarY( strConVar )
	self.m_strConVarY = strConVar
end
function PANEL:ConVarChanged( newValue, cvar )

	if ( !cvar || cvar:len() < 2 ) then return end

	GetConVar( cvar ):SetFloat( newValue )

	-- Prevent extra convar loops
	if ( cvar == self.m_strConVarX ) then self.m_strConVarXValue = GetConVarNumber( self.m_strConVarX ) end
	if ( cvar == self.m_strConVarY ) then self.m_strConVarYValue = GetConVarNumber( self.m_strConVarY ) end

end
function PANEL:ConVarXNumberThink()

	if ( !self.m_strConVarX || #self.m_strConVarX < 2 ) then return end

	local numValue = GetConVarNumber( self.m_strConVarX )

	-- In case the convar is a "nan"
	if ( numValue != numValue ) then return end
	if ( self.m_strConVarXValue == numValue ) then return end

	self.m_strConVarXValue = numValue
	self:SetSlideX( self.m_strConVarXValue )

end
function PANEL:ConVarYNumberThink()

	if ( !self.m_strConVarY || #self.m_strConVarY < 2 ) then return end

	local numValue = GetConVarNumber( self.m_strConVarY )

	-- In case the convar is a "nan"
	if ( numValue != numValue ) then return end
	if ( self.m_strConVarYValue == numValue ) then return end

	self.m_strConVarYValue = numValue
	self:SetSlideY( self.m_strConVarYValue )

end

local clr = ashop.GetColor('blurple')
function PANEL:Paint(w, h)
    draw.RoundedBox(2, 0, h/2-2, w, 4, clr)
end

derma.DefineControl( "AShop_DSlider", "", PANEL, "Panel" )
]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels/cl_tooltip.lua",[=[
local vgui = vgui
local IsValid = IsValid
local Color = Color
local draw = draw
local surface = surface
local derma = derma


--
-- The delay before a tooltip appears
--
local PANEL = {}

function PANEL:Init()
	self:NoClipping(true)
	self:SetDrawOnTop( true )
	self.DeleteContentsOnClose = false

	self.label = vgui.Create("DLabel", self)
	self.label:Dock(FILL)
	self.label:SetFont( "ashop_18" )
	self.label:SetText("")
	self.label:DockMargin(10, 10, 10, 10)
	self.label:SetTextColor(color_white)
end

function PANEL:SetContents( panel, bDelete )
	panel:SetParent( self )

	self.Contents = panel
	self.DeleteContentsOnClose = bDelete or false
	self.Contents:SizeToContents()
	self.Contents:SetVisible( false )
end

function PANEL:PositionTooltip()
	if ( !IsValid( self.TargetPanel ) ) then
		self:Close()
		return
	end

	local w, h = self.TargetPanel:GetSize()
	local w2, h2 = self:GetSize()
	local x, y = self.TargetPanel:LocalToScreen(w/2 - w2/2, -h2 - 10)

	self:SetPos(x, y)
end

local blue = ashop.GetColor('StateOff')
local blueR, blueG, blueB = blue:Unpack()
function PANEL:Paint( w, h )
	if !self.cachePoly then
		self.cachePoly = {
			{x = w/2 - 5, y = h },
			{x = w/2 + 5, y = h },
			{x = w/2, y = h + 5 },
		}
	end
	self:PositionTooltip()

	draw.RoundedBox(4, 0, 0, w, h, blue)

	surface.SetDrawColor(blueR, blueG, blueB)
	draw.NoTexture()
	surface.DrawPoly(self.cachePoly)

	local txtw, txth = self.label:GetTextSize()
	self:SetSize(txtw + 20, txth + 20)
end

function PANEL:SetText(txt)
	self.cachePoly = nil
	self.label:SetText(txt)
end

function PANEL:OpenForPanel( panel )
	if string.len(self.label:GetText()) == 0 then return end

	self.TargetPanel = panel

	surface.SetFont("ashop_18")
	local size_x, sizey = surface.GetTextSize(self.label:GetText())

	self:SetSize(size_x + 20, sizey + 20)
	self:PositionTooltip()
	self:SetVisible( true )
end

function PANEL:Close()
	self:Remove()
end

derma.DefineControl( "AShop_Tooltip", "", PANEL, "DPanel" )]=])

