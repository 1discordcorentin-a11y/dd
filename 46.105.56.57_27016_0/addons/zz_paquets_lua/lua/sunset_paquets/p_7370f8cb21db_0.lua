-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_7370f8cb21db.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_ashop/lua/","ashop/code/object_types/case_opening/sh_caseopening.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = "Case Opening"
OBJECT_TYPE.DefaultRender = "Consumables"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = "Model",
        type = 'SELECT',
        options = {
            selects = {
                {"Weapon case Crate", 'models/akulla/case/weapon-case.mdl'},
                {"Sci-Fi Crate", 'models/akulla/case/sci-fi.mdl'},
                {"Military Crate", 'models/akulla/case/military.mdl'}
            },

            outputType = TYPE_STRING,
            required = true,
        },
    },

    [2] = {
        name = "List of objects",
        type = 'LIST',
        options = {
            listObjects = {
                {"ITEMID", 'Item'},
                {"FLOAT", 'Drop rate'}
            },
            required = true
        },
    },

    [3] = {
        name = "Description",
        type = TYPE_STRING,
        options = {
            required = true,
            lineMultiplySize = 3
        }
    },

    [4] = {
        name = "Picture logo",
        type = TYPE_STRING
    },

    [5] = {
        name = "Color",
        type = TYPE_COLOR
    },

    [6] = {
        name = "Color 2",
        type = TYPE_COLOR
    },

    [7] = {
        name = "Picture override for first color",
        type = TYPE_STRING
    },

    [8] = {
        name = "Picture override for second color",
        type = TYPE_STRING
    },
}

OBJECT_TYPE.UniqueIdentifier = "CaseOpening"

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/case_opening/sh_hiddenmethods.lua",[=[
// I don't want these functions to be global
// This would be bullshit, so I hide them in a file that I can include after

return {
    GetCaseLuck = function(itemList, count)
        local m = 0
        for k, v in ipairs(itemList) do
            m = m + v[2]
        end
    
        local resultTable = {}
        for i = 1, (count or 1) do
            local rand = math.Rand(0, m)
            local count = 0
    
            for k, v in ipairs(itemList) do
                if count <= rand and rand <= (count + v[2]) then
                    table.insert(resultTable, v[1])
                    break
                else
                    count = count + v[2]
                end
            end
        end
    
        return resultTable
    end
}]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/commandes/cl_commandes.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = "Commandes"
OBJECT_TYPE.UniqueIdentifier = "Commandes"

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/commandes/sh_commandes.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = "Commandes"
OBJECT_TYPE.DefaultRender = "Consumables"
OBJECT_TYPE.UniqueIdentifier = "Commandes"

// Name, and extra data
OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('Commandes_1'),
        type = TYPE_STRING,
    },

    [2] = {
        name = ashop.L('Commandes_2'),
        type = 'SELECT',
        options = {
            selects = {
                {ashop.L('Commandes_2_0'), 1},
                {ashop.L('Commandes_2_1'), 2},
                {ashop.L('Commandes_2_2'), 3}
            },

            outputType = 'UInt8',
            required = true
        },
    },

    [3] = {
        name = ashop.L('Commandes_3'),
        type = TYPE_STRING
    }
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.UniqueIdentifier = "Commandes"

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/entities/cl_entity.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = "Entities"
OBJECT_TYPE.UniqueIdentifier = "Entities"

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle, fullSize)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local entClass = item.metadata[1]

    // wtf ?: ents.Create cannot be called while rendering
    /*
    local e = ents.CreateClientside(entClass)

    if IsValid(e) then
        mdl = e:GetModel()
        e:Remove()
    end
    */
    local mdl

    if !mdl then
        local eT = scripted_ents.Get(entClass)
        mdl = eT.Model or eT.model or item.metadata[2]
    end

    // rip
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local c = fullSize and math.max(w, h) or math.max(w, h) * 0.6

    if mdl then
        local SpawnI = vgui.Create( "SpawnIcon" , circleParent ) -- SpawnIcon
        SpawnI:SetSize(c, c)
        SpawnI:Center()
        SpawnI:SetModel( mdl ) -- Model we want for this spawn icon
        SpawnI:SetMouseInputEnabled(false)
    else
        local mat = Material('vgui/entities/' .. entClass)

        if item.metadata[2] and (!mat or mat:IsError()) then return end

        local SpawnI = vgui.Create( "DPanel" , circleParent ) -- SpawnIcon
        SpawnI:SetSize(c, c)
        SpawnI:Center()

        function SpawnI:Paint(w, h)
            surface.SetMaterial(mat)
            surface.SetDrawColor(255, 255, 255)
            surface.DrawTexturedRect(0, 0, w, h)
        end
    end
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/entities/sh_entity.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('EntitiesClass')
OBJECT_TYPE.DefaultRender = "Consumables"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('Entities_1'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },

    [2] = {
        name = ashop.L('Entities_2'),
        type = TYPE_STRING,
    },
}

OBJECT_TYPE.UniqueIdentifier = "Entities"

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/finishers/cl_finishers.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('FinishersClass')
OBJECT_TYPE.UniqueIdentifier = "Finishers"

local alreadyLoadedFile, alreadyLoadedParticle = {}, {}

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle)
    local md = item.metadata

    local m = vgui.Create( "DModelPanel" , parent )
    m:SetSize(parent:GetSize())
    m:SetModel( LocalPlayer():GetModel() )
    m:SetMouseInputEnabled(false)
    m:SetPaintedManually(true)
    m.FarZ = 4096*10

    local mn, mx = m.Entity:GetRenderBounds()
    local size = 0
    size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
    size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
    size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )
    
    m:SetFOV( 45 )
    m:SetCamPos( Vector( size, size, size ) * (md[9] or 1.5))

    function m:LayoutEntity() end

    if !md[2] then
        local id = tonumber(md[1])
        local finisher = ashop.FinisherList[id]

        if finisher and finisher.client then
            local l = finisher.client(m.Entity)

            for k, v in ipairs(l or {}) do
                v:SetNoDraw(true)
            end

            function m:OnRemove()
                for k, v in ipairs(l or {}) do
                    if IsValid(v) then
                        v:Remove()
                    end
                end

                if finisher.clientEnd then
                    finisher.clientEnd(m:GetEntity())
                end
            end

            if finisher.hidePM and !table.IsEmpty(l) then
                local mn, mx = l[1]:GetRenderBounds()
                local size = 0
                size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
                size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
                size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )
                
                m:SetFOV( 45 )
                m:SetCamPos( Vector( size, size, size ) * (md[9] or 1.5))
            end

            function m:PreDrawModel(ent)
                if finisher.hidePM then
                    if finisher.overrideModelDraw then
                        finisher.overrideModelDraw(ent)
                    end

                    if l and !table.IsEmpty(l) then
                        for k, mdl in ipairs(l) do
                            if !IsValid(mdl) then return end

                            mdl:DrawModel()
                        end
                    end
                    
                    return false
                end
            end

            if finisher.overrideModelDraw then
                function m:PostDrawModel(ent)
                    finisher.overrideModelDraw(ent)

                    if l and !table.IsEmpty(l) then
                        for k, mdl in ipairs(l) do
                            if !IsValid(mdl) then return end
                            mdl:DrawModel()
                        end
                    end
                end
            end
        end
    else
        if !alreadyLoadedFile[md[2]] then
            alreadyLoadedFile[md[2]] = true
            game.AddParticles( md[2] )
        end

        if !alreadyLoadedParticle[md[1]] then
            alreadyLoadedParticle[md[1]] = true
            PrecacheParticleSystem( md[1] )
        end

        local part = CreateParticleSystem(m:GetEntity(), md[1], md[8] and PATTACH_POINT_FOLLOW or PATTACH_ABSORIGIN, md[5] or 0, md[4])

        if part and part:IsValid() then
            part:SetShouldDraw(false)

            function m:PreDrawModel(ent)
                if part:IsValid() then
                    if part:IsFinished() != false then
                        // Don't ask me why, the particles are not valid after the execution
                        part:StopEmissionAndDestroyImmediately()
                        part = CreateParticleSystem(m:GetEntity(), md[1], md[8] and PATTACH_POINT_FOLLOW or PATTACH_ABSORIGIN, md[5] or 0, md[4])
                        part:SetShouldDraw(false)
                    end

                    part:Render()
                end

                return false
            end
        end
    end

    return true, {m}
end

net.Receive('ashop_Finisher', function()
    local attacker = net.ReadEntity()
    local plyItemID = net.ReadUInt(ashop.Config.BitsPlyItemID)
    local victim = net.ReadEntity()
    local ragdoll = net.ReadUInt(13)
    local pos = net.ReadVector()

    if !IsValid(attacker) then return end

    local timerID = 'ashop_finisher_findragdoll_' .. victim:EntIndex()
    
    timer.Create(timerID, 0.33, 15, function()
        local ragdoll = Entity(ragdoll)

        if !IsValid(ragdoll) or !ragdoll:IsRagdoll() then
            return
        end

        local plyItem = attacker.ashop_data.items[plyItemID]

        if !plyItem then return end

        local item = ashop.items[plyItem.item_id]
        if !item then return end
    
        local md = item.metadata

        if !md[2] or md[2] == "" then
            local id = tonumber(md[1])
    
            if ashop.FinisherList[id].client then
                local l = ashop.FinisherList[id].client(ragdoll, attacker, victim, pos)

                ragdoll:CallOnRemove('AshopCleanFinisher', function()
                    for k, v in ipairs(l or {}) do
                        if IsValid(v) then
                            v:Remove()
                        end
                    end

                    if ashop.FinisherList[id].clientEnd then
                        ashop.FinisherList[id].clientEnd(ragdoll, attacker, victim, pos)
                    end
                end)
            end
        else
            if !alreadyLoadedFile[md[2]] then
                alreadyLoadedFile[md[2]] = true
                game.AddParticles( md[2] )
            end
    
            if !alreadyLoadedParticle[md[1]] then
                alreadyLoadedParticle[md[1]] = true
                PrecacheParticleSystem( md[1] )
            end
    
            if md[3] then
                ragdoll:SetNoDraw(true)
            end
    
            local l = {}
            timer.Create('ashop_ragdolleffect_' .. victim:EntIndex(), md[7] or 0, md[6] or 1, function()
                if !IsValid(ragdoll) then return end
                table.insert(l, CreateParticleSystem(ragdoll, md[1], md[8] and PATTACH_POINT_FOLLOW or PATTACH_ABSORIGIN, md[5] or 0, md[4]))
            end)

            ragdoll:CallOnRemove('AshopCleanFinisher', function()
                for k, v in ipairs(l) do
                    if IsValid(v) and v:IsValid() then
                        if v.StopEmissionAndDestroyImmediately then
                            v:StopEmissionAndDestroyImmediately()
                        else
                            v:Remove()
                        end
                    end
                end
            end)
        end

        timer.Remove(timerID)
    end)
end)

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/finishers/premade_finishers/cl_clientpart.lua",[=[
net.Receive('ashop_finisherslowmotion', function()
    local c = CurTime()

    hook.Add( "RenderScreenspaceEffects", "ashop_finisherslowmotion", function()
        local diff = (CurTime() - c)
        if diff > 1 then
            hook.Remove( "RenderScreenspaceEffects", "ashop_finisherslowmotion")
            return
        end

        DrawColorModify({
            [ "$pp_colour_brightness" ] = 0,
            [ "$pp_colour_contrast" ] = 1.2,
            [ "$pp_colour_colour" ] = 1.2,
            [ "$pp_colour_mulb" ] = 5 * (1 - diff),
            [ "$pp_colour_addr" ] = -0.05,
            [ "$pp_colour_addg" ] = -0.05,
            [ "$pp_colour_addb" ] = 1 * (1 - diff),
        })
    end)
end)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/finishers/premade_finishers/sh_sharedfinishers.lua",[=[
ashop.FinisherList = ashop.FinisherList or {}

