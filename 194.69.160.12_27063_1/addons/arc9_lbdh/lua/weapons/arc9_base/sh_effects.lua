-- oink.industries
-- lua source: addons/arc9_lbdh/lua/weapons/arc9_base/sh_effects.lua
function SWEP:DoEffects()
    if !IsFirstTimePredicted() then return end
    if self:GetProcessedValue("NoMuzzleEffect", true) then return end

    local muzz_qca = self:GetQCAMuzzle()

    if vFireInstalled and self:GetProcessedValue("ShootEnt") == "vfire_ball" then
        local data = EffectData()
        data:SetEntity(self)
        data:SetAttachment(muzz_qca)
        -- We use the same QCA logic ARC9 already calculated
        util.Effect("arc9_boc_flamethrower_vfire", data, true, true)
        -- If you want to skip the standard muzzle flash when firing fire:
        return
    end

    local data = EffectData()
    data:SetEntity(self)
    data:SetAttachment(muzz_qca)
    data:SetSurfaceProp(self:GetNthShot() % 2) -- hopefully nobody uses this on a muzzle effect

    local muzzle = "arc9_muzzleeffect"

    local muzefect = self:GetProcessedValue("MuzzleEffect", true)

    if !self:GetProcessedValue("MuzzleParticle", true) and muzefect then
        muzzle = muzefect
        data:SetScale(1)
        data:SetFlags(0)
        data:SetEntity(self:GetVM())
    end

    util.Effect(muzzle, data, true)

    if IsValid(self.ActiveAfterShotPCF) then
        self.ActiveAfterShotPCF:StopEmission()
    end
end

function SWEP:GetQCAMuzzle()
    local processedValue = self.GetProcessedValue
    return processedValue(self, "MuzzleEffectQCA", !processedValue(self, "Akimbo", true))
end

function SWEP:GetQCAEject()
    local processedValue = self.GetProcessedValue
    return processedValue(self, "CaseEffectQCA", !processedValue(self, "Akimbo", true))
end

function SWEP:GetQCAMagdrop()
    return self:GetProcessedValue("DropMagazineQCA", true) or self:GetProcessedValue("CaseEffectQCA", true)
end

SWEP.EjectedShells = {}

function SWEP:DoEject(index, attachment)
    if !IsFirstTimePredicted() then return end
    local processedValue = self.GetProcessedValue

    -- if self:GetProcessedValue("NoShellEject") then return end

    local eject_qca = attachment or self:GetQCAEject()

    local data = EffectData()
    data:SetEntity(self)
    data:SetAttachment(eject_qca)
    data:SetFlags(index or 0)

    for i = 1, processedValue(self, "ShellEffectCount", true) do
        util.Effect(processedValue(self, "ShellEffect", true) or "ARC9_shelleffect", data, true)
    end
end

function SWEP:GetTracerOrigin()
    local ow = self:GetOwner()
    local vm = ow.GetViewModel and ow:GetViewModel() or nil
    local wm = ow != LocalPlayer() or ow:IsNPC() or !ow:IsValid() or !vm:IsValid() or ow:ShouldDrawLocalPlayer()
    local att = self:GetQCAMuzzle()
    local muzz = self

    if !wm then
        muzz = vm
    end

    if muzz and muzz:IsValid() then
        local posang = muzz:GetAttachment(att)
        if !posang then return muzz:GetPos() end
        local pos = posang.Pos

        return pos
    end
end

function SWEP:GetMuzzleDevice(wm, n)
    if self:GetProcessedValue("IgnoreMuzzleDevice", true) then
        if wm then return self:GetWM() else return self:GetVM() end
    end

    local model
    local muzz
    local nthShot = n or self:GetNthShot()

    local ubgl = self:GetUBGL()

    if wm then
        model = self.WModel
        muzz = self:GetWM()

        if ubgl and self.MuzzleDeviceUBGLWM then
            if istable(self.MuzzleDeviceUBGLWM) then
                return self.MuzzleDeviceUBGLWM[(nthShot % #self.MuzzleDeviceUBGLWM) + 1]
            else
                return self.MuzzleDeviceUBGLWM
            end
        elseif self.MuzzleDeviceWM then
            if istable(self.MuzzleDeviceWM) then
                return self.MuzzleDeviceWM[(nthShot % #self.MuzzleDeviceWM) + 1]
            else
                return self.MuzzleDeviceWM
            end
        end
    else
        model = self.VModel
        muzz = self:GetVM()

        if ubgl and self.MuzzleDeviceUBGLVM then
            if istable(self.MuzzleDeviceUBGLVM) then
                return self.MuzzleDeviceUBGLVM[(nthShot % #self.MuzzleDeviceUBGLVM) + 1]
            else
                return self.MuzzleDeviceUBGLVM
            end
        elseif self.MuzzleDeviceVM then
            if istable(self.MuzzleDeviceVM) then
                return self.MuzzleDeviceVM[(nthShot % #self.MuzzleDeviceVM) + 1]
            else
                return self.MuzzleDeviceVM
            end
        end
    end

    if model then
        for i, k in pairs(model) do
            if k.IsMuzzleDevice then
                return k
            end
        end
    end

    return muzz
end

function SWEP:DrawEjectedShells()
    -- Called from the render path on every visible weapon, every frame. It used to build a fresh
    -- table plus a table.insert per surviving shell just to drop the invalid ones. Compact in
    -- place instead: same result, no allocation, no GC pressure.
    -- SWEP.EjectedShells is declared once on the class, so every weapon starts out pointing at the
    -- same table. The old code hid that by assigning a fresh table back to self on every draw;
    -- compacting in place would not, and all weapons would end up sharing one shell list. Give each
    -- weapon its own table the first time it draws.
    if !self.OwnEjectedShells then
        self.EjectedShells = {}
        self.OwnEjectedShells = true
    end

    local shells = self.EjectedShells
    local n = #shells
    local w = 0

    for i = 1, n do
        local k = shells[i]

        if k:IsValid() then
            k:DrawModel()
            w = w + 1
            shells[w] = k
        end
    end

    for i = w + 1, n do
        shells[i] = nil
    end
end
