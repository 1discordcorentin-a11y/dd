-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_5ca1ffc65a8c.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_ashop/lua/","ashop/code/object_types/title_code/effect/sh_text.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('EffectClass')
OBJECT_TYPE.DefaultRender = "Titles"
OBJECT_TYPE.UniqueIdentifier = "TitleEffect"

// Name, and extra data
OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('Style'),
        type = "UInt8",
        options = {
            required = true
        }
    },
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.NoChild = true
OBJECT_TYPE.BlockSlotEdit = true

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/title_code/sh_init.lua",[=[
ashop.titles = ashop.titles or {
    styles = {},
    colors = {}
}]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/title_code/text/cl_text.lua",[=[
local OBJECT_TYPE = {}
OBJECT_TYPE.Name = ashop.L('TextClass')
OBJECT_TYPE.UniqueIdentifier = "TitleText"

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:Dock(FILL)
    circleParent:SetMouseInputEnabled(false)

    local t = {}
    local str = item.metadata[1]
    
    for i = 1, string.len(str) do
        t[i] = utf8.sub(str, i, i )
    end

    function circleParent:Paint(w, h)
        //surface.SetDrawColor(ashop.rarity[item.rarity])
        //surface.SetMaterial(circle)
        //surface.DrawTexturedRect(w*0.1, h*0.1, w*0.8, h*0.8)

        ashop.DrawTitle(t, color_white, nil, w/2, h/2, item.metadata[1], TEXT_ALIGN_CENTER)
    end
end

function OBJECT_TYPE.OnLocalEquip(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    local t = {}

    for i = 1, string.len(item.metadata[1]) do
        t[i] = utf8.sub( item.metadata[1], i, i )
    end

    ply.ashop_splittedTitle = t
    ply.ashop_title = item.metadata[1]
end

function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnLocalRemove(ply)
    OBJECT_TYPE.OnRemove(ply)
end

function OBJECT_TYPE.OnLocalFPDraw(ply)
end

function OBJECT_TYPE.OnRemove(ply)
    ply.ashop_splittedTitle = nil
    ply.ashop_title = nil
end

local function drawTitle(ply, font, fontHeight)
    if ply.ashop_splittedTitle then
        ashop.DrawTitle(ply.ashop_splittedTitle, ply.ashop_titlecolor, ply.ashop_titlestyle, 0, -fontHeight*1.25, ply.ashop_title, nil, font)
    end
end

local offset = Vector( 0, 0, 75 )
local offsetHead = Vector(0, 0, 15)
local angHead = Angle( 0, 0, 90 )

local drawTbl = {}
// SUNSET PERF 29/10/2026 : capture client du 28/10 (~90 joueurs) : AShop:DrawTitle 492 Ko/s et ashop_draw 556 Ko/s.
// drawTbl etait recree 2 fois par image (passage du skybox puis du monde) et chaque titre a moins de 300 u
// ajoutait une table neuve {pos, ang, ply, police, 18}. La liste est maintenant videe sur place et ses entrees
// sont reprises d'une image a l'autre (drawPool). Memes titres, meme ordre, memes valeurs.
local drawPool = {}

hook.Add("PostDrawTranslucentRenderables", "AShop:DrawTitle", function()
    for k, v in ipairs(drawTbl) do
        cam.Start3D2D( v[1], v[2], 0.05 )
            drawTitle(v[3], v[4], v[5])
        cam.End3D2D()
    end

    for k = #drawTbl, 1, -1 do
        drawTbl[k] = nil
    end
end)

local function addDraw(pos, ang, ply, font, fontHeight)
    local n = #drawTbl + 1
    local e = drawPool[n]
    if !e then
        e = {}
        drawPool[n] = e
    end

    e[1], e[2], e[3], e[4], e[5] = pos, ang, ply, font, fontHeight
    drawTbl[n] = e
end

local addVec = Vector(0, 0, ashop.Config.TitleVerticalPosAdd or 0)

// SUNSET PERF 28/10/2026 : capture client du 28/10 (65-70 joueurs) : ashop_draw (PostPlayerDraw) 0,291 ms
// et 446 Ko/s. Pour chaque joueur avec un titre : 2 Vector pour la distance, et 13 objets s'il est a moins
// de 300 u. La position du joueur local et l'angle de vue (EyeAngles, vehicule) ne changent pas pendant
// une image : lus une fois par image. Les additions se font sur le Vector neuf de GetPos/GetBonePosition
// (memes operations, meme ordre) : memes positions et angles qu'avant.
local titleFrame, titleLocalPos
local titleAngFrame, titleAngY

function OBJECT_TYPE.OnPostPlayerDraw(ply, plyItem, item, inModelPanel)
    if inModelPanel then
        cam.Start2D()
            cam.IgnoreZ(true)

            ashop.DrawTitle(ply.ashop_splittedTitle, ply.ashop_titlecolor, ply.ashop_titlestyle, ScrW()/2, ScrH()*0.15, item.metadata[1])
            cam.IgnoreZ(false)
        cam.End2D()
    else
        // a toute distance : sunseteasy_scenes s'en sert jusqu'a 400 u (effet grosse tete)
        if hook.Run("ashop_OverrideTitleDrawingCam", ply, plyItem, item, inModelPanel) then return end

        local l = LocalPlayer()
        local frame = FrameNumber()
        if titleFrame ~= frame then
            titleFrame = frame
            titleLocalPos = l:GetPos()
        end

        local pos = ply:GetPos()
        if ( titleLocalPos:DistToSqr( pos ) > 300 * 300 ) then return end

        if titleAngFrame ~= frame then
            titleAngFrame = frame

            local ang = l:EyeAngles()
            if l:InVehicle() then
                ang = l:GetVehicle():LocalToWorldAngles( l:EyeAngles() )
            end

            ang:RotateAroundAxis( ang:Forward(), 90 )
            ang:RotateAroundAxis( ang:Right(), 90 )

            titleAngY = ang.y
        end

        local targethead = ply:LookupBone("ValveBiped.Bip01_Head1")
        if isnumber(targethead) then
            pos = ply:GetBonePosition(targethead)
            pos:Add(offsetHead)
        else
            pos:Add(offset)
        end

        angHead.y = titleAngY

        if Flux then
            addDraw(pos + Vector(0, 0, 0.5), angHead, ply, "ashop_3D2D_" .. ashop.Config.FontSizeTitle, 18)
        else
            pos:Add(addVec)
            addDraw(pos, angHead, ply, "ashop_3D2D_" .. ashop.Config.FontSizeTitle, 18)
        end
    end
end

hook.Add('ahud_afterSHUDDraw', "AShopDrawTitle", drawTitle)

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/title_code/text/sh_text.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('TextClass')
OBJECT_TYPE.DefaultRender = "Titles"
OBJECT_TYPE.UniqueIdentifier = "TitleText"

// Name, and extra data
OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('TextClass'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    }
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.NoChild = true
OBJECT_TYPE.BlockSlotEdit = true

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/trails/cl_trails.lua",[=[
local alreadyLoaded = {}

function ashop.loadParticle(fileName, particleName)
    if !fileName then return end
    if !alreadyLoaded[fileName] then
        alreadyLoaded[fileName] = {}
        game.AddParticles( fileName )
    end

    if !particleName then return end
    if !alreadyLoaded[fileName][particleName] then
        alreadyLoaded[fileName][particleName] = true
        PrecacheParticleSystem( particleName )
    end
end

local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('TrailsClass')
OBJECT_TYPE.UniqueIdentifier = "Trails"

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle, fullSize)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local c = fullSize and math.max(w, h) or math.max(w, h) * 0.4

    // What an hack...
    local SpawnI = vgui.Create( "DPanel" , circleParent ) -- SpawnIcon
    SpawnI:SetSize(c, c)
    SpawnI:Center()
    
    local r1
    function SpawnI:Paint(w, h)
        if !r1 then
            r1 = ashop.ui.RoundedBox(ashop.Config.round, 0, 0, w, h)
        end

        ashop.StartStencil()
            surface.SetDrawColor(1,1,1,1)
            draw.NoTexture()
            surface.DrawPoly(r1)
        ashop.ReplaceStencil(1)
            surface.SetDrawColor(255, 255, 255)
            surface.SetTexture(surface.GetTextureID(item.metadata[2]))
            surface.DrawTexturedRect(0, 0, w, h)
        ashop.EndStencil()
    end
end

// Rendering
function OBJECT_TYPE.OnLocalEquip(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    if !item.metadata[1] then
        OBJECT_TYPE.OnRemove(ply, plyItem, item)
        assert(item.metadata[6], "Trail particle-based don't have a file dir, item name: " .. item.name)

        ashop.loadParticle(item.metadata[6], item.metadata[2])

        // Get attachment
        if item.metadata[3] then
            local attach = ply:LookupAttachment(item.metadata[4] or '') or 0

            local particle = CreateParticleSystem( ply, item.metadata[2], PATTACH_POINT_FOLLOW, attach )
            plyItem.particle = {particle}
        else
            // Look at these tricks bro
            local mdl = ClientsideModel("models/hunter/blocks/cube025x025x025.mdl")
            mdl:SetMoveType( MOVETYPE_NONE )
            mdl:SetNoDraw(true)

            local b = ply:LookupBone(item.metadata[4] or '')
            
            if !b then 
                print('[AShop] This bone does not exist on this model:', ply:GetModel())
                print('[AShop] We will use the first, found bone')
            end

            local boneVec, boneAngle = ply:GetBonePosition(b or 1)
            mdl:Spawn()
            mdl:SetAngles(ply:GetAngles())
            mdl:SetPos(ply:GetPos())

            mdl:FollowBone(ply, b or 1)
            plyItem.particle = {CreateParticleSystem( mdl, item.metadata[2], 4, 0 ), mdl}
        end
    end
end

function OBJECT_TYPE.OnLocalRemove(ply, plyItem, item)
    OBJECT_TYPE.OnRemove(ply, plyItem, item)
end

// All players
function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item, metadataKey, oldValue, newValue)
    if IsValid(plyItem.particle) then
        plyItem.particle:Remove()
    end

    if !item.metadata[1] then return end

    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnRemove(ply, plyItem, item)
    if !plyItem.particle then return end

    if plyItem.particle[1] and plyItem.particle[1]:IsValid() then
        plyItem.particle[1]:StopEmission(false, true)
    end

    if IsValid(plyItem.particle[2]) then
        plyItem.particle[2]:Remove()
    end

    plyItem.particle = nil
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/trails/sh_trails.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('TrailsClass')
OBJECT_TYPE.DefaultRender = "Accessories"

// Name, and extra data
OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('Trails_1'),
        type = TYPE_BOOL,
        options = {
            required = true
        }
    },

    [2] = {
        name = ashop.L('Trails_2'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },

    [3] = {
        name = ashop.L('Trails_3'),
        type = TYPE_BOOL,
        options = {
            required = true
        }
    },

    [4] = {
        name = ashop.L('Trails_4'),
        type = TYPE_STRING,
    },

    [5] = {
        name = ashop.L('Trails_5'),
        type = TYPE_VECTOR,
        options = {
            maxVar = 2
        }
    },

    [6] = {
        name = ashop.L('Trails_6'),
        type = TYPE_STRING,
    },

    [7] = {
        name = ashop.L('Trails_7'),
        type = TYPE_COLOR,
    },

    [8] = {
        name = ashop.L('Trails_8'),
        type = TYPE_BOOL,
    },

    [9] = {
        name = ashop.L('Trails_9'),
        type = "UInt8",
    },

    [10] = {
        name = ashop.L('Trails_10'),
        type = "UInt8",
    },

    [11] = {
        name = ashop.L('Trails_11'),
        type = "UInt4",
    },
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.UniqueIdentifier = "Trails"

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/weapon/cl_weapon.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('TempWeaponClass')
OBJECT_TYPE.UniqueIdentifier = "TempWeapons"

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local wep = weapons.Get(item.metadata[1]) or ashop.DefaultWeaponsHL2[item.metadata[1]]
    local key

    if string.find(item.metadata[1], 'fas2') then
        key = "WM"
    elseif ashop.DefaultWeaponsHL2[item.metadata[1]] then
        key = 1
    else
        key = "WorldModel"
    end

    if !wep then return end

    local m = vgui.Create( "DModelPanel" , pnl ) -- SpawnIcon
    m:Dock(FILL)
    m:SetModel( wep[key] ) -- Model we want for this spawn icon
    m:SetMouseInputEnabled(false)
    m:SetPaintedManually(true)

    m.FarZ = 4096*10

    local mn, mx = m.Entity:GetRenderBounds()
    local size = 0
    size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
    size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
    size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )

    m:SetFOV( 45 )
    m:SetLookAt( (mn + mx) * 0.5 )
    m:SetCamPos( Vector(size, size, 0))

    function m:LayoutEntity() end

    function m:PreDrawModel(ent)
        render.SetLightingMode(1)
    end

    function m:PostDrawModel(ent)
        render.SetLightingMode(0)
    end

    if item.metadata[4] then
        m:SetCamPos(item.metadata[4])
    end

    return true, {m}
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/weapon/sh_weapon.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('TempWeaponClass')
OBJECT_TYPE.UniqueIdentifier = "TempWeapons"
OBJECT_TYPE.DefaultRender = "Consumables"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('TempWeapon_1'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },

    [2] = {
        name = ashop.L('TempWeapon_2'),
        type = "UInt16",
    },

    [3] = {
        name = ashop.L('TempWeapon_3'),
        type = "UInt16",
    },

    [4] = {
        name = ashop.L('TempWeapon_4'),
        type = TYPE_VECTOR,
        options = {
            maxVar = 180,
        }
    },
}

function OBJECT_TYPE.RestrictUse()
    if (TTT or TTT2) and GetRoundState and GetRoundState() != ROUND_PREP then
        return true
    end
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/weapon_perms/cl_permwep.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('PermWeaponClass')
OBJECT_TYPE.UniqueIdentifier = "PermanentWeapons"


function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    if ply.DModelPanel then
        ply.DModelPanel:EquipWeapon(ashop.GetItemAttribute(plyItem, item, 1))
    end
end

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local wep = weapons.Get(item.metadata[1]) or ashop.DefaultWeaponsHL2[item.metadata[1]]
    local key

    if string.find(item.metadata[1], 'fas2') then
        key = "WM"
    elseif ashop.DefaultWeaponsHL2[item.metadata[1]] then
        key = 1
    else
        key = "WorldModel"
    end

    local m = vgui.Create( "DModelPanel" , pnl ) -- SpawnIcon
    m:Dock(FILL)
    m:SetModel( wep[key] ) -- Model we want for this spawn icon
    m:SetMouseInputEnabled(false)
    m:SetPaintedManually(true)

    m.FarZ = 4096*10

    local mn, mx = m.Entity:GetRenderBounds()
    local size = 0
    size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
    size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
    size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )

    m:SetFOV( 45 )
    m:SetLookAt( (mn + mx) * 0.5 )

    local camPos = Vector(size, size, size)*1.25
    m:SetCamPos( camPos )

    function m:LayoutEntity() end

    function m:PreDrawModel(ent)
        render.SetLightingMode(1)
    end

    function m:PostDrawModel(ent)
        render.SetLightingMode(0)
    end

    if item.metadata[4] then
        m:SetCamPos(item.metadata[4])
    end

    return true, {m}
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/weapon_perms/sh_permwep.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('PermWeaponClass')
OBJECT_TYPE.DefaultRender = "Accessories"

// Name, and extra data
OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('TempWeapon_1'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },

    [2] = {
        name = ashop.L('TempWeapon_2'),
        type = "UInt16",
    },

    [3] = {
        name = ashop.L('TempWeapon_3'),
        type = "UInt16",
    },

    [4] = {
        name = ashop.L('TempWeapon_4'),
        type = TYPE_VECTOR,
        options = {
            maxVar = 180,
        }
    },
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.UniqueIdentifier = "PermanentWeapons"

function OBJECT_TYPE.RestrictUse()
    if (TTT or TTT2) and GetRoundState and GetRoundState() != ROUND_PREP then
        return true
    end
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/weapon_skins/cl_weaponskin.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('WeaponSkinClass')
OBJECT_TYPE.UniqueIdentifier = "WeaponSkins"

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, ignoreThat, fullSize)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local c = fullSize and math.max(w, h) or math.max(w, h) * 0.4

    // What an hack...
    local vmt = file.Read("materials/" .. item.metadata[1] .. ".vmt", 'GAME')
    local t = {
        ["$basetexture"] = item.metadata[1]
    }

    if vmt and string.find(vmt, 'AnimatedTexture') then
        t['Proxies'] = {
            ["AnimatedTexture"] = {
                ["animatedTextureVar"] = "$basetexture",
                ["animatedTextureFrameNumVar"] = "$frame",
                ["animatedTextureFrameRate"] = 30
            }
        }
    elseif vmt and string.find(vmt, 'TextureScroll') then
        t['Proxies'] = {
            ["TextureScroll"] = {
                ["texturescrollvar"] = "$baseTextureTransform",
                ["texturescrollrate"] = 0.1,
                ["texturescrollangle"] = 130
            }
        }
    end

    local mat = CreateMaterial('ashop_weptex_' .. item.metadata[1], "UnLitGeneric", t)

    local SpawnI = vgui.Create( "DPanel" , circleParent ) -- SpawnIcon
    SpawnI:SetSize(c, c)
    SpawnI:Center()
    
    local r1
    function SpawnI:Paint(w, h)
        if !r1 then
            r1 = ashop.ui.RoundedBox(ashop.Config.round, 0, 0, w, h)
        end

        ashop.StartStencil()
            surface.SetDrawColor(1, 1, 1, 1)
            draw.NoTexture()
            surface.DrawPoly(r1)
        ashop.ReplaceStencil(1)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(mat)
            surface.DrawTexturedRect(0, 0, w, h)
        ashop.EndStencil()
    end
end

function OBJECT_TYPE.OnPostPlayerDraw(ply, _, _, inModelPanel)
    if inModelPanel and !IsValid(inModelPanel.WeaponModel) then return end
    ashop.WeaponSkinApply(ply, inModelPanel and inModelPanel.WeaponModel or ply:GetActiveWeapon())
