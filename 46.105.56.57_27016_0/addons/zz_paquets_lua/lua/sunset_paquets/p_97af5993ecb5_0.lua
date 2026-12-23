-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_97af5993ecb5.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/cl_premade.lua",[=[
local white = ashop.GetColor('White')

ashop.premades = ashop.premades or {}

function ashop.RegisterPremade(name, t)
    ashop.premades[name] = t
end

local function callback1(IDtoObjectTypesData, missingObjectTypes, selectItems, value, items, unloadableItems, itemWidth, editor)
    local function callback()
        local selected = {}

        local saveMe = vgui.Create('DButton', selectItems)
        saveMe:Dock(RIGHT)
        saveMe:SetFont('ashop_14_600')
        saveMe:SetTextColor(white)
        saveMe:SetText(ashop.L('ClickHereToSaveSelection'))
        saveMe:SetWide(saveMe:GetContentSize())
        saveMe:SetPaintBackground(false)

        saveMe.DoClick = function()
            for k, v in pairs(selected) do
                net.Start('ashop_Item_New')
                    net.WriteUInt(v.object_types, ashop.Config.BitsObjectType)
        
                    net.WriteBool(v.sub_cat != nil)
        
                    if v.sub_cat != nil then
                        net.WriteUInt(v.sub_cat, ashop.Config.BitsObjectType)
                    end
        
                    net.WriteString(v.name)
                    net.WriteUInt(v.rarity, ashop.Config.BitsRarity)

                    net.WriteBool(false)
                    net.WriteBool(false)
                    net.WriteBool(false)
                    net.WriteBool(false)
                    net.WriteBool(false)
                    net.WriteBool(false)
                    net.WriteBool(false)
                    net.WriteBool(false)
                    net.WriteBool(false)

                    for k, itemParam in SortedPairs(ashop.object_types[v.object_types].ItemParameters) do
                        if itemParam.userEditable then continue end

                        if v.metadata[k] == nil then
                            net.WriteBool(false)
                        else
                            net.WriteBool(true)
                            ashop.Network.GetWriteFunction(itemParam.type, v.metadata[k], itemParam.options)
                        end
                    end
                net.SendToServer()
            end
            editor:Clear()
        end

        for k, v in pairs(value.items) do
            if !IDtoObjectTypesData[v.rendering] then
                unloadableItems = unloadableItems + 1
                continue
            end

            // Derma
            local itemTbl = {
                rarity = ashop.FindFirstRarity(),
                name = v.name,
                object_types = IDtoObjectTypesData[v.rendering][1],
                sub_cat = IDtoObjectTypesData[v.rendering][2],
                metadata = v.metadata
            }

            local p = vgui.Create("AShop_ShopItem", items)
            p:SetSize(itemWidth, ashop.GetSize(189))
            
            function p:Paint()
                p:SetItem(nil, itemTbl, true)
            end

            function p:DoClick()
                if selected[k] then
                    selected[k] = nil
                    self.isEquipped = nil
                else
                    selected[k] = itemTbl
                    self.isEquipped = true
                end
            end
        end
    end

    if table.Count(IDtoObjectTypesData) == table.Count(missingObjectTypes) then
        callback()
    else
        ashop.ui.popAskbox(ashop.L('CreateMissingSubCat'), ashop.L('NeededToCreateProperly'), function()
            local count = 0
            // Il ne créer pas ici
            hook.Add("ashop_createdobjecttype", "checkPremade", function()
                count = count - 1

                if count <= 0 then
                    callback()
                end
            end)
        end, callback)
    end
end

local function callback2(editor, wepKey, value, parent)
    local marginVertical = ashop.GetSize(20)
    local selectItems = vgui.Create('DLabel', editor)
    selectItems:Dock(TOP)
    selectItems:SetFont('ashop_14_600')
    selectItems:SetTextColor(white)
    selectItems:SetTall(select(2, selectItems:GetContentSize()))
    selectItems:SetText(ashop.L('SelectItemsToImport'))
    selectItems:SetMouseInputEnabled(true)

    local scroll = vgui.Create("DScrollPanel", editor)
    scroll:Dock(FILL)
    local vbar = scroll:GetVBar()
    vbar:SetWide(1)
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    function vbar:Paint(w, h) end

    local stateOff = ashop.GetColor('StateOff')
    function vbar.btnGrip:Paint(w, h)
        DisableClipping(true)
        draw.RoundedBox(2, w + 4, 0, 2, h, stateOff)
        DisableClipping(false)
    end

    local items = vgui.Create('DIconLayout', scroll)
    items:Dock(TOP)
    items:SetSpaceY(marginVertical)
    items:SetSpaceX(marginVertical)
    items:DockMargin(0, 0, 0, 0)

    local itemWidth = math.floor((editor:GetWide() - marginVertical * 6) / 7) - 1

    // Missing object_types
    local IDtoObjectTypesData = {}
    local missingObjectTypes = table.Copy(value.objectTypes)
    local unloadableItems = 0
    local selectCategories = {}

    for k, v in ipairs(missingObjectTypes) do
        local good, objectTypeID, objectType = pcall(ashop.GetObjectTypeIDByUID, v[1])

        if !good then
            ashop.DermaNotify(ashop.L('ObjectTypeXIsMissing', v[1]), NOTIFY_ERROR, 6)
            missingObjectTypes[k] = nil
        end

        // Great, no sub_type, the best thing to happens
        if !v[2] then
            IDtoObjectTypesData[k] = {objectTypeID}
            continue
        end

        // Search if we can find any matching sub_type with same data
        for subCatID, subCatValues in pairs(objectType.sub_cat) do
            local cont = false

            for k, v in pairs(v[2]) do
                if v != subCatValues.metadata[k] then
                    cont = true
                    break
                end
            end

            if cont then continue end

            //IDtoObjectTypesData[k] = {objectTypeID, subCatID}
            selectCategories[k] = selectCategories[k] or {}
            table.insert(selectCategories[k], {objectTypeID, subCatID, subCatValues.name})
            //break
        end
    end

    if unloadableItems > 0 then
        ashop.DermaNotify(ashop.L('XItemsCouldntBeLoaded', unloadableItems), NOTIFY_HINT, 4)
    end

    if !table.IsEmpty(selectCategories) then
        local a = vgui.Create('AShop_Form', ashop.menu)
        a:SetTitle(ashop.L('WhichExistingCat'))

        for k, v in pairs(selectCategories) do
            local createList = {}

            for _, selectCat in pairs(v) do
                table.insert(createList, {selectCat[3], selectCat})
            end

            // Input list
            a:CreateEntry(true, ashop.L('UsedCatForX', missingObjectTypes[k][3]), 'SELECT', {selects = createList, required = true})
        end

        function a:OnSend(...)
            local t = {...}

            for k, v in pairs(selectCategories) do
                IDtoObjectTypesData[k] = {t[k][1], t[k][2]}
            end

            callback1(IDtoObjectTypesData, missingObjectTypes, selectItems, value, items, unloadableItems, itemWidth, editor)
        end

        a:Center()
    else
        callback1(IDtoObjectTypesData, missingObjectTypes, selectItems, value, items, unloadableItems, itemWidth, editor)
    end

    function editor:OnRemove()
        hook.Remove("ashop_createdobjecttype", "checkPremade")
    end
end

local function DrawInterior(editor, wepKey, value, parent)
    if value.requireWorkshop and value.requireWorkshop != "" then
        ashop.ui.popAskbox(ashop.L('RequireWorkshop'), ashop.L('AcceptToOpenPopup'), function()
            gui.OpenURL("https://steamcommunity.com/workshop/filedetails/?id=" .. value.requireWorkshop)
            callback2(editor, wepKey, value, parent)
        end, function()
            callback2(editor, wepKey, value, parent)
        end)
    else
        callback2(editor, wepKey, value, parent)
    end
end

