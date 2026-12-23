-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/util.lua
--[[  
    Addon: ATM
    By: SlownLS
]]

local TABLE = SlownLS.ATM

function TABLE:DrawRect(x,y,w,h,color)
    surface.SetDrawColor(color)
    surface.DrawRect(x,y,w,h)
end

function TABLE:DrawOutline(x,y,w,h,color)
    surface.SetDrawColor(color)
    surface.DrawOutlinedRect(x,y,w,h)
end

function TABLE:DrawMaterial(x,y,w,h,color,mat)
    surface.SetDrawColor(color)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(x,y,w,h)
end

function TABLE:GetTextSize(strText,strFont)
    surface.SetFont(strFont)
    return surface.GetTextSize(strText)
end

--[[ ATM ]]

function TABLE:GetRay(ent, intForward, vecPlane, vecNormal)
    local vecStartPos = LocalPlayer():EyePos()
    local vecDirection = LocalPlayer():EyeAngles():Forward()
	local vecPos = vecPlane or ent:GetPos() + ( ent:GetAngles():Forward() * intForward )
	local angPos = vecNormal or ent:GetAngles():Forward()

	local vecHitPos = util.IntersectRayWithPlane(vecStartPos, vecDirection, vecPos, angPos)

	if vecHitPos == nil then return false end

	vecHitPos = ent:WorldToLocal(vecHitPos)

    return vecHitPos
end

function TABLE:GetRayKeypad(ent)
 	local vecOrigin = LocalPlayer():EyePos()
	local vecDirection = LocalPlayer():EyeAngles():Forward()
	local vecPosition = ent:GetPos() + ( ent:GetAngles():Up() * -12 )

	local angPos = ent:GetAngles()
	angPos:RotateAroundAxis(angPos:Up(), 180)

	local vecNormal = angPos:Forward() 
	local angPos = Angle(0, 0, 0)
	angPos:RotateAroundAxis(ent:GetAngles():Right(), 70)
	vecNormal:Rotate(angPos)
 
	local vecHitPos = util.IntersectRayWithPlane(vecOrigin, vecDirection, vecPosition, vecNormal)

	if vecHitPos == nil then return false end

	vecHitPos = ent:WorldToLocal(vecHitPos)

    return vecHitPos
end

function TABLE:IsInScreen(ent)
	local vecHitPos = SlownLS.ATM:GetRay(ent, -6)

	if ( not vecHitPos ) then return end

	local vecFirst = ent.tblScreen.first
	local vecLast = ent.tblScreen.last

    local bool = false

	if ( vecHitPos.z < vecFirst.z and vecHitPos.z > vecLast.z ) then
	    if ( vecHitPos.y > vecFirst.y and vecHitPos.y < vecLast.y ) then 
            bool = true 
        end
    end

    return bool
end

function TABLE:VerifNumber(intAmount)
    return intAmount != nil and intAmount > 0
end

function TABLE:GetLogs(strGroup)
    if ( strGroup ) then
        local tblGroup = SlownLS.ATM.Groups[SlownLS.ATM.CurrentGroup]

        return tblGroup.logs
    end

    local tblLogs = SlownLS.ATM.Account.logs

    return tblLogs
end

function TABLE:Deposit(ent, intAmount, boolGroup)
    if ( not self:VerifNumber(intAmount) ) then return end

    if ( boolGroup ) then
        local tblGroup = SlownLS.ATM.Groups[SlownLS.ATM.CurrentGroup] 

        if ( not tblGroup ) then return end

        self.Net:Start("group_deposit", { ent = ent, amount = intAmount, group = tblGroup.steamid })
    else
        self.Net:Start("account_deposit", { ent = ent, amount = intAmount })
    end
end