end

function OBJECT_TYPE.OnViewModelChanged(ply, plyItem, item, _, _, vm, wep)
    if !wep or !IsValid(vm) or !IsValid(wep) then return end

    // What a painful weapon pack
    if wep.IsFAS2Weapon then
        if IsValid(wep.W_Wep) then
            for i = 1, #wep.W_Wep:GetMaterials() do
                wep.W_Wep:SetSubMaterial(i-1, nil)
            end
        end

        if IsValid(wep.Wep) then
            for i = 1, #wep.Wep:GetMaterials() do
                wep.Wep:SetSubMaterial(i-1, nil)
            end
        end
    elseif wep.CW20Weapon then
        if IsValid(wep.CW_VM) then
            for i = 1, #wep.CW_VM:GetMaterials() do
                wep.CW_VM:SetSubMaterial(i-1, nil)
            end
        end
    elseif wep.Base == "mg_base" then
        local vm = LocalPlayer():GetActiveWeapon()
        if IsValid(vm) and IsValid(vm:GetViewModel()) then
            vm = LocalPlayer():GetActiveWeapon():GetViewModel()
            for i = 1, #vm:GetMaterials() do
                vm:SetSubMaterial(i-1, nil)
            end
        end
    elseif wep.IsTFAWeapon then
        wep.MaterialCached_W = nil
        wep.MaterialCached_V = nil

        for i = 1, #vm:GetMaterials() do
            vm:SetSubMaterial(i-1, nil)
        end

        for i = 1, #wep:GetMaterials() do
            wep:SetSubMaterial(i-1, nil)
        end
        wep.MaterialCached = false
    else
        for i = 1, #vm:GetMaterials() do
            vm:SetSubMaterial(i-1, nil)
        end
    end

    if !item then return end

    local skinWep = ply.ashop_skinwep
    local skinTable = ashop.weaponmaterials[wep:GetClass()]
	local skinPath = item.metadata[1]

    if !skinTable or !skinPath or !skinWep then return end

	if wep.IsFAS2Weapon then
        // Fas2, duh !
        if IsValid(wep.W_Wep) then
            for matID in pairs(skinTable.wm) do
                wep.W_Wep:SetSubMaterial(matID, skinPath)
            end
        end
    
        if IsValid(wep.Wep) then
            for matID in pairs(skinTable.vm) do
                wep.Wep:SetSubMaterial(matID, skinPath)
            end
        end

        // https://github.com/Facepunch/garrysmod-issues/issues/2473
        timer.Create('ashop_FixGmodSwitchWeapon', 0.5, 0, function()
            if ply:GetActiveWeapon() != wep then
                ashop.OnViewModelChanged(ply:GetViewModel(), ply:GetActiveWeapon())
                timer.Remove('ashop_FixGmodSwitchWeapon')
            end
        end)
    elseif wep.CW20Weapon then
        if IsValid(wep.CW_VM) then
            for matID in pairs(skinTable.vm) do
                wep.CW_VM:SetSubMaterial(matID, skinPath)
            end
        end
    elseif wep.IsTFAWeapon then
        for k, v in ipairs({
            {wep.MaterialTable_V, skinTable.vm, wep.vRenderOrder, wep.VElements},
            {wep.MaterialTable_W, skinTable.wm, wep.wRenderOrder, wep.WElements},
        }) do
            for index = 0, #v[3] do
                if !v[2][index] then continue end
                v[1][index+1] = skinPath
                local obj = (k == 1 and vm or wep)
                obj:SetSubMaterial(index, skinPath)
            end

            local tfadetect = ashop.Config.aggressiveTFASkinDetection
            if tfadetect and tfadetect[wep:GetClass()] then            
                for k, v in pairs(v[4]) do
                    if !v.model or !v.bone or v.bone == "" or !(v.active or v.active == nil) then continue end
                    v.material = skinPath
                end
            end
        end

        wep:ClearStatCache()
    elseif wep.Base == "mg_base" then
        for i=0, 2 do
            // Some of the weapons seems to override sometimes on equip
            timer.Simple(i, function()
                local vm = LocalPlayer():GetActiveWeapon()
                if !IsValid(vm) or vm != wep then return end
        
                vm = vm:GetViewModel()
                if !IsValid(vm) then return end

                for matID in pairs(skinTable.vm) do
                    vm:SetSubMaterial(matID, skinPath)
                end
            end)
        end
    else
        for matID in pairs(skinTable.vm) do
            vm:SetSubMaterial(matID, skinPath)
        end
    end
end

function OBJECT_TYPE.OnLocalEquip(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    ply.ashop_skinwep = plyItem.id

    if !ply:IsPlayer() then
        ashop.WeaponSkinApply(ply, ply.Weapon)
    else
        local wep = ply:GetActiveWeapon()
        local vm = ply:GetViewModel()
        OBJECT_TYPE.OnViewModelChanged(ply, plyItem, item, nil, nil, vm, wep)
    end
end

function OBJECT_TYPE.OnLocalRemove(ply, plyItem, item)
    OBJECT_TYPE.OnRemove(ply, plyItem, item)
end

function OBJECT_TYPE.OnRemove(ply, plyItem, item)
    ply.ashop_skinwep = nil

    if !ply:IsPlayer() then
        ashop.WeaponSkinApply(ply, ply.Weapon)
    else
        local wep = ply:GetActiveWeapon()
        local vm = ply:GetViewModel()
        OBJECT_TYPE.OnViewModelChanged(ply, plyItem, item, nil, nil, vm, wep)
        ashop.WeaponSkinApply(ply, wep)
    end
end

// All players
function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item, metadataKey, oldValue, newValue)
    if !ply:IsPlayer() then
        ashop.WeaponSkinApply(ply, ply.Weapon)
    end
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/weapon_skins/sh_weaponskin.lua",[=[
local OBJECT_TYPE = {}

ashop.DefaultWeaponsHL2 = {
    ["weapon_357"] = {
        "models/weapons/w_357.mdl",
        "models/weapons/c_357.mdl",
    },
    ["weapon_pistol"] = {
        "models/weapons/w_pistol.mdl",
        "models/weapons/c_pistol.mdl",
    },
    ["weapon_bugbait"] = {
        "models/weapons/w_bugbait.mdl",
        "models/weapons/c_bugbait.mdl",
    },
    ["weapon_crossbow"] = {
        "models/weapons/w_crossbow.mdl",
        "models/weapons/c_crossbow.mdl",
    },
    ["weapon_crowbar"] = {
        "models/weapons/w_crowbar.mdl",
        "models/weapons/c_crowbar.mdl",
    },
    ["weapon_physcannon"] = {
        "models/weapons/w_Physics.mdl",
        "models/weapons/c_physcannon.mdl",
    },
    ["weapon_ar2"] = {
        "models/weapons/w_irifle.mdl",
        "models/weapons/c_irifle.mdl",
    },
    ["weapon_rpg"] = {
        "models/weapons/w_rocket_launcher.mdl",
        "models/weapons/c_rpg.mdl",
    },
    ["weapon_shotgun"] = {
        "models/weapons/w_shotgun.mdl",
        "models/weapons/c_shotgun.mdl",
    },
    ["weapon_smg1"] = {
        "models/weapons/w_smg1.mdl",
        "models/weapons/c_smg1.mdl",
    },
    ["weapon_stunstick"] = {
        "models/weapons/w_stunbaton.mdl",
        "models/weapons/c_stunstick.mdl",
    }
}

function ashop.WeaponSkinApply(ply, wep)
    if !wep or !IsValid(wep) then return end

	local skinWep = ply.ashop_skinwep
    if skinWep == wep.ashop_weaponskin then return end
    local c = wep.ashop_WepClass or wep:GetClass()
	wep.ashop_weaponskin = skinWep

    for i = 1, table.Count(wep:GetMaterials()) do
        wep:SetSubMaterial(i-1, nil)
    end

    if !skinWep then return end
    
    local skinTable = ashop.weaponmaterials[c]
    if !skinTable then return end
    local plyItem = ply.ashop_data.items[ply.ashop_skinwep]
	local skinPath = ashop.GetItemAttribute(plyItem, ashop.items[plyItem.item_id], 1)
    
    if !skinPath then return end

	if wep.IsFAS2Weapon then
        if CLIENT then
            if IsValid(wep.W_Wep) then
                for i = 1, table.Count(wep.W_Wep:GetMaterials()) do
                    wep.W_Wep:SetSubMaterial(i-1, nil)
                end
    
                for matID, _ in pairs(skinTable.wm) do
                    wep.W_Wep:SetSubMaterial(matID, (v != 0 and skinPath or nil))
                end
            end
    
            if IsValid(wep.Wep) then
                for i = 1, table.Count(wep.Wep:GetMaterials()) do
                    wep.Wep:SetSubMaterial(i-1, nil)
                end
    
                for matID, _ in pairs(skinTable.vm) do
                    wep.Wep:SetSubMaterial(matID, (v != 0 and skinPath or nil))
                end
            end
        end
    elseif wep.CW20Weapon and !wep.DrawTraditionalWorldModel then
        if IsValid(wep.WMEnt) then
            for i = 1, table.Count(wep.WMEnt:GetMaterials()) do
                wep.WMEnt:SetSubMaterial(i, nil)
            end

            for matID, _ in pairs(skinTable.wm) do
                wep.WMEnt:SetSubMaterial(matID, skinPath)
            end
        end
    elseif wep.m_WorldModel then
        if IsValid(wep.m_WorldModel) then
            for i = 1, table.Count(wep.m_WorldModel:GetMaterials()) do
                wep.m_WorldModel:SetSubMaterial(i, nil)
            end

            for matID, _ in pairs(skinTable.wm) do
                wep.m_WorldModel:SetSubMaterial(matID, skinPath)
            end
        end
    else
        for matID, _ in pairs(skinTable.wm) do
            wep:SetSubMaterial(matID, skinPath)
        end
    end
end

OBJECT_TYPE.Name = ashop.L('WeaponSkinClass')
OBJECT_TYPE.DefaultRender = "Weapons"

// Name, and extra data
OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = "Skin Dir",
        type = TYPE_STRING,
        options = {
            required = true
        }
    },
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.NoChild = true
OBJECT_TYPE.BlockSlotEdit = true
OBJECT_TYPE.UniqueIdentifier = "WeaponSkins"

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/wearable/cl_wearable.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('ClothesClass')
OBJECT_TYPE.UniqueIdentifier = "Wearables"

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle, fullSize)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)
    circleParent:SetPaintedManually(true)

    local c = fullSize and math.max(w, h) or math.max(w, h) * 0.6

    local SpawnI = vgui.Create( "DModelPanel" , circleParent )
    SpawnI:SetSize(c, c)
    SpawnI:Center()
    SpawnI:SetModel(item.metadata[1])
    SpawnI:SetMouseInputEnabled(false)
    SpawnI:SetPaintedManually(true)

    local oldPaint = SpawnI.Paint
    function SpawnI:Paint(w, h)
        oldPaint(SpawnI, w, h)
    end
    
    if item.metadata[11] and isnumber(item.metadata[11]) then
        SpawnI.Entity:SetSkin(item.metadata[11])
    end

    if item.metadata[9] then
        SpawnI:SetColor(item.metadata[9])
    end
    local mdlMin, mdlMax = SpawnI.Entity:GetModelBounds()
    local center = (mdlMax - mdlMin)/2 + mdlMin
    local tab = PositionSpawnIcon(SpawnI.Entity, center)

    function SpawnI:PreDrawModel(ent)
        render.SetLightingMode(1)
    end

    function SpawnI:PostDrawModel(ent)
        render.SetLightingMode(0)
    end

    if item.metadata[13] then
        tab.origin = item.metadata[13]
    end

    SpawnI:SetFOV(tab.fov)
    SpawnI:SetCamPos(tab.origin)
    SpawnI:SetLookAt(center)

    function SpawnI:LayoutEntity() end
    SpawnI.ZFar = tab.zfar

    if item.metadata[12] then
        // Have fun looking the DModelPanel code for an explanation
        SpawnI:SetCamPos(( tab.origin - center ):Angle():Forward() * item.metadata[12])
    end

    return true, {SpawnI}
end

function OBJECT_TYPE.OnLocalEquip(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

local emptyAng = Angle()
local emptyVec = Vector()
local vec1 = Vector(1, 1, 1)
local seqAnim, actAnim = "idle_camera", ACT_HL2MP_IDLE_CAMERA

local function playEquipAnim(ply)
    local seqNum = ply:LookupSequence(seqAnim)
    local seqDur = ply:SequenceDuration(seqNum)/4

    if ply:IsPlayer() then
        hook.Add("CalcMainActivity", "ashop_animwearable", function(plyAnim, vel)
            if ply == plyAnim then
                return actAnim, seqNum
            end
        end)

        timer.Simple(seqDur, function()
            hook.Remove("CalcMainActivity", "ashop_animwearable")
        end)
    end
end

// Ghetto trick
// I can't verify if the player was visible this frame
// So I use the last frame
// PrepLayerDraw does not work, since some PM are rendered after some accessories ( Ex. Opaque acc, translucent ply )
// I can't use DrawModel because of bonemerged accessories
// It could be do-able, but this would be painful

// SUNSET PERF 29/10/2026 : capture client du 28/10 (~90 joueurs) : ashop_AddFrameWearable (PrePlayerDraw) 21 Ko/s et
// ashop_ClearFrameWearable (PostRender) 4 Ko/s : la table des joueurs dessines etait recreee a chaque image puis
// regrandie joueur par joueur. Deux tables gardees et videes sur place : memes contenus.
// Elles vivent dans ashop.wearFrame et les RenderOverride les relisent a chaque appel : un lua refresh de ce fichier
// ne fige plus les accessoires (avant : RenderOverride lies aux anciennes locales, plus jamais mises a jour).
// Au 1er refresh depuis l'ancien fichier, ses deux tables sont reprises dans les upvalues de son hook PostRender.
local wearFrame = ashop.wearFrame
if !wearFrame then
    wearFrame = { cur = {}, post = {} }

    local tRender = hook.GetTable().PostRender
    local fOld = tRender and tRender["ashop_ClearFrameWearable"]
    if isfunction(fOld) and debug and isfunction(debug.getupvalue) then
        for i = 1, 255 do
            local sName, v = debug.getupvalue(fOld, i)
            if sName == nil then break end
            if sName == "wasRenderedThisFrame" and istable(v) then wearFrame.cur = v end
            if sName == "wasRenderedPostFrame" and istable(v) then wearFrame.post = v end
        end
    end

    ashop.wearFrame = wearFrame
end

hook.Add('PrePlayerDraw', 'ashop_AddFrameWearable', function(ply)
    wearFrame.cur[ply] = true
end)

hook.Add('PostRender', 'ashop_ClearFrameWearable', function()
    local old = wearFrame.post
    wearFrame.post = wearFrame.cur

    for k in pairs(old) do
        old[k] = nil
    end
    wearFrame.cur = old
end)

local function wearRenderOverride(cm, ply)
    function cm:RenderOverride(f)
        if wearFrame.post[ply] then
            self:DrawModel(f)
        end
    end
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    // item object: {itemTable, metadata, sub_category}
    local boneName = ashop.GetSubTypeAttributeByPlayerItem(plyItem, 1)
    local model = ashop.GetItemAttribute(plyItem, item, 1)
    local pac3 = ashop.GetItemAttribute(plyItem, item, 2)

    local boneID = ply:LookupBone(boneName)

    if !boneID then
        print('[AShop] Wearable object_type. This model "' .. ply:GetModel() .. '" does not have the bone "' .. boneName .. '"')
        return
    end

    playEquipAnim(ply)
    local cm = ClientsideModel(model)
    cm.owner = ply:GetClass()
    cm:SetPredictable(false)

    if !ply:IsPlayer() then
        cm:SetNoDraw(true)
    elseif ply == LocalPlayer() then
        function cm:RenderOverride(f)
            // The issue is that PrePlayerDraw may not use the correct flags to render
            // the prop, I think. This way is less intrusive since it let source
            // handle rendering flags without having me to interfere with a custom
            // entity or any bullshit.
            if (!ply.ShouldDrawLocalPlayer or ply:ShouldDrawLocalPlayer()) then
                self:DrawModel(f)
            end
        end
    else
        wearRenderOverride(cm, ply)
    end

    local offsetPos = (ashop.GetItemAttribute(plyItem, item, 3) or emptyVec) +
        (ashop.GetItemAttribute(plyItem, item, 6) or emptyVec)

    local offsetAng = (ashop.GetItemAttribute(plyItem, item, 4) or emptyAng) +
        (ashop.GetItemAttribute(plyItem, item, 5) or emptyAng)

    local offsetScale = vec1 *
        (ashop.GetItemAttribute(plyItem, item, 7) or vec1) +
        (ashop.GetItemAttribute(plyItem, item, 8) or emptyVec)

    offsetScale.x = math.Clamp(offsetScale.x, 0.02, 5)
    offsetScale.y = math.Clamp(offsetScale.y, 0.02, 5)
    offsetScale.z = math.Clamp(offsetScale.z, 0.02, 5)

    if offsetScale != emptyVec then
        local mat = Matrix()
        mat:Scale(offsetScale)
        cm:EnableMatrix("RenderMultiply", mat)
    end

    local s = ashop.GetItemAttribute(plyItem, item, 11)
    cm:SetSkin(isnumber(s) and s or 1)

    local clr = ashop.GetItemAttribute(plyItem, item, 9)
    if clr then
        cm:SetRenderMode(RENDERMODE_TRANSCOLOR)
        cm:SetColor(clr)
    end
    
    if pac and pac3 and ashop.pac3[pac3] and ashop.pac3[pac3].outfit then
        local e = ashop.pac3[pac3].model_attach and cm or ply

        pac.SetupENT(e)
        e:AttachPACPart(ashop.pac3[pac3].outfit)
    end

    if item.metadata[10] then
        cm:SetParent(ply)
        cm:AddEffects(EF_BONEMERGE)
    end

    cm:Spawn()

    if ply.Team and ashop.Config.jobsBlockEquipAccessories[ply:Team()] and IsValid(cm) then
        cm:Remove()
    end

    plyItem.ent = {cm, boneName, model, offsetPos, offsetAng, offsetScale}
end

function OBJECT_TYPE.OnLocalRemove(ply, plyItem, item)
    OBJECT_TYPE.OnRemove(ply, plyItem, item)
end

function OBJECT_TYPE.OnLocalFPDraw(ply)
end

// All players
function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item, metadataKey, oldValue, newValue)
    if !plyItem.ent then return end

    local cm = plyItem.ent[1]

    if metadataKey == 1 then
        if IsValid(cm) then
            cm:Remove()
        end

        OBJECT_TYPE.OnEquip(ply, plyItem, item)
    elseif metadataKey == 5 or metadataKey == 4 then
        plyItem.ent[5] = (ashop.GetItemAttribute(plyItem, item, 4) or emptyAng) +
            (ashop.GetItemAttribute(plyItem, item, 5) or emptyAng)
    elseif metadataKey == 3 or metadataKey == 6 then
        plyItem.ent[4] = (ashop.GetItemAttribute(plyItem, item, 3) or emptyVec) +
            (ashop.GetItemAttribute(plyItem, item, 6) or emptyVec)
    elseif metadataKey == 7 or metadataKey == 8 then
        plyItem.ent[6] = vec1 *
            (ashop.GetItemAttribute(plyItem, item, 7) or vec1) +
            (ashop.GetItemAttribute(plyItem, item, 8) or emptyVec)

        plyItem.ent[6].x = math.Clamp(plyItem.ent[6].x, 0.02, 5)
        plyItem.ent[6].y = math.Clamp(plyItem.ent[6].y, 0.02, 5)
        plyItem.ent[6].z = math.Clamp(plyItem.ent[6].z, 0.02, 5)

        local mat = Matrix()
        mat:Scale(plyItem.ent[6])
        cm:EnableMatrix("RenderMultiply", mat)
    elseif metadataKey == 9 then
        if newValue then
            cm:SetColor(newValue)
            cm:SetRenderMode(RENDERMODE_TRANSCOLOR)
        else
            cm:SetRenderMode(0)
            cm:SetColor(color_white)
        end
    elseif metadataKey == 11 then
        cm:SetSkin(newValue or 1)
    elseif metadataKey == 2 then
        if oldValue and ashop.pac3[oldValue] and ashop.pac3[oldValue].outfit then
            ply:RemovePACPart(ashop.pac3[oldValue].outfit)
        end

        if newValue and ashop.pac3[newValue] and ashop.pac3[newValue].outfit then
            if !ply.AttachPACPart then
                pac.SetupENT(ply)
            end

            ply:AttachPACPart(ashop.pac3[newValue].outfit)
        end
    elseif metadataKey == 10 then
        if newValue then
            cm:AddEffects(EF_BONEMERGE)
        else
            cm:RemoveEffects(EF_BONEMERGE)
        end
    elseif metadataKey == 11 then
        cm:SetSkin(newValue or 0)
    end