ashop.registerParameter('Premades', DrawInterior, function()
    local o = {}

    for k, v in pairs(ashop.premades) do
        table.insert(o, {k, k, v})
    end

    return o
end)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/cl_ranks.lua",[=[
local function DrawInterior(editor, key, value, parent)
    // Oh no
    if !CAMI then
        ashop.DermaNotify("You need CAMI to use this option", 1, 5)
        return
    end

    local scroll = vgui.Create("DScrollPanel", editor)
    scroll:Dock(FILL)

    local nameContainer = vgui.Create('AShop_Entry', scroll)
    nameContainer:Dock(TOP)
    nameContainer:SetTall(0)
    nameContainer:IsRequired(true)
    nameContainer:SetInput(ashop.L('GroupName'), TYPE_STRING, value.name, {
        required = true,
        maxLength = 24,
        minLength = 4
    })
    nameContainer.boxcolor = ashop.GetColor('Grad2_0')
    nameContainer:AddSeparator()

    function nameContainer:OnSave(n)
        net.Start('ashop_GroupRanks_Edit')
            net.WriteUInt(key, ashop.Config.BitsGroupRank)
            net.WriteUInt(0, 3)
            net.WriteString(n)
        net.SendToServer()
    end

    local descContainer = vgui.Create('AShop_Entry', scroll)
    descContainer:Dock(TOP)
    descContainer:SetTall(0)
    descContainer:SetInput(ashop.L('Description'), TYPE_STRING, value.desc, {
        required = true
    })
    descContainer:IsRequired(true)
    descContainer.boxcolor = ashop.GetColor('Grad2_0')
    descContainer:AddSeparator()

    function descContainer:OnSave(n)
        net.Start('ashop_GroupRanks_Edit')
            net.WriteUInt(key, ashop.Config.BitsGroupRank)
            net.WriteUInt(1, 3)
            
            net.WriteBool(n)
            if n then
                net.WriteString(n)
            end
        net.SendToServer()
    end

    local msgContainer = vgui.Create('AShop_Entry', scroll)
    msgContainer:Dock(TOP)
    msgContainer:SetTall(0)
    msgContainer:SetInput(ashop.L('MissingRankFailMsg'), TYPE_STRING, value.messageOnFail)
    msgContainer.boxcolor = ashop.GetColor('Grad2_0')
    msgContainer:AddSeparator()

    function msgContainer:OnSave(n)
        net.Start('ashop_GroupRanks_Edit')
            net.WriteUInt(key, ashop.Config.BitsGroupRank)
            net.WriteUInt(2, 3)
            
            net.WriteBool(n)
            if n then
                net.WriteString(n)
            end
        net.SendToServer()
    end

    local freeCoins = vgui.Create('AShop_Entry', scroll)
    freeCoins:Dock(TOP)
    freeCoins:SetTall(0)
    freeCoins:SetInput(ashop.L('FreeCoinsEvery5Min'), "UInt16", value.freePerTime or 0)
    freeCoins.boxcolor = ashop.GetColor('Grad2_0')
    freeCoins:AddSeparator()

    function freeCoins:OnSave(n)
        net.Start('ashop_GroupRanks_Edit')
            net.WriteUInt(key, ashop.Config.BitsGroupRank)
            net.WriteUInt(3, 3)
            
            net.WriteBool(n)
            if n then
                net.WriteUInt(tonumber(n) or 0, 16)
            end
        net.SendToServer()
    end

    local premiumCoins = vgui.Create('AShop_Entry', scroll)
    premiumCoins:Dock(TOP)
    premiumCoins:SetTall(0)
    premiumCoins:SetInput(ashop.L('PremiumCoinsEvery5Min'), "UInt16", value.premiumPerTime or 0)
    premiumCoins.boxcolor = ashop.GetColor('Grad2_0')
    premiumCoins:AddSeparator()

    function premiumCoins:OnSave(n)
        net.Start('ashop_GroupRanks_Edit')
            net.WriteUInt(key, ashop.Config.BitsGroupRank)
            net.WriteUInt(4, 3)
            
            net.WriteBool(n)
            if n then
                net.WriteUInt(tonumber(n) or 0, 16)
            end
        net.SendToServer()
    end

    local ranks = {}

    for k, v in pairs(CAMI.GetUsergroups()) do
        table.insert(ranks, {k, k})
    end

    local actualRanks = {}

    for k, v in pairs(ashop.groupranks[key].ranks) do
        table.insert(actualRanks, {k, k})
    end

    local groupContainer = vgui.Create('AShop_Entry', scroll)
    groupContainer:Dock(TOP) 
    groupContainer:SetTall(0)
    groupContainer:IsRequired(true)
    // value.ranks
    groupContainer:SetInput(ashop.L('AllowedRanks'), 'LIST', actualRanks, {
        listObjects = {
            {'SELECT', ashop.L('RankName'), true, {
                selects = ranks,
                outputType = TYPE_STRING,
                required = true
            }}
        },
        required = true
    })
    groupContainer.boxcolor = ashop.GetColor('Grad2_0')
    groupContainer:AddSeparator()

    function groupContainer:OnSave(n)
        net.Start('ashop_GroupRanks_Edit')
            net.WriteUInt(key, ashop.Config.BitsGroupRank)
            net.WriteUInt(5, 3)

            for k, v in ipairs(n) do
                net.WriteBool(true)
                net.WriteString(v[1])
            end
            net.WriteBool(false)
        net.SendToServer()
    end
end

