-- oink.industries
-- lua source: addons/[sent]_imagestickers-6849439/lua/imagestickers/urlwhitelist_menu.lua
-- Spawnmenu > Options > Image Stickers > URL Whitelist
-- Pure view over ImageStickers.URLWhitelist; all state changes go through the store.
local gurl = ImageStickers.gurl
local Store = ImageStickers.URLWhitelist
local GetPhrase = ImageStickers.Language.GetPhrase

local function populateList(list)
    list:Clear()
    for _, rule in ipairs(Store.GetRules()) do
        local line = list:AddLine(
            rule.enabled and GetPhrase("imagesticker.whitelist.yes", "Yes") or "-",
            gurl.TYPE_NAMES[rule.type],
            rule.text,
            rule.default and GetPhrase("imagesticker.whitelist.source_default", "Default") or GetPhrase("imagesticker.whitelist.source_custom", "Custom")
        )
        line.Rule = rule
    end
end

local function selectedRules(list)
    local rules = {}
    for _, line in ipairs(list:GetSelected()) do
        rules[#rules + 1] = line.Rule
    end
    return rules
end

local function notifyError(err)
    notification.AddLegacy(GetPhrase("imagesticker.whitelist.invalidrule", "Couldn't add rule:") .. " " .. err, NOTIFY_ERROR, 4)
    surface.PlaySound("buttons/button10.wav")
end

local function buildPanel(panel)
    panel:Help(GetPhrase("imagesticker.whitelist.help", "Image stickers will only load images from websites on this list. Dropbox, Google Drive, Imgur, GitHub, Wikipedia and Internet Archive links get converted to direct links for you. Double-click a rule to turn it on/off."))

    -- Rule list
    local list = vgui.Create("DListView", panel)
    list:SetTall(320)
    list:SetMultiSelect(true)
    list:AddColumn(GetPhrase("imagesticker.whitelist.col_enabled", "On")):SetFixedWidth(36)
    list:AddColumn(GetPhrase("imagesticker.whitelist.col_type", "Type")):SetFixedWidth(64)
    list:AddColumn(GetPhrase("imagesticker.whitelist.col_rule", "Rule"))
    list:AddColumn(GetPhrase("imagesticker.whitelist.col_source", "Source")):SetFixedWidth(56)
    panel:AddItem(list)

    function list:DoDoubleClick(_, line)
        Store.SetEnabled(line.Rule.key, not line.Rule.enabled)
    end

    local toggle = panel:Button(GetPhrase("imagesticker.whitelist.toggle", "Toggle Selected"))
    function toggle:DoClick()
        for _, rule in ipairs(selectedRules(list)) do
            Store.SetEnabled(rule.key, not rule.enabled)
        end
    end

    local remove = panel:Button(GetPhrase("imagesticker.whitelist.remove", "Remove Selected"))
    function remove:DoClick()
        for _, rule in ipairs(selectedRules(list)) do
            if not rule.default then Store.RemoveCustom(rule.key) end
        end
    end

    -- Adding rules
    panel:Help(GetPhrase("imagesticker.whitelist.help_simple", "Simple: a website, like i.imgur.com (subdomains have to be added separately)"))
    panel:Help(GetPhrase("imagesticker.whitelist.help_pattern", "Pattern: a Lua pattern that has to match the whole link, minus the http(s):// part (^ and $ are added for you)"))
    panel:Help(GetPhrase("imagesticker.whitelist.help_blacklist", "Blacklist: blocks any link starting with this, even if it's whitelisted"))

    local typeBox = panel:ComboBox(GetPhrase("imagesticker.whitelist.col_type", "Type"))
    for typ, name in ipairs(gurl.TYPE_NAMES) do
        typeBox:AddChoice(name, typ, typ == gurl.TYPE_SIMPLE)
    end

    local ruleEntry = panel:TextEntry(GetPhrase("imagesticker.whitelist.col_rule", "Rule"))
    ruleEntry:SetPlaceholderText("i.example.com")

    local function addRule()
        local _, typ = typeBox:GetSelected()
        local ok, err = Store.AddCustom(typ, ruleEntry:GetValue())
        if ok then
            ruleEntry:SetValue("")
        else
            notifyError(err)
        end
    end
    ruleEntry.OnEnter = addRule
    panel:Button(GetPhrase("imagesticker.whitelist.add", "Add Rule")).DoClick = addRule

    -- Testing a URL against the current rules
    local testEntry = panel:TextEntry(GetPhrase("imagesticker.whitelist.test", "Test URL"))
    testEntry:SetPlaceholderText("https://...")
    local testResult = panel:Help("")

    local function runTest()
        local link = testEntry:GetValue()
        if string.Trim(link) == "" then testResult:SetText("") return end

        local ok, urlOrErr = ImageStickers.ImageURL.Normalize(link)
        if not ok then
            testResult:SetText(urlOrErr)
            return
        end

        local allowed, reason = Store.Check(urlOrErr)
        if allowed then
            testResult:SetText(GetPhrase("imagesticker.whitelist.testallowed", "Allowed:") .. " " .. urlOrErr)
        else
            testResult:SetText(GetPhrase("imagesticker.whitelist.testblocked", "Blocked:") .. " " .. urlOrErr .. " (" .. reason .. ")")
        end
    end
    testEntry.OnChange = runTest

    -- Reset
    local reset = panel:Button(GetPhrase("imagesticker.whitelist.reset", "Reset to Defaults"))
    function reset:DoClick()
        Derma_Query(
            GetPhrase("imagesticker.whitelist.resetconfirm", "Are you sure? This will remove all of your custom rules and turn every default rule back on."),
            GetPhrase("imagesticker.whitelist.reset", "Reset to Defaults"),
            GetPhrase("imagesticker.whitelist.reset", "Reset to Defaults"), Store.ResetToDefaults,
            GetPhrase("imagesticker.whitelist.cancel", "Cancel")
        )
    end

    populateList(list)

    -- Keep the view in sync with the store; using the panel as the identifier removes the hook with it
    hook.Add("march.imagestickers.whitelistchanged", list, function()
        populateList(list)
        runTest()
    end)
end

hook.Add("PopulateToolMenu", "march.imagestickers.whitelistmenu", function()
    spawnmenu.AddToolMenuOption("Options", "Image Stickers", "imagestickers_urlwhitelist",
        GetPhrase("imagesticker.whitelist.title", "URL Whitelist"), "", "", buildPanel)
end)