ashop.FinisherList[7] = {
    client = function(ragdoll, attacker)
        local e = ents.CreateClientProp("models/food/hotdog.mdl")
        e:SetPos(ragdoll:GetPos())
        e:SetAngles(ragdoll:GetAngles())
        e:Spawn()

        ragdoll:SetNoDraw(true)

        return {e}
    end,
    hidePM = true
}

local vec5 = Vector(5,5,5)
ashop.FinisherList[8] = {
    client = function(ragdoll, attacker)
        local bone = ragdoll:LookupBone("ValveBiped.Bip01_Head1")

        if bone then
            ragdoll:ManipulateBoneScale(bone, vec5)
        end
    end
}

ashop.FinisherList[9] = {
    client = function(ragdoll, attacker)
        ragdoll:SetMaterial("models/props_foliage/tree_deciduous_01a_trunk")
    end
}

ashop.FinisherList[10] = {
    client = function(ragdoll, attacker)
        local e = ents.CreateClientProp("models/maxofs2d/companion_doll.mdl")
        e:SetPos(ragdoll:GetPos())
        e:SetAngles(ragdoll:GetAngles())
        e:Spawn()

        ragdoll:SetNoDraw(true)

        return {e}
    end
}

local haloEntities = {}

local function createHalo(id, clr)
    ashop.FinisherList[id] = {
        client = function(ragdoll, attacker)
            if table.IsEmpty(haloEntities) then
                hook.Add("PreDrawHalos", "ashop_finisherhalos_" .. id, function()
                    halo.Add(haloEntities, clr, 5, 5, 2)
                end)
            end
        
            table.insert(haloEntities, ragdoll)
        end,
    
        clientEnd = function(ragdoll)
            table.RemoveByValue(haloEntities, ragdoll)
    
            if table.IsEmpty(haloEntities) then
                hook.Remove("PreDrawHalos", "ashop_finisherhalos_" .. id)
            end
        end
    }
end

createHalo(11, color_white)
createHalo(12, Color(240, 50, 50))
createHalo(13, Color(50, 186, 240))
createHalo(14, Color(237, 240, 50))
createHalo(15, Color(104, 240, 50))
createHalo(16, Color(240, 50, 230))

local internalTable17 = {}
local clr_17 = Color(144, 248, 255)

ashop.FinisherList[17] = {
    client = function(ragdoll, attacker)
        ragdoll:SetRenderMode(RENDERMODE_TRANSCOLOR)
        ragdoll:SetColor(clr_17)
        if table.IsEmpty(internalTable17) then
            hook.Add("PostDrawTranslucentRenderables", "ashop_finisher17", function()
                local old_r, old_g, old_b = render.GetColorModulation()
                render.SetColorModulation( clr_17.r / 5, clr_17.g / 5, clr_17.b / 5 )
                render.SuppressEngineLighting(true)
                for k, v in ipairs(internalTable17) do
                    v:DrawModel()
                end
                render.SuppressEngineLighting(false)
                render.SetColorModulation( old_r, old_g, old_b )
            end)
        end

        if table.IsEmpty(haloEntities) then
            hook.Add("PreDrawHalos", "ashop_finisherhalos", function()
                halo.Add(haloEntities, color_white, 5, 5, 2)
            end)
        end
    
        table.insert(haloEntities, ragdoll)

        // Don't draw if this is a DModelPanel
        if ragdoll:IsRagdoll() then
            table.insert(internalTable17, ragdoll)
        end
    end,

    clientEnd = function(ragdoll)
        table.RemoveByValue(internalTable17, ragdoll)

        if table.IsEmpty(internalTable17) then
            hook.Remove("PostDrawTranslucentRenderables", "ashop_finisher17")
        end

        table.RemoveByValue(haloEntities, ragdoll)
    
        if table.IsEmpty(haloEntities) then
            hook.Remove("PreDrawHalos", "ashop_finisherhalos")
        end
    end,

    overrideModelDraw = function(ragdoll)
        local old_r, old_g, old_b = render.GetColorModulation()
        render.SetColorModulation( clr_17.r / 5, clr_17.g / 5, clr_17.b / 5 )
        render.SuppressEngineLighting(true)
        for k, v in ipairs(internalTable17) do
            ragdoll:DrawModel()
        end
        render.SuppressEngineLighting(false)
        render.SetColorModulation( old_r, old_g, old_b )
    end,
}

local internalTable18 = {}

ashop.FinisherList[18] = {
    client = function(ragdoll, attacker)
        if table.IsEmpty(internalTable18) then
            hook.Add("PostDrawTranslucentRenderables", "ashop_finisher18", function()
                for k, v in ipairs(internalTable18) do
                    local phys = v:GetPhysicsObject()
                    if !IsValid(phys) then
                        return
                    end

                    local old_r, old_g, old_b = render.GetColorModulation()
                    render.SetColorModulation( 0, 0, 0 )

                    local oldP = v:GetPos()
                    phys:SetPos(oldP + VectorRand(-5, 5))
                    v:SetupBones()
                    v:DrawModel()
                    phys:SetPos(oldP)
                    v:SetupBones()

                    render.SetColorModulation( old_r, old_g, old_b )
                end
            end)
        end

        if ragdoll:IsRagdoll() then
            table.insert(internalTable18, ragdoll)
        end
    end,

    clientEnd = function(ragdoll)
        table.RemoveByValue(internalTable18, ragdoll)

        if table.IsEmpty(internalTable18) then
            hook.Remove("PostDrawTranslucentRenderables", "ashop_finisher18")
        end
    end,

    overrideModelDraw = function(ragdoll)
        local old_r, old_g, old_b = render.GetColorModulation()
        render.SetColorModulation( 0, 0, 0 )

        local oldP = ragdoll:GetPos()
        ragdoll:SetPos(oldP + VectorRand(-5, 5))
        ragdoll:SetupBones()
        ragdoll:DrawModel()
        ragdoll:SetPos(oldP)
        ragdoll:SetupBones()

        render.SetColorModulation( old_r, old_g, old_b )
    end,
}

ashop.FinisherList[19] = {
    client = function(ragdoll, attacker)
        ragdoll:SetMaterial('debug/env_cubemap_model')
    end,

    clientEnd = function(ragdoll)
        ragdoll:SetMaterial("")
    end,
}

// What a no-sense finisher
// All this effort for a meme
// But it's so funny
local internalTable20 = {}
local packwatchVectorFrBroGetSmokedHAHAHA = Vector(0, 0, 30)
local mat100 = Material('akulla/emojis/100.png', "smooth")
local matJoy = Material('akulla/emojis/joy.png', "smooth")

hook.Remove("PostDrawTranslucentRenderables", "ashop_finisher20")
ashop.FinisherList[20] = {
    client = function(ragdoll, attacker, _, pos)
        if !pos then return end

        sound.PlayURL('https://152.228.135.94/ashop/rip_bozo.mp3', '3d', function(station)
            if IsValid(station) then
                if !IsValid(ragdoll) then
                    if IsValid(station) then
                        station:Remove()
                    end
                    return
                else
                    station:SetPos(pos)
                    station:SetVolume(0.5)
                    station:Play()
                end

                table.insert(internalTable20, {ragdoll, station})

                //
                surface.SetFont( 'ashop_3D2D_40' )
                local w, h = surface.GetTextSize( 'REST IN PISS YOU WON\'T BE MISSED XD' )
                local transVec = -Vector( w / 2, h / 2, 0 )
                local lply = LocalPlayer()
                local vec = Vector( 40, 100, 0 )
                local plyAng, plyAngRefresh = Angle(0, lply:GetAngles().y - 90, 90), 0
                local dynAng = Angle( 0, 0, 0 )
                local dynVec = Vector( 0, 0, 1 )

                hook.Add("PostDrawTranslucentRenderables", "ashop_finisher20", function()
                    local c = CurTime()
                    for k, v in ipairs(internalTable20) do
                        if c > plyAngRefresh then
                            plyAngRefresh = c + 0.1
                            plyAng.y = lply:GetAngles().y - 90
                        end

                        if !IsValid(v[1]) then
                            table.remove(internalTable20, k)

                            if v[2]:IsValid() then
                                v[2]:Stop()
                            end

                            if table.IsEmpty(internalTable20) then
                                hook.Remove("PostDrawTranslucentRenderables", "ashop_finisher20")
                            end
                            return
                        end

                        cam.Start3D2D(pos + packwatchVectorFrBroGetSmokedHAHAHA, plyAng, 0.1)
                            local packX, packY = draw.SimpleText('#PACKWATCH', "ashop_3D2D_40", 0, 0, color_white, 1, 1)
                            surface.SetMaterial(mat100)
                            surface.SetDrawColor(255, 255, 255)
                            surface.DrawTexturedRect(packX/2, -packY/2, 40, packY)

                            local bozoX, bozoY = draw.SimpleText('RIP BOZO', "ashop_3D2D_40", -20, 40, color_white, 1, 1)
                            surface.SetMaterial(matJoy)
                            surface.SetDrawColor(255, 255, 255)
                            surface.DrawTexturedRect(bozoX/2 - 20, -bozoY/2 + 40, 40, bozoY)
                            surface.DrawTexturedRect(bozoX/2 - 20 + 40, -bozoY/2 + 40, 40, bozoY)

                            dynAng.y = math.sin(c*2)*5 - 10
                            dynVec.y = math.sin(c*5)*0.1 + 1
                            dynVec.x = dynVec.y

                            local m = Matrix()
                            m:Translate( vec )
                            m:Rotate( dynAng )
                            m:Scale( dynVec )
                            m:Translate( transVec )
                            surface.SetTextPos(0, 0)

                            cam.PushModelMatrix( m, true )
                                surface.DrawText('REST IN PISS YOU WON\'T BE MISSED XD')
                            cam.PopModelMatrix()
                        cam.End3D2D()
                    end
                end)
            else
                print('[AShop] Invalid URL for the finisher Rip Bozo')
            end
        end)
    end,

    clientEnd = function(ragdoll)
        table.RemoveByValue(internalTable20, ragdoll)

        if table.IsEmpty(internalTable20) then
            hook.Remove("PostDrawTranslucentRenderables", "ashop_finisher20")
        end
    end
}]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/finishers/sh_finishers.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('FinishersClass')
OBJECT_TYPE.DefaultRender = "Accessories"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('Finisher_0'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },

    [2] = {
        name = ashop.L('Finisher_1'),
        type = TYPE_STRING,
    },

    [3] = {
        name = ashop.L('Finisher_2'),
        type = TYPE_BOOL,
    },

    [4] = {
        name = ashop.L('Finisher_3'),
        type = TYPE_VECTOR,
        options = {
            maxVar = 10
        }
    },

    [5] = {
        name = ashop.L('Finisher_4'),
        type = "UInt8",
    },

    [6] = {
        name = ashop.L('Finisher_5'),
        type = "UInt6",
    },

    [7] = {
        name = ashop.L('Finisher_6'),
        type = "FLOAT",
    },

    [8] = {
        name = ashop.L('Finisher_7'),
        type = TYPE_BOOL
    },

    [9] = {
        name = ashop.L('Finisher_8'),
        type = "FLOAT"
    }
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.UniqueIdentifier = "Finishers"

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/kill_card/cl_killcard.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = "Kill Cards"
OBJECT_TYPE.UniqueIdentifier = "KillCards"