ashop.registerParameter(ashop.L('RankGroups'), DrawInterior, function()
    local o = {}

    for k, v in pairs(ashop.groupranks) do
        table.insert(o, {v.name, k, v})
    end

    return o
end, function()
    local a = vgui.Create('AShop_Form', ashop.menu)
    a:SetTitle(ashop.L('CreateRankGroup'))
    a:CreateEntry(true, ashop.L('GroupName'), TYPE_STRING, {
        maxLength = 24,
        minLength = 4
    })

    function a:OnSend(n)
        net.Start('ashop_GroupRanks_New')
            net.WriteString(n)
        net.SendToServer()
    end
    a:Center()
end, function(but, settingButton, objectTarget)
    function but:DoRightClick()
        CloseDermaMenus()
        local menu = vgui.Create( "AShop_DMenu", but )
        menu:AddOption(ashop.L('Remove'), function()
            // Check if this rarity is applied to items
            local f = 0

            for _, v in pairs(ashop.items) do
                if v.group_restrained == objectTarget.id then
                    f = f + 1
                end
            end

            if f > 0 then
                ashop.ui.popAskbox(ashop.L('WarningDeleteRankGroup', objectTarget.name, f), ashop.L('CantUndoOperation'), function()
                    net.Start('ashop_GroupRanks_Delete')
                        net.WriteUInt(objectTarget.id, ashop.Config.BitsGroupRank)
                    net.SendToServer()
                end)
            else
                ashop.ui.popAskbox(ashop.L("Delete the rank ", objectTarget.name), ashop.L('CantUndoOperation'), function()
                    net.Start('ashop_GroupRanks_Delete')
                        net.WriteUInt(objectTarget.id, ashop.Config.BitsGroupRank)
                    net.SendToServer()
                end)
            end
        end)

        menu:Open()
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/cl_rankspromo.lua",[=[
local function DrawInterior(editor, key, value, parent)
    local ranks = {}
    for k, v in pairs(CAMI.GetUsergroups()) do
        table.insert(ranks, {k, k})
    end

    local scroll = vgui.Create("DScrollPanel", editor)
    scroll:Dock(FILL)

    local nameContainer = vgui.Create('AShop_Entry', scroll)
    nameContainer:Dock(TOP)
    nameContainer:SetTall(0)
    nameContainer:IsRequired(true)
    nameContainer:SetInput(ashop.L('RankName'), 'SELECT', key, {
        selects = ranks,
        outputType = TYPE_STRING,
        required = true,
        maxLength = 18,
        minLength = 4
    })
    nameContainer.boxcolor = ashop.GetColor('Grad2_0')
    nameContainer:AddSeparator()

    function nameContainer:OnSave(value)
        if ashop.rankpromo[value] then
            ashop.DermaNotify(ashop.L('RankAlreadyExistWithThatName'), NOTIFY_ERROR, 4)
            return
        end
        parent:SetText(value)
        net.Start('ashop_RankPromotion_Edit')
            net.WriteString(key)

            net.WriteBool(true)
            net.WriteString(value)
        net.SendToServer()

        key = value
    end

    local idContainer = vgui.Create('AShop_Entry', scroll)
    idContainer:Dock(TOP)
    idContainer:SetTall(0)
    idContainer:IsRequired(true)
    idContainer:AddSeparator()

    idContainer:SetInput(ashop.L('PromotionAmount'), 'UInt7', value, {
        required = true
    })
    idContainer.boxcolor = ashop.GetColor('Grad2_0')

    function idContainer:OnSave(value)
        net.Start('ashop_RankPromotion_Edit')
            net.WriteString(key)

            net.WriteBool(false)
            net.WriteUInt(value, 7)
        net.SendToServer()
    end
end

ashop.registerParameter(ashop.L('RankPromo'), DrawInterior, function()
    local o = {}

    for k, v in pairs(ashop.rankpromo) do
        table.insert(o, {k, k, v})
    end

    return o
end, function()
    local ranks = {}
    for k, v in pairs(CAMI.GetUsergroups()) do
        table.insert(ranks, {k, k})
    end

    local a = vgui.Create('AShop_Form', ashop.menu)
    a:SetTitle(ashop.L('CreatePromoBasedOnRank'))
    a:CreateEntry(true, ashop.L('Rank'), 'SELECT', {
        selects = ranks,
        outputType = TYPE_STRING
    })
    a:CreateEntry(true, ashop.L('PromotionAmount'), "UInt7")

    function a:OnSend(rank, amt)
        if ashop.rankpromo[rank] then
            ashop.DermaNotify(ashop.L('RankAlreadyExistWithThatName'), NOTIFY_ERROR, 4)
            return
        end

        net.Start('ashop_RankPromotion_Create')
            net.WriteString(rank)
            net.WriteUInt(amt, 7)
        net.SendToServer()
    end
    a:Center()
end, function(but, settingButton, objectTarget, fullObject)
    function but:DoRightClick()
        CloseDermaMenus()
        local menu = vgui.Create( "AShop_DMenu", but )
        menu:AddOption(ashop.L('Remove'), function()
            ashop.ui.popAskbox(ashop.L('SureToDeletePromotionRank'), "", function()
                net.Start('ashop_RankPromotion_Delete')
                    net.WriteString(fullObject[1])
                net.SendToServer()
            end)
        end)

        menu:Open()
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/cl_rarity.lua",[=[
local function DrawInterior(editor, key, value, parent)
    local scroll = vgui.Create("DScrollPanel", editor)
    scroll:Dock(FILL)
    scroll:SetWide(editor:GetWide())

    local nameContainer = vgui.Create('AShop_Entry', scroll)
    nameContainer:Dock(TOP)
    nameContainer:SetTall(0)
    nameContainer:IsRequired(true)
    nameContainer:SetInput(ashop.L('Name'), TYPE_STRING, value.name, {
        maxLength = 18,
        minLength = 4,
        required = true
    })
    nameContainer.boxcolor = ashop.GetColor('Grad2_0')
    nameContainer:AddSeparator()

    function nameContainer:OnSave(value)
        parent:SetText(value)

        net.Start('ashop_Rarity_Edit')
            net.WriteUInt(0, 3)
            net.WriteUInt(key, ashop.Config.BitsRarity)
            net.WriteString(value)
        net.SendToServer()
    end

    local clr = vgui.Create('AShop_Entry', scroll)
    clr:Dock(TOP)
    clr:SetTall(0)
    clr:IsRequired(true)
    clr:SetInput(ashop.L('Color'), TYPE_COLOR, value.clr, {
        required = true
    })
    clr.boxcolor = ashop.GetColor('Grad2_0')
    clr:AddSeparator()

    function clr:OnSave(value)
        net.Start('ashop_Rarity_Edit')
            net.WriteUInt(1, 3)
            net.WriteUInt(key, ashop.Config.BitsRarity)
            net.WriteColor(value)
        net.SendToServer()
    end

    local style = vgui.Create('AShop_Entry', scroll)
    style:Dock(TOP)
    style:SetTall(0)
    style:SetInput(ashop.L('Style'), "UInt8", value.style, {
        required = true
    })
    style.boxcolor = ashop.GetColor('Grad2_0')
    style:AddSeparator()

    function style:OnSave(value)
        net.Start('ashop_Rarity_Edit')
            net.WriteUInt(2, 3)
            net.WriteUInt(key, ashop.Config.BitsRarity)
            net.WriteUInt(value, 8)
        net.SendToServer()
    end

    local notif = vgui.Create('AShop_Entry', scroll)
    notif:Dock(TOP)
    notif:SetTall(0)
    notif:SetInput("Notification on unbox", TYPE_BOOL, value.notif_unbox)
    notif.boxcolor = ashop.GetColor('Grad2_0')
    notif:AddSeparator()

    function notif:OnSave(value)
        net.Start('ashop_Rarity_Edit')
            net.WriteUInt(3, 3)
            net.WriteUInt(key, ashop.Config.BitsRarity)
            net.WriteBool(value)
        net.SendToServer()
    end

    local notifSound = vgui.Create('AShop_Entry', scroll)
    notifSound:Dock(TOP)
    notifSound:SetTall(0)
    notifSound:SetInput("Notification sound on unbox ( URL or audio path )", TYPE_STRING, value.notif_unboxsound, {
        minLength = 0,
        maxLength = 256
    })
    notifSound.boxcolor = ashop.GetColor('Grad2_0')
    notifSound:AddSeparator()

    function notifSound:OnSave(value)
        net.Start('ashop_Rarity_Edit')
            net.WriteUInt(4, 3)
            net.WriteUInt(key, ashop.Config.BitsRarity)

            net.WriteBool(value)

            if value then
                net.WriteString(value)
            end
        net.SendToServer()
    end
end

ashop.registerParameter(ashop.L('Rarity'), DrawInterior, function()
    local o = {}

    for k, v in pairs(ashop.rarity) do
        table.insert(o, {v.name, k, v})
    end

    return o
end, function()
    local a = vgui.Create('AShop_Form', ashop.menu)
    a:SetTitle(ashop.L('CreateARarity'))
    a:CreateEntry(true, ashop.L('Name'), TYPE_STRING, {
        maxLength = 18,
        minLength = 4
    })
    a:CreateEntry(true, ashop.L('Color'), TYPE_COLOR)
    a:CreateEntry(false, ashop.L('Style'), "UInt8")
    a:CreateEntry(false, "Notification on unbox", TYPE_BOOL)
    a:CreateEntry(false, "Notification sound on unbox", TYPE_STRING, {
        minLength = 0,
        maxLength = 256
    })

    function a:OnSend(name, ...)
        local t = {...}

        net.Start('ashop_Rarity_New')
            net.WriteString(name or "")
            net.WriteColor(t[1])

            net.WriteBool(t[2])
            
            if t[2] then
                net.WriteUInt(t[2], 8)
            end

            if t[3] then
                net.WriteBool(t[3])
            end

            if t[4] then
                net.WriteBool(t[4])
            end
        net.SendToServer()
    end
    a:Center()
end, function(but, settingButton, objectTarget)
    function but:DoRightClick()
        CloseDermaMenus()
        local menu = vgui.Create( "AShop_DMenu", but )
        menu:AddOption(ashop.L('Remove'), function()
            // Check if this rarity is applied to items
            local f = 0

            for _, v in pairs(ashop.items) do
                if v.rarity == objectTarget.id then
                    f = f + 1
                end
            end

            if f > 0 then
                ashop.ui.popAskbox(ashop.L('WarningDeleteRankGroup', objectTarget.name, f), ashop.L('CantUndoOperation'), function()
                    net.Start('ashop_Rarity_Delete')
                        net.WriteUInt(objectTarget.id, ashop.Config.BitsRarity)
                    net.SendToServer()
                end)
            else
                ashop.ui.popAskbox(ashop.L('DeleteTheRarity', objectTarget.name), ashop.L('CantUndoOperation'), function()
                    net.Start('ashop_Rarity_Delete')
                        net.WriteUInt(objectTarget.id, ashop.Config.BitsRarity)
                    net.SendToServer()
                end)
            end
        end)

        menu:Open()
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/cl_renderedit.lua",[=[
local function DrawInterior(editor, key, value, parent)
    local scroll = vgui.Create("DScrollPanel", editor)
    scroll:Dock(FILL)

    ashop.ui.SkinScrollPanel(scroll)

    local nameContainer = vgui.Create('AShop_Entry', scroll)
    nameContainer:Dock(TOP)
    nameContainer:SetTall(0)
    nameContainer:IsRequired(true)
    nameContainer:SetInput(ashop.L('Name'), TYPE_STRING, value.name, {
        required = true,
        maxLength = 24,
        minLength = 4
    })
    nameContainer.boxcolor = ashop.GetColor('Grad2_0')
    nameContainer:AddSeparator()

    function nameContainer:OnSave(value)
        parent:SetText(value)

        net.Start('ashop_Render_Edit')
            net.WriteBool(true)
            net.WriteUInt(key, ashop.Config.BitsRender)
            net.WriteString(value)
        net.SendToServer()
    end

    for k, v in pairs(ashop.object_types) do
        if value.cat[k] then continue end

        local objectType = vgui.Create('AShop_Entry', scroll)
        objectType:Dock(TOP)
        objectType:AddSeparator()

        objectType:SetInput(ashop.L('DrawObjectTypeInShopCategory', v.Name), TYPE_BOOL, value.cat[k])

        function objectType:OnSave(value)
            net.Start('ashop_Render_Edit')
                net.WriteBool(false)
                net.WriteUInt(key, ashop.Config.BitsRender)
                net.WriteUInt(k, ashop.Config.BitsObjectType)
            net.SendToServer()

            if value then
                objectType:Remove()
                scroll:InvalidateLayout()
            end
        end
        objectType.boxcolor = ashop.GetColor('Grad2_0')
    end
end

ashop.registerParameter(ashop.L('Renders'), DrawInterior, function()
    local o = {}

    for k, v in pairs(ashop.render) do
        table.insert(o, {v.name, k, v})
    end

    return o
end, function()
    local a = vgui.Create('AShop_Form', ashop.menu)
    a:SetTitle(ashop.L('CreateARender'))
    a:CreateEntry(true, ashop.L('Name'), TYPE_STRING, {
        maxLength = 24,
        minLength = 4
    })

    for k, v in pairs(ashop.object_types) do
        a:CreateEntry(true, ashop.L('DrawObjectTypeInShopCategory', v.Name), TYPE_BOOL)
    end

    function a:OnSend(name, ...)
        local t = {...}

        net.Start('ashop_Render_New')
            net.WriteString(name)
            ashop.Network.W_Bulk(
                t,
                function(t)
                    net.WriteBool(t)
                end,
                0, ashop.Config.BitsObjectType, ashop.Config.BitsObjectType
            )
        net.SendToServer()
    end
    a:Center()
end, function(but, settingButton, objectTarget, fullObject)
    function but:DoRightClick()
        if table.Count(ashop.render) <= 1 then return end

        CloseDermaMenus()
        local menu = vgui.Create( "AShop_DMenu", but )

        menu:AddOption(ashop.L('Remove'), function()
            if objectTarget.cat and !table.IsEmpty(objectTarget.cat) then
                local id = next(objectTarget.cat)
                ashop.DermaNotify(ashop.L('CantDeleteNotEmptyRender') .. ". The object type you need to move is : " .. ashop.object_types[id].Name, NOTIFY_ERROR, 3)
                return
            end

            // Check if only one

            ashop.ui.popAskbox(ashop.L('DeleteRender', objectTarget.name), ashop.L('CantUndoOperation'), function()
                net.Start('ashop_Render_Delete')
                    net.WriteUInt(fullObject[2], ashop.Config.BitsRender)
                net.SendToServer()
            end)
        end)

        menu:Open()
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/cl_weaponskins.lua",[=[
local TEX_SIZE = 512

-- Create the RT
local tex = GetRenderTarget( "AShopWhite", TEX_SIZE, TEX_SIZE )

-- Create a render-able material for our render target
local myMat = CreateMaterial( "ashop_white", "UnlitGeneric", {
	["$basetexture"] = tex:GetName() -- Make the material use our render target texture
} )

function ashop.GetRT()
    return tex, myMat
end

local function DrawInterior(editor, wepKey, value, parent)
    local horizontalMargin = ashop.GetSize(64)
    local round = ashop.Config.round
    local wep = weapons.Get(wepKey) or ashop.DefaultWeaponsHL2[wepKey]
    local marginVertical = ashop.GetSize(20)
    local clr = ashop.GetColor('Grad2_0')
    local clr2 = ashop.GetColor('Grad2_1')

    for i = 1, 2 do
        local key

        if string.find(wepKey, 'fas2') then
            key = i == 1 and "WM" or "VM"
        elseif string.find(wepKey, 'mg_') then
            key = i == 1 and "WorldModel" or "VModel"
        elseif ashop.DefaultWeaponsHL2[wepKey] then
            key = i
        else
            key = i == 1 and "WorldModel" or "ViewModel"
        end
        local key2 = i == 1 and "wm" or "vm"

        local p = vgui.Create("DPanel", editor)
        p:Dock(TOP)
        p:SetTall(editor:GetTall()/2 - horizontalMargin/2)
        p:DockMargin(0, 0, 0, horizontalMargin)
        p:DockPadding(marginVertical, marginVertical, marginVertical, marginVertical)
        function p:Paint(w, h)
            local c = HSVToColor(CurTime()*100, 1, 1)
            render.PushRenderTarget( tex )
            cam.Start2D()
                surface.SetDrawColor( c )
                surface.DrawRect( 0, 0, TEX_SIZE, TEX_SIZE )
            cam.End2D()
            render.PopRenderTarget()
        end

        local modelContainer = vgui.Create("DPanel", p)
        modelContainer:Dock(RIGHT)
        modelContainer:SetWide(p:GetTall() - marginVertical)
        modelContainer:DockMargin(marginVertical, 0, 0, 0)

        function modelContainer:Paint(w, h)
            draw.RoundedBox(round, 0, 0, w, h, clr2)
        end

        modelContainer:InvalidateLayout(true)

        local model = vgui.Create("DAdjustableModelPanel", modelContainer)
        model:Dock(FILL)
        model:SetModel(wep[key])
        function model:LayoutEntity()
            self:RunAnimation()
        end

        //
        timer.Simple(0, function()
            local mX, mY = input.GetCursorPos()
            //input.SetCursorPos(model:GetWide()/2-2, model:GetTall()/2-2)
            
            timer.Simple(0, function()
                model:OnMousePressed( MOUSE_FIRST )
                timer.Simple(0.01, function()
                    model:OnMouseReleased(MOUSE_FIRST)
                    input.SetCursorPos(mX, mY)
                end)
            end)
        end)

        local oldPress = model.OnMousePressed
        local oldOnMouseReleased = model.OnMouseReleased

        function model:OnMousePressed(mousecode)
            ashop.menu.noquit = true
            oldPress(self, mousecode)
        end

        function model:OnMouseReleased(mousecode)
            oldOnMouseReleased(self, mousecode)
            ashop.menu.noquit = false
        end

        local title = vgui.Create("DLabel", p)
        title:Dock(TOP)
        title:SetFont("ashop_14_600")
        title:SetText(key)
        title:SetTall(select(2, title:GetContentSize()))
        title:SetTextColor(color_white)

        local scroll = vgui.Create("DScrollPanel", p)
        scroll:Dock(FILL)
        ashop.ui.SkinScrollPanel(scroll)

        local r = ashop.Config.round

        for k, v in ipairs(model.Entity:GetMaterials()) do
            local c = vgui.Create('AShop_Entry', scroll)
            c:Dock(TOP)
            c:SetTall(0)
            c:DockMargin(0, marginVertical, 0, 0)
            c:SetInput(v .. "(ID: " .. (k-1) .. ")", TYPE_BOOL, value[key2][k-1], {required = true})
            c.boxcolor = ashop.GetColor('entryColor')

            function c:OnValueChanged(b)
                model.Entity:SetSubMaterial(k-1, b and "!ashop_white" or "")
            end

            function c:Paint(w, h)
                draw.RoundedBox(r, 0, 0, w, h, self.boxcolor)
            end
        
            function c:OnSave(value)
                net.Start('ashop_WeaponMaterial_EditBulk')
                    net.WriteString(wepKey)
                    net.WriteBool(value)
                    net.WriteBool(i == 1)
                    net.WriteUInt(k-1, 8)
                net.SendToServer()
            end

            c:OnValueChanged(value[key2][k-1])
        end
    end
end

ashop.registerParameter(ashop.L('WeaponSkins'), DrawInterior, function()
    local o = {}

    for k, v in pairs(ashop.weaponmaterials) do
        table.insert(o, {k, k, v})
    end

    return o
end, function()
    local a = vgui.Create('AShop_Form', ashop.menu)
    a:SetTitle(ashop.L('CreateAWepClassSkin'))
    a:CreateEntry(true, ashop.L('TempWeapon_1'), TYPE_STRING, {
        maxLength = 64,
        minLength = 4
    })

    function a:OnSend(wep, ...)
        if ashop.weaponmaterials[wep] then
            ashop.DermaNotify(ashop.L('AWeaponWithThisClass'), 1, 3)
            return
        end

        local t = {...}

        net.Start('ashop_WeaponMaterial_Create')
            net.WriteString(wep)
        net.SendToServer()
    end
    a:Center()
end, function(but, settingButton, objectTarget, completeObject)
    function but:DoRightClick()
        CloseDermaMenus()
        local menu = vgui.Create( "AShop_DMenu", but )
        menu:AddOption(ashop.L('Remove'), function()
            ashop.ui.popAskbox(ashop.L('DeleteWeaponClassSkin', completeObject[1]), ashop.L('CantUndoOperation'), function()
                net.Start('ashop_WeaponMaterial_Delete')
                    net.WriteString(completeObject[1])
                net.SendToServer()
            end)
        end)

        menu:Open()
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_anims.lua",[=[
ashop.RegisterPremade("wOs Taunts", {
    requireWorkshop = "3060662332",

    objectTypes = {
        {
            "Taunts",
        }
    },

    items = {
        {
            metadata={ true, 'accolades', true, nil, 0.65},
            name='Accolades',
            rendering=1,
        },
        {
            metadata={ true, 'acrobatic_superhero', true, nil, 0.65},
            name='Superhero',
            rendering=1,
        },
        {
            metadata={ true, 'aerobicchamp', true, nil, 0.65},
            name='Aerobic Champ',
            rendering=1,
        },
        {
            metadata={ true, 'afrohouse', true, 'https://akulla.dev/ashop/afro.mp3', 0.65},
            name='Afrohouse',
            rendering=1,
        },
        {
            metadata={ true, 'arwmave', true, nil, 0.65},
            name='Armwave',
            rendering=1,
        },
        {
            metadata={ true, 'bbd', true, nil, 0.65},
            name='BBD',
            rendering=1,
        },
        {
            metadata={ true, 'banana', true, 'https://akulla.dev/ashop/banana.mp3', 0.65},
            name='Banana',
            rendering=1,
        },
        {
            metadata={ true, 'blow_kiss', true, nil, 0.65},
            name='Blow Kiss',
            rendering=1,
        },
        {
            metadata={ true, 'break_dance_v2', true, nil, 0.65},
            name='Break Dance V2',
            rendering=1,
        },
        {
            metadata={ true, 'break_dance', true, nil, 0.65},
            name='Break Dance',
            rendering=1,
        },
        {
            metadata={ true, 'breakboy', true, nil, 0.65},
            name='Break Boy',
            rendering=1,
        },
        {
            metadata={ true, 'infinidab', true, nil, 0.65},
            name='Infinidab',
            rendering=1,
        },
        {
            metadata={ true, 'calculated', true, nil, 0.65},
            name='Calculated',
            rendering=1,
        },
        {
            metadata={ true, 'capoeira', true, nil, 0.65},
            name='Capoeira',
            rendering=1,
        },
        {
            metadata={ true, 'cartwheel', true, nil, 0.65},
            name='Cartwheel',
            rendering=1,
        },
        {
            metadata={ true, 'celebration', true, nil, 0.65},
            name='Celebration',
            rendering=1,
        },
        {
            metadata={ true, 'chicken_moves', true, nil, 0.65},
            name='Scared',
            rendering=1,
        },
        {
            metadata={ true, 'confused', true, nil, 0.65},
            name='Confused',
            rendering=1,
        },
        {
            metadata={ true, 'crazydance', true, nil, 0.65},
            name='Crazy',
            rendering=1,
        },
        {
            metadata={ true, 'loser_dance', true, nil, 0.65},
            name='Loser Dance',
            rendering=1,
        },
        {
            metadata={ true, 'hula', true, nil, 0.65},
            name='Hula',
            rendering=1,
        },
        {
            metadata={ true, 'cry', true, nil, 0.65},
            name='Cry',
            rendering=1,
        },
        {
            metadata={ true, 'livinglarge', true, nil, 0.65},
            name='Living Large',
            rendering=1,
        },
        {
            metadata={ true, 'dk_drop', true, 'https://akulla.dev/ashop/dj.mp3', 0.65},
            name='DJ',
            rendering=1,
        },
        {
            metadata={ true, 'iheartyou', true, nil, 0.65},
            name='Heart',
            rendering=1,
        },
        {
            metadata={ true, 'mime', true, nil, 0.65},
            name='Mime',
            rendering=1,
        },
        {
            metadata={ true, 'security_guard', true, nil, 0.65},
            name='Security Guard',
            rendering=1,
        },
        {
            metadata={ true, 'kitty_cat', true, nil, 0.65},
            name='Kitty Cat',
            rendering=1,
        },
        {
            metadata={ true, 'kpop_dance03', true, 'https://akulla.dev/ashop/boombayah.mp3', 0.65},
            name='KPop',
            rendering=1,
        },
        {
            metadata={ true, 'mask_off', true, nil, 0.65},
            name='Mask Off',
            rendering=1,
        },
        {
            metadata={ true, 'kpop_02', true, 'https://akulla.dev/ashop/boombayah.mp3', 0.65},
            name='KPop 2',
            rendering=1,
        },
        {
            metadata={ true, 'kpop_03', true, 'https://akulla.dev/ashop/boombayah.mp3', 0.65},
            name='KPop 3',
            rendering=1,
        },
        {
            metadata={ true, 'kpop_04', true, 'https://akulla.dev/ashop/boombayah.mp3', 0.65},
            name='KPop 4',
            rendering=1,
        },
        {
            metadata={ true, 'dance_worm', true, nil, 0.65},
            name='Worm',
            rendering=1,
        },
        {
            metadata={ true, 'dance_disco_t3', true, nil, 0.65},
            name='Disco',
            rendering=1,
        },
        {
            metadata={ true, 'wiggle', true, nil, 0.65},
            name='Wavy',
            rendering=1,
        },
        {
            metadata={ true, 'dance_nobones', true, nil, 0.65},
            name='No bones',
            rendering=1,
        },
        {
            metadata={ true, 'dance_shoot', true, nil, 0.65},
            name='Shoot',
            rendering=1,
        },
        {
            metadata={ true, 'dance_swipeit', true, nil, 0.65},
            name='Swipe it',
            rendering=1,
        },
        {
            metadata={ true, 'divinepose', true, nil, 0.65},
            name='Divine',
            rendering=1,
        },
        {
            metadata={ true, 'kungfu_salute', true, nil, 0.65},
            name='KungFu Salute',
            rendering=1,
        },
        {
            metadata={ true, 'technozombie', true, nil, 0.65},
            name='Zombie',
            rendering=1,
        },
        {
            metadata={ true, 'idle_lower', true, nil, 0.65},
            name='Aggressive Stand',
            rendering=1,
        },
        {
            metadata={ true, 'headbanger', true, 'https://akulla.dev/ashop/entersandman.mp3', 0.65},
            name='Headbanger',
            rendering=1,
        },
        {
            metadata={ true, 'dunk', true, nil, 0.65},
            name='Dunk',
            rendering=1,
        },
        {
            metadata={ true, 'dust_off_shoulders', true, nil, 0.65},
            name='Dust Off',
            rendering=1,
        },
        {
            metadata={ true, 'electroswing', true, nil, 0.65},
            name='Electro',
            rendering=1,
        },
        {
            metadata={ true, 'flex', true, nil, 0.65},
            name='Flex',
            rendering=1,
        },
        {
            metadata={ true, 'flippnsexy', true, nil, 0.65},
            name='Sexy Flip',
            rendering=1,
        },
        {
            metadata={ true, 'dancemoves', true, nil, 0.65},
            name='Fortnite Them',
            rendering=1,
        },
    }
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_ashop_wepskin_anim.lua",[=[
ashop.RegisterPremade("AShop Animated Weps", {
        requireWorkshop = "",

        objectTypes = {
            {
                "WeaponSkins",
                // {} metadatas,
            }
        },

        items = {
        {
            metadata = {"akulla/weaponskins/animated_1"},
            name = "Blue Galaxy",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/animated_2"},
            name = "Dark Blue Galaxy",
            rendering = 1
        },

        {
            name = "Dark Green Galaxy",
            metadata = {"akulla/weaponskins/animated_3"},
            rendering = 1
        },

        {
            name = "Green Galaxy",
            metadata = {"akulla/weaponskins/animated_4"},
            rendering = 1
        },

        {
            name = "Dark Pink Galaxy",
            metadata = {"akulla/weaponskins/animated_6"},
            rendering = 1
        },

        {
            name = "Dark Pink Galaxy 2",
            metadata = {"akulla/weaponskins/animated_7"},
            rendering = 1
        },

        {
            name = "Purple Galaxy",
            metadata = {"akulla/weaponskins/animated_8"},
            rendering = 1
        },

        {
            name = "Candy",
            metadata = {"akulla/weaponskins/animated_9"},
            rendering = 1
        },

        {
            name = "Lines and Circles",
            metadata = {"akulla/weaponskins/animated_10"},
            rendering = 1
        },

        {
            name = "Dark Matter",
            metadata = {"akulla/weaponskins/animated_11"},
            rendering = 1
        },

        {
            name = "Night Surf",
            metadata = {"akulla/weaponskins/animated_12"},
            rendering = 1
        },

        {
            name = "Heavenly Water",
            metadata = {"akulla/weaponskins/animated_13"},
            rendering = 1
        },

        {
            name = "Computer Blood",
            metadata = {"akulla/weaponskins/animated_14"},
            rendering = 1
        },

        {
            name = "Bad Core",
            metadata = {"akulla/weaponskins/animated_15"},
            rendering = 1
        },

        {
            name = "Saints Water",
            metadata = {"akulla/weaponskins/animated_16"},
            rendering = 1
        },

        {
            name = "GhostBuster",
            metadata = {"akulla/weaponskins/animated_17"},
            rendering = 1
        },
    }})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_ashop_wepskin_static.lua",[=[
ashop.RegisterPremade("AShop Static Weps", {
        requireWorkshop = "",

        objectTypes = {
            {
                "WeaponSkins",
                // {} metadatas,
            }
        },

        items = {
        {
            metadata = {"akulla/weaponskins/static_1"},
            name = "Volcano",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_2"},
            name = "Purple Cloth",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_3"},
            name = "Ice Strawberry",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_4"},
            name = "Grey Cloth",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_5"},
            name = "Black Leather",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_6"},
            name = "Blue Cloth",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_7"},
            name = "Blue/Pink Geometry",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_8"},
            name = "Rainbow Cream",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_9"},
            name = "Red Spikes",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_10"},
            name = "Rainbow",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_11"},
            name = "Red Geometric",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_12"},
            name = "Pink/Blue Aesthetic",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_13"},
            name = "Purple/Black Aesthetic",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_14"},
            name = "Glass Light",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_15"},
            name = "Red/Blue",
            rendering = 1
        },

        {
            metadata = {"akulla/weaponskins/static_16"},
            name = "Blue Rainbow",
            rendering = 1
        },
    }})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_codcards.lua",[=[
ashop.RegisterPremade("COD Cards", {
    objectTypes = {
        {
            "KillCards",
        }
    },

    items = {
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_167.webm?10697530', Color(214, 198, 177)},
            name='Afrodisiac',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t91019.png?10697530', Color(215, 96, 35)},
            name='Action packed',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t91012.png?10697530', Color(75, 69, 51)},
            name='Action packed 2',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_003.png?10697530', Color(181, 156, 113)},
            name='Adam Bomb',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_653.png?10697530', Color(113, 81, 140)},
            name='Adventures in Space',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9625.png?10697530', Color(14, 42, 35)},
            name='Aggression',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_606.png?10697530', Color(137, 62, 50)},
            name='Aggro Ape',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_035.png?10697530', Color(126, 129, 141)},
            name='Akimbo',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91094.webm?10697530', Color(62, 42, 37)},
            name='Akimbo Herb',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9298.png?10697530', Color(201, 121, 49)},
            name='Akuma',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1500.webm?10697530', Color(187, 122, 65)},
            name='Alas Poor Yorick',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_891.webm?10697530', Color(18, 25, 42)},
            name='All Choked Up',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_425.webm?10697530', Color(4, 5, 4)},
            name='Always A Party',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9879.webm?10697530', Color(145, 134, 126)},
            name='Angel Grace',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91069.webm?10697530', Color(128, 116, 95)},
            name='Animated Passengers',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_1413.png?10697530', Color(102, 99, 98)},
            name='Anime Enthusiast',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1431.webm?10697530', Color(51, 40, 42)},
            name='Apis Awakens',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9599_v1.png?10697530', Color(23, 20, 32)},
            name='Antihero',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1416.webm?10697530', Color(42, 47, 69)},
            name='Alternating Current',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9581_v1.png?10697530', Color(70, 189, 50)},
            name='Armed to the Teeth',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9639.png?10697530', Color(32, 58, 64)},
            name='Armor Breaker',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1430.webm?10697530', Color(50, 42, 38)},
            name='Ancient Curse',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9770.png?10697530', Color(72, 40, 28)},
            name='Anti-Vehicle',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1247.webm?10697530', Color(166, 5, 52)},
            name='Ascension',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91467.webm?10697530', Color(36, 35, 43)},
            name='Artificial Self',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_068.png?10697530', Color(184, 131, 36)},
            name='Armored Corp',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t91516.png?10697530', Color(5, 4, 4)},
            name='Assassination',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_815.webm?10697530', Color(115, 131, 130)},
            name='Aurora',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_862.webm?10697530', Color(126, 124, 118)},
            name='Automated Sentries',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9599.png?10697530', Color(10, 13, 13)},
            name='Awkward Chat',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9624.png?10697530', Color(26, 32, 47)},
            name='BAMF',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9371.webm?10697530', Color(23, 40, 77)},
            name='BRB',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9622.png?10697530', Color(131, 122, 104)},
            name='Back at you',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_808.webm?10697530', Color(43, 44, 38)},
            name='Back to back',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_077.png?10697530', Color(146, 101, 141)},
            name='Bandita',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9623.png?10697530', Color(38, 31, 22)},
            name='Bang for the buck',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t91491.png?10697530', Color(148, 117, 97)},
            name='Battle under moon',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91027.webm?10697530', Color(64, 44, 29)},
            name='Bear hug',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t91488.png?10697530', Color(154, 64, 129)},
            name='Bienvenido',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1074.webm?10697530', Color(163, 95, 78)},
            name='Big Iron',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9583.png?10697530', Color(176, 96, 86)},
            name='Blaster',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9899.png?10697530', Color(156, 125, 31)},
            name='Blast Zone',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_094.png?10697530', Color(224, 176, 164)},
            name='Blessed Excrement',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_953.webm?10697530', Color(146, 124, 88)},
            name='Bleed',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_157.webm?10697530', Color(52, 51, 46)},
            name='Blood Donor',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91321.webm?10697530', Color(126, 125, 123)},
            name='Bloodshot',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9168.png?10697530', Color(217, 197, 62)},
            name='Bombs Away',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_504.png?10697530', Color(51, 60, 50)},
            name='Bone Appetite',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_498.png?10697530', Color(42, 55, 80)},
            name='Bone Brawl',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_508.png?10697530', Color(109, 41, 35)},
            name='Bone-Headed',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t91048.png?10697530', Color(22, 34, 40)},
            name='Bloody Burial',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_004.png?10697530', Color(82, 160, 191)},
            name='Bouquet O\' Bullets',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_807.webm?10697530', Color(49, 49, 47)},
            name='Breach',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_229.png?10697530', Color(141, 112, 110)},
            name='Breach Babe',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1008.webm?10697530', Color(165, 118, 61)},
            name='Bring out your dead',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1077.webm?10697530', Color(141, 127, 69)},
            name='Broadside',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9928.webm?10697530', Color(51, 32, 18)},
            name='Broken Carousel',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1415.webm?10697530', Color(134, 123, 124)},
            name='Brutality',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9703.png?10697530', Color(48, 15, 31)},
            name='Burn Pit',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_203.webm?10697530', Color(122, 123, 133)},
            name='CYA',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1494.webm?10697530', Color(163, 96, 64)},
            name='Cadaverous',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_949.webm?10697530', Color(93, 73, 56)},
            name='Lucky Shot',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1199.webm?10697530', Color(124, 121, 109)},
            name='Capsule View',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_1208.png?10697530', Color(58, 39, 40)},
            name='Catch your death',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_185.png?10697530', Color(11, 51, 24)},
            name='Caught in a Web',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_193.png?10697530', Color(62, 47, 114)},
            name='Caw-Caw',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9692.webm?10697530', Color(181, 5, 5)},
            name='Chain Snapper',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1506.webm?10697530', Color(145, 115, 94)},
            name='Chow Time',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_242.webm?10697530', Color(121, 68, 61)},
            name='Chummed Waters',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9302.png?10697530', Color(53, 28, 49)},
            name='Clear Message',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1419.webm?10697530', Color(139, 122, 86)},
            name='Clean Kills',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_845.png?10697530', Color(141, 82, 40)},
            name='City Limits',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1230.webm?10697530', Color(51, 46, 43)},
            name='Cogs of War',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t91479.png?10697530', Color(61, 78, 126)},
            name='Cold Treats',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_207.png?10697530', Color(64, 63, 79)},
            name='Cold-Blooded Killer',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91632.webm?10697530', Color(35, 42, 31)},
            name='Combat Mastermind',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9583_v1.png?10697530', Color(58, 119, 195)},
            name='Coldfront',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9871.webm?10697530', Color(218, 99, 8)},
            name='Containment Protocol',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9599_v2.png?10697530', Color(13, 12, 20)},
            name='Cover your tracks',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9685.png?10697530', Color(175, 121, 63)},
            name='Creep Forward',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9709.png?10697530', Color(50, 30, 35)},
            name='Crosswalk Chaos',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1498.webm?10697530', Color(47, 11, 9)},
            name='Crow Keeper',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9727.webm?10697530', Color(39, 44, 46)},
            name='Cry Wolf',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t91504.png?10697530', Color(56, 64, 107)},
            name='Cthulhu',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91359.webm?10697530', Color(57, 22, 67)},
            name='Cyber Space',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1553.webm?10697530', Color(135, 138, 132)},
            name='Cute toot',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91004.webm?10697530', Color(31, 28, 28)},
            name='Cultural Export',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_083.webm?10697530', Color(59, 68, 64)},
            name='Danger Zone',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91426.webm?10697530', Color(98, 57, 64)},
            name='Dangerous Byte',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1212.webm?10697530', Color(57, 57, 53)},
            name='Dark Humor',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1082.webm?10697530', Color(24, 9, 29)},
            name='Davy Jones Locker',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91035.webm?10697530', Color(136, 73, 28)},
            name='Death Blossom',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1559.webm?10697530', Color(49, 42, 29)},
            name='Death Comes Swiftly',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9884.webm?10697530', Color(57, 9, 8)},
            name='Demon\'s Lust',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_854.webm?10697530', Color(126, 110, 87)},
            name='Desert Wraith',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_853.webm?10697530', Color(124, 123, 119)},
            name='Dirty Deeds',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_236.png?10697530', Color(160, 83, 41)},
            name='Don\'t Look Back',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9656_v1.png?10697530', Color(203, 99, 58)},
            name='Don\'t Call Me Chicken',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1295.webm?10697530', Color(62, 26, 25)},
            name='Down To the wire',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_996.webm?10697530', Color(62, 51, 41)},
            name='Down the Hatch',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9715.png?10697530', Color(48, 20, 16)},
            name='Dynasty Killer',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1054.webm?10697530', Color(66, 78, 70)},
            name='Early To Rise',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_812.webm?10697530', Color(58, 46, 40)},
            name='Embers',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1552.webm?10697530', Color(118, 121, 120)},
            name='End and Rebirth',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_989.webm?10697530', Color(182, 102, 100)},
            name='Fatal Attraction',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_222.png?10697530', Color(133, 118, 113)},
            name='Faded Memories',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9850.webm?10697530', Color(27, 29, 17)},
            name='Field Researcher Master',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_1207.png?10697530', Color(36, 31, 31)},
            name='Fields of the Fallen',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1515.webm?10697530', Color(148, 132, 117)},
            name='Fiesta',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1158.webm?10697530', Color(129, 125, 150)},
            name='Festival Fun',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_890.webm?10697530', Color(55, 52, 59)},
            name='Final Thoughts',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9694.png?10697530', Color(39, 35, 21)},
            name='Final Prayers',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91388.webm?10697530', Color(156, 116, 91)},
            name='Furry Friends',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_665.png?10697530', Color(156, 145, 140)},
            name='Fun in the Sun',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1231.webm?10697530', Color(61, 53, 46)},
            name='Forever Loyal',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_855.webm?10697530', Color(133, 127, 109)},
            name='Ghost Wind',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9584.png?10697530', Color(55, 43, 27)},
            name='From the Shadows',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91561_pc.webm?10697530', Color(64, 51, 49)},
            name='Get Lost',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_059.webm?10697530', Color(69, 66, 65)},
            name='Gassed Out',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1495.webm?10697530', Color(146, 115, 72)},
            name='Hades',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_234.png?10697530', Color(62, 64, 52)},
            name='Hack This!',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9734.webm?10697530', Color(173, 133, 117)},
            name='Haunted Vision',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_216.webm?10697530', Color(134, 105, 151)},
            name='Hand Cannon',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9601_v2.webm?10697530', Color(36, 16, 28)},
            name='Highly Proficient Master',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_172.webm?10697530', Color(185, 110, 108)},
            name='Hot Lead',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9868.webm?10697530', Color(161, 118, 143)},
            name='Hopping Away',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_154.webm?10697530', Color(70, 43, 54)},
            name='Insatiable',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_012.png?10697530', Color(175, 88, 162)},
            name='Instant Organ Donor',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_852.webm?10697530', Color(160, 153, 129)},
            name='Ink Spiller',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9581_v8.png?10697530', Color(62, 24, 51)},
            name='Invincible',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_211.webm?10697530', Color(95, 92, 134)},
            name='It\'s Just Business',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_019.webm?10697530', Color(187, 63, 172)},
            name='Joint Ops',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_073.png?10697530', Color(97, 134, 165)},
            name='Juiced Up',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9297.png?10697530', Color(205, 120, 142)},
            name='Jump Start',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91005.webm?10697530', Color(34, 38, 39)},
            name='Jungle Combat',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1160.webm?10697530', Color(69, 124, 165)},
            name='Just Purrfect',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9654.png?10697530', Color(63, 100, 166)},
            name='King of Silverback',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1121.webm?10697530', Color(141, 33, 17)},
            name='Lady of the Lake',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1421.webm?10697530', Color(131, 123, 117)},
            name='Lady in the Moon',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_017.png?10697530', Color(67, 56, 60)},
            name='Mary Jane',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_247.webm?10697530', Color(40, 40, 40)},
            name='Mighty Mushroom',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_156.webm?10697530', Color(66, 49, 61)},
            name='Mondays',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1205.webm?10697530', Color(58, 22, 36)},
            name='Night Light',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9582_v5.png?10697530', Color(36, 27, 38)},
            name='No Stone Unturned',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9622_v9.png?10697530', Color(197, 70, 29)},
            name='Nuked Out',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_769.webm?10697530', Color(28, 26, 27)},
            name='Nocturnal Predator',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_091.webm?10697530', Color(129, 129, 91)},
            name='Neutral Party',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_889.webm?10697530', Color(180, 106, 32)},
            name='Ome Smug Jugg',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91534.webm?10697530', Color(82, 106, 88)},
            name='One Handed',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91096.webm?10697530', Color(73, 36, 46)},
            name='Orchestrator',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1455.webm?10697530', Color(32, 22, 20)},
            name='Outside the Circle',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_082.webm?10697530', Color(136, 96, 64)},
            name='Parting Gift',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1497.webm?10697530', Color(79, 32, 40)},
            name='Pumpkin Peril',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_098.png?10697530', Color(44, 67, 64)},
            name='Politely Disagree',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9341.png?10697530', Color(136, 74, 36)},
            name='Pizza Boys',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_249.webm?10697530', Color(42, 34, 37)},
            name='Rainin Lead',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t9925.webm?10697530', Color(69, 30, 78)},
            name='Rainbow Renegade',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_039.webm?10697530', Color(29, 24, 16)},
            name='Rattle Mags',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1048.webm?10697530', Color(66, 59, 44)},
            name='Ready to Strike',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9628_v5.png?10697530', Color(156, 116, 81)},
            name='Resistance',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9978.png?10697530', Color(40, 58, 36)},
            name='Reduce Reuse Recycle',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_015.webm?10697530', Color(181, 110, 225)},
            name='Rinse and Repeat',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9584_v4.png?10697530', Color(120, 83, 65)},
            name='Ringmaster',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91009.webm?10697530', Color(47, 26, 14)},
            name='Road Rage',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_062.png?10697530', Color(146, 126, 77)},
            name='Rolling Horizon',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_155.webm?10697530', Color(119, 48, 45)},
            name='Repugnance',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_851.webm?10697530', Color(124, 123, 119)},
            name='Ruthless',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1507.webm?10697530', Color(128, 119, 110)},
            name='SAW',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_087.png?10697530', Color(74, 67, 71)},
            name='Salutations',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1510.webm?10697530', Color(67, 59, 62)},
            name='Scary Speed',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9580_v4.png?10697530', Color(52, 31, 52)},
            name='Scavenger',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1459.webm?10697530', Color(34, 25, 18)},
            name='Shadow Corps',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91021.webm?10697530', Color(48, 97, 109)},
            name='Serenity Blossom',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_031.png?10697530', Color(126, 124, 104)},
            name='Seeing Red',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_164.png?10697530', Color(31, 94, 74)},
            name='Seeing Double',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_189.png?10697530', Color(42, 57, 114)},
            name='Shark Bait',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_069.png?10697530', Color(138, 123, 99)},
            name='Shadow of Death',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_168.png?10697530', Color(165, 90, 120)},
            name='Skirting Death',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_987.webm?10697530', Color(89, 91, 118)},
            name='Silent Night',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_178.png?10697530', Color(45, 42, 42)},
            name='Skulls in Arms',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t91565.png?10697530', Color(50, 54, 55)},
            name='Snack Time',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91429.webm?10697530', Color(227, 33, 10)},
            name='Smolder',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91350.webm?10697530', Color(48, 49, 55)},
            name='Smoke Signals',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_208.png?10697530', Color(71, 71, 72)},
            name='Sleeved Assassin',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91418.webm?10697530', Color(150, 110, 115)},
            name='Song Birds',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91387.webm?10697530', Color(24, 74, 135)},
            name='Space Cadet',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1201.webm?10697530', Color(155, 109, 88)},
            name='Space Dive',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1604.webm?10697530', Color(58, 82, 187)},
            name='Space Hog',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91620.webm?10697530', Color(205, 56, 17)},
            name='Spicy Harvest',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_020.webm?10697530', Color(164, 76, 86)},
            name='Spliffhanger',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91564.webm?10697530', Color(29, 25, 29)},
            name='Stabbing Motion',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1496.webm?10697530', Color(68, 48, 42)},
            name='Spooky Scene',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1200.webm?10697530', Color(114, 77, 93)},
            name='Stargazer',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9963.png?10697530', Color(41, 53, 91)},
            name='Swivel',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_052.png?10697530', Color(96, 130, 143)},
            name='Testing the Waters',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91355.webm?10697530', Color(48, 67, 77)},
            name='The Masses',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1460.webm?10697530', Color(39, 41, 26)},
            name='The Unseen',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1521.webm?10697530', Color(101, 78, 124)},
            name='The Warlock',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_074.png?10697530', Color(165, 141, 68)},
            name='Trick Shot',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91319.webm?10697530', Color(43, 38, 57)},
            name='Toxic Amusement',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91354.webm?10697530', Color(53, 52, 63)},
            name='Toxic Kiss',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_223.png?10697530', Color(67, 55, 74)},
            name='Time to Play',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_228.png?10697530', Color(173, 91, 98)},
            name='Wanna Dance',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_239.webm?10697530', Color(123, 125, 128)},
            name='Victory of Iron Trials',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_237.webm?10697530', Color(117, 102, 91)},
            name='Venerable Brat',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9705.png?10697530', Color(33, 25, 11)},
            name='War Party',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_1120.webm?10697530', Color(124, 124, 105)},
            name='Wave of mutilation',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/videos/ui_playercard_t91010.webm?10697530', Color(122, 123, 128)},
            name='Zombie Bride',
            rendering=1,
        },
        {
            metadata={'https://titles.trackercdn.com/modern-warfare/db/images/ui_playercard_t9600_v6.png?10697530', Color(49, 37, 46)},
            name='Your Worst Nightmare',
            rendering=1,
        },

    },
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_corona.lua",[=[
ashop.RegisterPremade("Chirurgical/Corona mask", {
        requireWorkshop = "2174343063",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Facemask"
            }
        },

        items = {
            {
                name = "Corona Mask",
                rendering = 2,
                metadata = {
                    [1] = 'models/rebs/maske/maske.mdl',
                    [3] = Vector(0.40625, -5.03125, -0.0625),
                    [4] = Angle(0.25, -75, -90),
                    [11] = 1,
                },
            },

            {
                name = "Corona Mask 2",
                rendering = 2,
                metadata = {
                    [1] = 'models/rebs/maske/maske.mdl',
                    [3] = Vector(0.40625, -5.03125, -0.0625),
                    [4] = Angle(0.25, -75, -90),
                },
            },
        }
    }
)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_darkrp_money.lua",[=[
ashop.RegisterPremade("DarkRP Money", {
    objectTypes = {
        {
            "Commandes",
        }
    },

    items = {
        {
            name = "1000 DarkRP Money",
            rendering = 1,
            metadata = {
                [2] = 3,
                [3] = 'player.GetBySteamID({PLAYER_STEAMID}):addMoney(1000)',
            },
        },
    },
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_externalweaponskin.lua",[=[
if !Flux then return end

ashop.RegisterPremade("External Weapon Skins", {
    requireWorkshop = "",

    objectTypes = {
        {
            "WeaponSkins",
            // {} metadatas,
        }
    },

    items = {
        {
            metadata = {"z_easyskins/camo/bloodshot"},
            name = "Red Camo",
            rendering = 1
        },

        {
            metadata = {"z_easyskins/camo/devgru"},
            name = "Camo",
            rendering = 1
        },

        {
            name = "Digital Camo",
            metadata = {"z_easyskins/camo/digital"},
            rendering = 1
        },

        {
            name = "Mango Camo",
            metadata = {"z_easyskins/camo/mango"},
            rendering = 1
        },
        {
            name = "Sahara Camo",
            metadata = { "z_easyskins/camo/sahara"},
            rendering = 1,
        },
        {
            name = "ATACS",
            metadata = { "z_easyskins/camo/atacs"},
            rendering = 1,
        },
        {
            name = "ACU",
            metadata = { "skins/acu"},
            rendering = 1,
        },
    
        {
            name = "CityWhite",
            metadata = { "skins/citywhite"},
            rendering = 1,
        },
    
        {
            name = "clearsky",
            metadata = { "skins/clearsky"},
            rendering = 1,
        },
    
        {
            name = "desert",
            metadata = { "skins/desert"},
            rendering = 1,
        },
    
        {
            name = "erdl",
            metadata = { "skins/erdl"},
            rendering = 1,
        },
    
        {
            name = "flek",
            metadata = { "skins/flek"},
            rendering = 1,
        },
    
        {
            name = "german",
            metadata = { "skins/german"},
            rendering = 1,
        },
    
        {
            name = "gorka",
            metadata = { "skins/gorka"},
            rendering = 1,
        },
    
        {
            name = "jungle",
            metadata = { "skins/jungle"},
            rendering = 1,
        },
    
        {
            name = "multicam",
            metadata = { "skins/multicam"},
            rendering = 1,
        },
    
        {
            name = "pinkddpat",
            metadata = { "skins/pinkddpat"},
            rendering = 1,
        },
    
        {
            name = "russia",
            metadata = { "skins/russia"},
            rendering = 1,
        },
    
        {
            name = "ruswood",
            metadata = { "skins/ruswood"},
            rendering = 1,
        },
    
        {
            name = "snake",
            metadata = { "skins/snake"},
            rendering = 1,
        },
    
        {
            name = "urban",
            metadata = { "skins/urban"},
            rendering = 1,
        },
    
        {
            name = "vega",
            metadata = { "skins/vega"},
            rendering = 1,
        },
    
        {
            name = "woodland",
            metadata = { "skins/woodland"},
            rendering = 1,
        },
    
    
        -- Patterns
        {
            name = "Bananes",
            metadata = { "skins/banana"},
            rendering = 1,
        },
        {
            name = "Zebra",
            metadata = { "z_easyskins/camo/craze"},
            rendering = 1,
        },

        {
            name = "Dollars",
            metadata = { "z_easyskins/camo/dollars"},
            rendering = 1,
        },
        {
            name = "Gold",
            metadata = { "z_easyskins/camo/gold"},
            rendering = 1,
        },
        {
            name = "Aqua",
            metadata = { "z_easyskins/camo/aqua"},
            rendering = 1,
        },
        {
            name = "Wired",
            metadata = { "z_easyskins/camo/wired"},
            rendering = 1,
        },
        {
            name = "Flora",
            metadata = { "z_easyskins/camo/flora"},
            rendering = 1,
        },
        {
            name = "Day Of The Dead",
            metadata = { "z_easyskins/camo/dayofdead"},
            rendering = 1,
        },
        {
            name = "Coyote",
            metadata = { "z_easyskins/camo/coyote"},
            rendering = 1,
        },
        {
            name = "Breach",
            metadata = { "z_easyskins/camo/breach"},
            rendering = 1,
        },
        {
            name = "Color Blitz",
            metadata = { "z_easyskins/camo/blitz"},
            rendering = 1,
        },
        {
            name = "Blackops",
            metadata = { "z_easyskins/camo/blackops"},
            rendering = 1,
        },

        
        -- Better patterns
        {
            name = "shit",
            metadata = { "skins/shit"},
            rendering = 1,
        },
        {
            name = "Kawai",
            metadata = { "z_easyskins/camo/kawai"},
            rendering = 1,
        },
        {
            name = "Rainbow Zebra",
            metadata = { "z_easyskins/camo/zebra"},
            rendering = 1,
        },
        {
            name = "Graffiti",
            metadata = { "z_easyskins/camo/graffiti"},
            rendering = 1,
        },
        {
            name = "Ronin",
            metadata = { "z_easyskins/camo/ronin"},
            rendering = 1,
        },
        {
            name = "Comic",
            metadata = { "z_easyskins/camo/comic"},
            rendering = 1,
        },
        {
            name = "Der Riese",
            metadata = { "z_easyskins/camo/der_riese"},
            rendering = 1,
        },

        {
            name = "gold",
            metadata = { "skins/gold"},
            rendering = 1,
        },
        
        
        -- Animated
        {
            name = "Blackhole",
            metadata = { "z_easyskins/camo/blackhole"},
            rendering = 1,
        },

        {
            name = "Blue Wave",
            metadata = { "z_easyskins/camo/blue_wave"},
            rendering = 1,
        },
        {
            name = "Burn",
            metadata = { "z_easyskins/camo/burn"},
            rendering = 1,
        },
        {
            name = "Void",
            metadata = { "z_easyskins/camo/dark_matter"},
            rendering = 1,
        },
        {
            name = "Void Wave",
            metadata = { "z_easyskins/camo/dark_pulse"},
            rendering = 1,
        },
        {
            name = "Dragon Scales",
            metadata = { "z_easyskins/camo/dragon"},
            rendering = 1,
        },
        {
            name = "Gold Matter",
            metadata = { "z_easyskins/camo/gold_matter"},
            rendering = 1,
        },
        {
            name = "Stars",
            metadata = { "z_easyskins/camo/stars"},
            rendering = 1,
        },
        {
            name = "Ripple",
            metadata = { "z_easyskins/camo/ripple"},
            rendering = 1,
        },
    }
})]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/premades/cl_fc3_head.lua",[=[
ashop.RegisterPremade("Far Cry 3 Head", {
        requireWorkshop = "734200566",

        objectTypes = {
            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Hat"
            },

            {
                "Wearables",
                {"ValveBiped.Bip01_Head1"},
                "Facemask"
            },
        },

        items = {
        {
            name = "Diver",
            rendering = 2,
            metadata = {
                [1] = 'models/fo3_diver.mdl',
                [3] = Vector(-23.625, -0.5625, 2.21875),
                [4] = Angle(180, -90, -82),
            },
        },
        {
            name = "General Cap",
            rendering = 1,
            metadata = {
                [1] = 'models/fo3_general_cap.mdl',
                [3] = Vector(0.40625, 0.5625, -4.375),
                [4] = Angle(-0.25, -74.09375, -90.40625),
                [7] = Vector(1, 1.03125, 1),
            },
        },
        {
            name = "Aviator Helmet",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/aviator_helmet.mdl',
                [3] = Vector(3.21875, -0.90625, 0.0625),
                [4] = Angle(-0.25, -65.40625, -90.40625),
            },
        },
        {
            name = "Confederate Hat",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/confederate_hat.mdl',
                [3] = Vector(4.0625, -1.21875, 1.71875),
                [4] = Angle(-0.25, -79, -90.40625),
            },
        },

        {
            name = "Enclave Officer Cap",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/enclave_officer_cap.mdl',
                [3] = Vector(8.1875, -8.03125, 5.21875),
                [4] = Angle(-0.25, -79, -90.40625),
                [7] = Vector(1, 1.09375, 1),
            },
        },

        {
            name = "Motorcycle Goggles",
            rendering = 2,
            metadata = {
                [1] = 'models/fallout 3/motorcycle_goggles.mdl',
                [3] = Vector(3.375, -4.5625, 0.90625),
                [4] = Angle(-0.25, -79, -90.40625),
            },
        },

        {
            name = "MotorCycle Helmet",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/motorcycle_helmet.mdl',
                [3] = Vector(2.875, -2.71875, 2.0625),
                [4] = Angle(-0.25, -79, -90.40625),
            },
        },

        {
            name = "Red Polish Beret",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/polish_beret.mdl',
                [3] = Vector(5.53125, -0.90625, 1.21875),
                [4] = Angle(-0.25, -79, -90.40625),
            },
        },

        {
            name = "Black Polish Beret",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/polish_beret.mdl',
                [3] = Vector(5.53125, -0.90625, 1.21875),
                [4] = Angle(-0.25, -79, -90.40625),
                [11] = 1,
            },
        },

        {
            name = "Green Polish Beret",
            rendering = 1,
            metadata = {
                [1] = 'models/fallout 3/polish_beret.mdl',
                [3] = Vector(5.53125, -0.90625, 1.21875),
                [4] = Angle(-0.25, -79, -90.40625),
                [11] = 2,
            },
        },
    }
})]=])

