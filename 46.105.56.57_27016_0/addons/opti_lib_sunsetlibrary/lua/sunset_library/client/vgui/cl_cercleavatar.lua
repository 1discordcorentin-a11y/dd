-- oink.industries
-- lua source: addons/opti_lib_sunsetlibrary/lua/sunset_library/client/vgui/cl_cercleavatar.lua
local PANEL = {}

-- Initialize the panel
function PANEL:Init()
    
    self.vBase = vgui.Create("AvatarImage", self)
    self.vBase:Dock(FILL)
    self.vBase:SetPaintedManually(true)

end

-- Get the base avatar image
function PANEL:GetBase()
    return self.vBase
end

-- Set the player to get the avatar from
function PANEL:SetPlayer(pPlayer, iSize)
    self:GetBase():SetPlayer(pPlayer, iSize)
end

-- Set the steam ID to get the avatar from
function PANEL:SetSteamID(sID, iSize)
    self:GetBase():SetSteamID(sID, iSize)
end

-- Push the mask
function PANEL:PushMask(mask)

    render.ClearStencil()
    render.SetStencilEnable(true)

    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)

    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)

    mask(self)

    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(1)

end

-- Pop the mask
function PANEL:PopMask()

    render.SetStencilEnable(false)
    render.ClearStencil()

end

-- Draw the circle (SUNSET PERF 22/12/2026 : une seule fonction au lieu d'une neuve par image)
local function DrawCircle(self)

    draw.NoTexture()
    surface.SetDrawColor(color_white)
    surface.DrawPoly(self.tPoly)

end

-- Paint the circle mask for the avatar
function PANEL:Paint(w, h)

    -- Build the circle polygon only once per size instead of every frame (huge win when many avatars are shown)
    if not self.tPoly or self.iPolyW ~= w or self.iPolyH ~= h then

        self.tPoly = {}
        self.iPolyW, self.iPolyH = w, h

        local x, y = w / 2, h / 2
        for angPos = 1, 64 do -- 64 côtés : écart au cercle sous 0,15 pixel
            local rad = math.rad(angPos * 360 / 64)
            self.tPoly[angPos] = {
                x = x + math.cos(rad) * y,
                y = y + math.sin(rad) * y
            }
        end

    end

    self:PushMask(DrawCircle)

    self.vBase:PaintManual()
    self:PopMask()

end

vgui.Register("Sunset:CercleAvatar", PANEL)