local lastKillCard

local function simpleFormat(num)
    if num > 1000000 then
        return math.floor(num / 1000000) .. "m"
    elseif num > 1000 then
        return math.floor(num / 1000) .. "k"
    else
        return num
    end
end

local function spawnCard(mat, ourDmg, ourBullet, theirDmg, theirBullet, wep, n, item)
    local w = ashop.GetSize(466)
    local h = w * (128 / 512)
    local fontSize = ashop.GetFontHeight('ashop_16_600')
    local white25 = ashop.GetColor('White25')
    local poly
    local cR, cG, cB = item.metadata[2]:Unpack()
    local shotCount = math.min(theirBullet, 1000)
    local logoMargin = fontSize/3*2
    local logoSize = ashop.GetFontHeight('ashop_icon_18')
    local fontSize = ashop.GetFontHeight('ashop_16_600')
    local kcR, kcG, kcB = 40, 40, 40

    theirDmg = simpleFormat(theirDmg)
    ourDmg = simpleFormat(ourDmg)

    local p = vgui.Create('DPanel')
    p:SetSize(w, h + fontSize + fontSize*1.5)
    p:SetPos(ScrW()/2 - w/2, ScrH()*0.1 - p:GetTall()/2)
    p:SetAlpha(0)
    p:AlphaTo(255, 0.25)

    function p:Paint(w, h)
        surface.SetDrawColor(kcR, kcG, kcB)
        surface.DrawRect(0, 0, w, h)
    end

    local topPart = vgui.Create('EditablePanel', p)
    topPart:Dock(TOP)
    topPart:SetTall(fontSize + fontSize*1.5)
    topPart:DockPadding(fontSize/2, fontSize/2, fontSize/2, fontSize/2)

    local rightPart = vgui.Create('EditablePanel', topPart)
    rightPart:Dock(RIGHT)
    rightPart:SetWide(logoMargin)

    for k, v in ipairs({{"/", ourDmg}, {".", ourBullet}}) do
        local amt = vgui.Create('DLabel', rightPart)
        amt:SetFont('ashop_16_600')
        amt:Dock(RIGHT)
        amt:SetText(v[2])
        amt:SetWide(amt:GetContentSize()+1)
        amt:SetTextColor(color_white)
        amt:DockMargin(fontSize/4, 0, 0, 0)

        local icon = vgui.Create('DLabel', rightPart)
        icon:SetFont('ashop_icon_18')
        icon:Dock(RIGHT)
        icon:SetText(v[1])
        icon:SetWide(icon:GetContentSize()+1)
        icon:SetTextColor(white25)
        icon:DockMargin(logoMargin, 0, 0, 0)

        rightPart:SetWide(rightPart:GetWide() + logoMargin + fontSize/4 + icon:GetWide() + amt:GetWide())
    end

    local leftPart = vgui.Create('EditablePanel', topPart)
    leftPart:Dock(FILL)

    function leftPart:Paint(w, h)
        if !poly then
            poly = {
                {
                    x = math.ceil(-fontSize/2),
                    y = -fontSize/2
                },

                {
                    x = w - (h + fontSize)/2,
                    y = -fontSize/2,
                },

                {
                    x = w + (h + fontSize)/2,
                    y = h + fontSize/2,
                },

                {
                    x =  math.ceil(-fontSize/2),
                    y = (h + fontSize)
                }
            }
        end

        DisableClipping(true)
        surface.SetDrawColor(cR, cG, cB)
        draw.NoTexture()
        surface.DrawPoly(poly)
        DisableClipping(false)
    end

    surface.SetFont("ashop_16_600")

    local leftWide = p:GetWide() - fontSize*2 - rightPart:GetWide()
    leftWide = leftWide - surface.GetTextSize(theirDmg)
        - surface.GetTextSize(shotCount) - (logoMargin + logoSize + fontSize/4) * (wep and 4 or 3)

    local nameSize, nameScroll
    local wepSize, wepScroll
    nameSize = surface.GetTextSize(n)
    wepSize = surface.GetTextSize(wep or "")

    if wepSize == 0 then
        nameScroll = nameSize > leftWide and leftWide or nil
    elseif nameSize + wepSize > leftWide then
        // We should make wepScroll, in this case
        // Name size isn't that big
        if nameSize < leftWide/2 then
            wepScroll = leftWide - nameSize
        elseif wepSize < leftWide/2 then
            nameScroll = leftWide - wepSize
        else
            nameScroll = leftWide / 2
            wepScroll = leftWide / 2
        end
    end

    for k, v in ipairs({{"1", n, nameScroll}, {"0", wep, wepScroll}, {"/", theirDmg}, {".", shotCount}}) do
        if !v[2] then continue end

        local icon = vgui.Create('DLabel', leftPart)
        icon:SetFont('ashop_icon_18')
        icon:Dock(LEFT)
        icon:SetText(v[1])
        icon:SetTextColor(white25)
        icon:DockMargin(logoMargin, 0, 0, 0)
        icon:SetWide(icon:GetContentSize()+1)

        leftPart:SetWide(leftPart:GetWide() + logoMargin + icon:GetWide())
        local refCurTime = CurTime() - 1

        local amt = vgui.Create(v[3] and 'EditablePanel' or 'DLabel', leftPart)
        amt:Dock(LEFT)
        amt:DockMargin(fontSize/4, 0, 0, 0)

        if v[3] then
            surface.SetFont("ashop_16_600")
            amt:SetWide(v[3])
            local tX = surface.GetTextSize(v[2])

            function amt:Paint(w, h)
                local sub = (CurTime() - refCurTime)/4
                local rat

                if sub > 1 then
                    rat = math.abs(sub % 2) - 1
                else
                    rat = 0
                end

                draw.SimpleText(v[2], "ashop_16_600", (tX - w) * -rat, h/2, color_white, 0, 1)
            end
        else
            amt:SetFont('ashop_16_600')
            amt:SetText(v[2])
            amt:SetTextColor(color_white)
            amt:SetWide(amt:GetContentSize()+1)
        end

        leftPart:SetWide(leftPart:GetWide() + fontSize / 3 * 2 + amt:GetWide())
    end

    local paint = vgui.Create('EditablePanel', p)
    paint:Dock(FILL)
    
    function paint:Paint(w, h)
        if !mat then return end

        local m2 = isfunction(mat) and mat() or mat
        if !m2 then return end // matériau animé pas encore prêt -> on saute la frame

        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(m2)
        surface.DrawTexturedRect(0, 0, w, h)
    end
    
    function p:OnRemove()
        if removeFunc then
            removeFunc()
        end
    end

    return p
end

net.Receive('ashop_killcards', function()
    local id = net.ReadUInt(ashop.Config.BitsItemID)
    local b = net.ReadBool()
    local ent = net.ReadEntity()
    local ourDmg, ourBullet = net.ReadUInt(16), net.ReadUInt(16)
    local theirDmg, theirBullet = net.ReadUInt(16), net.ReadUInt(16)

    local item

    if !net.ReadBool() then
        item = ashop.Network.R_ItemData()
        ashop.items[item.id] = item
    else
        item = ashop.items[id]
    end

    local w = ashop.GetSize(512)
    ashop.ui.setMaterialByLink(item.metadata[1], {
        ["$translucent"] = 1,
    }, function(m)
        if !IsValid(ent) then return end
        if IsValid(lastKillCard) then
            lastKillCard:Remove()
        end

        local p = spawnCard(m, ourDmg, ourBullet, theirDmg, theirBullet, (IsValid(ent:GetActiveWeapon()) and ent:GetActiveWeapon().PrintName or nil), ent:Nick(), item)
        lastKillCard = p

        if !b then
            local lply = LocalPlayer()
            function p:Think()
                if lply:Alive() then
                    self:Remove()
                end
            end
        else
            timer.Simple(5, function()
                if IsValid(lastKillCard) then
                    lastKillCard:Remove()
                end
            end)
        end
    end, 'UnlitGeneric')
end)

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle)
    parent:SetMouseInputEnabled(true)

    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)

    local c = math.max(w, h) * 0.6
    local sub = vgui.Create("EditablePanel", circleParent)
    sub:SetSize(c, c)
    sub:Center()

    local link = item.metadata[1]

    local function loadCard()
        ashop.ui.setMaterialByLink(link, nil, function(m)
            if !IsValid(pnl) then
                return
            end

            local p = spawnCard(m, 100, 5, 50, 5, "Example Weapon", LocalPlayer():Nick(), item)
            p:SetVisible(false)
            p:SetMouseInputEnabled(false)

            parent:SetTooltipPanel(p)
            //sub:SetTooltipPanel(tooltip)
            parent:SetTooltipPanelOverride("ashop_TooltipAvatar")

            function circleParent:OnRemove()
                p:Remove()
            end

            if !IsValid(sub) then return end

            local r1
            function sub:Paint(w, h)
                if !r1 then
                    r1 = ashop.ui.RoundedBox(ashop.Config.round, 0, 0, w, h)
                end

                // En grille on affiche une image fixe (frame 1) au lieu d'animer la
                // carte. Seuls le survol (tooltip) et la kill card en jeu sont animés.
                local mat
                if isfunction(m) then
                    mat = ashop.ui.staticFrame[link] or m()
                else
                    mat = m
                end

                // Matériau pas encore chargé (chargement asynchrone de l'image) -> on
                // saute cette frame au lieu de crasher sur SetMaterial(nil)/mat:Height()
                if !mat or (mat.IsError and mat:IsError()) then return end

                ashop.StartStencil()
                surface.SetDrawColor(1,1,1,1)
                draw.NoTexture()
                surface.DrawPoly(r1)
                ashop.ReplaceStencil(1)
                surface.SetDrawColor(255, 255, 255)
                surface.SetMaterial(mat)

                local wOffset = mat:Height() / mat:Width()
                surface.DrawTexturedRectUV(0, 0, w, h, 0.5 - wOffset/2, 0, 0.5 + wOffset/2, 1)
                ashop.EndStencil()
            end
        end, 'UnlitGeneric')
    end

    // Lazy-load : on ne télécharge/splitte la carte que lorsqu'elle entre
    // réellement dans la zone visible, au lieu de charger les ~200 cartes d'un
    // coup à l'ouverture de l'onglet (la cause des saccades).
    local requested = false
    function circleParent:Think()
        if requested then return end
        if !self:IsVisible() then return end

        local _, sy = self:LocalToScreen(0, 0)
        if sy + h < 0 or sy > ScrH() then return end // hors écran (au-dessus / en dessous)

        requested = true
        self.Think = nil
        loadCard()
    end