end

function OBJECT_TYPE.OnRemove(ply, plyItem, item)
    if plyItem.ent then
        local pac3 = ashop.GetItemAttribute(plyItem, item, 2)

        if pac3 and ashop.pac3[pac3] then
            if ashop.pac3[pac3].model_attach then
                plyItem.ent[1]:RemovePACPart(ashop.pac3[pac3].outfit)
            else
                ply:RemovePACPart(ashop.pac3[pac3].outfit)
            end
        end

        plyItem.ent[1]:Remove()
        playEquipAnim(ply)
    end

    plyItem.ent = nil
end

// SUNSET PERF 21/12/2026 : le cache cacheResults et son hook "AShop_WearShow" ne servaient jamais (la premiere valeur
// n'etait posee nulle part) : retires, avec leur minuteur.
timer.Remove("AShop_ClearCacheResults")

// Numero de l'os d'un modele : LookupBone compare le nom a tous les os du squelette, a chaque image et pour chaque
// accessoire. Il ne depend que du modele. (false = os absent ; nil relu, le modele n'est peut-etre pas charge)
local tOs = {}
local function trouverOs(ply, boneName)
    local mdl = ply:GetModel()
    if !mdl then return ply:LookupBone(boneName) end
    local t = tOs[mdl]
    if !t then
        t = {}
        tOs[mdl] = t
    end
    local id = t[boneName]
    if id == nil then
        id = ply:LookupBone(boneName)
        if id then t[boneName] = id end
    end
    return id
end

// SUNSET PERF 29/10/2026 : capture client du 28/10 : ashop_draw (PostPlayerDraw) 556 Ko/s, surtout ici : par accessoire et
// par dessin, GetBoneMatrix + GetTranslation + GetAngles + LocalToWorld (2) = 5 objets neufs, tous necessaires au calcul
// exact sauf GetTranslation : la translation (colonne 4 de la matrice) est lue avec GetField dans un Vector reutilise,
// memes flottants (LocalToWorld ne garde pas le Vector). Verifie au chargement, sinon on garde GetTranslation.
local boneTrans = Vector()
local transByField = false
do
    local ok, res = pcall(function()
        local m = Matrix()
        m:SetTranslation(Vector(1.5, -2.25, 3.125))
        local v = m:GetTranslation()
        return m:GetField(1, 4) == v.x and m:GetField(2, 4) == v.y and m:GetField(3, 4) == v.z
    end)
    transByField = ok and res == true
end

function OBJECT_TYPE.OnPostPlayerDraw(ply, plyItem, item, inModelPanel)
    if !plyItem.ent or item.metadata[10] then return end

    local cm = plyItem.ent[1]
    if ply.Team and ashop.Config.jobsBlockEquipAccessories[ply:Team()] then
        if IsValid(cm) then
            plyItem.ent[1]:Remove()
        end

        return
    end

    if !IsValid(cm) then
        // un essai par seconde : si l'os n'existe pas sur ce modele, OnEquip ne cree rien (et l'ecrit dans la console)
        local ent, t = plyItem.ent, RealTime()
        if (ent.prochainEssai or 0) > t then return end
        ent.prochainEssai = t + 1

        OBJECT_TYPE.OnEquip(ply, plyItem, item)
        cm = plyItem.ent[1]
        if !IsValid(cm) then return end
    end

    local boneID = trouverOs(ply, plyItem.ent[2])

    if !inModelPanel then
        if !boneID then
            cm:SetNoDraw(true)
            return
        elseif cm:GetNoDraw() then
            cm:SetNoDraw(false)
        end
    end

    // Uh oh, lag deleted it
    local matrix = ply:GetBoneMatrix(boneID)
    if !matrix then return end
    local trans
    if transByField then
        boneTrans:SetUnpacked(matrix:GetField(1, 4), matrix:GetField(2, 4), matrix:GetField(3, 4))
        trans = boneTrans
    else
        trans = matrix:GetTranslation()
    end
    local bonePos, boneAng = LocalToWorld( plyItem.ent[4], plyItem.ent[5], trans, matrix:GetAngles() )

    cm:SetPos(bonePos)
    cm:SetAngles(boneAng)
    cm:SetupBones()

    if !inModelPanel then
        //cm:DrawModel(8)
    else
        // Don't throw tomatoes at me, this is how DModelPanel manage this
        if cm.RemovePACPart then
            pac.ShowEntityParts(cm)
            pac.ForceRendering(true)
            cm:SetupBones()
            pac.FlashlightDisable(true)

            force_draw_localplayer = true
        end
        local c = cm:GetColor()
        local old_r, old_g, old_b = render.GetColorModulation()

        render.SetColorModulation( c.r / 255, c.g / 255, c.b / 255 )
        cm:DrawModel()
        render.SetColorModulation( old_r, old_g, old_b )

        if cm.RemovePACPart then
            pac.RenderOverride(cm, "opaque")
            pac.RenderOverride(cm, "translucent")

            force_draw_localplayer = false

            pac.FlashlightDisable(false)
            pac.ForceRendering(false)
        end
    end
end

ashop.RegisterObjectType(OBJECT_TYPE)

// SUNSET PERF 29/10/2026 : lua refresh depuis l'ancien fichier : les accessoires deja portes par les autres joueurs
// gardent un RenderOverride lie a ses locales (wasRenderedPostFrame) : on les rebranche sur ashop.wearFrame.
// Ceux du joueur local (ShouldDrawLocalPlayer) et ceux deja crees par ce fichier n'en ont pas besoin.
if debug and isfunction(debug.getupvalue) then
    local function usesOldFrame(fn)
        if !isfunction(fn) then return false end
        for i = 1, 255 do
            local sName = debug.getupvalue(fn, i)
            if sName == nil then return false end
            if sName == "wasRenderedPostFrame" then return true end
        end
        return false
    end

    local wearID = ashop.GetObjectTypeIDByUID('Wearables', true)
    for _, ply in ipairs(player.GetAll()) do
        local data = ply.ashop_data
        local equipped = wearID and data and data.items and data.equipped and data.equipped[wearID]
        if !equipped then continue end

        for _, slots in pairs(equipped) do
            for _, plyItemID in pairs(slots) do
                local plyItem = data.items[plyItemID]
                local cm = plyItem and istable(plyItem.ent) and plyItem.ent[1]
                if IsValid(cm) and usesOldFrame(cm.RenderOverride) then
                    wearRenderOverride(cm, ply)
                end
            end
        end
    end
end



// Cmd
// SUNSET PERF 29/10/2026 : lua refresh : backtrack (accessoires retires via le menu radial) gardee dans ashop.wearBacktrack ;
// au 1er refresh depuis l'ancien fichier, reprise dans les upvalues de son ancienne commande.
local backtrack = ashop.wearBacktrack
if !backtrack then
    backtrack = {}

    local fOld = concommand.GetTable()["ashop_openclothesmenu"]
    if isfunction(fOld) and debug and isfunction(debug.getupvalue) then
        for i = 1, 255 do
            local sName, v = debug.getupvalue(fOld, i)
            if sName == nil then break end
            if sName == "backtrack" and istable(v) then
                backtrack = v
                break
            end
        end
    end

    ashop.wearBacktrack = backtrack
end

concommand.Add("ashop_OpenClothesMenu", function()
    local ply = LocalPlayer()
    local b = ashop.GetObjectTypeIDByUID('Wearables')

    local l = {}
    backtrack = backtrack or {}

    for k, v in pairs(ashop.object_types[b].sub_cat) do
        local equipped, count = ply:AShop_SlotStateGet(b, k)
        backtrack[k] = backtrack[k] or {}

        if count < 1 then continue end

        for i = 1, count do
            if !equipped[i] and (!backtrack[k][i] or !ply.ashop_data.items[backtrack[k][i]]) then continue end

            local t = {
                name = v.name .. ": " .. i,
                data = {
                    subCat = k,
                    slotID = i,
                    item = equipped[i] or backtrack[k][i],
                    isEquipped = equipped[i] != nil,
                    count = count
                },
            }

            table.insert(l, t)

            local c = t.data.isEquipped and color_white or ColorAlpha(color_white, 100)

            if string.StartsWith(v.metadata[2], 'ht') then
                ashop.ui.setMaterialByLink(v.metadata[2], {
                    ["$translucent"] = 1,
                }, function(m)
                    t.data.drawMe = function(x, y, w, h)
                        surface.SetMaterial(isfunction(m) and m() or m)
                        surface.SetDrawColor(c)
                        surface.DrawTexturedRect(x, y, w, h)
                    end
                end, 'UnlitGeneric')
            else
                t.data.drawMe = function(x, y, w, h)
                    draw.SimpleText(v.metadata[2], 'ashop_icon_50', x+w/2, y+h/2, c, 1, 1)
                end
            end

            ashop.ui.setMaterialByLink(v.metadata[2], nil, function(m)
                t.data.mat = m
            end, 'UnlitGeneric')
        end
    end

    if table.IsEmpty(l) then return end

    local u = vgui.Create('AShop_RadialMenu')
    function u:CallbackItem(data)
        net.Start('ashop_PlayerEquippedItem')
            net.WriteUInt(data.item, ashop.Config.BitsPlyItemID)
            net.WriteBool(true)
            net.WriteUInt(data.slotID, math.ceil(math.log(data.count, 2)))
        net.SendToServer()

        backtrack[data.subCat][data.slotID] = data.item
        u:Remove()
    end

    function u:DrawItem(data, x, y, w, h, key)
        if data.drawMe then
            data.drawMe(x, y, w, h)
            draw.NoTexture()
        end
    end

    u.desc = "Remove/Add an accessory"

    u:SetContents(table.Count(l), l)
end)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/wearable/sh_wearable.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('ClothesClass')
OBJECT_TYPE.DefaultRender = "Accessories"

// Name, and extra data
OBJECT_TYPE.SubCategoriesParameters = {
    {ashop.L('Bone'), TYPE_STRING},
    {ashop.L('PictureLinkNotOverride'), TYPE_STRING},
}

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('Clothes_1'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },

    [2] = {
        name = ashop.L('Pac3'),
        type = "UInt12",
    },

    [3] = {
        name = ashop.L('Pos'),
        type = TYPE_VECTOR,
        options = {
            maxVar = 55,
        }
    },

    [4] = {
        name = ashop.L('Ang'),
        type = TYPE_ANGLE,
        options = {
            maxVar = 180,
        }
    },

    [5] = {
        name = ashop.L('Clothes_5'),
        type = TYPE_ANGLE,
        options = {
            maxVar = 15,
        },
        userEditable = true
    },

    [6] = {
        name = ashop.L('Clothes_6'),
        type = TYPE_VECTOR,
        options = {
            maxVar = 5,
        },
        userEditable = true
    },

    [7] = {
        name = ashop.L('Scale'),
        type = TYPE_VECTOR,
        options = {
            maxVar = 3,
            minVar = 0.01

        },
        defaultValue = Vector(1, 1, 1)
    },

    [8] = {
        name = ashop.L('UserScale'),
        type = TYPE_VECTOR,

        userEditable = true,
        options = {
            maxVar = 0.25
        }
    },

    [9] = {
        name = ashop.L('Color'),
        type = TYPE_COLOR,
    },

    [10] = {
        name = ashop.L('Bonemergable'),
        type = TYPE_BOOL
    },

    [11] = {
        name = ashop.L('SkinID'),
        type = "UInt5"
    },

    [12] = {
        name = ashop.L('PreviewDistance'),
        type = "FLOAT",
    },

    [13] = {
        name = ashop.L('PreviewPos'),
        type = TYPE_VECTOR,
        options = {
            maxVar = 200,
        }
    },
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.UniqueIdentifier = "Wearables"

OBJECT_TYPE.DefaultSubCategories = {
    [ashop.L('ClothesDefaultHat')] = {"ValveBiped.Bip01_Head1", '5'},
    [ashop.L('ClothesDefaultBack')] = {"ValveBiped.Bip01_Spine2", '8'},
    [ashop.L('ClothesDefaultFacemask')] = {"ValveBiped.Bip01_Head1", '6'},
    [ashop.L('ClothesDefaultGlasses')] = {"ValveBiped.Bip01_Head1", '7'},
    [ashop.L('ClothesDefaultNeck')] = {"ValveBiped.Bip01_Neck1", '9'},
}

ashop.RegisterObjectType(OBJECT_TYPE)

// Compatibility
local PLAYER = FindMetaTable("Player")
local cacheUID

function PLAYER:ashop_equippedModel(mdl)
    if !cacheUID then
        cacheUID = ashop.GetObjectTypeIDByUID('Wearables')
    end

    if !self.ashop_data or !self.ashop_data.equipped or !self.ashop_data.equipped[cacheUID] then return false end

    local c = self.ashop_data.equipped[cacheUID]

    for _, slots in pairs(c or {}) do
        for slotID, plyItemID in pairs(slots) do
            local plyItem = self.ashop_data.items[plyItemID]

            local item = ashop.items[plyItem.item_id]
            if !item then continue end

            local model = ashop.GetItemAttribute(plyItem, item, 1)

            if model and model == mdl then
                return true
            end
        end
    end

    return false