function TABLE:Withdraw(ent, intAmount, boolGroup)
    if ( not self:VerifNumber(intAmount) ) then return end
    
    if ( boolGroup ) then
        local tblGroup = SlownLS.ATM.Groups[SlownLS.ATM.CurrentGroup] 

        if ( not tblGroup ) then return end

        self.Net:Start("group_withdraw", { ent = ent, amount = intAmount, group = tblGroup.steamid })
    else
        self.Net:Start("account_withdraw", { ent = ent, amount = intAmount })
    end
end

function TABLE:Transfer(ent, intAmount, pPlayer)
    if ( not self:VerifNumber(intAmount) ) then return end
    
    self.Net:Start("account_transfer", { ent = ent, amount = intAmount, player = pPlayer })
end

function TABLE:AddMember(ent, pPlayer)
    local tblGroup = SlownLS.ATM.Groups[SlownLS.ATM.CurrentGroup] 

    if ( not tblGroup ) then return end

    self.Net:Start("group_addmember", { ent = ent, group = tblGroup.steamid, player = pPlayer })
end

function TABLE:KickMember(ent, pPlayer)
    local tblGroup = SlownLS.ATM.Groups[SlownLS.ATM.CurrentGroup] 

    if ( not tblGroup ) then return end

    self.Net:Start("group_kickmember", { ent = ent, group = tblGroup.steamid, player = pPlayer })
end

function TABLE:StringRequest(strText, strDefaultText, fnEnter)
    surface.SetFont("SlownLS:ATM:18")
	local w, h = surface.GetTextSize(strText)
	w = math.max(w, 400)

    local intOffsetX = 10

	local frame = vgui.Create("SlownLS:ATM:DFrame")
	frame:SetDraggable(false)
	frame:SetDrawOnTop(true)
	frame:SetSize(w + 50, h + 25 + 95)
	frame:Center()
	frame:MakePopup()
	frame:DoModal()
    frame:FadeIn()
    frame:SetHeader({h = 50, text = strText})
    function frame:PaintOver(w, h)
        surface.SetDrawColor(SlownLS.ATM:GetColor("outline"))
        surface.DrawOutlinedRect(0, 0, w, h)
    end

	local pnlEntry = vgui.Create("DTextEntry", frame)
    pnlEntry:SetSize(frame:GetWide() - 20, 25)
    pnlEntry:SetPos(10, 60)
	pnlEntry:SetText(strDefaultText or "")
	pnlEntry:RequestFocus()
    pnlEntry:SetDrawLanguageID(false)
	pnlEntry:SelectAllText(true)
	pnlEntry.OnEnter = function() frame:FadeOut() fnEnter( pnlEntry:GetValue() ) end

    for i = 1, 2 do
        local w = frame:GetWide() / 2.14
        local str = SlownLS.ATM:GetLanguage('validate')

        if ( i == 2 ) then str = SlownLS.ATM:GetLanguage('cancel') end

        local btn = vgui.Create("SlownLS:ATM:DButton", frame)
            btn:SetSize(w, 30)
            btn:SetPos(intOffsetX, 95)
            btn:SetText(str)

            if ( i == 2 ) then
                btn:SetBackgroundColorHover(SlownLS.ATM:GetColor("red"))
            end

            btn.DoClick = function()
                frame:FadeOut()

                if ( i == 2 ) then
                    return
                end

                fnEnter(pnlEntry:GetValue())
            end

        intOffsetX = intOffsetX + ( w + 10 )
    end

	return frame
end

--[[ PANEL ]]
local PANEL = FindMetaTable("Panel")

function PANEL:InitTable(tbl)    
    self.table = tbl

    function self:GetColor(...) return tbl:GetColor(...) end
    function self:GetTextSize(...) return tbl:GetTextSize(...) end
    function self:DrawRect(...) return tbl:DrawRect(...) end
    function self:DrawMaterial(...) return tbl:DrawMaterial(...) end
end

--[[ PLAYER ]]
local PLAYER = FindMetaTable("Player")

function PLAYER:SlownLS_ATM_Balance()
    if ( not SlownLS.ATM.Account ) then return 0 end

    return tonumber(SlownLS.ATM.Account.balance)
end