end

ashop.RegisterObjectType(OBJECT_TYPE)

local killCardID

hook.Add('ashop_equip', 'loadKillCard', function(_, slot, item, plyItem)
    if !killCardID then
        killCardID = ashop.GetObjectTypeIDByUID("KillCards")
    end

    if item.object_types == killCardID then
        ashop.ui.setMaterialByLink(item.metadata[1], nil, nil, 'UnlitGeneric')
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/kill_card/sh_killcard.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('KillCardClass')
OBJECT_TYPE.DefaultRender = "Accessories"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('KillCard_1'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },

    [2] = {
        name = ashop.L('KillCard_2'),
        type = TYPE_COLOR,
        options = {
            required = true
        }
    },
}

OBJECT_TYPE.UniqueIdentifier = "KillCards"
OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.NoChild = true
OBJECT_TYPE.BlockSlotEdit = true

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/model/cl_model.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('PlayerModelClass')
OBJECT_TYPE.UniqueIdentifier = "PlayerModel"

local vec = Vector(15, 0, 0)

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle)
    local m = vgui.Create( "DModelPanel" , parent ) -- SpawnIcon
    m:SetSize(parent:GetSize())
    m:SetModel( item.metadata[1] ) -- Model we want for this spawn icon
    m:SetMouseInputEnabled(false)
    m:SetPaintedManually(true)

    local fov = LocalPlayer():GetFOV()
    m:SetFOV(fov)
    m.FarZ = 4096*10

    function m:LayoutEntity() end

    local ent = m:GetEntity()
    local b = ent:LookupBone("ValveBiped.Bip01_Head1")
    local eyepos = b and ent:GetBonePosition(b) or Vector(0, 0, 60)

    m:SetLookAt(eyepos)
    m:SetCamPos(eyepos+vec)

    if item.metadata[4] then
        m:SetCamPos(eyepos + item.metadata[4])
    end

    return true, {m}
end

// Rendering
function OBJECT_TYPE.OnLocalEquip(ply, plyItem, item)
    if ply.DModelPanel and ply.DModelPanel:GetModel() != ashop.GetItemAttribute(plyItem, item, 1) then
        ply.ashop_oldmodel = ply:GetModel()
        ply.DModelPanel:SetModel(ashop.GetItemAttribute(plyItem, item, 1))
    elseif !ply.DModelPanel then
        ply.ashop_oldmodel = ply:GetModel()
        ply:SetModel(ashop.GetItemAttribute(plyItem, item, 1))
    end
end

function OBJECT_TYPE.OnLocalRemove(ply, plyItem, item)
    if ply.ashop_oldmodel and ply:GetModel() == ashop.GetItemAttribute(plyItem, item, 1) then
        if ply.DModelPanel then
            ply.DModelPanel:SetModel(ply.ashop_oldmodel)
        else
            ply:SetModel(ply.ashop_oldmodel)
        end
    end
end

function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item, metadataKey, oldValue, newValue)
    if ply.DModelPanel and metadataKey == 1 then
        ply.DModelPanel:SetModel(newValue)
    end
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/model/sh_model.lua",[=[
local OBJECT_TYPE = {}

-- Capture l'etat des bodygroups sous forme de map id -> valeur selectionnee.
-- IMPORTANT : ply:GetBodyGroups() (pluriel) renvoie un tableau de DESCRIPTEURS
-- ({id, name, num...}), pas les valeurs. Stocker ca tel quel faisait passer une
-- table a SetBodygroup() lors de la restauration -> crash. On stocke donc
-- id -> ply:GetBodygroup(id) (un nombre), exploitable directement au remove.
local function captureBodygroups(ply)
    local t = {}
    for _, v in ipairs(ply:GetBodyGroups() or {}) do
        t[v.id] = ply:GetBodygroup(v.id)
    end
    return t
end

OBJECT_TYPE.Name = ashop.L('PlayerModelClass')
OBJECT_TYPE.DefaultRender = "Accessories"
OBJECT_TYPE.UniqueIdentifier = "PlayerModel"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('PlayerModel1'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },
    [2] = {
        name = ashop.L('PlayerModel2'),
        type = TYPE_STRING,
    },
    [3] = {
        name = ashop.L('PlayerModel3'),
        type = TYPE_NUMBER,
    },
    [4] = {
        name = ashop.L('PreviewPos'),
        type = TYPE_VECTOR,
        options = {
            maxVar = 200,
        }
    }
}

OBJECT_TYPE.SlotDefault = 1

// All players
function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item, metadataKey, oldValue, newValue)
    if !plyItem.ent then return end

    if metadataKey == 1 then
        ply:SetModel(newValue)
    elseif ply:GetModel() == item.metadata[1] then
        if metadataKey == 2 then
            ply:SetBodyGroups(newValue)
        elseif metadataKey == 3 then
            ply:SetSkin(newValue)
        end
    end
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    if ply.DModelPanel then
        if string.lower(ply.DModelPanel:GetModel()) != string.lower(ashop.GetItemAttribute(plyItem, item, 1)) then
            ply.ashop_oldmodel = ply:GetModel()
            ply.ashop_oldskin = ply:GetSkin()
            ply.ashop_oldbodygroups = captureBodygroups(ply)
            ply.DModelPanel:SetModel(ashop.GetItemAttribute(plyItem, item, 1))

            local s = ashop.GetItemAttribute(plyItem, item, 3)
            if s then
                ply.DModelPanel:SetSkin(s)
            end

            local b = ashop.GetItemAttribute(plyItem, item, 2)
            if b then
                ply.DModelPanel:SetBodyGroups(b)
            end
        end
    else
        ply.ashop_oldmodel = ply:GetModel()
        ply.ashop_oldskin = ply:GetSkin()
        ply.ashop_oldbodygroups = captureBodygroups(ply)

        ply:SetModel(ashop.GetItemAttribute(plyItem, item, 1))

        local s = ashop.GetItemAttribute(plyItem, item, 3)

        if s then
            ply:SetSkin(s)
        end

        local b = ashop.GetItemAttribute(plyItem, item, 2)

        if b then
            ply:SetBodyGroups(b)
        end
    end
end

function OBJECT_TYPE.OnRemove(ply, plyItem, item)
    if ply.ashop_oldmodel then
        local oldModel = ply.ashop_oldmodel
        ply.ashop_oldmodel = nil

        if ply:GetModel() == ashop.GetItemAttribute(plyItem, item, 1) then
            if ply.DModelPanel then
                ply.DModelPanel:SetModel(oldModel)
                ply.DModelPanel:SetSkin(ply.ashop_oldskin or 0)

                for k, v in pairs(ply.DModelPanel.Entity:GetBodyGroups() or {}) do
                    local bgid = v.id
                    local bgs = ply.ashop_oldbodygroups or {}
                    ply.DModelPanel.Entity:SetBodygroup(bgid, bgs[bgid] or 0)
                end
            else
                ply:SetModel(oldModel)
                ply:SetSkin(ply.ashop_oldskin or 0)

                for k, v in pairs(ply:GetBodyGroups() or {}) do
                    local bgid = v.id
                    local bgs = ply.ashop_oldbodygroups or {}
                    ply:SetBodygroup(bgid, bgs[bgid] or 0)
                end
            end
        end
    end
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/pac3/cl_pac3.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('Pac3')
OBJECT_TYPE.UniqueIdentifier = "Pac3"

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle)
    local m = vgui.Create( "DModelPanel" , parent ) -- SpawnIcon
    m:SetSize(parent:GetSize())
    m:SetModel( LocalPlayer():GetModel() ) -- Model we want for this spawn icon
    m:SetMouseInputEnabled(false)
    m:SetPaintedManually(true)

    local fov = LocalPlayer():GetFOV()
    m:SetFOV(fov)
    m.FarZ = 4096*10

    local mn, mx = m.Entity:GetRenderBounds()
    local size = 0
    size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
    size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
    size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )

    m:SetFOV( 45 )
    m:SetCamPos( Vector( size, size, size ) )
    m:SetLookAt( (mn + mx) * 0.5 )

    if item.metadata[1] then
        local pac3 = item.metadata[2]
        if pac and pac3 and ashop.pac3[pac3] and ashop.pac3[pac3].outfit then
            pac.SetupENT(m.Entity)
            m.Entity:AttachPACPart(ashop.pac3[pac3].outfit)

            function m:PreDrawModel(ent)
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
            
                if ent.RemovePACPart then
                    pac.RenderOverride(ent, "opaque")
                    pac.RenderOverride(ent, "translucent")
                    pac.ForceRendering(false)
                end

                ashop.PostPlayerDraw(ent, nil, self)
            
                return true
            end
        end
    else
        ashop.loadParticle(item.metadata[3], item.metadata[4])
        local ply = m:GetEntity()

        /*

        if item.metadata[5] and item.metadata[5] != '' then
            local b = ply:LookupBone(item.metadata[5] or '')
            
            if !b and item.metadata[5] != '' then
                print('[AShop] This bone does not exist on this model:', ply:GetModel())
                print('[AShop] We will use the first, found bone')
            end
            
            local mdl = ClientsideModel("models/hunter/blocks/cube025x025x025.mdl")
            mdl:SetMoveType( MOVETYPE_NONE )
            mdl:SetNoDraw(true)
            
            local boneVec, boneAngle = ply:GetBonePosition(b or 1)
            mdl:Spawn()
            mdl:SetAngles(ply:GetAngles())
            mdl:SetPos(ply:GetPos())
            
            mdl:FollowBone(ply, b or 1)
            //plyItem.particle = {CreateParticleSystem( mdl, item.metadata[4], 4, 0 ), mdl}
        else
            if item.metadata[4] then
                //    plyItem.particle = {CreateParticleSystem( ply, item.metadata[4], item.metadata[7] or 0, 0 )}
            end
        end
        */
    end

    m.LayoutEntity = function() end

    return true, {m}
end

function OBJECT_TYPE.OnLocalEquip(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    if item.metadata[1] then
        local pac3 = ashop.GetItemAttribute(plyItem, item, 2)

        if pac and pac3 and ashop.pac3[pac3] and ashop.pac3[pac3].outfit then
            pac.SetupENT(ply)
            ply:AttachPACPart(ashop.pac3[pac3].outfit, ply)
        end
    else
        ashop.loadParticle(item.metadata[3], item.metadata[4])

        if item.metadata[5] and item.metadata[5] != '' then
            local b = ply:LookupBone(item.metadata[5] or '')

            if !b and item.metadata[5] != '' then
                print('[AShop] This bone does not exist on this model:', ply:GetModel())
                print('[AShop] We will use the first, found bone')
            end

            local mdl = ClientsideModel("models/hunter/blocks/cube025x025x025.mdl")
            mdl:SetMoveType( MOVETYPE_NONE )
            mdl:SetNoDraw(true)

            local boneVec, boneAngle = ply:GetBonePosition(b or 1)
            mdl:Spawn()

            mdl:SetPos(ply:GetPos())
            mdl:FollowBone(ply, b or 1)
            mdl:SetAngles(ply:GetAngles() + (item.metadata[8] or Angle()))
            plyItem.particle = {mdl:CreateParticleEffect(item.metadata[4], 0)}
        else
            if item.metadata[4] then
                plyItem.particle = {CreateParticleSystem( ply, item.metadata[4], item.metadata[7] or 0, 0 )}
            end
        end

        plyItem.particle[1]:SetShouldDraw(ply:IsPlayer())
    end
end

function OBJECT_TYPE.OnLocalRemove(ply, plyItem, item)
    OBJECT_TYPE.OnRemove(ply, plyItem, item)
end

// All players
function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item, metadataKey, oldValue, newValue)
    if item.metadata[1] and metadataKey == 2 then
        if oldValue and ashop.pac3[oldValue] and ashop.pac3[oldValue].outfit then
            ply:RemovePACPart(ashop.pac3[oldValue].outfit)
        end

        if newValue and ashop.pac3[newValue] and ashop.pac3[newValue].outfit then
            if !ply.AttachPACPart then
                pac.SetupENT(ply)
            end

            ply:AttachPACPart(ashop.pac3[newValue].outfit)
        end
    elseif metadataKey == 8 and plyItem.particle and plyItem.particle[2] then
        plyItem.particle[2]:SetAngles(newValue or Angle())
    end