end]=])
A("addons/gms_ashop/lua/","ashop/code/players/equip/cl_init.lua",[=[
function ashop.EquipChange(e, plyItemID, slot, is_remove)
    e:AShop_ItemEquip(plyItemID, slot, is_remove)
end

function ashop.UnequipAll(e)
    if !e or !e.ashop_data or !e.ashop_data.equipped then return end

    // UnequipAll is called every SetModel
    // UnequippAll will call PlayerModel Unequip
    // That will call SetModel
    // = infinite loop
    local good, objectTypeID, objectType = pcall(ashop.GetObjectTypeIDByUID, 'PlayerModel')
    for object_typeID, v in pairs(e.ashop_data.equipped) do
        if object_typeID == objectTypeID then continue end
        for sub_type, j in pairs(v) do
            for slot, plyItemID in pairs(j) do
                ashop.EquipChange(e, plyItemID, slot, true)
            end
        end
    end
end

hook.Add('ashop_unequip', 'ashop_callobjecttype', function(e, slot, item, plyItem)
    local object_type = ashop.object_types[item.object_types]
    assert(object_type, "Object_type does not exist")

    if e == LocalPlayer() and object_type.OnLocalRemove then
        if object_type.OnLocalRemove then
            object_type.OnLocalRemove(e, plyItem, item)
        end
    else
        if object_type.OnRemove then
            object_type.OnRemove(e, plyItem, item)
        end
    end
end)

// TODO: Cache player value, if he didn't changed items
local function loopHook(ply, isModelPanel, funcName, ...)
    -- `equipped` testé ici: évite l'alloc d'une table vide (`or {}`) à chaque frame
    -- par joueur dessiné (PostPlayerDraw) -> ~6000 tables/sec inutiles à 100 joueurs.
    if !ply.ashop_data or !ply.ashop_data.items or !ply.ashop_data.equipped then return false end

    local fired = false
    for objectTypeID, subCatTable in pairs(ply.ashop_data.equipped) do
        local o = ashop.object_types[objectTypeID]
        if !o[funcName] then continue end
    
        for subCatID, slots in pairs(subCatTable) do
            for slotID, plyItemID in pairs(slots) do
                local plyItem = ply.ashop_data.items[plyItemID]
                o[funcName](ply, plyItem, ashop.items[plyItem.item_id], isModelPanel, slotID, ...)
                fired = true
            end
        end
    end

    return fired
end

function ashop.OnViewModelChanged(vm, wep)
    local fired = loopHook(LocalPlayer(), false, 'OnViewModelChanged', vm, wep)

    if !fired then
        // Fallback for skins, reset it.
        local b = ashop.GetObjectTypeIDByUID('WeaponSkins', true)
        if !b then return end

        ashop.object_types[b].OnViewModelChanged(LocalPlayer(), nil, nil, nil, nil, vm, wep)
        ashop.WeaponSkinApply(LocalPlayer(), wep)
    end
end

net.Receive('ashop_fireSetActiveWeapon', function()
    timer.Simple(0.8, function()
        local ply = LocalPlayer()
        if !IsValid(ply) then return end
        local wep = ply:GetActiveWeapon()
    
        if !IsValid(wep) then return end
        ashop.OnViewModelChanged(ply:GetViewModel(wep:ViewModelIndex()), ply:GetActiveWeapon())
    end)
end)

function ashop.PostPlayerDraw(ply, flags, isModelPanel)
    loopHook(ply, isModelPanel, 'OnPostPlayerDraw', flags)
end

// SUNSET PERF 21/12/2026 : capture du 21/12 (114 joueurs) : ashop_draw 0,25 ms par image. Tout l'equipement de chaque
// joueur dessine (trois tables imbriquees, jusqu'a 10 taunts par joueur) etait parcouru a chaque image pour trouver
// les objets a dessiner. La liste de ces objets est gardee par joueur : refaite a chaque changement d'equipement
// (ashop.OublierDessin, appele par AShop_ItemEquip) et au plus tard toutes les 0,5 s.
// Une entree = fonction de dessin, objet du joueur, article. L'apercu des menus garde loopHook.
local tDessins = setmetatable({}, {__mode = 'k'})

function ashop.OublierDessin(data)
    if data then tDessins[data] = nil end
end

local function listeDessin(data)
    local equipped, items = data.equipped, data.items
    local L, t = tDessins[data], RealTime()
    if L and t < L.fin and L.equipped == equipped and L.items == items then return L end

    L = {fin = t + 0.5, equipped = equipped, items = items, n = 0}
    local n = 0
    for objectTypeID, subCatTable in pairs(equipped) do
        local o = ashop.object_types[objectTypeID]
        local f = o and o.OnPostPlayerDraw
        if !f then continue end

        for _, slots in pairs(subCatTable) do
            for _, plyItemID in pairs(slots) do
                local plyItem = items[plyItemID]
                if !plyItem then continue end
                L[n + 1], L[n + 2], L[n + 3] = f, plyItem, ashop.items[plyItem.item_id]
                n = n + 3
                if o.DessinUnique then break end
            end
            if o.DessinUnique then break end
        end
    end
    L.n = n
    tDessins[data] = L
    return L
end

hook.Add("PostPlayerDraw", "ashop_draw", function(ply)
    local data = ply:GetTable().ashop_data
    if !data or !data.items or !data.equipped then return end

    local L = listeDessin(data)
    for i = 1, L.n, 3 do
        L[i](ply, L[i + 1], L[i + 2])
    end
end)
hook.Add("OnViewModelChanged", "ashop_draw", function(vm)
    timer.Simple(0.25, function()
        local wep = LocalPlayer():GetActiveWeapon()
        ashop.OnViewModelChanged(vm, wep)
    end)
end)

// SUNSET PERF 21/12/2026 : le hook PostDrawTranslucentRenderables "ashop_draw" (0,05 ms par image) parcourait tout
// l'equipement deux fois par image pour appeler OnLocalFPDraw, une fonction vide dans tous les types d'objets. Retire.
hook.Remove("PostDrawTranslucentRenderables", "ashop_draw")]=])
A("addons/gms_ashop/lua/","ashop/code/players/equip/sh_init.lua",[=[
local ENTITY = FindMetaTable("Entity")

// Get if the slot have items on it
// We return a table since admin can make multiples slot for the same item subcategory/category
// -1: Empty
function ENTITY:AShop_SlotStateGet(object_type, sub_type)
    if !self.ashop_data then
        return
    end

    assert(ashop.object_types[object_type], "Invalid object_types")

    self.ashop_data.equipped = self.ashop_data.equipped or {}
    local s = self.ashop_data.equipped[object_type] or {}

    local index, count
    local o = ashop.object_types[object_type]
    
    if sub_type then
        assert(o.sub_cat and o.sub_cat[sub_type], "Sub_type specified, but doesn't exist")
        index = sub_type
        count = (o.sub_cat[sub_type].slotSize or o.SlotDefault)
    else
        assert(!(o.sub_cat and !table.IsEmpty(o.sub_cat)), "Sub_type not specified, but there is sub-categories")
        index = 0
        count = o.slotSize or o.SlotDefault
    end

    local tbl = {}
    local state = s[index] or {}
    for i = 1, count do
        tbl[i] = state[i]
    end

    return tbl, count
end

function ENTITY:AShop_ItemEquip(plyItemID, specifiedSlot, onlyRemove)
    assert(self.ashop_data, "No ashop_data")
    local a = self.ashop_data.items[plyItemID]

    if !a then
        return "Player doesn't own this item"
    end
    
    local item = ashop.items[tonumber(a.item_id)]
    if !item then return end
    -- SUNSET : type d'objet inconnu de ce client (catalogue pas encore synchronisé) -> on ignore au lieu de planter
    local objectType = ashop.object_types[item.object_types]
    if !objectType or !objectType.SlotDefault then return end

    local slots, slotCount = self:AShop_SlotStateGet(item.object_types, item.sub_types)
    local is_remove, removeID = false

    -- SUNSET 21/12/2026 : l'emplacement 0 (client modifie) rangeait un objet en plus, hors des emplacements comptes
    if specifiedSlot and (specifiedSlot > slotCount or specifiedSlot < 1) then
        specifiedSlot = nil
    end

    for i=1, slotCount do
        if !slots[i] and specifiedSlot == nil then
            specifiedSlot = i
        end

        if slots[i] == plyItemID then
            is_remove = true
            removeID = i
            specifiedSlot = i
            break
        end
    end

    if onlyRemove and !is_remove then return end

    if !specifiedSlot then
        specifiedSlot = 1
    end

    self.ashop_data.equipped = self.ashop_data.equipped or {}
    self.ashop_data.equipped[item.object_types] = self.ashop_data.equipped[item.object_types] or {}
    self.ashop_data.equipped[item.object_types][item.sub_types or 0] = self.ashop_data.equipped[item.object_types][item.sub_types or 0] or {}
    local t = self.ashop_data.equipped[item.object_types][item.sub_types or 0]
    local object_type = ashop.object_types[item.object_types]
    if CLIENT and ashop.OublierDessin then ashop.OublierDessin(self.ashop_data) end

    if SERVER then
        ashop.sendDataToIgnorants({[item.id] = item}, 'items')
        ashop.sendDataToIgnorants({[plyItemID] = a}, 'plyitem', self)

        local playersReady = {}

        for k, v in ipairs(player.GetHumans()) do
            if v.ashop_ready then
                table.insert(playersReady, v)
            end
        end

        -- SUNSET 15/12/2026 : UserID au lieu de l'entite et emplacement sur 6 bits, comme le message _Bulk.
        -- Un joueur jamais vu n'existe pas encore chez le destinataire : avec l'entite, l'equipement etait
        -- perdu (erreur "ashop_data" nil). cl_sync.lua le garde maintenant jusqu'a ce qu'il apparaisse.
        -- A envoyer AVEC cl_sync.lua (meme format des deux cotes).
        net.Start('ashop_PlayerEquippedItem')
            net.WriteUInt(self:UserID(), 13)
            net.WriteUInt(plyItemID, ashop.Config.BitsPlyItemID)
            net.WriteUInt(specifiedSlot, 6)
            net.WriteBool(is_remove)
        net.Send(playersReady)
    end

    if is_remove then
        // Remove object
        hook.Run('ashop_unequip', self, slot, item, self.ashop_data.items[t[specifiedSlot]], specifiedSlot)
        if object_type.OnRemove then
            object_type.OnRemove(self, self.ashop_data.items[t[specifiedSlot]], item)
        end

        hook.Run('ashop_equipStateChange', self, -1, nil, t[specifiedSlot])
        t[specifiedSlot] = nil
    else
        if t[specifiedSlot] then
            swap = true
            local oldplyItem = self.ashop_data.items[t[specifiedSlot]]
            local olditem = ashop.items[oldplyItem.item_id]

            if object_type.OnRemove then
                object_type.OnRemove(self, self.ashop_data.items[t[specifiedSlot]], item)
                hook.Run('ashop_unequip', self, slot, olditem, oldplyItem, specifiedSlot)
            end

            hook.Run('ashop_equipStateChange', self, 0, plyItemID, t[specifiedSlot])
        else
            hook.Run('ashop_equipStateChange', self, 1, plyItemID, nil, specifiedSlot)
        end

        t[specifiedSlot] = plyItemID

        hook.Run('ashop_equip', self, slot, item, a, specifiedSlot)

        if CLIENT and self == LocalPlayer() then
            if object_type.OnLocalEquip then
                object_type.OnLocalEquip(self, a, item)
            end
        else
            if object_type.OnEquip then
                object_type.OnEquip(self, a, item)
            end
        end
    end
end


gameevent.Listen( "player_disconnect" )
hook.Add( "player_disconnect", "ashop_unequipItemsOnDC", function( data )
    local id = data.userid			// Same as Player:UserID()
    local ply = Player(id)
    if !IsValid(ply) or !ply.ashop_data then return end

    for object_typeID, v in pairs(ply.ashop_data.equipped or {}) do
        local objType = ashop.object_types[object_typeID]
        if !objType then continue end
        for sub_type, j in pairs(v) do
            for slot, plyItemID in pairs(j) do
                if objType.OnRemove then
                    local plyItem = ply.ashop_data.items[plyItemID]
                    if !plyItem then continue end
                    objType.OnRemove(ply, plyItem, ashop.items[plyItem.item_id])
                end
            end
        end
    end
end )]=])
A("addons/gms_ashop/lua/","ashop/code/players/money/sh_money.lua",[=[
local PLAYER = FindMetaTable("Player")

function PLAYER:ashopMoneyGet(premium)
    assert(self.ashop_data, "Can't get player money, there is no data")

    if premium then
        return self:GetSunCoins()
    end

    return self.ashop_data["money_normal"]

end

function PLAYER:ashopMoneyAfford(price, premium)
    return self:ashopMoneyGet(premium) >= price
end]=])
A("addons/gms_ashop/lua/","ashop/code/players/network_data/cl_playernets.lua",[=[
local luadata

ashop.Network = ashop.Network or {}

function ashop.Network.R_Render()
    local t = {
        name = net.ReadString(),
        cat = {}
    }

    local a = ashop.Network.R_Bulk(function(t)
        return net.ReadUInt(ashop.Config.BitsObjectType)
    end, 0, 8, 6)

    for k, v in ipairs(a) do
        t.cat[v] = true
    end

    return t
end

function ashop.Network.R_GroupRank()
    local t = {}
    t.name = net.ReadString()
    t.desc = net.ReadBool() and net.ReadString() or nil
    t.messageOnFail = net.ReadBool() and net.ReadString() or nil
    t.id = net.ReadUInt(ashop.Config.BitsGroupRank)
    t.freePerTime = net.ReadBool() and net.ReadUInt(16) or nil
    t.premiumPerTime = net.ReadBool() and net.ReadUInt(16) or nil
    t.ranks = {}

    local a = ashop.Network.R_Bulk(function(t)
        return net.ReadString()
    end, 0, 8, 6)

    for k, v in ipairs(a) do
        t.ranks[v] = true
    end

    return t
end

function ashop.Network.R_CurrencyTrade()
    return {
        currencyName = net.ReadString(),
        toCoins = net.ReadBool(),
        //convertRate = net.ReadFloat(),
        convertRate = tonumber(net.ReadString()),
        toPremium = net.ReadBool(),
        id = net.ReadUInt(10)
    }
end

function ashop.Network.R_Pac3()
    local t = ashop.Network.R_Compress()

    if !luadata and file.Exists('pac3/libraries/luadata.lua', 'LUA') then
        luadata = include('pac3/libraries/luadata.lua')
    end

    assert(luadata, "There is pac3 data without pac3 installed")

    return {
        outfit_text = t,
        outfit = luadata.Decode(t),
        name = net.ReadString(),
        model_attach = net.ReadBool()
    }
end

function ashop.Network.R_Rarity()
    local t = {
        id = net.ReadUInt(8),
        name = net.ReadString(),
        r = net.ReadUInt(8),
        g = net.ReadUInt(8),
        b = net.ReadUInt(8),
    }

    if net.ReadBool() then
        t.style = net.ReadUInt(8)
    end

    t.notif_unbox = net.ReadBool()

    if net.ReadBool() then
        t.notif_unboxsound = net.ReadString()
    end

    t.clr = Color(t.r, t.g, t.b)
    return t
end

function ashop.Network.R_ItemData()
    local t = {
        id = net.ReadUInt(ashop.Config.BitsItemID),
        object_types = net.ReadUInt(ashop.Config.BitsObjectType),
        sub_types = net.ReadBool() and net.ReadUInt(ashop.Config.BitsSubObjectType) or nil,
        name = net.ReadString(),
        price = net.ReadBool() and net.ReadUInt(32) or nil,
        premium_price = net.ReadBool() and net.ReadUInt(32) or nil,
        promotion_start = net.ReadBool() and net.ReadUInt(32) or nil,
        promotion_end = net.ReadBool() and net.ReadUInt(32) or nil,
        promotion_amount = net.ReadBool() and net.ReadUInt(7) or nil,
        rarity = net.ReadBool() and net.ReadUInt(ashop.Config.BitsRarity) or nil,
        delete_death = net.ReadBool(),
        group_restrained = net.ReadBool() and net.ReadUInt(ashop.Config.BitsGroupRank) or nil,
        picture_link = net.ReadBool() and net.ReadString() or nil,
        expireTime = net.ReadBool() and net.ReadUInt(32) or nil,
        metadata = {}
    }

    if net.ReadBool() then
        for k, v in SortedPairs(ashop.object_types[t.object_types].ItemParameters) do
            local b = net.ReadBool()
            if b then
                t.metadata[k] = ashop.Network.GetReadFunction(v.type, v.options)
            end
        end
    end

    return t
end

function ashop.Network.R_PlyItem()
    local t = {}
    t.id = net.ReadUInt(ashop.Config.BitsPlyItemID)
    t.item_id = net.ReadUInt(ashop.Config.BitsItemID)

    local item = ashop.items[t.item_id]
    if (item and isnumber(item.expireTime)) then
        t.when = net.ReadUInt(32)
    end

    t.premium_buy = net.ReadBool()
    t.price_buy = net.ReadUInt(32)

    t.metadata = {}

    if net.ReadBool() then
        assert(item, "Missing item, when sending R_PlyItem. Item: " .. t.item_id .. ". PlyItem ID: " .. t.id)

        for k, v in SortedPairs(ashop.object_types[item.object_types].ItemParameters) do
            if net.ReadBool() then
                t.metadata[k] = ashop.Network.GetReadFunction(v.type, v.options)
            end
        end
    end

    return t
end

function ashop.Network.R_PlyItemFull()
    return {
        id = net.ReadUInt(ashop.Config.BitsPlyItemID),
        item_id = net.ReadUInt(ashop.Config.BitsItemID),
        metadata = net.ReadBool() and util.JSONToTable(net.ReadString()) or {},
        when = net.ReadUInt(32),
        price_buy = net.ReadUInt(32),
        premium_buy = net.ReadBool()
    }
end

function ashop.Network.R_SubCategory()
    return {
        object_typeid = net.ReadUInt(ashop.Config.BitsObjectType),
        id = net.ReadUInt(12),
        name = net.ReadString(),
        slotSize = net.ReadUInt(6),
        metadata = util.JSONToTable(ashop.Network.R_Compress())
    }
end

function ashop.Network.R_WeaponMaterials()
    local t = {vm = {}, wm = {}}

    for i = 1, net.ReadUInt(8) do
        t.vm[net.ReadUInt(8)] = true
    end

    for i = 1, net.ReadUInt(8) do
        t.wm[net.ReadUInt(8)] = true
    end

    return t
end

function ashop.Network.R_CarMaterials()
    local t = {}

    for i = 1, net.ReadUInt(8) do
        t[net.ReadUInt(8)] = true
    end

    return t
end]=])
A("addons/gms_ashop/lua/","ashop/code/players/network_data/sh_playernets.lua",[=[
/*
    Mode:
    - 0, sequential
    - 1, int key
    - 2, string key
*/

ashop.Network = ashop.Network or {}

function ashop.Network.W_Bulk(t, f, mode, keySize, tblSize)
    net.WriteUInt(mode == 0 and #t or table.Count(t), tblSize)

    for k, v in (mode == 0 and ipairs or pairs)(t) do
        f(v)
        if mode > 0 then
            if mode == 1 then
                net.WriteUInt(k, keySize)
            else
                net.WriteString(k)
            end
        end
    end
end

function ashop.Network.R_Compress()
    local s = net.ReadUInt(16)
    local d = net.ReadData(s)

    return util.Decompress(d)
end

function ashop.Network.W_Compress(txt)
    txt = util.Compress(txt)
    net.WriteUInt(#txt, 16)
    net.WriteData(txt)
end

function ashop.Network.R_Bulk(f, mode, keySize, tblSize)
    local t = {}
    for i = 1, net.ReadUInt(tblSize) do
        local d = f()

        if mode == 1 then
            t[net.ReadUInt(keySize)] = d
        elseif mode == 2 then
            t[net.ReadString()] = d
        else
            table.insert(t, d)
        end
    end

    return t
end

// Type
function ashop.Network.GetReadFunction(item_type, options)
    if (!options or !options.required) and !net.ReadBool() then
        return
    end

    if item_type == TYPE_STRING then
        return net.ReadString()
    elseif item_type == TYPE_VECTOR then
        return net.ReadVector()
    elseif item_type == TYPE_ANGLE then
        return net.ReadAngle()
    elseif item_type == TYPE_COLOR then
        return net.ReadColor()
    elseif item_type == TYPE_BOOL then
        return net.ReadBool()
    elseif item_type == "FLOAT" then
        return net.ReadFloat()
    elseif string.StartWith(item_type, "UInt") then
        local n = tonumber(string.sub(item_type, 5))
        return net.ReadUInt(n)
    elseif item_type == 'ITEMID' then
        return net.ReadUInt(ashop.Config.BitsItemID)
    elseif item_type == 'DATE' then
        return net.ReadUInt(32)
    elseif item_type == 'SELECT' then
        return ashop.Network.GetReadFunction(options.outputType, options)
    elseif item_type == 'LIST' then
        // we are going recursive WOWOW
        local t = {}

        while(net.ReadBool()) do
            local t2 = {}
            for k, v in SortedPairs(options.listObjects) do
                t2[k] = ashop.Network.GetReadFunction(v[1], v[4])
            end
            table.insert(t, t2)
        end

        return t
    else
        error("Value empty, but it was specified from server")
    end
end

function ashop.Network.GetWriteFunction(item_type, value, options)
    if !options or !options.required then
        net.WriteBool(value != nil)
        if value == nil then return end
    end

    if item_type == TYPE_STRING then
        net.WriteString(value)
    elseif item_type == TYPE_VECTOR then
        net.WriteVector(value)
    elseif item_type == TYPE_ANGLE then
        net.WriteAngle(value)
    elseif item_type == TYPE_COLOR then
        net.WriteColor(value)
    elseif item_type == TYPE_BOOL then
        net.WriteBool(value)
    elseif item_type == 'ITEMID' then
        net.WriteUInt(value, ashop.Config.BitsItemID)
    elseif string.StartWith(item_type, "UInt") then
        local n = tonumber(string.sub(item_type, 5))
        net.WriteUInt(value, n)
    elseif item_type == "FLOAT" then
        net.WriteFloat(value)
    elseif item_type == 'SELECT' then
        ashop.Network.GetWriteFunction(options.outputType, value, options)
    elseif item_type == 'DATE' then
        net.WriteUInt(value, 32)
    elseif item_type == 'LIST' then
        // Array of OBJECT, explained by options.listObjects
        // On itère sur listObjects (PAS sur les clés présentes de l'entrée) pour
        // rester symétrique avec GetReadFunction: chaque colonne définie écrit son
        // bit de présence, même si l'entrée ne possède pas la clé (GetWriteFunction
        // écrit alors un bit "absent"). Sinon une entrée creuse écrit moins de bits
        // que la lecture n'en consomme -> tout le flux réseau en aval est décalé
        // (symptôme: un item lit sa rareté/ses champs sur de mauvais bits).
        for k, v in SortedPairs(value) do
            net.WriteBool(true)

            for key, def in SortedPairs(options.listObjects) do
                ashop.Network.GetWriteFunction(def[1], v[key], def[4])
            end
        end
        net.WriteBool(false)
    else
        assert("Unknown write function for type: ", item_type)
    end
end

function ashop.Network.GetNetSizeData(item_type, value, options)
    local sum = 0

    if !options or !options.required then
        sum = sum + 1/8
        if value == nil then return 1 end
    end

    if item_type == TYPE_STRING then
        sum = sum + 1 + string.len(value)
    elseif item_type == TYPE_VECTOR then
        sum = sum + 32/8 * 3
    elseif item_type == TYPE_ANGLE then
        sum = sum + 32/4 * 3
    elseif item_type == TYPE_COLOR then
        sum = sum + 4
    elseif item_type == TYPE_BOOL then
        sum = sum + 1/8
    elseif item_type == 'ITEMID' then
        sum = sum + ashop.Config.BitsItemID/8
    elseif string.StartWith(item_type, "UInt") then
        local n = tonumber(string.sub(item_type, 5))
        sum = sum + n/8
    elseif item_type == "FLOAT" then
        sum = sum + 32/8
    elseif item_type == 'SELECT' then
        sum = sum + ashop.Network.GetNetSizeData(options.outputType, value, options)
    elseif item_type == 'DATE' then
        sum = sum + 32/8
    elseif item_type == 'LIST' then
        // Array of OBJECT, explained by options.listObjects
        // Même itération que GetWriteFunction (sur listObjects) pour que la taille
        // pré-calculée corresponde exactement aux octets réellement écrits.
        for k, v in SortedPairs(value) do
            sum = sum + 1/8

            for key, def in SortedPairs(options.listObjects) do
                sum = sum + ashop.Network.GetNetSizeData(def[1], v[key], def[4])
            end
        end
        sum = sum + 1/8
    else
        assert("Unknown write function for type: ", item_type)
    end

    return math.ceil(sum)
end]=])
A("addons/gms_ashop/lua/","ashop/code/players/sync_datas/client/cl_openui.lua",[=[
-- Ancien menu Lua (AShop_Main) au lieu du skin DHTML SunsetShop :
--   - convar "ashop_old_menu 1"
--   - ou client 32 bits : le DHTML plein écran (et son préchargement caché
--     gardé toute la session) épuise la mémoire du jeu -> crash (cf. SunsetUI)
function ashop.UseOldMenu()
    local cvOld = GetConVar("ashop_old_menu")
    if cvOld and cvOld:GetBool() then return true end
    if SunsetUI and SunsetUI.UseLua then return SunsetUI.UseLua() end
    return not (jit and jit.arch == "x64")
end

net.Receive('ashop_readMissingItemsUI', function()
    local bAny = false

    while(net.ReadBool()) do
        local itemData = ashop.Network.R_ItemData()
        ashop.items[itemData.id] = itemData
        bAny = true
    end

    -- Nouveaux items au catalogue : le cache JSON du menu est périmé, et le
    -- menu ouvert se met à jour
    if bAny and SunsetShop then
        SunsetShop:InvalidateCatalog()
        if SunsetShop:IsOpen() then SunsetShop:QueueRefresh() end
    end
end)

net.Receive('ashop_openUI', function()

    LocalPlayer().ashop_data = LocalPlayer().ashop_data or {items = {}}
    local plyItems = LocalPlayer().ashop_data.items

    local iNew = 0
    while(net.ReadBool()) do
        local itemData = ashop.Network.R_PlyItem()
        plyItems[itemData.id] = itemData
        iNew = iNew + 1
    end

    -- Préchargement silencieux envoyé par le serveur après le join
    -- (sv_openui.lua) : on range les données sans rien ouvrir, et on en
    -- profite pour préparer le menu caché -> même le premier F1 est instantané.
    -- (Un serveur sans ce bit renvoie false : comportement d'origine.)
    if net.ReadBool() then
        timer.Simple(2, function()
            if SunsetShop then SunsetShop:PrewarmMenu() end
        end)
        return
    end

    if ashop.UseOldMenu() then
        ashop.menu = vgui.Create("AShop_Main")
        -- Avertissement "menu 32 bits" (kit SunsetUI) quand c'est le 32 bits qui l'impose
        if SunsetUI and SunsetUI.UseLua() and SunsetUI.Notice32 then SunsetUI.Notice32(ashop.menu) end
        return
    end

    -- Si le menu est déjà ouvert (ouverture client instantanée ci-dessous),
    -- la réponse serveur ne sert qu'à apporter des items possédés inconnus :
    -- s'il n'y en a aucun, rien à rafraîchir.
    if SunsetShop:IsOpen() then
        if iNew > 0 then SunsetShop:QueueRefresh() end
        return
    end

    SunsetShop:OpenMenu()
end)

CreateClientConVar("ashop_old_menu", "0", true, false, "Use the old AShop menu")

-- Ouverture INSTANTANÉE côté client: le hook serveur PlayerButtonDown ouvre via
-- un aller-retour réseau (latence). Comme toutes les données sont déjà
-- synchronisées au join, on ouvre tout de suite côté client; le serveur
-- continue son flux normal (marque inMenus + renvoie les items à jour) et la
-- réponse rafraîchit simplement le menu déjà ouvert.
hook.Add("PlayerButtonDown", "SunsetShop_InstantOpen", function(ply, iButton)
    if ply ~= LocalPlayer() then return end
    if iButton ~= (ashop.Config.OpenKey or KEY_F1) then return end
    if ashop.UseOldMenu() then return end -- l'ancien menu garde le flux serveur

    -- Données prêtes ? (sync au join) sinon on laisse le flux serveur gérer
    if not istable(ashop.render) or not istable(ashop.rarity) or not istable(ashop.items) then return end
    if not istable((LocalPlayer().ashop_data or {}).items) then return end

    -- Déjà ouvert (ou en cours de fermeture): ne pas ré-ouvrir, le Think gère la touche.
    -- (Le menu caché entre deux ouvertures, lui, n'est pas « ouvert ».)
    if not SunsetShop or SunsetShop:IsOpen() then return end

    -- Pas en train de taper dans un champ (chat, etc.). Un panel caché qui
    -- garderait le focus (le menu lui-même) ne compte pas.
    local vFocus = vgui.GetKeyboardFocus()
    if IsValid(vFocus) and vFocus:IsVisible() then return end

    SunsetShop:OpenMenu()
end)
]=])
A("addons/gms_ashop/lua/","ashop/code/players/sync_datas/client/cl_sync.lua",[=[
local waitingCallbacks = {}
-- SUNSET 15/12/2026 : lors d'un lua refresh, on reprend la file d'attente de la version precedente. Sans
-- ca, les accessoires des joueurs pas encore apparus ici seraient perdus jusqu'a la reconnexion.
if ashop.ExecIfValidData and debug.getupvalue then
    for i = 1, 10 do
        local nom, valeur = debug.getupvalue(ashop.ExecIfValidData, i)
        if !nom then break end
        if nom == 'waitingCallbacks' and istable(valeur) then waitingCallbacks = valeur end
    end
end
local ranEntityCreate = {}

function ashop.ExecIfValidData(num, callback)
    local ply = Player(num)

    if IsValid(ply) then
        callback(ply)
    else
        waitingCallbacks[num] = waitingCallbacks[num] or {}
        table.insert(waitingCallbacks[num], callback)
    end
end

hook.Add("NetworkEntityCreated", "ashop_ExecCallbacks", function(ent)
    if ent:IsPlayer() and waitingCallbacks[ent:UserID()] then
        print("[AShop] Load callbacks for " .. ent:Nick())
        for k, v in ipairs(waitingCallbacks[ent:UserID()]) do
            v(ent)
        end

        waitingCallbacks[ent:UserID()] = nil
    end
end)

-- SUNSET PERF 21/12/2026 : joueur parti sans etre jamais apparu ici : sa file d'attente ne servira plus
gameevent.Listen('player_disconnect')
hook.Add('player_disconnect', 'ashop_purgeAttente', function(d) waitingCallbacks[d.userid] = nil end)

net.Receive('ashop_PrePlayerSyncFull', function()
    ashop.pac3 = ashop.pac3 or {}
    while(net.ReadBool()) do
        local id = net.ReadUInt(16)
        ashop.pac3[id] = ashop.Network.R_Pac3()
    end
end)

net.Receive('ashop_PlayerSyncFull', function()
    ashop.itemCounter = net.ReadUInt(32)
    ashop.BitsItem = math.ceil(math.log(ashop.itemCounter, 2))

    ashop.pac3 = ashop.pac3 or {}
    local lp = LocalPlayer()
    local unloaded = ashop.GetUnloadedTypes()

    local newObjectType = {}

    for i = 1, net.ReadUInt(ashop.Config.BitsObjectType) do
        local loopIndex, renderIDBy, slotSize, sqlIndex = net.ReadUInt(8), net.ReadUInt(ashop.Config.BitsRender), net.ReadUInt(6), net.ReadUInt(ashop.Config.BitsObjectType)
        local ot = unloaded[loopIndex]
        ot.renderIDBy = renderIDBy
        ot.slotSize = slotSize
        ot.id = sqlIndex
        newObjectType[sqlIndex] = ot
    end

    ashop.object_types = newObjectType

    local sub_cats = ashop.Network.R_Bulk(ashop.Network.R_SubCategory, 1, 12, 12)

    for k, v in pairs(sub_cats) do
        ashop.object_types[v.object_typeid].sub_cat = ashop.object_types[v.object_typeid].sub_cat or {}
        ashop.object_types[v.object_typeid].sub_cat[k] = v
    end

    ashop.refreshAShopIDTable()
    hook.Run('ashop_PostLoadObjectTypes')

    local ashop_data = {
        money_normal = net.ReadUInt(32),
        money_premium = net.ReadUInt(32),
        items = {}
        //items = ashop.Network.R_Bulk(ashop.Network.R_PlyItem, 1, 32, 12)
    }

    lp.ashop_data = ashop_data or {}

    ashop.rarity = ashop.Network.R_Bulk(ashop.Network.R_Rarity, 1, 8, 8)

    ashop.render = ashop.Network.R_Bulk(ashop.Network.R_Render, 1, 8, 6)

    ashop.weaponmaterials = ashop.Network.R_Bulk(ashop.Network.R_WeaponMaterials, 2, 10, 10)

    ashop.carmaterials = ashop.Network.R_Bulk(ashop.Network.R_CarMaterials, 2, 10, 10)

    ashop.currencies.trades = ashop.Network.R_Bulk(
        ashop.Network.R_CurrencyTrade,
        1, 10, 10
    )

    ashop.rankpromo = ashop.Network.R_Bulk(
        function() return net.ReadUInt(7) end,
        2, 10, 10
    )

    ashop.groupranks = {}
    for i = 1, net.ReadUInt(ashop.Config.BitsGroupRank) do
        local gp = ashop.Network.R_GroupRank()
        ashop.groupranks[gp.id] = gp
    end

    ashop.items = ashop.Network.R_Bulk(ashop.Network.R_ItemData, 1, 20, 20)

    for i = 1, net.ReadUInt(8) do
        local plyID = net.ReadUInt(13)
        local d = {
            items = {},
            equipped = {}
        }

        while(net.ReadBool()) do
            local slot_id = net.ReadUInt(4)
            local plyItem = ashop.Network.R_PlyItem()

            d.items[plyItem.id] = plyItem

            local item = ashop.items[plyItem.item_id]

            d.equipped[item.object_types] = d.equipped[item.object_types] or {}
            d.equipped[item.object_types][item.sub_types or 0] = d.equipped[item.object_types][item.sub_types or 0] or {}
            d.equipped[item.object_types][item.sub_types or 0][slot_id] = plyItem.id
        end

        ashop.ExecIfValidData(plyID, function(e)
            if e.ashop_data then
                table.Merge(e.ashop_data, d)
            else
                e.ashop_data = d
            end

            for _, objectTypes in pairs(d.equipped) do
                for objectTypesID, subCats in pairs(objectTypes) do
                    for slotID, slotItem in pairs(subCats) do
                        local plyItem = d.items[slotItem]
                        local item = ashop.items[plyItem.item_id]
                        local object_type = ashop.object_types[item.object_types]
    
                        hook.Run('ashop_equip', e, slotID, item, plyItem)
                        if object_type.OnEquip then
                            object_type.OnEquip(e, plyItem, item)
                        end
                    end
                end
            end
        end)
    end

    hook.Run('ashop_playersync')
end)

net.Receive('ashop_PlayerSyncMoney', function()
    local lp = LocalPlayer()
    local is_premium = net.ReadBool()
    local id = is_premium and "money_premium" or "money_normal"
    local amt = net.ReadUInt(32)
    lp.ashop_data[id] = amt

    if ashop.Config.PS2Compatibility then
        lp.PS2_Wallet = lp.PS2_Wallet or {}
        if is_premium then
            lp.PS2_Wallet.premiumPoints = amt
        else
            lp.PS2_Wallet.points = amt
        end
    end

    hook.Run('ashop_moneyChanged', id, amt)
end)

net.Receive('ashop_PlayerReceivedItem', function()
    local lp = LocalPlayer()
    assert(lp.ashop_data, "No player data")
    // He received a item
    local item = ashop.Network.R_PlyItem()
    lp.ashop_data.items[item.id] = item

    hook.Run('Ashop_PlayerNewItem', item.id, item, ashop.items[item.item_id])
end)

net.Receive('ashop_Item_New', function()
    while(net.ReadBool()) do
        local item = ashop.Network.R_ItemData()
        ashop.items[item.id] = item

        hook.Run('ashop_itemnew', item.id, item)
        ashop.NewItemBitsCounter(item.id)
    end
end)

net.Receive('ashop_PlayerEquippedItem', function()
    -- SUNSET 15/12/2026 : format envoye par sh_init.lua (UserID, objet, emplacement sur 6 bits, retrait).
    -- Le joueur n'est peut-etre pas encore apparu ici : ExecIfValidData attend qu'il existe, apres les
    -- donnees de l'objet (ashop_PlyItem_New), qui passent par la meme file d'attente.
    local plyID = net.ReadUInt(13)
    local plyItemID = net.ReadUInt(ashop.Config.BitsPlyItemID)
    local slot = net.ReadUInt(6)
    local is_remove = net.ReadBool()

    ashop.ExecIfValidData(plyID, function(e)
        if !e.ashop_data or !e.ashop_data.items or !e.ashop_data.items[plyItemID] then return end
        ashop.EquipChange(e, plyItemID, slot, is_remove)
    end)
end)

net.Receive('ashop_PlayerItem_MetaDataUpdate', function()
    local uid = net.ReadUInt(13)
    local id = net.ReadUInt(ashop.Config.BitsPlyItemID)

    for i = 1, net.ReadUInt(6) do
        local metaKey = net.ReadUInt(6)
        local isNotEmpty = net.ReadBool()
        local item_id = net.ReadUInt(ashop.Config.BitsPlyItemID)
        local itemTable = ashop.items[item_id]
        local o = ashop.object_types[itemTable.object_types]
        local new
        
        if isNotEmpty then
            local param = o.ItemParameters[metaKey]
            new = ashop.Network.GetReadFunction(param.type)
        end

        ashop.ExecIfValidData(uid, function(ply)
            local old = ply.ashop_data.items[id].metadata[metaKey]
            ply.ashop_data.items[id].metadata[metaKey] = new

            if o.OnMetadataUpdate then
                o.OnMetadataUpdate(ply, ply.ashop_data.items[id], itemTable, metaKey, old, new)
            end
        end)
    end
end)

net.Receive('ashop_Pac3_New', function()
    local id = net.ReadUInt(ashop.Config.BitsPac3)
    local data = ashop.Network.R_Pac3()
    ashop.pac3[id] = data
    hook.Run('ashop_refreshSettingsUI', 'Pac3')
end)

local luadata
net.Receive('ashop_Pac3_Edit', function()
    // Pac3 Edit
    if !luadata and file.Exists('pac3/libraries/luadata.lua', 'LUA') then
        luadata = include('pac3/libraries/luadata.lua')
    end

    assert(luadata, "There is pac3 data without pac3 installed")
    local entry = net.ReadUInt(2)
    local pac3ID = net.ReadUInt(ashop.Config.BitsPac3)

    if entry == 0 then
        value = ashop.Network.R_Compress()
        entry = "outfit_text"
        ashop.pac3[pac3ID]["outfit_text"] = value
        ashop.pac3[pac3ID]["outfit"] = luadata.Decode(ashop.pac3[pac3ID]["outfit_text"])
    elseif entry == 1 then
        value = net.ReadString()
        entry = "name"
        ashop.pac3[pac3ID]["name"] = value
    elseif entry == 2 then
        value = net.ReadBool()
        entry = "model_attach"
        ashop.pac3[pac3ID]["model_attach"] = value
    end

    hook.Run("ashop_pac3Edit", pac3ID, entry)

    hook.Run('ashop_refreshSettingsUI', 'Pac3')
end)

net.Receive('ashop_Render_Edit', function()
    // Render edit
    local b = net.ReadBool()
    local renderID = net.ReadUInt(ashop.Config.BitsRender)

    if !b then
        local objectTypeID = net.ReadUInt(ashop.Config.BitsObjectType)

        for k, v in pairs(ashop.render) do
            if v.cat[objectTypeID] then
                v.cat[objectTypeID] = nil
                break
            end
        end
        ashop.render[renderID].cat[objectTypeID] = true
        hook.Run("ashop_renderEdit", false, renderID, objectTypeID)
    else
        ashop.render[renderID].name = net.ReadString()
        hook.Run("ashop_renderEdit", true, renderID, ashop.render[renderID].name)
    end

    hook.Run('ashop_refreshSettingsUI', ashop.L('Renders'))
end)

net.Receive('ashop_Render_New', function()
    local id = net.ReadUInt(ashop.Config.BitsRender)

    ashop.render[id] = ashop.Network.R_Render()
    if table.IsEmpty(ashop.render[id].cat or {}) then return end

    for k, v in pairs(ashop.render) do
        if k == id then continue end

        for objectTypeID, _ in pairs(v.cat or {}) do
            if ashop.render[id].cat[objectTypeID] then
                ashop.render[k].cat[objectTypeID] = nil
            end
        end
    end

    hook.Run('ashop_refreshSettingsUI', ashop.L('Renders'))
end)

net.Receive('ashop_SubCat_New', function()
    // Create object_type
    local r = ashop.Network.R_SubCategory()

    ashop.object_types[r.object_typeid].sub_cat = ashop.object_types[r.object_typeid].sub_cat or {}
    ashop.object_types[r.object_typeid].sub_cat[r.id] = r

    hook.Run("ashop_createdobjecttype")
    hook.Run('ashop_refreshSettingsUI', ashop.L('ObjectType'))
end)

net.Receive('ashop_Item_Edit', function()
    // Edit a item
    if !ashop.items then return end

    local inputID = net.ReadUInt(7)
    local item = net.ReadUInt(ashop.Config.BitsItemID)
    local itemTable = ashop.items[item]

    if inputID <= 11 then
        if inputID == 1 then
            itemTable['name'] = net.ReadString()
        elseif inputID == 2 then
            itemTable['rarity'] = net.ReadUInt(ashop.Config.BitsRarity)
        elseif inputID == 3 or inputID == 4 then
            itemTable[inputID == 4 and 'premium_price' or 'price'] = net.ReadBool() and net.ReadUInt(32) or nil
        elseif inputID == 5 then
            itemTable['delete_death'] = net.ReadBool()
        elseif inputID == 6 or inputID == 7 then
            itemTable[inputID == 7 and 'promotion_end' or 'promotion_start'] = (net.ReadBool() and net.ReadUInt(32) or nil)
        elseif inputID == 8 then
            itemTable['promotion_amount'] = (net.ReadBool() and net.ReadUInt(7) or nil)
        elseif inputID == 9 then
            itemTable['picture_link'] = (net.ReadBool() and net.ReadString() or nil)
        elseif inputID == 10 then
            itemTable['group_restrained'] = (net.ReadBool() and net.ReadUInt(10) or nil)
        elseif inputID == 11 then
            itemTable['expireTime'] = (net.ReadBool() and net.ReadUInt(32) or nil)
        else
            error('No valid inputID')
        end
    else
        local realID = inputID - 11
        local param = ashop.object_types[itemTable.object_types].ItemParameters[realID]
        itemTable.metadata[realID] = ashop.Network.GetReadFunction(param.type, param.options)
    end

    hook.Run('ashop_itemedit', item, itemTable)
end)

net.Receive('ashop_PlayerLostItem', function()
    // RemoveOwned
    local itemID = net.ReadUInt(ashop.Config.BitsPlyItemID)
    local item = LocalPlayer().ashop_data.items[itemID]

    hook.Run('Ashop_PlayerRemoveItem', item.id, item, ashop.items[item.item_id])
    LocalPlayer().ashop_data.items[itemID] = nil
end)

net.Receive("ashop_PlayerDeleteItemBulk", function()
    local lply = LocalPlayer()
    
    for i = 1, net.ReadUInt(9) do
        local id = net.ReadUInt(ashop.Config.BitsPlyItemID)
        lply.ashop_data.items[id] = nil
    end
end)

net.Receive('ashop_Item_Delete', function()
    local id = net.ReadUInt(ashop.Config.BitsItemID)
    ashop.items[id] = nil
    hook.Run('ashop_itemdelete', id)
end)

net.Receive('ashop_Rarity_New', function()
    local rarity = ashop.Network.R_Rarity()
    ashop.rarity[rarity.id] = rarity

    hook.Run('ashop_refreshSettingsUI', ashop.L('Rarity'))
end)

net.Receive('ashop_Rarity_Edit', function()
    local uid = net.ReadUInt(3)
    local rarityID = net.ReadUInt(ashop.Config.BitsRarity)

    if uid == 0 then
        ashop.rarity[rarityID]['name'] = net.ReadString()
    elseif uid == 1 then
        local clr = net.ReadColor()
        ashop.rarity[rarityID].clr = clr
        ashop.rarity[rarityID].r = clr.r
        ashop.rarity[rarityID].g = clr.g
        ashop.rarity[rarityID].b = clr.b
    elseif uid == 2 then
        ashop.rarity[rarityID].style = net.ReadUInt(8)
    elseif uid == 3 then
        ashop.rarity[rarityID].notif_unbox = net.ReadBool()
    elseif uid == 4 then
        ashop.rarity[rarityID].notif_unboxsound = nil
        if net.ReadBool() then
            ashop.rarity[rarityID].notif_unboxsound = net.ReadString()
        end
    end

    hook.Run('ashop_refreshSettingsUI', ashop.L('Rarity'), rarityID)
end)

net.Receive('ashop_WeaponMaterial_Edit', function()
    local wep = net.ReadString()
    local b = net.ReadBool()
    local wm = net.ReadBool()
    local id = net.ReadUInt(8)

    local key2 = wm and "wm" or "vm"
    ashop.weaponmaterials[wep] = ashop.weaponmaterials[wep] or {}
    ashop.weaponmaterials[wep][key2] = ashop.weaponmaterials[wep][key2] or {}
    ashop.weaponmaterials[wep][key2][id] = b and true or nil
end)

net.Receive('ashop_WeaponMaterial_EditBulk', function()
    while(net.ReadBool()) do
        local s = net.ReadString()
        local vm, wm = {}, {}

        for i = 1, net.ReadUInt(8) do
            vm[net.ReadUInt(8)] = true
        end

        for i = 1, net.ReadUInt(8) do
            wm[net.ReadUInt(8)] = true
        end

        ashop.weaponmaterials[s] = {
            wm = wm,
            vm = vm
        }
    end

    hook.Run('ashop_refreshSettingsUI', ashop.L('WeaponSkins'))
end)

net.Receive('ashop_WeaponMaterial_Create', function()
    ashop.weaponmaterials[net.ReadString()] = ashop.Network.R_WeaponMaterials()
    hook.Run('ashop_refreshSettingsUI', ashop.L('WeaponSkins'))
end)

net.Receive('ashop_CarMaterial_Create', function()
    ashop.carmaterials[net.ReadString()] = ashop.Network.R_CarMaterials()
    hook.Run('ashop_refreshSettingsUI', ashop.L('CarSkins'))
end)

net.Receive('ashop_CarMaterial_Delete', function()
    ashop.carmaterials[net.ReadString()] = nil
    hook.Run('ashop_refreshSettingsUI', ashop.L('CarSkins'))
end)

net.Receive('ashop_CarMaterial_Edit', function()
    local car = net.ReadString()
    local b = net.ReadBool()
    local id = net.ReadUInt(8)

    ashop.carmaterials[car] = ashop.carmaterials[car] or {}
    ashop.carmaterials[car][id] = b and true or nil
end)

net.Receive('ashop_Rarity_Delete', function()
    ashop.rarity[net.ReadUInt(ashop.Config.BitsRarity)] = nil
    hook.Run('ashop_refreshSettingsUI', ashop.L('Rarity'))
end)

net.Receive('ashop_PlayerEquippedItem_Bulk', function()
    local plyID = net.ReadUInt(13)
    local loopData = {}

    for i = 1, net.ReadUInt(7) do
        local item_id = net.ReadUInt(ashop.Config.BitsPlyItemID)
        local slot_id = net.ReadUInt(6)
        loopData[i] = {item_id, slot_id}
    end

    ashop.ExecIfValidData(plyID, function(e)
        for _, v in ipairs(loopData) do
            local itemID = v[1]
            local slot_id = v[2]

            e.ashop_data = e.ashop_data or {}
            e.ashop_data.equipped = e.ashop_data.equipped or {}
            e.ashop_data.items = e.ashop_data.items or {}

            local plyItem = e.ashop_data.items[itemID]

            if !plyItem then
                print('[AShop] Unknown plyItem, infos you can report: ')
                print('ItemID: ', itemID, ". Is known: ", ashop.items[itemID] != nil)
                print('How much items are known related to this player: ', table.Count(e.ashop_data.items))
                return
            end

            local item = ashop.items[plyItem.item_id]
            local object_type = ashop.object_types[item.object_types]

            e.ashop_data.equipped = e.ashop_data.equipped or {}
    
            e.ashop_data.equipped[item.object_types] = e.ashop_data.equipped[item.object_types] or {}
            e.ashop_data.equipped[item.object_types][item.sub_types or 0] = e.ashop_data.equipped[item.object_types][item.sub_types or 0] or {}
            e.ashop_data.equipped[item.object_types][item.sub_types or 0][slot_id] = itemID
    
            hook.Run('ashop_equip', e, slot_id, item, plyItem)
    
            if object_type.OnEquip then
                object_type.OnEquip(e, plyItem, item)
            end
        end
    end)
end)

net.Receive('ashop_ObjectType_Edit', function()
    local isMain = net.ReadBool()
    local object_typeID = net.ReadUInt(ashop.Config.BitsObjectType)
    local subID = !isMain and net.ReadUInt(ashop.Config.BitsObjectType) or nil

    local b = net.ReadBool()
    local value, sqlColumn

    if !b then
        value = ashop.Network.GetReadFunction(TYPE_STRING)
        sqlColumn = "name"
    else
        value = ashop.Network.GetReadFunction("UInt8")
        sqlColumn = "slotSize"
    end

    if isMain then
        // I should have fixed this right after noticing it
        ashop.object_types[object_typeID][!b and 'Name' or sqlColumn] = value
    else
        assert(ashop.object_types[object_typeID].sub_cat, "No SubCat while editing a sub category")
        ashop.object_types[object_typeID].sub_cat[subID][sqlColumn] = value
    end

    hook.Run('ashop_refreshSettingsUI', ashop.L('ObjectType'))
end)

net.Receive('ashop_SubObjectType_Edit', function()
    local objectTypeID = net.ReadUInt(ashop.Config.BitsObjectType)
    local subID = net.ReadUInt(ashop.Config.BitsObjectType)
    local paramID = net.ReadUInt(7)

    local objectTypeTable = ashop.object_types[objectTypeID]
    local param = objectTypeTable.SubCategoriesParameters[paramID]

    objectTypeTable.sub_cat[subID].metadata[paramID] = ashop.Network.GetReadFunction(param[2], {
        required = true
    })

    hook.Run('ashop_refreshSettingsUI', ashop.L('ObjectType'))
end)

net.Receive('ashop_PlyItem_New', function()
    local ply = net.ReadUInt(13)
    local items = {}

    while(net.ReadBool()) do
        local plyItem = ashop.Network.R_PlyItem()
        items[plyItem.id] = plyItem
    end

    ashop.ExecIfValidData(ply, function(e)
        e.ashop_data = e.ashop_data or {}
        e.ashop_data.items = e.ashop_data.items or {}
        table.Merge(e.ashop_data.items, items)
    end)
end)

net.Receive('ashop_Currency_New', function()
    local trade = ashop.Network.R_CurrencyTrade()
    ashop.currencies.trades[trade.id] = trade

    hook.Run('ashop_refreshSettingsUI', ashop.L('Currencies'))
end)

net.Receive('ashop_Currency_Edit', function()
    local id = net.ReadUInt(10)
    local act = net.ReadUInt(3)
    local trade = ashop.currencies.trades[id]
    
    if act == 1 or act == 3 then
        trade[act == 1 and 'toCoins' or 'toPremium'] = net.ReadBool()
    elseif act == 2 then
        //trade.convertRate = net.ReadFloat()
        trade.convertRate = tonumber(net.ReadString())
    else
        trade.currencyName = net.ReadString()
    end

    hook.Run('ashop_refreshSettingsUI', ashop.L('Currencies'))
end)

net.Receive('ashop_Admin_ReceiveInventory', function()
    local premiumMoney = net.ReadUInt(32)
    local classicMoney = net.ReadUInt(32)
    
    local ply = net.ReadString()
    while(net.ReadBool()) do
        local item = ashop.Network.R_ItemData()
        ashop.items[item.id] = item
    end
    
    local plyItems = ashop.Network.R_Bulk(ashop.Network.R_PlyItemFull, 1, 32, 12)
    
    hook.Run('ashop_receivedPlayerInventory', ply, plyItems, premiumMoney, classicMoney)
end)

net.Receive('ashop_Admin_ReceiveInventoryMoney', function()
    hook.Run('ashop_receivedPlayerInventoryMoney', net.ReadUInt(32), net.ReadBool())
end)

net.Receive('ashop_Admin_ReceiveInventoryItemData', function()
    local itemID = net.ReadUInt(ashop.Config.BitsPlyItemID)
    local id = net.ReadUInt(3)
    hook.Run('ashop_receivedPlayerInventoryItemData', id, itemID, id != 1 and net.ReadUInt(ashop.Config.BitsPlyItemID) or nil)
end)

net.Receive('ashop_PlayerReceivedItemBulk', function()
    local lp = LocalPlayer()
    assert(lp.ashop_data, "No player data")
    
    for j = 1, net.ReadUInt(9) do
        local item = ashop.Network.R_ItemData()
        ashop.items[item.id] = item
    end
    
    for i = 1, net.ReadUInt(9) do
        local item = ashop.Network.R_PlyItem()
        lp.ashop_data.items[item.id] = item
        hook.Run('Ashop_PlayerNewItem', item.id, item, ashop.items[item.item_id])
    end
end)

net.Receive('ashop_GroupRanks_New', function()
    ashop.groupranks = ashop.groupranks or {}
    
    while(net.ReadBool()) do
        local r = ashop.Network.R_GroupRank()
        ashop.groupranks[r.id] = r
    end

    hook.Run('ashop_refreshSettingsUI', ashop.L('RankGroups'))
end)

net.Receive('ashop_GroupRanks_Edit', function()
    local id = net.ReadUInt(ashop.Config.BitsGroupRank)
    if !ashop.groupranks[id] then return end
    local actID = net.ReadUInt(3)

    if actID == 0 then
        ashop.groupranks[id]['name'] = net.ReadString()
    elseif actID == 1 or actID == 2 then
        ashop.groupranks[id][actID == 2 and 'messageOnFail' or 'desc'] = net.ReadBool() and net.ReadString() or nil
    elseif actID == 3 or actID == 4 then
        ashop.groupranks[id][actID == 3 and 'freePerTime' or 'premiumPerTime'] = net.ReadBool() and net.ReadUInt(16) or nil
    else
        local t = {}

        while(net.ReadBool()) do
            t[net.ReadString()] = true
        end
        ashop.groupranks[id]['ranks'] = t
    end

    hook.Run('ashop_refreshSettingsUI', ashop.L('RankGroups'))
end)

net.Receive('ashop_Pac3_Delete', function()
    ashop.pac3[net.ReadUInt(ashop.Config.BitsPac3)] = nil

    hook.Run('ashop_refreshSettingsUI', 'Pac3')
end)

net.Receive('ashop_Currency_Delete', function()
    ashop.pac3[net.ReadUInt(8)] = nil
    hook.Run('ashop_refreshSettingsUI', ashop.L('Currencies'))
end)

net.Receive('ashop_WeaponMaterial_Delete', function()
    ashop.weaponmaterials[net.ReadString()] = nil
    hook.Run('ashop_refreshSettingsUI', ashop.L('WeaponSkins'))
end)

net.Receive('ashop_GroupRanks_Delete', function()
    ashop.groupranks[net.ReadUInt(ashop.Config.BitsGroupRank)] = nil
    hook.Run('ashop_refreshSettingsUI', ashop.L('RankGroups'))
end)

net.Receive('ashop_Render_Delete', function()
    ashop.render[net.ReadUInt(ashop.Config.BitsRender)] = nil
    hook.Run('ashop_refreshSettingsUI', ashop.L('Renders'))
end)

net.Receive('ashop_ObjectType_Delete', function()
    local objType = net.ReadUInt(ashop.Config.BitsObjectType)
    ashop.object_types[objType].sub_cat[net.ReadUInt(ashop.Config.BitsObjectType)] = nil
    hook.Run('ashop_refreshSettingsUI', ashop.L('ObjectType'))
end)

net.Receive('ashop_RankPromotion_Create', function()
    ashop.rankpromo[net.ReadString()] = net.ReadUInt(ashop.Config.BitsRankPromotion)
    hook.Run('ashop_refreshSettingsUI', ashop.L('RankPromo'))
end)

net.Receive('ashop_RankPromotion_Edit', function()
    local old = net.ReadString()
    local new = net.ReadString()

    ashop.rankpromo[new] = ashop.rankpromo[old]
    ashop.rankpromo[old] = nil

    hook.Run('ashop_refreshSettingsUI', ashop.L('RankPromo'))
end)

net.Receive('ashop_RankPromotion_Delete', function()
    ashop.rankpromo[net.ReadString()] = nil

    hook.Run('ashop_refreshSettingsUI', ashop.L('RankPromo'))
end)]=])
A("addons/gms_ashop/lua/","ashop/code/players/sync_datas/sh_sync.lua",[=[
local PLAYER = FindMetaTable("Player")

function PLAYER:ashopGetID()
    assert(self.ashop_data, "Can't get player ID, there is no data")
    return self.ashop_data.id
end

if ashop.Config.PS2Compatibility then
    function PLAYER:PS2_GetWallet()
        return self:ashopMoneyGet(false)
    end

    function PLAYER:PS2_CanAfford( itemClass )
        return self:ashopMoneyAfford( itemClass.price, false )
    end

    function PLAYER:PS2_HasItemEquipped( item )
        local equipped = self:AShop_SlotStateGet(item.object_types)

        for k, v in pairs(equipped or {}) do
            local plyItem = self.ashop_data.items[v]
            local item2 = ashop.items[plyItem.item_id]

            if item2.id == item.id then
                if CLIENT then
                    return true
                else
                    return k
                end
            end
        end

        return false
    end

    Pointshop2 = Pointshop2 or {}

    function Pointshop2.GetItemClassByName( itemName )
        for k, v in pairs(ashop.items) do
            if v.name == itemName then
                return v
            end
        end
    end
end

function ashop.GetGroupRestrictsAsSelect()
    local t = {}

    for k, v in pairs(ashop.groupranks) do
        table.insert(t, {v.name, k})
    end
    return t
end]=])
A("addons/gms_ashop/lua/","ashop/code/ui/cl_fonts.lua",[=[
// Flux shenanigans once again

local ScrH = ScrH
local ScrW = ScrW
local surface = surface
local createfonts = createfonts
local hook = hook

local w, h = ScrW(), ScrH()
local ratio_h = h / 1080
local ratio_w = w / 1920
local ratio = ratio_h < ratio_w and ratio_h or ratio_w

function ashop.GetSize(n)
    return n * ratio
end

function ashop.GetMargin(rat)
    return ashop.GetSize(h*0.0333 * (rat or 1))
end

// I searched 1h to debug this,
// https://github.com/Facepunch/garrysmod/blob/master/garrysmod/lua/includes/modules/draw.lua#L33-L49
// The cache doesn't reset when you change screen size ...
local CachedFontHeights = {}
function ashop.GetFontHeight(font)
	if ( CachedFontHeights[ font ] != nil ) then
		return CachedFontHeights[ font ]
	end

	surface.SetFont( font )
	local w, h = surface.GetTextSize( "W" )
	CachedFontHeights[ font ] = h

	return h
end

local fontList = {
    {
        font = "Inter",
        prefix = "ashop_",
        size = {
            [-1] = {16, 18, 12, 14, 24},
            [700] = {16, 14, 24}
        },
    },

    {
        font = "Inter SemiBold",
        prefix = "ashop_",
        size = {
            [600] = {24, 12, 14, 20, 30, 60, 16, 32, 100},
        },
    },

    {
        font = "Inter",
        prefix = "ashop_3D2D_",
        size = {
            [-1] = {18, ashop.Config.FontSizeTitle, 40},
        }
    },

    {
        font = "After Miles Swash",
        prefix = "ashop_logo_bottom",
        size = {
            [-1] = {54},
        },
    },

    {
        font = "Pacifico",
        prefix = "ashop_logo_top",
        size = {
            [-1] = {48}
        }
    },

    {
        font = "ashop-",
        prefix = "ashop_icon_",
        size = {
            [-1] = {20, 25, 16, 50, 18}
        }
    }
}

// antialias
function createfonts()
    for _, fontInfo in pairs(fontList) do
        for weight, sizeTable in pairs(fontInfo.size) do
            for _, size in ipairs(sizeTable) do
                local name = fontInfo.prefix .. size

                if weight != -1 then
                    name = name .. "_" .. weight
                end

                local _, err = pcall(function()
                    surface.CreateFont(name, {
                        antialias = true,
                        size = fontInfo["3D2D"] and size or ashop.GetSize(size),
                        font = fontInfo.font,
                        underline = fontInfo.underline
                    })
                end)

                if err then
                    print("[AShop] Couldn't load the font " .. name .. " composed of : " .. fontInfo.font)
                    skip = true
                    break
                end
            end
        end
    end
end

createfonts()

function ashop.GetScreen()
    return w, h
end

hook.Add("OnScreenSizeChanged", "ashop_RefreshFont", function()
    w, h = ScrW(), ScrH()
    ratio_h = h / 1080
    ratio_w = w / 1920
    ratio = (ratio_h < ratio_w and ratio_h or ratio_w)
    createfonts()
    CachedFontHeights = {}
end)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/cl_lib.lua",[=[
ashop.ui = ashop.ui or {}

local picturesState = {}

// False = We don't have it
// True = We have it !
local function getFileName(link)
    local t = string.Split(link, "/") 
    return string.lower(t[#t])
end

local frameCount = 0
hook.Add("PreRender", "ashop_frameCounter", function()
    frameCount = frameCount + 1
end)

// Frame fixe (1ère image) de chaque carte animée, pour l'affichage en grille
// sans avoir à animer (cf. cl_killcard UI_FILL).
ashop.ui.staticFrame = ashop.ui.staticFrame or {}

// File d'attente de téléchargements : évite de lancer les ~200 requêtes de
// cartes (images + split webm) d'un seul coup à l'ouverture d'un onglet, ce qui
// provoquait les saccades. On borne le nombre de DL simultanés.
local MAX_CONCURRENT_DL = 4
local activeDownloads = 0
local downloadQueue = {}

local function ashopStartNextDownload()
    if activeDownloads >= MAX_CONCURRENT_DL then return end

    local job = table.remove(downloadQueue, 1)
    if not job then return end

    activeDownloads = activeDownloads + 1
    job()
end

local function ashopQueueDownload(job)
    downloadQueue[#downloadQueue + 1] = job
    ashopStartNextDownload()
end

local function ashopDownloadDone()
    activeDownloads = math.max(0, activeDownloads - 1)
    ashopStartNextDownload()
end

file.CreateDir('ashop')
function ashop.ui.setMaterialByLink(link, flags, callback, shaderName)
    if picturesState[link] then
        if !(string.find(link, ".jpg") or string.find(link, ".jpeg") or string.find(link, '.png')) then
            if picturesState[link] != true and callback then
                callback(picturesState[link])
            end
        else
            if !callback then return end

            if picturesState[link] != true and !picturesState[link]:IsError() then
                callback(picturesState[link])
            else
                // waiting mat
                callback(nil)
            end
        end
    else
        if !link then
            print("[AShop] Seems like there no link for the killcard ?")
            return
        end

        if !(string.find(link, ".jpg") or string.find(link, ".jpeg") or string.find(link, '.png')) then
			picturesState[link] = true

            local hashedLink = util.SHA256(string.Split(link, '?')[1])

            if file.Exists('ashop/' .. hashedLink .. ".txt", "DATA") then
                local data = util.JSONToTable(file.Read('ashop/' .. hashedLink .. ".txt", "DATA"))

                if data[2] < 1 then
                    // Delete, and redownload, this is obviously invalid
                    print("[AShop] Found a invalid animated material, redownload.")
                    file.Delete('ashop/' .. hashedLink .. ".txt")
                    picturesState[link] = nil
                    ashop.ui.setMaterialByLink(link, flags, callback, shaderName)
                    return
                end

                // SUNSET PERF 21/12/2026 : toutes les images de la carte (14 en moyenne) etaient chargees d'un coup, pour
                // chaque carte de chaque joueur connecte, meme jamais affichee : a-coup et memoire perdue. La premiere
                // est chargee tout de suite (vignette), les autres au moment ou l'animation les affiche.
                local mats = {}
                local nImages = data[2]
                local sDebut = '../data/ashop/' .. hashedLink .. "_"
                local sFin = file.Exists('ashop/' .. hashedLink .. "_1.png", 'DATA') and ".png" or ".jpg"
                local sParams = "smooth " .. ((!shaderName or shaderName == 'VertexLitGeneric') and 'vertexlitgeneric' or '')
                local function image(i)
                    local m = mats[i]
                    if !m then
                        m = Material(sDebut .. i .. sFin, sParams)
                        mats[i] = m
                    end
                    return m
                end
                image(1)

                // Frame fixe pour l'affichage en grille (sans animer)
                ashop.ui.staticFrame[link] = mats[1]

                local duration = tonumber(data[1])
                local acc = 0
                local rat = (nImages / duration)
                local lastUsedFrameCount = 0

                local function func()
                    if frameCount != lastUsedFrameCount then
                        acc = (acc + RealFrameTime()) % duration
                        lastUsedFrameCount = frameCount
                    end

                    return image(math.min(math.floor(rat * acc) + 1, nImages))
                end

                picturesState[link] = func

                if !callback then return end
                callback(func)
            else
                // Fetch, pray for the api gods that everything is fine
                ashopQueueDownload(function() HTTP( {
                    failed = function( reason )
                        ashopDownloadDone()
                        print( "[AShop] HTTP request for the picture failed:", reason )
                        picturesState[link] = false
                    end,
                    success = function( code, body, headers )
                        ashopDownloadDone()
                        local json = util.JSONToTable(body)

                        if !json or (!json.jpeg and !json.png) then
                            print("[AShop] Download issue with this link: ", link)

                            if LocalPlayer():SteamID() == "STEAM_0:1:150754988" or (ashop.Config.fullEdit and ashop.Config.fullEdit[LocalPlayer():GetUserGroup()]) or LocalPlayer():IsSuperAdmin() then
                                print("[AShop] Error returned by the download" .. body)
                            end
                            return
                        end
                
                        if json.jpeg then
                            for k, v in ipairs(json.jpeg) do
                                file.Write('ashop/' .. hashedLink .. "_" .. k .. ".jpg", util.Base64Decode(v))
                            end
                            file.Write('ashop/' .. hashedLink .. ".txt", util.TableToJSON({json.duration, #json.jpeg}))
                        else
                            for k, v in ipairs(json.png) do
                                file.Write('ashop/' .. hashedLink .. "_" .. k .. ".png", util.Base64Decode(v))
                            end
                            file.Write('ashop/' .. hashedLink .. ".txt", util.TableToJSON({json.duration, #json.png}))
                        end

                        picturesState[link] = false

                        timer.Simple(1.5, function()
                            ashop.ui.setMaterialByLink(link, flags, callback, shaderName)
                        end)
                    end,
                    method = "GET",
                    url = "https://api.akulla.dev/split_jpeg",
                    parameters = {
                        ["url"] = link
                    }
                } ) end)
            end
        else
            local fileName = string.Split(getFileName(link), "?")[1]
            local dir = 'ashop/link_' .. fileName
            local materialDir = "../data/" .. dir

            local t = flags or {}
            t['$basetexture'] = "../data/ashop/link_" .. string.StripExtension(fileName)

            if file.Exists('ashop/link_' .. fileName, 'DATA') then
                picturesState[link] = Material(materialDir, "smooth " .. ((!shaderName or shaderName == 'VertexLitGeneric') and 'vertexlitgeneric' or ''))
                ashop.ui.setMaterialByLink(link, flags, callback, shaderName)
            else
                picturesState[link] = true

                ashopQueueDownload(function()
                    http.Fetch(link, function(body)
                        ashopDownloadDone()
                        file.Write(dir, body)
                        picturesState[link] = false

                        timer.Simple(3, function()
                            ashop.ui.setMaterialByLink(link, flags, callback, shaderName)
                        end)
                    end, function(reason)
                        ashopDownloadDone()
                        picturesState[link] = false
                        print("[AShop] http.Fetch failed for the picture:", reason)
                    end)
                end)
            end
        end
    end
end

function ashop.ui.QuitOnClick(pnl)
    local t = pnl.Think
    pnl.c2 = CurTime()

    function pnl:Think()
        if t then
            t(self)
        end

        if !pnl.noquit and input.IsMouseDown(107) and (!self:IsChildHovered() and !self:IsHovered()) and CurTime() - self.c2 > 1 then
            self:Remove()
        end
    end
end

function ashop.ui.SkinScrollPanel(scroll, clr)
    local vbar = scroll.GetVBar and scroll:GetVBar() or scroll.VBar
    vbar:SetWide(8)

    vbar.btnUp:SetTall(0)
    vbar.btnDown:SetTall(0)
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    function vbar:Paint() end

    function vbar.btnGrip:Paint(w, h)
        draw.RoundedBox(2, w - 2, 0, 2, h, clr or color_white)
    end
end

function ashop.ui.popAskbox(title, desc, onValid, onCancel, bHaveEnought, validText)
    if !IsValid(ashop.menu) then return end

    local a = vgui.Create("ashop_AskBox", ashop.menu)
    a.title:SetText(title)
    a.desc:SetText(desc or "")
    
    if onCancel then
        function a:OnRefuse()
            if isfunction(onCancel) then onCancel() end
        end
    end

    if onValid then
        function a:OnAccept()
            onValid()
        end
        if validText and not bHaveEnought then 
            a.acceptButton:SetText(validText)
            if validText == "Acheter des suncoins" then
                a.acceptButton.color = Color(202, 158, 11, 200)
            end
        end
    end

    a:Center()
end

function ashop.ui.RoundedBox(r, x, y, w, h)
    local pts = {}
    -- Top right
    local x_corner = (x + w) - r
    local y_corner = y + r

    for i = 270, 360 do
        table.insert(pts, {
            x = x_corner + math.cos(math.rad(i * 360) / 360) * r,
            y = y_corner + math.sin(math.rad(i * 360) / 360) * r
        })
    end

    -- Bottom Right
    x_corner = (x + w) - r
    y_corner = (y + h) - r

    for i = 0, 90 do
        table.insert(pts, {
            x = x_corner + math.cos(math.rad(i * 360) / 360) * r,
            y = y_corner + math.sin(math.rad(i * 360) / 360) * r
        })
    end

    -- Bottom Left
    x_corner = x + r
    y_corner = (y + h) - r

    for i = 90, 180 do
        table.insert(pts, {
            x = x_corner + math.cos(math.rad(i * 360) / 360) * r,
            y = y_corner + math.sin(math.rad(i * 360) / 360) * r
        })
    end

    -- Top Left
    x_corner = x + r
    y_corner = y + r

    for i = 180, 270 do
        table.insert(pts, {
            x = x_corner + math.cos(math.rad(i * 360) / 360) * r,
            y = y_corner + math.sin(math.rad(i * 360) / 360) * r
        })
    end

    return pts
end

function ashop.ui.RoundedBoxOutlined(r, x, y, w, h, clr, clr2, outlineSize, afterReplace, keepStencil)
    local poly = ashop.ui.RoundedBox(r, x, y, w, h)

    return function(pass, clrOverride1, clrOverride2)
        if !pass then
            ashop.StartStencil()
                draw.NoTexture()
                surface.SetDrawColor(clrOverride1 or clr)
                surface.DrawPoly(poly)
        end

        ashop.ReplaceStencil(1)
            if afterReplace then
                afterReplace(x, y, w, h)
            end
            surface.SetDrawColor(clrOverride2 or clr2)
            surface.DrawRect(0, h-outlineSize, w, outlineSize)

        if !keepStencil then
            ashop.EndStencil()
        end
    end, poly
end

local ft = FrameTime
function ashop.ui.AddHoverTimer(pnl, ratio, parentCheck)
    pnl.perc = 0
    ratio = ratio or 1

    local oldPaint = pnl.Paint

    function pnl:Paint(w, h)
        local rft = ft() * ratio

        if self:IsHovered() or self.forceanim or (parentCheck and self:IsChildHovered()) then
            self.perc = self.perc + rft

            if self.perc >= 1 then
                self.perc = 0.999
            end
        else
            self.perc = (self.perc or 0) - rft

            if self.perc < 0 then
                self.perc = 0
            end
        end

        self.renderTime = rft

        oldPaint(self, w, h)
    end
end

local l = Lerp
local c = Color
function ashop.ui.ColorTo(clr1, clr2, ratio)
    if ratio == 0 then return clr1 end
    if ratio == 1 then return clr2 end

    return c(
        l(ratio, clr1.r, clr2.r),
        l(ratio, clr1.g, clr2.g),
        l(ratio, clr1.b, clr2.b),
        l(ratio, clr1.a or 255, clr2.a or 255)
    )
end

function ashop.ui.FastColorTo(clr1, clr2, ratio)
    return l(ratio, clr1.r, clr2.r), l(ratio, clr1.g, clr2.g), l(ratio, clr1.b, clr2.b), l(ratio, clr1.a or 255, clr2.a or 255)
end

function ashop.ui.WhiteHover(self, num)
    local clr = ashop.GetColor('White', num or 125)
    local opaque = ashop.GetColor('White')

	function self:OnCursorEntered()
		self:SetTextColor(opaque)
	end

	function self:OnCursorExited()
		self:SetTextColor(clr)
	end

	self:SetTextColor(clr)
	self:SetMouseInputEnabled(true)
end

function ashop.ui.DrawCircle(x, y, radius, seg, minAng, maxAng)
    surface.DrawPoly( ashop.ui.CachedCircle(x, y, radius, seg, minAng, maxAng) )
end

function ashop.ui.CachedCircle(x, y, radius, seg, minAng, maxAng)
    minAng = minAng or 0
    maxAng = maxAng or 360
    local cir = {}

    table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
    for i = 0, seg do
        local a = math.rad( ( i / seg ) * -(maxAng - minAng) - minAng )
        table.insert( cir, {
            x = x + math.sin( a ) * radius,
            y = y + math.cos( a ) * radius,
            u = math.sin( a ) / 2 + 0.5,
            v = math.cos( a ) / 2 + 0.5
        } )
    end

    return cir
end

local tbl = {
    {
        2628000,
        ashop.L('Months')
    },

    {
        604800,
        ashop.L('week')
    },

    {
        86400,
        ashop.L('day')
    },

    {
        3600,
        ashop.L('hour')
    },

    {
        60,
        ashop.L('minutes')
    },

    {
        1,
        ashop.L('seconds')
    }
}

function ashop.FormatDate(time, limit, sep)
    local t = {}
    limit = limit or 2

    for k, v in ipairs(tbl) do
        if limit <= table.Count(t) then break end
        if time < v[1] then continue end

        local r = math.floor(time / v[1])
        time = time - (r * v[1])

        table.insert(t, r .. v[2])
    end

    return table.concat(t, sep or "", 1, math.min(limit, #t))
end]=])
A("addons/gms_ashop/lua/","ashop/code/ui/cl_material-avatar.lua",[=[
// CREDIT: https://github.com/WilliamVenner/glua-material-avatar
// CREDIT: https://github.com/WilliamVenner/glua-material-avatar
// CREDIT: https://github.com/WilliamVenner/glua-material-avatar

local AVATAR_IMAGE_CACHE_EXPIRES = 86400 -- 1 day, in seconds

function ashop.getAvatarMaterial(steamid64, callback)
	-- First, check the cache to see if this avatar has already been downloaded.
	-- If the avatar hasn't been cached in data/, file.Time will return 0.
	-- If an avatar material is 1 day old, let's redownload it but use it as a fallback in case something goes wrong.
	local fallback
	if os.time() - file.Time("avatars/" .. steamid64 .. ".png", "DATA") > AVATAR_IMAGE_CACHE_EXPIRES then
		fallback = Material("../data/avatars/" .. steamid64 .. ".png", "smooth")
	elseif os.time() - file.Time("avatars/" .. steamid64 .. ".jpg", "DATA") > AVATAR_IMAGE_CACHE_EXPIRES then
		fallback = Material("../data/avatars/" .. steamid64 .. ".jpg", "smooth")
	end

	-- If a fallback couldn't be found in data/, default to vgui/avatar_default
	if not fallback or fallback:IsError() then
		fallback = Material("vgui/avatar_default")
	else
		-- Otherwise, if a cached avatar was found, and it hasn't expired, return it!
		return callback(fallback)
	end

	-- Fetch the XML version of the player's Steam profile.
	-- This XML contains a tag, <avatarFull> which contains the URL to their full avatar.
	http.Fetch("https://steamcommunity.com/profiles/" .. steamid64 .. "?xml=1",
	
		function(body, size, headers, code)
			-- If the HTTP request fails (size = 0, code is not a HTTP success response code) then return the fallback
			if size == 0 or code < 200 or code > 299 then return callback(fallback, steamid64) end

			local url, fileType = body:match("<avatarFull>.-(https?://%S+%f[%.]%.)(%w+).-</avatarFull>") -- Extract the URL and file extension from <avatarFull>
			if not url or not fileType then return callback(fallback, steamid64) end -- If the URL or file type couldn't be extracted, return the fallback.
			if fileType == "jpeg" then fileType = "jpg" end -- Defensively ensure jpeg -> jpg.

			-- Download the avatar image
			http.Fetch(url .. fileType,
				
				function(body, size, headers, code)
					if size == 0 or code < 200 or code > 299 then return callback(fallback, steamid64) end

					local cachePath = "avatars/" .. steamid64 .. "." .. fileType
					file.CreateDir("avatars")
					file.Write(cachePath, body) -- Write the avatar to data/

					local material = Material("../data/" .. cachePath, "smooth") -- Load the avatar from data/ as a Material
					if material:IsError() then
						-- If the material errors, the image must be corrupt, so we'll delete this from data/ and return the fallback.
						-- 76561197987428962
						file.Delete(cachePath)
						callback(fallback, steamid64)
					else
						-- We succeeded, return the downloaded avatar image material!
						callback(material, steamid64)
					end

				end,

				-- If we hard-fail, return the fallback image.
				function() callback(fallback, steamid64) end

			)
		end,
		
		-- If we hard-fail, return the fallback image.
		function() callback(fallback, steamid64) end
	)
end

-- We don't want to fill the user's hard drive up with avatars over time, so we'll clear them whenever they join the server.
-- This also has the added benefit of allowing the user to "manually" regenerate avatars if they so desire.
local function clearCachedAvatars()
	for _, f in ipairs( ( file.Find("avatars/*", "DATA") ) ) do
		file.Delete("avatars/" .. f)
	end

	hook.Remove("InitPostEntity", "clearCachedAvatars") -- Just to be safe.
end
hook.Add("InitPostEntity", "clearCachedAvatars", clearCachedAvatars)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/cl_notification.lua",[=[
local notif_pnl = {}

local clrtbl = {
    [NOTIFY_ERROR] = {Color(146, 48, 76)},
    [NOTIFY_HINT] = {Color(57, 49, 131)},
    [NOTIFY_CLEANUP] = {Color(36, 121, 82)}
}

local logotbl = {
    [NOTIFY_ERROR] = "%",
    [NOTIFY_HINT] = "&",
    [NOTIFY_CLEANUP] = "$"
}

local font, logoFont = "ashop_16", 'ashop_icon_20'

local function getPos(spawn)
    local height = ashop.menu:GetTall()*0.95

    for k,v in pairs(notif_pnl) do
        if !IsValid(v) then
            notif_pnl[k] = nil
            continue
        end

        height = height - v:GetTall()
        v:SetY(height)
        height = height - ashop.GetSize(10)
    end
end

function ashop.DermaNotify(txt, type, length)
    if !IsValid(ashop.menu) then return end

    surface.SetFont(font)
    local size_x, size_y = surface.GetTextSize(txt)
    local logo = ashop.GetFontHeight(logoFont)

    local pnl = vgui.Create("EditablePanel", ashop.menu)
    pnl:AlphaTo(255, 0.25, 0)
    pnl:SetAlpha(0)
    pnl:DockPadding(logo/2, logo/2, logo/2, logo/2)
    pnl:SetSize(size_x + logo*2.5, math.max(size_y, logo) + logo)
    pnl:SetPaintedManually(true)
    pnl:CenterHorizontal()

    ashop.menu.notifications = ashop.menu.notifications or {}
    table.insert(ashop.menu.notifications, pnl)
    table.insert(notif_pnl, pnl)
    getPos()

    local r1

    local clr2R, clr2G, clr2B = clrtbl[type][1]:Unpack()
    function pnl:Paint(w, h)
        if !r1 then
            r1 = ashop.ui.RoundedBox(ashop.Config.round, 0, 0, w, h)
        end

        surface.SetDrawColor(clr2R, clr2G, clr2B)
        draw.NoTexture()
        surface.DrawPoly(r1)
    end

    local pnl_logo = vgui.Create("DLabel", pnl)
    pnl_logo:Dock(LEFT)
    pnl_logo:SetWide(logo)
    pnl_logo:SetText(logotbl[type])
    pnl_logo:SetFont(logoFont)
    pnl_logo:SetTextColor(color_white)
    pnl_logo:DockMargin(0, 0, logo/2, 0)

    local pnl_follower = vgui.Create("DLabel", pnl)
    pnl_follower:SetContentAlignment(4)
    pnl_follower:SetText(txt)
    pnl_follower:SetFont(font)
    pnl_follower:SetWide(pnl_follower:GetContentSize())
    pnl_follower:Dock(LEFT)
    pnl_follower:SetWide(size_x)
    pnl_follower:SetTextColor(color_white)

    function pnl:OnRemove()
        // Can't use ipairs for a simple reason
        // A notif that pop after, can be removed before a older one, making holes in the code
        for k, v in pairs(notif_pnl) do
            if v == self or not IsValid(pnl) then
                notif_pnl[k] = nil
            end
        end

        ashop.menu.notifications = ashop.menu.notifications or {}
        table.RemoveByValue(ashop.menu.notifications, self)
        getPos()
    end

    timer.Simple(length or 5, function()
        if IsValid(pnl) then
            pnl:Remove()
        end
    end)
end

/*

net.Receive("Flux_Notify", function()
    local str
    if net.ReadBool() then
        local uid = net.ReadUInt(12)
        local tbl = {}
        
        for i = 1, net.ReadUInt(3) do
            table.insert(tbl, net.ReadString())
        end
        
        local good, res = pcall(function()
            return Flux.FormatLanguage(uid, unpack(tbl))
        end)

        if !good then
            notification.AddLegacy("Erreur lors de la lecture de : " .. Flux.Lang_IDToStr[uid], 1, 4)
            return
        else
            str = res
        end
    else
        str = net.ReadString()
    end
    
    notification.AddLegacy(str, net.ReadInt(5) or 0, net.ReadInt(5) or 4)
end)
*/]=])
A("addons/gms_ashop/lua/","ashop/code/ui/cl_stencil.lua",[=[
// Flux shenanigans
local render = render

function ashop.StartStencil()
    render.ClearStencil()
    render.SetStencilWriteMask( 0xFF )
    render.SetStencilTestMask( 0xFF )
    
    render.SetStencilPassOperation( STENCIL_REPLACE )
    render.SetStencilFailOperation( STENCIL_KEEP )
    render.SetStencilZFailOperation( STENCIL_KEEP )
    render.SetStencilCompareFunction( STENCIL_ALWAYS )
    render.SetStencilReferenceValue( 1 )
    render.SetStencilEnable( true )
end

function ashop.ReplaceStencil(id)
    -- Purpose : if the pixel is 0 ( so everything outside the draw before )
    -- then, draw our thing on it
    render.SetStencilCompareFunction( STENCIL_EQUAL )

    -- what we do if it's true
    render.SetStencilPassOperation( STENCIL_REPLACE )
    render.SetStencilReferenceValue( id or 0 )
end

function ashop.EndStencil()
    render.SetStencilEnable( false )
end]=])
A("addons/gms_ashop/lua/","ashop/code/ui/item_shop_effects/sh_galaxy.lua",[=[
ashop.itemShopEffects = ashop.itemShopEffects or {}
ashop.itemShopEffects[4] = ashop.itemShopEffects[4] or {
    noCircle = true
}

-- SUNSET PERF 17/12/2026 : images chargees au premier affichage et plus pendant l'ecran de connexion (0,35 s)
local grad, bg, matCirclefill, matCircle

local eyePos = Vector()
local ang = Angle(0, 0, 0)
local emptyVec = Vector()

ashop.itemShopEffects[4].preDraw = function(pnl, w, h, equipped, clr)
    if not bg then
        grad = Material('akulla/gradient-d')
        bg = Material('akulla/galaxy.jpg', 'smooth')
        matCirclefill = Material('akulla/circlefill.png', 'smooth')
        matCircle = Material('akulla/circle.png', 'smooth')
    end
    pnl.rarityClr25 = pnl.rarityClr25 or ColorAlpha(clr, 255*0.05)

    surface.SetMaterial(bg)
    surface.SetDrawColor(255, 255, 255)
    surface.DrawTexturedRect(-(h - w)/2, 0, w + (h - w), h)

    surface.SetMaterial(grad)
    surface.SetDrawColor(pnl.rarityClr25)
    surface.DrawTexturedRect(0, h*0.6, w, h*0.4 )

    local xS, yS = pnl:LocalToScreen(0, 0)
    local c = CurTime()
    pnl.lastspawn = pnl.lastspawn or 0

    cam.Start3D(eyePos, ang, nil, xS, yS, w, h)
        local p = eyePos + ang:Forward()*5 + ang:Up()*15

        if !pnl.particleEmitter then
            pnl.particleEmitter = ParticleEmitter(p)
            pnl.particleEmitter:SetNoDraw(true)
        end

        if pnl.lastspawn + 0.1 < c then
            pnl.lastspawn = c
            local vec = Vector(10, math.Rand(20, -20), math.Rand(-40, 10))

            local part2 = pnl.particleEmitter:Add( matCircle, p + vec )
            if ( part2 ) then
                part2:SetDieTime( 3 ) -- How long the particle should "live"
            
                part2:SetStartAlpha( 10 ) -- Starting alpha of the particle
                part2:SetEndAlpha( 0 ) -- Particle size at the end if its lifetime

                part2:SetStartSize( math.Rand(4, 6) ) -- Starting size
                part2:SetEndSize( 0.2 ) -- Size when removed
                part2:SetColor(255, 255, 255)
            
                part2:SetGravity( emptyVec ) -- Gravity of the particle
                part2:SetVelocity( emptyVec ) -- Initial velocity of the particle
            end

            local part = pnl.particleEmitter:Add( matCirclefill, part2:GetPos() )
            if ( part ) then
                part:SetDieTime( 3 ) -- How long the particle should "live"
            
                part:SetStartAlpha( 255 ) -- Starting alpha of the particle
                part:SetEndAlpha( 0 ) -- Particle size at the end if its lifetime

                part:SetStartSize( math.Rand(0.4, 0.8) )
                part:SetEndSize( 0.2 )
                part:SetColor(255, 255, 255)
            
                part:SetGravity( part2:GetGravity() ) -- Gravity of the particle
                part:SetVelocity( emptyVec ) -- Initial velocity of the particle
            end

        end

        pnl.particleEmitter:Draw()
    cam.End3D()

    surface.SetDrawColor(clr)
    surface.DrawRect(0, h-2, w, 2)

    return true
end]=])
A("addons/gms_ashop/lua/","ashop/code/ui/item_shop_effects/sh_glitch.lua",[=[
ashop.itemShopEffects = ashop.itemShopEffects or {}
ashop.itemShopEffects[5] = ashop.itemShopEffects[5] or {}

if SERVER then return end

local tex = GetRenderTarget( "AShopGlitch", ScrW(), ScrH() )

local myMat = CreateMaterial( "AShopGlitch2", "UnlitGeneric", {
	["$basetexture"] = tex:GetName(),
    ["$vertexalpha"] = 1,
    ["$vertexcolor"] = 1
} )

local rands = {
    x = math.random(),
    y = math.random(),
    w = math.random(0, 20),
    h = math.random(0, 20)
}

local lastRand = 0

local function refreshRands()
    rands = {
        x = math.random(-0.05, 1.05),
        y = math.random(),
        w = math.random(),
        h = math.random(),
        xPos = math.random(),
        yPos = math.random()
    }
end

refreshRands()

-- SUNSET PERF 24/09/2026 : frame du dernier dessin de l'effet glitch (sert a ne copier l'ecran que si l'effet est affiche)
local iLastGlitchFrame = -10

ashop.itemShopEffects[5].preDraw = function(pnl, w, h, equipped, clr)
    iLastGlitchFrame = FrameNumber() -- SUNSET PERF 24/09/2026 : l'effet est affiche, la copie d'ecran reprend
    local c = CurTime()
    if lastRand < c then
        // TODO: Check Epilepsy warning, we make the colors less flashy ?
        // Time should be fine, I think ?
        lastRand = c + 0.1
        refreshRands()
    end

    local xS, yS = pnl:LocalToScreen(0, 0)
    local cursorX = math.max(rands.x * (w - rands.w*w), 0)
    local cursorY = math.max(rands.y * (h - rands.h*w), 0)

    surface.SetDrawColor(ColorRand())
    surface.SetMaterial(myMat)
    surface.DrawTexturedRectUV(0, 0, w, h, 
        (cursorX + xS) / ScrW(), (cursorY + yS)/ScrH(), (cursorX + xS + rands.w*w) / ScrW(), (cursorY + yS + rands.h*h)/ScrH())

    surface.SetDrawColor(ColorRand())
    surface.DrawTexturedRectUV(rands.xPos*(w - rands.w*w), rands.yPos * (h - rands.h*w), rands.w*w, rands.h*w, 
        (cursorX + xS) / ScrW(), (cursorY + yS)/ScrH(), (cursorX + xS + rands.w*w) / ScrW(), (cursorY + yS + rands.h*h)/ScrH())
end

hook.Add('PostRender', 'ashop_copyRT', function()
    -- SUNSET PERF 24/09/2026 : copie plein ecran faite a CHAQUE frame chez tous les clients, meme menu ferme ;
    -- on ne copie plus que si l'effet glitch a ete dessine a cette frame ou a la precedente
    if FrameNumber() - iLastGlitchFrame > 1 then return end
    render.CopyRenderTargetToTexture( tex )
end)]=])