end

function OBJECT_TYPE.OnRemove(ply, plyItem, item)
    if item.metadata[1] then
        if !item.metadata[2] then return end
        ply:RemovePACPart(ashop.pac3[item.metadata[2]].outfit)
    else
        if !plyItem.particle then return end

        if plyItem.particle[1] and plyItem.particle[1]:IsValid() then
            plyItem.particle[1]:StopEmission(false, true)
        end
    
        if IsValid(plyItem.particle[2]) then
            plyItem.particle[2]:Remove()
        end
    
        plyItem.particle = nil
    end
end

function OBJECT_TYPE.OnPostPlayerDraw(ply, plyItem, item, inModelPanel)
    if !inModelPanel then return end

    if item.metadata[1] then
        if !ply.RemovePACPart then return end
        //pac.RenderOverride(ply, "opaque")
        //pac.RenderOverride(ply, "translucent", true)
    else
        plyItem.particle[1]:Render()
    end
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/pac3/sh_pac3.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = 'Effets'
OBJECT_TYPE.DefaultRender = "Accessories"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = "Simple particles or Pac3 (Checked)",
        type = TYPE_BOOL,
    },

    [2] = {
        name = ashop.L('Pac3') .. " ID",
        type = "UInt12",
    },

    [3] = {
        name = "Particle file name",
        type = TYPE_STRING,
    },

    [4] = {
        name = "Particle name",
        type = TYPE_STRING,
    },

    [5] = {
        name = "Bone name ( Will use a entity )",
        type = TYPE_STRING,
    },

    [6] = {
        name = "Offset, if using bone",
        type = TYPE_VECTOR,
        options = {
            maxVar = 5,
        },
    },

    [7] = {
        name = "PAttach ( Useful if you don't use a bone )",
        type = "UInt4",
    },

    [8] = {
        name = "Angle, if using bone",
        type = TYPE_ANGLE,
        options = {
            maxVar = 180,
        }
    }
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.UniqueIdentifier = "Pac3"

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/pets/cl_pets.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('PetClass')
OBJECT_TYPE.UniqueIdentifier = "Pets"

net.Receive('ashop_pet', function()
    local eIndex = net.ReadUInt(16)
    local id = net.ReadUInt(ashop.Config.BitsPlyItemID)
    local ply = net.ReadEntity()

    timer.Create('ashop_waitpetEnt_' .. eIndex, 1, 300, function()
        local e = Entity(eIndex)

        if !IsValid(ply) then
            timer.Remove('ashop_waitpetEnt_' .. eIndex)
            return
        end

        if !IsValid(e) or !e.RegenerateClientsideModel or !ply.ashop_data then return end

        // SUNSET 22/12/2026 : objet pas encore recu : on reessaie a la seconde suivante au lieu d'une erreur
        local plyItem = ply.ashop_data.items and ply.ashop_data.items[id]
        local item = plyItem and ashop.items[plyItem.item_id]
        if !item then return end

        e.ashop_item = item
        e.ashop_plyitem = plyItem
        ply.ashop_data.items[id].ent = e
        e.owner = ply

        e:RegenerateClientsideModel()

        timer.Remove('ashop_waitpetEnt_' .. eIndex)
    end)
end)

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle, fullSize)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local c = fullSize and math.max(w, h) or math.max(w, h) * 0.6

    local SpawnI = vgui.Create( "SpawnIcon" , circleParent ) -- SpawnIcon
    SpawnI:SetSize(c, c)
    SpawnI:Center()
    SpawnI:SetModel( item.metadata[1], item.metadata[2] ) -- Model we want for this spawn icon
    SpawnI:SetMouseInputEnabled(false)

    if item.metadata[2] then
        SpawnI:SetSkin(item.metadata[2])
    end
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item, _, slotID)
    if !ply:IsPlayer() then
        if IsValid(plyItem.modelPanelPreview) then
            plyItem.modelPanelPreview:Remove()
        end

        local invertDir = slotID == 1
        local e = ClientsideModel(item.metadata[1])
        e:SetModelScale(math.Clamp((item.metadata[9] or 1), 0.1, 2))
        e:SetNoDraw(true)

        local p = select(2, e:GetModelBounds())*e:GetModelScale()
        p.y = !invertDir and (-p.y) or p.y
        p.z = 0

        p:Rotate(ply:GetAngles())
        e:SetPos(ply:GetPos() + p)
        e:SetAngles(Angle(0, ply:GetAngles().y + (!invertDir and 45 or -45), 0))
        e:SetParent(ply)

        if item.metadata[2] then
            e:SetSkin(item.metadata[2])
        end
        e.offsetY = item.metadata[3] or 0
        e:Spawn()

        plyItem.modelPanelPreview = e
    end
end

function OBJECT_TYPE.OnRemove(ply, plyItem, item)
    if IsValid(plyItem.modelPanelPreview) then
        plyItem.modelPanelPreview:Remove()
    end
end

function OBJECT_TYPE.OnPostPlayerDraw(ply, plyItem, item, inModelPanel)
    if inModelPanel and plyItem.modelPanelPreview and IsValid(plyItem.modelPanelPreview) then
        local self = plyItem.modelPanelPreview
        local seq = item.metadata[5]

        local old = self:GetCycle()
        local new = (CurTime() * (self.seqSpeed or 1) / self:SequenceDuration()) % 1
        self:SetCycle(new)
        
        if old > new or !self.seqSpeed and !table.IsEmpty(seq) then
            local t = seq[math.random(#seq)]
            self.seqSpeed = t[2]
            self:SetSequence(t[1])
        end

        self:DrawModel()
    end
end

// All players / // 76561197987428746
function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item, metadataKey, oldValue, newValue)
    return true
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/pets/sh_pets.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('PetClass')
OBJECT_TYPE.DefaultRender = "Accessories"

OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('PlayerModel1'),
        type = TYPE_STRING,
        options = {
            required = true
        }
    },

    [2] = {
        name = ashop.L('Skin'),
        type = "UInt8",
    },

    [3] = {
        name = ashop.L('Finisher_3') .. " Y",
        type = "UInt6",
    },

    [4] = {
        name = ashop.L('Pet_4'),
        type = 'LIST',
        options = {
            listObjects = {
                {TYPE_STRING, ashop.L('Pet_Alt')},
                {"FLOAT", ashop.L('Pet_Alt2')},
            },
            required = true
        },
    },

    [5] = {
        name = ashop.L('Pet_5'),
        type = 'LIST',
        options = {
            listObjects = {
                {TYPE_STRING, ashop.L('Pet_Alt')},
                {"FLOAT", ashop.L('Pet_Alt2')},
            },
            required = true
        },
    },

    [6] = {
        name = ashop.L('Pet_6'),
        type = 'LIST',
        options = {
            listObjects = {
                {TYPE_STRING, ashop.L('Pet_Alt')},
                {"FLOAT", ashop.L('Pet_Alt2')},
            },
        },
    },

    [7] = {
        name = ashop.L('Pet_7'),
        type = 'LIST',
        options = {
            listObjects = {
                {TYPE_STRING, ashop.L('Pet_Alt')},
                {"FLOAT", ashop.L('Pet_Alt2')},
            },
        },
    },

    [8] = {
        name = ashop.L('Pet_8'),
        type = TYPE_STRING,
        userEditable = true,
    },

    [9] = {
        name = ashop.L('Scale'),
        type = "FLOAT",
    }
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.UniqueIdentifier = "Pets"

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/taunts/cl_taunts.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('TauntsClass')
OBJECT_TYPE.UniqueIdentifier = "Taunts"
OBJECT_TYPE.DefaultRender = "Accessories"

local ang90 = Angle(0, 90, 0)

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h, noCircle)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:SetSize(w, h)
    circleParent:SetMouseInputEnabled(false)

    local m = vgui.Create( "DModelPanel" , pnl ) -- SpawnIcon
    m:Dock(FILL)
    m:SetModel( LocalPlayer():GetModel() ) -- Model we want for this spawn icon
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
    m.Entity:SetAngles(m.Entity:GetAngles() + ang90)
    m.Entity:ResetSequence(item.metadata[2])

    function m:LayoutEntity() end

    function m:PreDrawModel(ent)
        local fr = FrameTime()
        local c = ent:GetCycle()
        local seqD = ent:SequenceDuration()
        local mdRat = item.metadata[5] or 1

        ratio = fr * mdRat
        c = (c + ratio/seqD) % 1

        ent:SetCycle(c)
        render.SetLightingMode(1)
    end

    function m:PostDrawModel(ent)
        render.SetLightingMode(0)
    end

    return true, {m}
end

function OBJECT_TYPE.OnLocalRemove(ply, plyItem, item)
    OBJECT_TYPE.OnRemove(ply, plyItem, item)
end

function OBJECT_TYPE.OnLocalFPDraw(ply)
end

function OBJECT_TYPE.OnRemove(ply, plyItem, item)
    // Remove the anim taunt from player, if any
    ply.ashop_anim = nil
end

// Check if player was visible this frame
local radios = {}

// Get all radios from players, if lua refresh
for k, v in ipairs(player.GetHumans()) do
    if v.ashop_animmusic then
        radios[v.ashop_animmusic[1]] = v
    end
end

// Ne depend pas de l'objet equipe : une fois par joueur suffit (jusqu'a 10 taunts equipes)
OBJECT_TYPE.DessinUnique = true
function OBJECT_TYPE.OnPostPlayerDraw(ply, plyItem, item, inModelPanel)
    if ply.ashop_animmusic and IsValid(ply.ashop_animmusic[1]) then
        ply.ashop_animmusic[1]:SetPos(ply:GetPos() + ply:OBBMaxs())
    end
end

// When gmod is waiting to get the URL, you can't disconnect
// Making painful to disconnect when there a loop looping to get links
local blockedURLs = {}

ashop.RegisterObjectType(OBJECT_TYPE)

// The "most" optimised method I found, avoiding think or PostPlayerDraw
timer.Create("ashop_checkradios", 0.33, 0, function()
    for k, v in pairs(radios) do
        // Player not valid
        if !IsValid(v) or !v.ashop_anim then
            if k:IsValid() then
                k:Stop()
            end

            radios[k] = nil
            if IsValid(v) then v.ashop_animmusic = nil end
            continue
        end

        
        // Radio not valid, happens sometimes
        if !k:IsValid() then
            local url = v.ashop_animmusic[2]

            if !blockedURLs[url] then
                sound.PlayURL ( url, "noblock" .. (LocalPlayer() == v and "" or "3d"), function( station )
                    if !IsValid(v) then return end

                    if ( IsValid( station ) ) then
                        station:SetPos( v:GetPos() )
                        station:Play()
                        station:EnableLooping(true)
                        v.ashop_animmusic = {station, url}
                        radios[station] = v
                    else
                        print( "[AShop] Invalid Anim music URL !" )
                        blockedURLs[url] = true
                    end
                end )
            end
            
            radios[k] = nil
            continue
        end

        if v:IsDormant() then
            k:Pause()
        else
            k:Play()
            k:SetPos(v:GetPos())
        end
    end
end)

net.Receive("ashop_selectTaunt", function()
    local ply = net.ReadEntity()

    if !IsValid(ply) then return end

    if ply.ashop_anim then
        if ply.ashop_animmusic and IsValid(ply.ashop_animmusic[1]) then
            radios[ply.ashop_animmusic[1]] = nil
            ply.ashop_animmusic[1]:Stop()
        end
        ply.ashop_animmusic = nil
        ply.ashop_anim = nil
    end

    if net.ReadBool() then
        local itemid = net.ReadUInt(ashop.Config.BitsItemID)
        if !ashop.items or !ashop.items[itemid] then return end

        local item = ashop.items[itemid]
        local url = item.metadata[4]
        ply.ashop_anim = {item.metadata[2], item.metadata[5], item.metadata[3] or false}

        if url and !blockedURLs[url] then
            sound.PlayURL ( url, "noblock " .. (ply != LocalPlayer() and "3d" or ""), function( station )
                if !IsValid(ply) then return end

                if ( IsValid( station ) ) then
                    station:SetPos( ply:GetPos() )
                    station:Play()
                    station:EnableLooping(true)
                    ply.ashop_animmusic = {station, url}

                    radios[station] = ply
                else
                    print( "[AShop] Invalid Anim music URL !" )
                    blockedURLs[url] = true
                end
            end )
        end
    end

    ply:SetCycle( 0 )
end)

local ang180 = Angle(0, 180, 0)
local ang45 = Angle(0, 45, 0)
concommand.Add("ashop_OpenTauntMenu", function()
    local ply = LocalPlayer()
    local localModel = ply:GetModel()
    local b = ashop.GetObjectTypeIDByUID('Taunts')
    local equipped, count = ply:AShop_SlotStateGet(b)

    local u = vgui.Create('AShop_RadialMenu')
    function u:CallbackItem(data)
        net.Start('ashop_selectTaunt')
            net.WriteBool(true)
            net.WriteUInt(data, ashop.Config.BitsPlyItemID)
        net.SendToServer()
        u:Remove()
    end

    local radialItems = {}
    if count > 0 then
        for i = 1, count do
            if equipped[i] then
                local item = ashop.items[ply.ashop_data.items[equipped[i]].item_id]
                local cm = ClientsideModel(localModel)
                cm:SetNoDraw(true)
                cm:Spawn()
                cm:ResetSequence(item.metadata[2])
                cm:SetAngles(ang45)

                radialItems[i] = {
                    name = item.name,
                    data = equipped[i],
                    cm = cm,
                    item = item
                }

                local bMin, bMax = cm:GetModelBounds()
                local size = 0
                size = math.max( size, math.abs(bMin.x) + math.abs(bMax.x) )
                local center = (bMax - bMin) / 2 + bMin

                cm.viewPos = Vector( size, size, size ) + Angle():Forward()*100 + Vector(0, 0, size/2)
                cm.ang = (cm.viewPos - center):Angle() + ang180
            end
        end
    end

    function u:DrawItem(data, x, y, w, h, key)
        local mdl = radialItems[key].cm
        local Sx, Sy = self:LocalToScreen(x, y)

        ashop.StartStencil()
            cam.Start3D(mdl.viewPos, mdl.ang, 40, Sx, Sy, w, h, 50, 800)
            mdl:DrawModel()
            mdl:SetCycle(radialItems[key].item.metadata[6] or 0.8)
            cam.End3D()
        ashop.ReplaceStencil(1)
            surface.SetDrawColor(255, 255, 255)
            surface.DrawRect(x, y, w, h)
        ashop.EndStencil()
    end

    function u:OnRemove()
        for k, v in pairs(radialItems) do
            if v.cm and IsValid(v.cm) then
                v.cm:Remove()
            end
        end
    end

    u.desc = ashop.L('ClickTaunt')

    u:SetContents(count, radialItems)
end)

hook.Add("CalcView", "ashop_animFirstPerson", function(ply, origin, angles)
    if ply.ashop_anim and !ply:ShouldDrawLocalPlayer() then
        local b = ply:LookupBone('ValveBiped.Bip01_Head1')
        if !b then return end

        local pos, ang = ply:GetBonePosition(b)
        ang = ang

        ang:RotateAroundAxis(ang:Up(), -90)
        ang:RotateAroundAxis(ang:Forward(), -90)

        return {
            // Get this value with origin - pos
            origin = pos + ang:Forward()*8,
            angles = ang,
            drawviewer = true
        }
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/taunts/sh_taunts.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('TauntsClass')
OBJECT_TYPE.DefaultRender = "Accessories"

OBJECT_TYPE.ItemParameters = {
    [2] = {
        name = ashop.L('Taunts_2'),
        type = TYPE_STRING,
    },

    [3] = {
        name = ashop.L('Taunts_3'),
        type = TYPE_BOOL,
    },

    [4] = {
        name = ashop.L('Taunts_4'),
        type = TYPE_STRING
    },

    [5] = {
        name = ashop.L('Taunts_5'),
        type = "FLOAT"
    }
}

OBJECT_TYPE.SlotDefault = 10
OBJECT_TYPE.UniqueIdentifier = "Taunts"

ashop.RegisterObjectType(OBJECT_TYPE)

hook.Add("CalcMainActivity", "ashop_anims", function(ply, vel)
    // SUNSET PERF 21/12/2026 : lecture directe dans la table du joueur (appele pour chaque joueur, chaque image)
    if ply:GetTable().ashop_anim then
        local seq = ply:LookupSequence( ply.ashop_anim[1] )
        if seq < 1 then return end

        local c = ply:GetCycle()
        if c >= 1 then
            if ply.ashop_anim[3] then
                ply:SetCycle(0)
            else
                if SERVER then
                    net.Start('ashop_selectTaunt')
                        net.WriteEntity(ply)
                        net.WriteBool(false)
                    net.Broadcast()
                    ply.ashop_anim = nil
                end
            end
        else
            if ply.ashop_anim[2] then
                ply:SetCycle(ply:GetCycle() + 0.0001)
            end
        end

        return ply:GetSequenceActivity(seq), seq
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/title_code/cl_init.lua",[=[
ashop.titles = ashop.titles or {
    styles = {},
    colors = {}
}

local function defaultEffect(text, color, xOffset, yOffset, textOriginal, topAlign, font)
    local textSize = #text
    surface.SetFont(font or "ashop_18")
    local w, h = surface.GetTextSize(textOriginal)
    local xOffset = xOffset or 0
    local yOffset = yOffset or 0

    surface.SetTextPos(xOffset - w/2, yOffset - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0))

    for i = 1, textSize do
        if istable(color) then
            surface.SetTextColor(color)
        else
            local r, g, b, a = ashop.titles.colors[color].draw(i, textSize)
            surface.SetTextColor( r, g, b, a )
        end
        surface.DrawText( text[i] )
    end
end
ashop.titles.styles[0] = defaultEffect

local t = {}
local str = "A Cool Title"

for i = 1, string.len(str) do
    t[i] = utf8.sub(str, i, i )
end

// TODO: Custom fonts ?. Maybe in a update
function ashop.DrawTitle(text, color, effect, x, y, textOriginal, topAlign, font)
    effect = effect or defaultEffect
    effect(text or t, color or color_white, x, y, textOriginal or str, topAlign, font)
end]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/title_code/color/cl_colors.lua",[=[
// Optimisation
// We cache curtime every frame
// IT CAN be useless if nobody have a title
// But on some title, there can be 20 curtime calls
// And there can be multiples players
// For a micro, slight, 0.00001 fps lost, I prefer to do this optimisation
local cachedCurTime = CurTime()

hook.Add('PreRender', "ashop_cacheCurTimeTitle", function()
    cachedCurTime = CurTime()
end)

// HSV -> RGB SANS allocation. Les titres animés appelaient HSVToColor (qui alloue
// une Color neuve) une fois PAR CARACTÈRE × PAR JOUEUR × PAR FRAME, juste pour en
// extraire r,g,b -> ~90 000 tables/s à 100 joueurs (gros générateur de GC client).
// Cette version retourne directement r,g,b.
// SÉCURITÉ DE RENDU: on valide au chargement contre HSVToColor; si la version GMod
// diffère (autre algo/arrondi), on retombe sur HSVToColor -> rendu garanti identique.
local floor = math.floor
local function HSVToRGB(h, s, v)
    h = h % 360
    if s <= 0 then
        local c = v * 255
        return c, c, c
    end

    h = h / 60
    local i = floor(h)
    local f = h - i
    local p = v * (1 - s)
    local q = v * (1 - s * f)
    local t = v * (1 - s * (1 - f))

    if i == 0 then return v * 255, t * 255, p * 255
    elseif i == 1 then return q * 255, v * 255, p * 255
    elseif i == 2 then return p * 255, v * 255, t * 255
    elseif i == 3 then return p * 255, q * 255, v * 255
    elseif i == 4 then return t * 255, p * 255, v * 255
    else return v * 255, p * 255, q * 255 end
end

do
    local bOk = true
    for _, t in ipairs({ {0,1,1}, {123.4,1,1}, {200,0.5,1}, {359,1,0.5}, {90,0,0.7}, {270,0.5,1}, {45,1,1} }) do
        local c = HSVToColor(t[1], t[2], t[3])
        local r, g, b = HSVToRGB(t[1], t[2], t[3])
        // tolérance 1: en dessous, le rendu (qui tronque les composantes) est identique
        if math.abs(c.r - r) > 1 or math.abs(c.g - g) > 1 or math.abs(c.b - b) > 1 then
            bOk = false
            break
        end
    end

    if !bOk then
        // Repli sûr: divergence détectée -> on utilise HSVToColor (comportement d'origine)
        function HSVToRGB(h, s, v)
            local c = HSVToColor(h, s, v)
            return c.r, c.g, c.b
        end
    end
end

ashop.titles.colors[1] = {
    name = "Country - USA",
    draw = function(i, textSize)
        local rat = 1 / textSize * i

        if rat < 0.30 then
            return 10, 49, 97
        elseif i % 2 == 0 then
            return 179, 25, 66
        else
            return 255, 255, 255
        end
    end
}

ashop.titles.colors[2] = {
    name = "Rainbow2",
    draw = function(i, textSize)
        local r = ((20 * ((i / textSize) * i)) + cachedCurTime * 120) % 360
        return HSVToRGB( r, 0.5, 1 )
    end
}

ashop.titles.colors[3] = {
    name = "Rainbow",
    draw = function(i, textSize)
        return HSVToRGB( (cachedCurTime*50 + i * 4) % 360, 1, 1 )
    end
}

ashop.titles.colors[4] = {
    name = "Gradient - Violet",
    draw = function(i, textSize)
        local timing = math.abs((cachedCurTime*50 + i * 4) % 180 - 90)
        return HSVToRGB( timing + 270, 1, 1 )
    end
}

ashop.titles.colors[5] = {
    name = "Cutted - Violet",
    draw = function(i, textSize)
        local timing = math.abs((cachedCurTime*50 + i * 25) % 180 - 90)
        return HSVToRGB( timing + 270, 1, 1 )
    end
}

ashop.titles.colors[6] = {
    name = "Cutted - Green",
    draw = function(i, textSize)
        local timing = math.abs((cachedCurTime*50 + i * 25) % 180 - 90)
        return HSVToRGB( timing + 90, 1, 1 )
    end
}

ashop.titles.colors[7] = {
    name = "Cutted - Blue",
    draw = function(i, textSize)
        local timing = math.abs((cachedCurTime*50 + i * 25) % 180 - 90)
        return HSVToRGB( timing + 180, 1, 1 )
    end
}

ashop.titles.colors[8] = {
    name = "Cutted - Orange",
    draw = function(i, textSize)
        local timing = math.abs((cachedCurTime*50 + i * 25) % 180 - 90)
        return HSVToRGB( timing + 330, 1, 1 )
    end
}

ashop.titles.colors[9] = {
    name = "Cutted - Rose",
    draw = function(i, textSize)
        local timing = math.abs((cachedCurTime*50 + i * 4) % 180 - 90)
        return HSVToRGB( timing + 270, 0.5, 1 )
    end
}

ashop.titles.colors[10] = {
    name = "Sequins",
    draw = function(i, textSize)
        local c = cachedCurTime

        local timing = math.abs((c * 50 + i * 25) % 180 - 90)
        return HSVToRGB( timing + 270, 1, math.abs(c%2 - 1) + i/4 )
    end
}

ashop.titles.colors[11] = {
    name = "Sequins - Red",
    draw = function(i, textSize)
        local c = cachedCurTime
        local timing = math.abs((c*50 + i * 25) % 180 - 90)
        local r = HSVToRGB( timing + 270, 1, math.abs(c%2 - 1) + i/4 )
        return r, 0, 0
    end
}

ashop.titles.colors[12] = {
    name = "Sequins - Blue",
    draw = function(i, textSize)
        local c = cachedCurTime
        local timing = math.abs((c*50 + i * 25) % 180 - 90)
        local _, _, b = HSVToRGB( timing + 180, 1, math.abs(c%2 - 1) + i/4 )
        return 0, 0, b
    end
}

ashop.titles.colors[13] = {
    name = "Sequins - Green",
    draw = function(i, textSize)
        local c = cachedCurTime
        local timing = math.abs((c*50 + i * 25) % 180 - 90)
        local _, g = HSVToRGB( timing + 90, 1, math.abs(c%2 - 1) + i/4 )
        return 0, g, 0
    end
}

ashop.titles.colors[14] = {
    name = "Country - Spanish",
    draw = function(i, textSize)
        local rat = 1 / textSize * i

        if rat > 0.33 and rat < 0.66 then
            return 241, 191, 0
        else
            return 170, 21, 27
        end
    end
}

ashop.titles.colors[15] = {
    name = "Country - France",
    draw = function(i, textSize)
        local rat = 1 / textSize * i

        if rat < 0.33 then
            return 50, 50, 255
        elseif rat < 0.66 then
            return 255, 255, 255
        else
            return 255, 50, 50
        end
    end
}

ashop.titles.colors[16] = {
    name = "Country - Morocco",
    draw = function(i, textSize)
        local rat = 1 / textSize * i

        if rat > 0.3 and rat < 0.70 then
            return 0, 150, 0
        else
            return 255, 50, 50
        end
    end
}

ashop.titles.colors[17] = {
    name = "Country - Belgium",
    draw = function(i, textSize)
        local rat = 1 / textSize * i

        if rat < 0.33 then
            return 0, 0, 0
        elseif rat < 0.66 then
            return 253, 218, 36
        else
            return 239, 51, 64
        end
    end
}

ashop.titles.colors[18] = {
    name = "Country - Algeria",
    draw = function(i, textSize)
        local rat = 1 / textSize * i

        if rat < 0.4 then
            return 0, 150, 0
        elseif rat < 0.6 then
            return 255, 50, 50
        else
            return 255, 255, 255
        end
    end
}

ashop.titles.colors[19] = {
    name = "Country - Quebec",
    draw = function(i, textSize)
        local rat = 1 / textSize * i

        if rat > 0.35 and rat < 0.65 then
            return 250, 250, 250
        else
            return 0, 31, 151
        end
    end
}

local gradOP1 = Color(232, 67, 147)
local gradOP2 = Color(253, 203, 110)
ashop.titles.colors[20] = {
    name = "Gradient - Orange-Pink",
    draw = function(i, textSize)
        local rat = 1 / textSize
        return ashop.ui.FastColorTo(gradOP1, gradOP2, rat * i)
    end
}

ashop.titles.colors[21] = {
    name = "Crimson",
    draw = function(i, textSize)
        local rand = math.random(0, 2)

        if rand == 0 then
            return 192, 57, 43
        elseif rand == 1 then
            return 92, 39, 33
        else
            return 30, 30, 30
        end
    end
}

ashop.titles.colors[22] = {
    name = "Summer",
    draw = function(i, textSize)
        if i%3 == 0 then
            return 135, 206, 235
        elseif i%3 == 1 then
            return 220, 192, 139
        else
            return 255, 255, 255
        end
    end
}

local Hacking1 = Color(231, 240, 241)
local Hacking2 = Color(46, 204, 113)

ashop.titles.colors[23] = {
    name = "Hacking",
    draw = function(i, textSize)
        local odd = (i % 2 == 0) and 0x0000001 or 0x0000000
        local b = (cachedCurTime*20) % 10 < 5 and 0x0000001 or 0x0000000
        local cond = (bit.bxor(b, odd) == 0x0000001) and Hacking1 or Hacking2
    
        return cond.r, cond.g, cond.b
    end
}

ashop.titles.colors[24] = {
    name = "Uranium",
    draw = function(i, textSize)
        return 0, 147, 255
    end
}

// New
ashop.titles.colors[25] = {
    name = "Country - India",
    draw = function(i, textSize)
        local rat = 1 / textSize * i
        if rat < 0.33 then
            return 255,143,28
        elseif rat < 0.45 then
            return 255,255,255
        elseif rat < 0.55 then
            return 37,14,98
        elseif rat < 0.8 then
            return 255,255,255
        else
            return 80,158,47
        end
    end
}

ashop.titles.colors[26] = {
    name = "Country - China",
    draw = function(i, textSize)
        local rat = 1 / textSize * i
        if rat < 0.1 or rat > 0.4 then
            return 252, 227, 0
        else
            return 200, 16, 46
        end
    end
}

ashop.titles.colors[27] = {
    name = "Country - Japan",
    draw = function(i, textSize)
        local rat = 1 / textSize * i
        if rat < 0.33 or rat > 0.66 then
            return 255, 255, 255
        else
            return 239,51,64
        end
    end
}

ashop.titles.colors[28] = {
    name = "Country - Russian",
    draw = function(i, textSize)
        local rat = 1 / textSize * i
        if rat < 0.33 then
            return 255, 255, 255
        elseif rat < 0.66 then
            return 0, 114, 206
        else
            return 239, 51, 64
        end
    end
}]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/title_code/color/cl_text.lua",[=[
local OBJECT_TYPE = {}

// UI
OBJECT_TYPE.Name = ashop.L('ColorClass')
OBJECT_TYPE.BlockSlotEdit = true
OBJECT_TYPE.UniqueIdentifier = "TitleColor"

function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:Dock(FILL)
    circleParent:SetMouseInputEnabled(false)

    function circleParent:Paint(w, h)
        ashop.DrawTitle(nil, item.metadata[2] or item.metadata[1], nil, w/2, h/2, nil, TEXT_ALIGN_CENTER)
    end
end

// Rendering
function OBJECT_TYPE.OnLocalEquip(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    ply.ashop_titlecolor = nil
    if item.metadata then
        ply.ashop_titlecolor = item.metadata[2] or item.metadata[1]
    end
end

function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnLocalRemove(ply, plyItem, item)
    OBJECT_TYPE.OnRemove(ply, plyItem, item)
end

function OBJECT_TYPE.OnLocalFPDraw(ply)
end

function OBJECT_TYPE.OnRemove(ply, plyItem, item)
    ply.ashop_titlecolor = nil
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/title_code/color/sh_text.lua",[=[
local OBJECT_TYPE = {}

OBJECT_TYPE.Name = ashop.L('ColorClass')
OBJECT_TYPE.DefaultRender = "Titles"
OBJECT_TYPE.UniqueIdentifier = "TitleColor"

// Name, and extra data
OBJECT_TYPE.ItemParameters = {
    [1] = {
        name = ashop.L('Color_1'),
        type = TYPE_COLOR,
    },

    [2] = {
        name = ashop.L('Color_2'),
        type = "UInt8"
    }
}

OBJECT_TYPE.SlotDefault = 1
OBJECT_TYPE.NoChild = true
OBJECT_TYPE.BlockSlotEdit = true

ashop.RegisterObjectType(OBJECT_TYPE)]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/title_code/effect/cl_styles.lua",[=[
ashop.titles.styles = ashop.titles.styles or {}

// SUNSET PERF 29/10/2026 : lua refresh : chaque joueur garde dans ply.ashop_titlestyle la fonction draw de son
// style (cf. effect/cl_text.lua). On note les anciennes fonctions pour les remplacer par les nouvelles en fin de fichier.
local oldStyleDraws = {}
for k, v in pairs(ashop.titles.styles) do
    if istable(v) and v.draw then oldStyleDraws[v.draw] = k end
end

ashop.titles.styles[1] = {
    name = "Glitch",
    draw = function(text, colorIndex, txtw, txth, textOriginal, topAlign, font)
        local randNumber = math.floor(((CurTime() * 50) % #text)) + 1
        local old = text[randNumber]
        if !old then return end

        text[randNumber] = string.char(math.Round(math.Rand(33,125)))
        ashop.titles.styles[0](text, colorIndex, txtw, txth, textOriginal, topAlign, font)
        text[randNumber] = old
    end,
}

ashop.titles.styles[2] = {
    name = "Shiny",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        local textSize = #text
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)
        local xOffset = xOffset or 0
        local yOffset = yOffset or 0

        xOffset = xOffset - w/2
        yOffset = yOffset - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0)

        local r, g, b, isFunc

        if istable(color) then
            r = color.r
            g = color.g
            b = color.b
            isFunc = false
        else
            isFunc = true
        end

        for i = 1, textSize do
            local c = text[i]

            local outlinewidth = 3
            local steps = 1

            if isFunc then
                r, g, b = ashop.titles.colors[color].draw(i, textSize)
            end

            surface.SetTextColor(r - 40, g - 40, b - 40, 10)

            for _x = -outlinewidth, outlinewidth, steps do
                for _y = -outlinewidth, outlinewidth, steps do
                    surface.SetTextPos(xOffset + _x, yOffset + _y)
                    surface.DrawText(c)
                end
            end

            surface.SetTextPos(xOffset, yOffset)
            surface.SetTextColor(r, g, b)
            surface.DrawText(c)

            xOffset = xOffset + select(1, surface.GetTextSize(c))
        end
    end,
}

ashop.titles.styles[3] = {
    name = "Waves",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        local textSize = #text
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)
        xOffset = xOffset or 0
        yOffset = yOffset or 0
        local cT = CurTime()

        xOffset = xOffset - w/2
        yOffset = yOffset - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0)

        local r, g, b, isFunc

        if istable(color) then
            r = color.r
            g = color.g
            b = color.b
            isFunc = false
        else
            isFunc = true
        end

        for i = 1, textSize do
            if isFunc then
                r, g, b  = ashop.titles.colors[color].draw(i, textSize)
            end

            local c = text[i]

            surface.SetTextColor( r, g, b )
            surface.SetTextPos(xOffset, yOffset + math.sin(cT*2 + i/10)*10)
            surface.DrawText( c )

            xOffset = xOffset + surface.GetTextSize(c)
        end
    end,
}

ashop.titles.styles[4] = {
    name = "Reverse",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        local textSize = #text
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)

        surface.SetTextPos((xOffset or 0) - w/2, 
            (yOffset or 0) - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0))

        local r, g, b, isFunc

        if istable(color) then
            r = color.r
            g = color.g
            b = color.b
            isFunc = false
        else
            isFunc = true
        end

        for i = 1, textSize do
            if isFunc then
                r, g, b  = ashop.titles.colors[color].draw(i, textSize)
            end

            surface.SetTextColor( r, g, b )
            surface.DrawText( text[textSize - (i - 1)] )
        end
    end,
}

ashop.titles.styles[5] = {
    name = "Pixel Wave",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        local textSize = #text
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)
        local xOffset = xOffset or 0
        local yOffset = yOffset or 0
        local cT = CurTime()

        xOffset = xOffset - w/2
        yOffset = yOffset - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0)

        local r, g, b, isFunc

        if istable(color) then
            r = color.r
            g = color.g
            b = color.b
            isFunc = false
        else
            isFunc = true
        end

        for i = 1, textSize do
            if isFunc then
                r, g, b = ashop.titles.colors[color].draw(i, textSize)
            end

            local c = text[i]
            local htxt = math.floor(math.sin(cT*2 + i/10)*5)*2

            surface.SetTextColor( r, g, b )
            surface.SetTextPos(xOffset, yOffset + htxt)
            surface.DrawText( c )

            xOffset = xOffset + surface.GetTextSize(c)
        end
    end,
}

local clrHypnotique = {
    Color(253, 121, 168),
    Color(225, 112, 85),
    Color(253, 203, 110),
    Color(85, 239, 196),
    Color(116, 185, 255),
}
local clrAmt = #clrHypnotique
local rat = 1 / clrAmt

// SUNSET PERF 29/10/2026 : capture client du 28/10 (~90 joueurs) : AShop:DrawTitle allouait 492 Ko/s (~8 Ko par image).
// Les styles Psychodelic appelaient ashop.ui.DrawCircle pour chaque anneau (4 a 5 par titre), a chaque image :
// ashop.ui.CachedCircle refait 1 table + 7 sommets (~1,3 Ko) a chaque appel, et Psychodelic 2 cree une Color par anneau.
// Ici : meme polygone (memes formules que CachedCircle, sin/cos calcules une fois par nombre de segments) rempli dans
// des tables reutilisees, et une Color reutilisee. Memes sommets, memes couleurs.
local circleCache = {}
local function drawCircle(x, y, radius, seg)
    local cache = circleCache[seg]
    if !cache then
        local minAng, maxAng = 0, 360
        cache = { poly = { { x = 0, y = 0, u = 0.5, v = 0.5 } }, sin = {}, cos = {} }

        for i = 0, seg do
            local a = math.rad( ( i / seg ) * -(maxAng - minAng) - minAng )
            cache.sin[i + 2] = math.sin( a )
            cache.cos[i + 2] = math.cos( a )
            cache.poly[i + 2] = { x = 0, y = 0, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 }
        end

        circleCache[seg] = cache
    end

    local poly, sin, cos = cache.poly, cache.sin, cache.cos
    poly[1].x = x
    poly[1].y = y

    for i = 2, seg + 2 do
        local vtx = poly[i]
        vtx.x = x + sin[i] * radius
        vtx.y = y + cos[i] * radius
    end

    surface.DrawPoly(poly)
end

// Color(r, g, b) de GMod plafonne chaque composante a 255 : meme calcul dans une Color reutilisee.
// Verifie au chargement contre Color() ; si une version de GMod differe, on garde Color() (comportement d'origine).
local psyColor = Color(255, 255, 255)
local function psyColorSet(r, g, b)
    psyColor.r = math.min(tonumber(r), 255)
    psyColor.g = math.min(tonumber(g), 255)
    psyColor.b = math.min(tonumber(b), 255)
    psyColor.a = 255
    return psyColor
end

do
    local bOk = true
    for _, t in ipairs({ {0, 0, 0}, {255, 255, 255}, {263, 12.5, -4}, {300.7, 255.2, 254.9}, {"12", 40, 1e9} }) do
        local c = Color(t[1], t[2], t[3])
        local d = psyColorSet(t[1], t[2], t[3])
        if c.r != d.r or c.g != d.g or c.b != d.b or c.a != d.a then
            bOk = false
            break
        end
    end

    if !bOk then
        psyColorSet = Color
    end
end

ashop.titles.styles[6] = {
    name = "Psychodelic",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)

        local c = CurTime()
        local cT = c % 1 // Get the current anim, on 1sec
        local cL = c % rat
        local index = math.floor(clrAmt * cT) + 1 // Get current color

        local radius = (w + h*4) / 2

        local xOffset = (xOffset or 0) - w/2
        local yOffset = (yOffset or 0) - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0)

        draw.NoTexture()
        for i=clrAmt, 0, -1 do
            local id = (index + i) % #clrHypnotique + 1
            local clr = clrHypnotique[id]

            local irad = (i*rat) - cL

            if irad < 0 then continue end

            ashop.StartStencil()
                surface.SetDrawColor(1, 1, 1, 1)
                drawCircle(xOffset + w/2, yOffset + h/2, radius * irad, 5)

            ashop.ReplaceStencil(1)
                draw.SimpleText(textOriginal, font or "ashop_18", xOffset, yOffset, clr, 0, 0)
            ashop.EndStencil()
        end
    end,
}

ashop.titles.styles[7] = {
    name = "Psychodelic 2",
    draw = function(text, color, xOffset, yOffset, textOriginal, topAlign, font)
        local clrAmt = 4
        local rat = 1 / clrAmt
        surface.SetFont(font or "ashop_18")
        local w, h = surface.GetTextSize(textOriginal)

        local c = CurTime()
        local cT = c % 1 // Get the current anim, on 1sec
        local cL = c % rat
        local index = math.floor(clrAmt * cT) + 1 // Get current color

        local radius = (w + h*4) / 2

        local xOffset = (xOffset or 0) - w/2
        local yOffset = (yOffset or 0) - (topAlign == TEXT_ALIGN_CENTER and h/2 or 0)

        draw.NoTexture()
        local r, g, b, isFunc

        if istable(color) then
            r = color.r
            g = color.g
            b = color.b
            isFunc = false
        else
            isFunc = true
        end

        for i=clrAmt, 0, -1 do
            local id = (index + i) % clrAmt + 1
            local clr = clrHypnotique[id]

            local irad = (i*rat) - cL

            if isFunc then
                r, g, b = ashop.titles.colors[color].draw(id, clrAmt)
            end

            r = r + id * 4 - id * 2
            g = g + id * 4 - id * 2
            b = b + id * 4 - id * 2

            if irad < 0 then continue end

            ashop.StartStencil()
                surface.SetDrawColor(1, 1, 1, 1)
                drawCircle(xOffset + w/2, yOffset + h/2, radius * irad, 5)

            ashop.ReplaceStencil(1)
                draw.SimpleText(textOriginal, font or "ashop_18", xOffset, yOffset, psyColorSet(r, g, b), 0, 0)
            ashop.EndStencil()
        end
    end,
}

// SUNSET PERF 29/10/2026 : lua refresh : les joueurs deja equipes passent sur les nouvelles fonctions draw
for _, ply in ipairs(player.GetAll()) do
    local k = oldStyleDraws[ply.ashop_titlestyle]
    if k and ashop.titles.styles[k] and ashop.titles.styles[k].draw then
        ply.ashop_titlestyle = ashop.titles.styles[k].draw
    end
end]=])
A("addons/gms_ashop/lua/","ashop/code/object_types/title_code/effect/cl_text.lua",[=[
local OBJECT_TYPE = {}

// UI
OBJECT_TYPE.Name = ashop.L('EffectClass')
OBJECT_TYPE.BlockSlotEdit = true
OBJECT_TYPE.UniqueIdentifier = "TitleEffect"

local circle = Material('akulla/circle.png', 'smooth')
function OBJECT_TYPE.UI_FILL(plyItem, item, pnl, parent, w, h)
    local circleParent = vgui.Create("EditablePanel", pnl)
    circleParent:Dock(FILL)
    circleParent:SetMouseInputEnabled(false)

    local clrR, clrG, clrB, clrA = ColorAlpha(ashop.rarity[item.rarity], 20):Unpack()
    function circleParent:Paint(w, h)
        if !noCircle then
            surface.SetDrawColor(clrR, clrG, clrB, clrA)
            surface.SetMaterial(circle)
            surface.DrawTexturedRect(w*0.1, h*0.1, w*0.8, h*0.8)
        end

        ashop.DrawTitle(nil, nil, ashop.titles.styles[item.metadata[1]] and ashop.titles.styles[item.metadata[1]].draw or nil, w/2, h/2, nil, TEXT_ALIGN_CENTER)
    end
end

// Rendering
function OBJECT_TYPE.OnLocalEquip(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnEquip(ply, plyItem, item)
    ply.ashop_titlestyle = nil
    if item.metadata[1] and ashop.titles.styles[item.metadata[1]] then
        ply.ashop_titlestyle = ashop.titles.styles[item.metadata[1]].draw
    end
end

function OBJECT_TYPE.OnMetadataUpdate(ply, plyItem, item)
    OBJECT_TYPE.OnEquip(ply, plyItem, item)
end

function OBJECT_TYPE.OnLocalRemove(ply, plyItem, item)
    OBJECT_TYPE.OnRemove(ply, plyItem, item)
end

function OBJECT_TYPE.OnLocalFPDraw(ply)
end

function OBJECT_TYPE.OnRemove(ply, plyItem, item)
    ply.ashop_titlestyle = nil
end

ashop.RegisterObjectType(OBJECT_TYPE)]=])

