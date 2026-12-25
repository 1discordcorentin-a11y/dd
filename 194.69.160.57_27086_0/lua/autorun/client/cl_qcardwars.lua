-- oink.industries
-- lua source: lua/autorun/client/cl_qcardwars.lua
-- // QCardWars - By MerekiDor & toobeduge

MsgN("[ QCardWars Client Initialized! ] - By MerekiDor & toobeduge")

qcwAuthList = {}
local idnames = {}
local lua_type = type
local color_black = Color(0,0,0)
local abilClipboard, abilClipboardFrom

local textValidator = function(ch)
    local b = string.byte(ch)
    if (b>=65 and b<=90) or (b==95) or (b>=97 and b<=122) or (b>=48 and b<=57) then
        return ch
    else
        return ""
    end
end

local getLaneColor = function(lane,a)
    if lane then
        return Color(lane.cr,lane.cg,lane.cb,a or 255)
    end
end

local closeTab = function(self,tab) -- GMOD's :CloseTab() is a fucking disaster. I had to rewrite it.
    for k,v in ipairs(self.Items) do
        if v.Tab==tab then
            table.remove(self.Items, k)
            break
        end
    end
    
    for k,v in ipairs(self.tabScroller.Panels) do
        if v.Tab==tab then
            table.remove(self.tabScroller.panels, k)
            break
        end
    end
    
    self.tabScroller:InvalidateLayout(true)
    self.m_pActiveTab = nil
    tab:GetPanel():Remove()
    tab:Remove()
    self:InvalidateLayout(true)
end

local openAbilEditor = function(b)
    local frame = vgui.Create("DFrame")
    frame:SetSize(720,450)
    frame:Center()
    frame:SetTitle(b.info.name..": "..b:GetText())
    frame:MakePopup()
    local old = frame.Think
    function frame:Think()
        if not IsValid(b) then
            self:Remove()
        end
    end
    
    -- // Tutorials {{{
        local cats = frame:Add("DCategoryList")
        cats:Dock(RIGHT)
        cats:SetWide(256)
        cats:DockMargin(4,0,0,0)
        
        -- How does it work {{{
        local c = cats:Add("How does it work?"); local p = vgui.Create("DPanel"); c:SetContents(p) do
            c:DoExpansion(false)
            
            local desc = p:Add("DTextEntry")
            desc:Dock(TOP)
            desc:SetTall(200)
            desc:SetEnabled(false)
            desc:SetPaintBackground(false)
            desc:SetVerticalScrollbarEnabled(true)
            desc:SetText("    Specials are sets of actions that are executed in the order you put them.\n    Example: 'Set HP' - sets HP of unit to a certain number.\n\n    Actions have arguments, where you specify things, such as *which* unit gets affected.\n    Example: 'Set ATK' action has 2 arguments:\n  • ID of the unit\n  • How much ATK?\n\n    Most actions have something to do with units, but there are actions such as 'Set Mana', which affects players, or 'Terminate', which aborts execution of current ability any further.")
            desc:SetMultiline(true)
        end -- }}}
        
        -- Card IDs {{{
        c = cats:Add("Card IDs"); local p = vgui.Create("DPanel"); c:SetContents(p) do
            c:DoExpansion(false)
            
            local desc = p:Add("DTextEntry")
            desc:Dock(TOP)
            desc:SetTall(200)
            desc:SetEnabled(false)
            desc:SetPaintBackground(false)
            desc:SetVerticalScrollbarEnabled(true)
            desc:SetText("    All cards have IDs. ID is 2 numbers:\n  • Player ID (1 or 2)\n  • Lane ID (0 - 3)\n    Example: Player 1's first card has id 10, because 1 is their ID, and 0 is lane ID (first lane is 0, second is 1, note this!)\n\n    Lanes go from left to right. Lane on the left is id 0, and lane on the right is 3, two lanes in the middle are 1 and 2.\n\n    If you want to know a building's ID, just add any digit after unit ID.\n    Example: building that is on unit 23's lane is 230. Or 231. Or 236. Doesn't matter.\n\n    If your lane is 1, then enemy's lane in front of yours is 2, because order is different from their perspective.")
            desc:SetMultiline(true)
        end -- }}}
        
        -- Variables {{{
        c = cats:Add("Variables"); local p = vgui.Create("DPanel"); c:SetContents(p) do
            c:DoExpansion(false)
            
            local desc = p:Add("DTextEntry")
            desc:Dock(TOP)
            desc:SetTall(200)
            desc:SetEnabled(false)
            desc:SetPaintBackground(false)
            desc:SetVerticalScrollbarEnabled(true)
            desc:SetText("    How do you know what your card ID is? I mean, you can't just guess, right?\n\n    Variables are magic words that get replaced with numbers.\n  • !SELF - ID of the current card. If current card has ID 23, then !SELF is also 23.\n  • !AID - your player ID. Can be 1 or 2. It's the first number of card ID.\n  • !LID - lane ID, number between 0 and 3. If card ID is 12, then !LID is 2.\n  • !SELF is same as !AID!LID, just shorter and easier to read.\n\n    There are more variables, like !ENEMY, !TURN, !RAND... you will use them a lot. Complete list is at the bottom.")
            desc:SetMultiline(true)
        end -- }}}
        
        -- Values {{{
        c = cats:Add("Values"); local p = vgui.Create("DPanel"); c:SetContents(p) do
            c:DoExpansion(false)
            
            local desc = p:Add("DTextEntry")
            desc:Dock(TOP)
            desc:SetTall(200)
            desc:SetEnabled(false)
            desc:SetPaintBackground(false)
            desc:SetVerticalScrollbarEnabled(true)
            desc:SetText("    Every card has values inside of them. For example, card's ATK, or HP.\n  • !SELF::hp - Card's HP\n  • !ENEMY::atk - Enemy's ATK\n\n    Basically you write the card ID, then ::, then the name of the value, like ATK or HP, and you have it. It's just like variables. Buildings have them too, just saying. Don't put spaces!\n\n    If you want to increase unit's ATK by 2, you use:\n  • Set ATK; id; id::atk+2\n\n    All values are listed at the bottom, after variables.")
            desc:SetMultiline(true)
        end -- }}}
        
        -- Maths {{{
        c = cats:Add("Maths"); local p = vgui.Create("DPanel"); c:SetContents(p) do
            c:DoExpansion(false)
            
            local desc = p:Add("DTextEntry")
            desc:Dock(TOP)
            desc:SetTall(200)
            desc:SetEnabled(false)
            desc:SetPaintBackground(false)
            desc:SetVerticalScrollbarEnabled(true)
            desc:SetText("    You can use the following mathematical operations on any number, value or variable:\n  • '+' - Add\n  • '-' - Subtract\n  • '*' - Multiply\n  • '^' - Exponent (power)\n  • '%' - Modulo\n\n    NOTE: There's no '/' (division) operator. If you want to divide by 2, instead multiply by 0.5")
            desc:SetMultiline(true)
        end -- }}}
        
        -- Conditions {{{
        c = cats:Add("Conditions"); local p = vgui.Create("DPanel"); c:SetContents(p) do
            c:DoExpansion(false)
            
            local desc = p:Add("DTextEntry")
            desc:Dock(TOP)
            desc:SetTall(200)
            desc:SetEnabled(false)
            desc:SetPaintBackground(false)
            desc:SetVerticalScrollbarEnabled(true)
            desc:SetText("    Conditions are hard to explain. They're like questions where you answer yes or no. And depending on the answer, the result they give is different.\n    If you're a programmer, these things are called ternary operators. If you're not, see examples and try to understand how it works.\n\n    They're written like this:\n        [ condition ? yes : no ]\n\n  • condition - for example, 2>3, or !SELF::atk > !SELF::hp. Can be true or false.\n  • yes - number or text to use IF condition above is true\n  • no - if condition is false.\n\n    Example: [2>3?4:-3]. Here, condition is 2>3. If this statement is true, you have 4. If not, you have -3. Obviously, 2>3 is bullshit, so that's false, hence the result is -3.\n\n    Conditions use logical operators, such as 'equals', 'less than', etc.\n  • < - less\n  • <= - less or equal\n  • > - greater\n  • >= greater or equal\n  • == - equal (two signs!)\n  • ~= - not equal\n\n    You can put conditions inside conditions. And you can use variables or values there, too.")
            desc:SetMultiline(true)
        end -- }}}
        
        -- List {{{
        c = cats:Add("List of Variables"); local p = vgui.Create("DPanel"); c:SetContents(p) do
            local desc = p:Add("DTextEntry")
            desc:Dock(TOP)
            desc:SetTall(300)
            desc:SetEnabled(false)
            desc:SetPaintBackground(false)
            desc:SetVerticalScrollbarEnabled(true)
            desc:SetText("    You can use these in arguments of abilities. They will be replaced with numbers they represent.\n\n• !SELF - Full ID of current unit.\n• !ENEMY - Enemy unit ID directly in front of you.\n\n• !AID - Current player's ID.\n• !EID - Enemy player's ID.\n• !LID - ID of current lane (0-3).\n• !OLID - ID of the enemy lane in front of this one (0-3).\n• !SID - ID of selected lane (only for some abilities).\n\n• !AHP - Your (player) HP.\n• !EHP - Enemy player's HP.\n• !MANA - Your mana.\n• !TURN - Current turn.\n\n• !RAND - Random number between 0 and 1.\n• !RN1, !RN2, !RN3, !RN4 - Random numbers (0-1) that are guaranteed to be the same for current ability.")
            desc:SetMultiline(true)
        end -- }}}
        
        -- List {{{
        c = cats:Add("List of Values"); local p = vgui.Create("DPanel"); c:SetContents(p) do
            local desc = p:Add("DTextEntry")
            desc:Dock(TOP)
            desc:SetTall(300)
            desc:SetEnabled(false)
            desc:SetPaintBackground(false)
            desc:SetVerticalScrollbarEnabled(true)
            desc:SetText("    This is a list of values stored inside units, some of them are in buildings too.\n\n• hp - Current HP\n• hpm - Max HP\n• atk\n• name\n• class - Name of the class\n• cost - MP cost\n• type - Card type (building, unit, power)\n• mdl - Path to model\n• mdlAlt - Alt. Model\n• material\n• mdlScale - Scale of model\n• mdlYaw - Rotation\n• elev - Elevation\n• sdesc - Special ability description\n• scost - Cost of special ability\n• spick - Pick mode of ability (0, 1 or 2)\n• lane\n• cr,cg,cb,ca - Red, Green, Blue, Opacity\n• eMissMul - Enemy's miss chance multiplier (bigger is better for you)\n• eCritMul - Enemy's crit multiplier (bigger is worse)\n• sMissMul - Your own miss chance multiplier (less is better)\n• sCritMul - Your crit chance multiplier (bigger is better)\n• float - Flying animation (true/false)\n• spinning - Rotations per second\n• uid - Unique ID of this card (always different for every individual card, you never see two same UIDs)")
            desc:SetMultiline(true)
        end -- }}}
    -- // }}}
    
    local p1 = frame:Add("DPanel")
    p1:Dock(FILL)
    p1:DockPadding(8,40,8,40)
    
    local seq = p1:Add("DScrollPanel")
    seq:Dock(FILL)
    seq.actions = {}
    function seq:PaintOver(w,h)
        surface.SetDrawColor(0,0,0,75)
        surface.DrawOutlinedRect(0,0,w,h,2)
    end
    
    local function addAction(a,data)
        local specData = qcwSpecials[a]
        if specData then
            seq.edited = true
            local ttip = specData.desc and tostring(a).."\n"..specData.desc or tostring(a)
            
            local panel = seq:Add("DPanel")
            panel:SetSize(seq:GetWide()-8,32)
            panel:SetPos(4,4+(32+2)*#seq.actions)
            panel:SetBackgroundColor(Color(a=="Terminate" and 255 or 128,128,128))
            panel:DockPadding(8,2,8,2)
            panel:SetTooltip(ttip)
            
            local remove = panel:Add("DImageButton")
            remove:SetPos(0,0)
            remove:SetSize(16,16)
            remove:SetImage("icon16/cancel.png")
            function remove:DoClick()
                local myKey
                for id,a in ipairs(seq.actions) do
                    if a[1]==panel then
                        print("my id is",id)
                        myKey = id
                        break
                    end
                end
                
                if myKey then
                    surface.PlaySound("garrysmod/ui_click.wav")
                    panel:Remove()
                    table.remove(seq.actions,myKey)
                    
                    for id,a in ipairs(seq.actions) do
                        if a[1] then
                            a[1]:MoveTo(4,4+(32+2)*(id-1),0.25,0,0.1*id)
                        end
                    end
                    seq.edited = true
                end
            end
            
            local upDownClick = function(b)
                local myKey
                for id,a in ipairs(seq.actions) do
                    if a[1]==panel then
                        print("my id is",id)
                        myKey = id
                        break
                    end
                end
                
                if myKey then
                    local old = myKey
                    myKey = math.Clamp(myKey+b.p,1,#seq.actions)
                    print("going from",old,myKey)
                    
                    if myKey~=old then
                        local ref = seq.actions[myKey]
                        seq.actions[myKey] = seq.actions[old]
                        seq.actions[old]   = ref
                        
                        for id,a in ipairs(seq.actions) do
                            if a[1] then
                                a[1]:MoveTo(4,4+(32+2)*(id-1),0.25,0,0.1*id)
                            end
                        end
                        surface.PlaySound("garrysmod/ui_hover.wav")
                        seq.edited = true
                    end
                else
                    -- Invalid for some reason
                    panel:Remove()
                end
            end
            
            local up = panel:Add("DImageButton")
            up:SetPos(16+2,0)
            up:SetSize(16,16)
            up:SetImage("icon16/arrow_up.png")
            up.DoClick =  upDownClick
            up.p = -1
            local down = panel:Add("DImageButton")
            down:SetPos(32+4,0)
            down:SetSize(16,16)
            down:SetImage("icon16/arrow_down.png")
            down.DoClick =  upDownClick
            down.p = 1
            
            local actionData = istable(data) and table.Copy(data) or {a}
            panel.actionData = actionData
            
            local label = panel:Add("DLabel")
            label:Dock(LEFT)
            label:SetWidth(80)
            label:SetColor(color_white)
            label:SetFont("Trebuchet18")
            label:SetText(a)
            label:SetContentAlignment(1)
            
            local ovc = function(self,to)
                seq.edited = true
                panel.actionData[self.argn] = to
            end
            
            for i=1,#specData.argDescs do
                local entry = panel:Add("DTextEntry")
                entry:SetPlaceholderText(specData.argDescs[i])
                entry:Dock(LEFT)
                entry:DockMargin(2,2,2,2)
                entry:SetWide( (panel:GetWide()-16-label:GetWide())/#specData.argDescs-3 )
                entry:SetText(actionData[i+1] or "")
                entry:SetTooltip(ttip)
                entry:SetUpdateOnType(true)
                entry.OnValueChange = ovc
                entry.argn = i+1
            end
            
            table.insert(seq.actions,{panel,actionData})
        end
    end
    
    local picker = p1:Add("DComboBox")
    picker:SetPos(8,8)
    picker:SetSize(200,24)
    for id,info in SortedPairs(qcwSpecials) do
        if id:sub(1,2)~="C_" then
            picker:AddChoice(id,info)
        end
    end
    
    picker:SetValue("Add action...")
    function picker:OnSelect(id,val,data)
        addAction(val)
        surface.PlaySound("garrysmod/ui_click.wav")
        picker:SetValue("Add action...")
    end
    
    local abilSeq = istable(b.info[b.type]) and table.Copy(b.info[b.type]) or {}
    
    local save = p1:Add("DButton")
    save:SetPos(8,384)
    save:SetText("Save")
    save:SetEnabled(false)
    function save:Think()
        self:SetEnabled(seq.edited)
    end
    function save:DoClick()
        table.Empty(abilSeq)
        
        for i,t in ipairs(seq.actions) do
            abilSeq[i] = t[2]
            print(t[2])
        end
        
        b.item.edited  = true
        b.info[b.type] = abilSeq
        notification.AddLegacy("Changes to the ability applied, but not saved.",3,4)
    end
    
    local copy = p1:Add("DButton")
    copy:SetPos(8+save:GetWide()+4,384)
    copy:SetText("Copy")
    function copy:DoClick()
        abilClipboard     = table.Copy(abilSeq)
        abilClipboardFrom = b.info and b.info.name.." ("..b.info.class..")" or "somewhere"
    end
    
    local paste = p1:Add("DButton")
    paste:SetPos(8+save:GetWide()*2+8,384)
    paste:SetText("Paste")
    paste:SetWide(200)
    function paste:Think()
        self:SetEnabled(abilClipboard and abilClipboardFrom)
        self:SetText(abilClipboardFrom and "Paste from "..abilClipboardFrom or "Paste")
    end
    function paste:DoClick()
        abilSeq = table.Copy(abilClipboard)
        
        for id,n in ipairs(seq.actions) do
            if IsValid( n[1] ) then
                n[1]:Remove()
            end
            seq.actions[id] = nil
        end
        
        for id,info in ipairs(abilSeq) do
            addAction(info[1],info)
        end
    end
    
    timer.Simple(0.01,function()
        if IsValid(seq) then
            local pre = seq.edited
            for id,info in ipairs(abilSeq) do
                addAction(info[1],info)
            end
            seq.edited = pre
        end
    end)
end

local pickDescs = {
    [0] = "You're simply asked for confirmation, without having to pick any unit.",
    [1] = "You have to select one of your own lanes.",
    [2] = "You have to select one of the opposite, enemy lanes."
}

local mulDescs = {
    {
        base = "[Tier 1] Starter cards. They cost 1 MP. ",
        unit = "Every lane type must have these, otherwise the player starts with an empty deck. They can also be used to cover up exposed lanes.",
        building = "Buildings are meant to be introduced bit later, so it might not be a good idea to create a Tier 1 building. But you do you, I guess.",
        power = "Very weak powers that can barely do jack shit."
    },
    {
        base = "[Tier 2] ",
        unit = "Weak cards. They cost 2-4 MP. They possess rather weak abilities, but are quite numerous and can keep up a decent fight, especially in the beginning.",
        building = "Buildings that provide small benefits for 2-4 MP. Just a little push forward for you.",
        power = "Basic powers, nothing interesting. They're cheap, only at 2-4 MP."
    },
    {
        base = "[Tier 3] ",
        unit = "Fighter cards. They cost 5-7 MP. They're numerous and make up the bulk of your attack force, being the most common types of cards you fight with once the round gets hot!",
        building = "These buildings provide rather powerful effects and benefit the units on the lane. Cost 5-7 MP.",
        power = "Powers that have a good impact on the course of battle. Cost 5-7 MP."
    },
    {
        base = "[Tier 4] ",
        unit = "Hero cards. They cost 8-14 MP. They possess strong abilities, stats and can kick ass pretty good, but only a few generate per deck. Use them carefully.",
        building = "Extremely strong buildings that cost 8-14 MP and provide great benefit to the lane they're placed on. Priority target for enemies.",
        power = "Tide turning or really powerful abilities that cost 8-14 MP and can possibly shift the battle in your favor even if you're losing!"
    },
    {
        base = "[Tier 5] Legendary cards. 15 MP+. ",
        unit = "They're deadly and capable of mass destruction, however only 1 such card generates in a deck. Rare and powerful!",
        building = "Some really damn powerful building. Something that would make the unit on it indestructible. Only one of these generates in your deck, so be careful with placement!",
        power = "These powers are capable of totally wrecking your opponent. Only one of these generates in your deck."
    }
}
local function getMul(mana) -- power tiers of cards (ctrl+c ctrl+v from ent_qcardwars.lua)
    if not mana then return 2 end
    if mana <= 1 then
        return 1
    elseif mana <= 4 then
        return 2
    elseif mana <= 7 then
        return 3
    elseif mana<=14 then
        return 4
    else
        return 5
    end
end

-- // Menu {{{

    local qcwRainbow  = Color(0,0,0)
    local qcwBuilding = Color(0,0,0)
    local qcwPower    = Color(0,0,0)

    local shown = false
    
    function qcwOpenMenu()
        if IsValid(qcwMenu) then
            qcwMenu:Remove()
        end
        
        if not shown then
            shown = true
            
            local frame = vgui.Create("DFrame")
            frame:SetSize(600,400)
            frame:Center()
            frame:MakePopup()
            frame:SetTitle("Attention!")
            frame:DoModal()
            frame:SetBackgroundBlur(true)
            frame:ShowCloseButton(true)
            
            local text = frame:Add("DTextEntry")
            text:Dock(FILL)
            text:SetMultiline(true)
            text:SetPaintBackground(false)
            text:SetTextColor(color_white)
            text:SetVerticalScrollbarEnabled(true)
            text:SetText("Attention! This is important!\n\n    THIS IS NOT 2.0, OR 1.1.\n    First of all, I want to say sorry to everyone for making you wait with the new update. 2.0 has added SO MUCH to qcardwars that it's hard to even call it qcardwars anymore. What I thought would be a silly tiny board game in gmod turned out to be much bigger than I ever expected. So I thought that an update was an order! I started working on 2.0 almost immediately after release, but development lasted 1 month, until March. In March, due to real life reasons, I had to put the project on hiatus. But now it's summer, my exams and uni are over, and I'm ready to work on the addon again.\n    The addon blew up so big that I was pretty overwhelmed with how it turned out. But I am also very glad. I want to say thank you to all of you who played and loved the addon, joined our discord server and supported our work. I know it probably means nothing to *you* specifically, given that you're just one out of thousands, but seriously, you have no idea. I know I probably pissed off a lot of people by making them wait for the new update, and I'm not big on promises, but thank you for waiting anyway.\n\n    Now, what is this about? I released a small patch that fixes the special ability thing resetting, plus the model caching error. Honestly, I should've done that a lot sooner. But I haven't added anything new, and most bugs are still there. Majority of them are so deep-rooted that they can't be fixed at all, which is why I started 2.0 in the first place.\n    Another important thing: most of your custom-created decks probably won't work in 2.0. Plus, the default cards and factions are getting a rebalance and overhaul. So... I know that this will make some people angry, but I'm sorry.\n    And finally, LUA SCRIPTING will replace the dogshit special ability system that you're using today. Yes, you will be able to put script into your cards. And if you have never used lua before - please, don't worry! It's MUCH EASIER than whatever the hell you're doing in 1.0, trust me. Plus, I included a tutorial and many examples in the remake, so don't be afraid. For advanced players and fellow modders, though, this will be a huge bonus.\n\nNow, here's a list of the major things that 2.0 adds.\n • The graphics are COMPLETELY changed. The table is more responsive, because all input will now be handled on the client (on your computer) rather than sent to server. So now high-ping players can experience the game much more comfortably.\n • AI! Lonely players, I've heard you. AI is fully working, and it even adapts to custom cards. It's not extremely smart, but hell, it's fun.\n • Lane-specific buildings and powers. Now you can make buildings that can only be put onto combine lanes, for example.\n • Table settings. Now each table can be customized and duped with the duplicator. The options include: Vanilla mode (forces the table to only use vanilla cards, independent from the server), player health, winning condition (kill the player, empty the deck, or script it yourself), LANE COUNT (yes, you can now have from 1 to 8 lanes on each side, rather than forced 4!), whitelist/blacklist for content, BOSS LANES (inscryption fans, were you the ones asking for it?), deck size (it was forced 64/player, now you can decide)\n • Gamerules. Now you can alter the rules of your game by creating scripts that run in the background of your game! Do you want to instakill any card that is attacked? Sure thing! Do you want to heal the player whenever a card is killed? That's possible! Or perhaps randomize stats of all units every turn? Give you a new set of cards each turn? Absolutely. Gamerules now allow you to bend the essence of your game, allowing for so much more customization.\n • Lua scripting for cards. In 1.0 there's only 'on kill', 'on special', 'on death'. Boring. In 2.0, you can literally do whatever you want with your cards. You can edit the way they attack, the way they process damage, the enemy they target. You can make them do something when enemy uses a special ability. You can give them effect when they're played. You can give them effect when another card is played... You can even print something in your enemy's chat if you want. The complexity in 2.0 is far beyond anything 1.0 offers you.\n • Cards now can be rotated into any direction, they can also consist of more than 1 model. Bodygroups, skins and many other things are in 2.0.\n • QCardWars is used on large servers, as far as I'm aware. So I also optimized it.\n • Card animations... yeah.\n • An asset browser. Allows you to see what sounds, models and materials are available for your cards.\n\n    There's prolly a lot more that I've forgotten, because 2.0 is huge. So naturally it takes a lot of time to develop. Stay tuned.\n\n    And while I'm here, consider joining the discord server, where i post 2.0 previews: https://discord.gg/YxEC5tZPmd\n    Для русскоязычных пользователей, подписывайтесь на группу ВК: https://vk.com/octantiscommunity\n\n - MerekiDor")
            function text:AllowInput() return true end
        end
        
        local frame = vgui.Create("DFrame")
        frame:SetSize(650,500)
        frame:Center()
        frame:MakePopup()
        frame:SetTitle("QCardWars Menu   //   By MerekiDor & toobeduge")
        qcwMenu = frame
        
        local old = frame.Think
        frame.Think = function(self)
            old(self)
            
            local ct = CurTime()
            qcwRainbow  = HSVToColor( (ct*200)%360, 0.6, 1 )
            qcwBuilding = HSVToColor( 120,0.75-ct%0.5,0.5 )
            qcwPower = HSVToColor( 15+(math.sin(ct*10)+1)*15, 1, 1 )
        end
        
        local sheets = frame:Add("DPropertySheet")
        sheets:Dock(FILL)
        
        function sheets:OnActiveTabChanged(old,new)
            if old~=new then
                local t = new:GetText()
                local cond1 = t=="Admin"
                      t = old:GetText()
                local cond2 = t=="Admin"
            end
        end
        
        -- Admin {{{
        if LocalPlayer():IsSuperAdmin() then
            local cats = sheets:Add("DCategoryList")
            sheets:AddSheet("Admin", cats, "icon16/shield.png",false,false,"Manage presets & data!")
            
            local c1 = cats:Add("Presets") do
                local p = vgui.Create("DPanel")
                p:DockPadding(8,8,8,8)
                c1:SetContents(p)
                
                local presets = vgui.Create("DListView",p)
                presets:Dock(TOP)
                presets:SetTall(128)
                presets:InvalidateParent(true)
                
                presets:AddColumn("Preset")
                presets:SetMultiSelect(false)
                for id,preset in ipairs(file.Find("qcardwars/*.dat","DATA")) do
                    local n = preset:gsub("%.dat","")
                    local l = presets:AddLine(n)
                    l.n     = n
                end
                
                function presets:netRefresh()
                    local _,linen = self:GetSelectedLine()
                    linen = linen and linen.n
                    
                    self:Clear()
                    for id,preset in ipairs(file.Find("qcardwars/*.dat","DATA")) do
                        local n = preset:gsub("%.dat","")
                        local l = self:AddLine(n)
                        l.n     = n
                        if n==linen then
                            self:SelectItem(l)
                        end
                    end
                end
                qcwNetRefreshables[presets] = -1
                
                local entry = vgui.Create("DTextEntry",p)
                entry:SetPos(presets:GetX()+100,presets:GetY()+presets:GetTall()+4)
                entry:SetSize(254,24)
                entry:SetPlaceholderText("Preset name")
                local save = vgui.Create("DButton",p)
                save:SetPos(entry:GetX()-100,entry:GetY())
                save:SetSize(96,24)
                save:SetText("Save")
                save:SetTooltip("Saves current game data as a preset.")
                function save:DoClick()
                    local txt = entry:GetText()
                    local cor = txt:gsub(".",textValidator)
                    
                    if txt~=cor then
                        notification.AddLegacy("[QCW] Invalid characters were detected in file name!\nThey were removed. Use numbers and latin letters only.",1,4)
                        entry:SetText(cor)
                    else
                        net.Start("qcw_communicate")
                            net.WriteUInt(3,3)
                            net.WriteString(cor)
                        net.SendToServer()
                        entry:SetText("")
                    end
                end
                
                local btnThink = function(self)
                    local _,line = presets:GetSelectedLine()
                    self:SetEnabled(line)
                    if not line and self:GetText()=="Confirm" then
                        self:SetText("Delete preset")
                    end
                end
                
                local btnLoadFunc = function(self)
                    local _,line = presets:GetSelectedLine()
                    if line then
                        net.Start("qcw_communicate")
                            net.WriteUInt(2,3)
                            net.WriteString(line.n)
                            net.WriteUInt(self._mode,2)
                        net.SendToServer()
                    end
                end
                
                local load1 = vgui.Create("DButton",p)
                load1:SetPos(save:GetX(),save:GetY()+save:GetTall()+4)
                load1:SetSize(356/3-2,24)
                load1:SetText("Load preset")
                load1:SetTooltip("The card/lane data you're playing with will be lost.\nPreset will fully override current data.")
                load1._mode = 0
                load1.DoClick = btnLoadFunc
                load1.Think   = btnThink
                local load2 = vgui.Create("DButton",p)
                load2:SetPos(save:GetX()+356/3+0.5,save:GetY()+save:GetTall()+4)
                load2:SetSize(356/3-2,24)
                load2:SetText("Add cards from preset")
                load2:SetTooltip("Data from this preset will be loaded on top of existing.\nIf two matching cards are found, new data is preferred.")
                load2._mode = 1
                load2.DoClick = btnLoadFunc
                load2.Think   = btnThink
                local load3 = vgui.Create("DButton",p)
                load3:SetPos(save:GetX()+356/3*2+1,save:GetY()+save:GetTall()+4)
                load3:SetSize(356/3-2,24)
                load3:SetText("Add without overriding")
                load3:SetTooltip("Data from this preset will be loaded without overriding existing.\nIf two matching cards are found, new data isn't loaded, keeping the old data.")
                load3._mode = 2
                load3.DoClick = btnLoadFunc
                load3.Think   = btnThink
                local del = vgui.Create("DButton",p)
                del:SetPos(load1:GetX(),load1:GetY()+load1:GetTall()+4)
                del:SetSize(354,24)
                del:SetText("Delete preset")
                function del:DoClick()
                    local _,line = presets:GetSelectedLine()
                    if line then
                        if self:GetText()=="Confirm" then
                            net.Start("qcw_communicate")
                                net.WriteUInt(4,3)
                                net.WriteString(line.n)
                            net.SendToServer()
                            self:SetText("Delete preset")
                        else
                            self:SetText("Confirm")
                        end
                    end
                end
                del.Think   = btnThink
                local label = vgui.Create("DLabel",p)
                label:SetPos(del:GetX(),del:GetY()+del:GetTall()+4)
                label:SetText("Keep in mind that only the data that is currently on server gets saved\ninto a preset. Unsaved changes do not get written into the files.\n\nDefault, unedited cards and lanes DO NOT get saved into the preset.\nIf you save a preset that has mixed default and custom cards, only\ncustom ones will be saved! So when you load that preset, none of the\ndefault cards will be there. Because of this, make sure to press\n'Add cards from preset', and not 'Load preset'.")
                label:SetSize(350,108)
                label:SetTextColor(color_black)
            end
            
            local c2 = cats:Add("Quick actions") do
                local p = vgui.Create("DPanel")
                p:DockPadding(8,8,8,8)
                c2:SetContents(p)
                
                local entry = p:Add("DTextEntry")
                entry:Dock(TOP)
                entry:SetPlaceholderText("Filter")
                entry:SetTall(24)
                entry:InvalidateParent()
                
                local label = vgui.Create("DLabel",p)
                label:Dock(TOP)
                label:SetTall(32)
                label:SetText("Actions below will only apply to cards that fit the filter query.\nE.g. 'combine_' will only affect cards that contain 'combine_' in their name.\nYou can also use lua patterns. If you know what they are, that is!\nIf filter is blank, actions are applied to all cards.")
                label:SetSize(350,64)
                label:SetTextColor(color_black)
                
                local btnQuickAct = function(self)
                    if self:GetText()=="Confirm" then
                        net.Start("qcw_communicate")
                            net.WriteUInt(6,3)
                            net.WriteString(self.mode)
                            net.WriteString(utf8.sub(entry:GetText(),1,32))
                        net.SendToServer()
                        self:SetText(self._t)
                    else
                        self._t = self:GetText()
                        self:SetText("Confirm")
                    end
                end
                
                local b = p:Add("DButton")
                b:Dock(TOP)
                b:SetText("Activate all cards")
                b:DockMargin(0,0,0,4)
                b.DoClick = btnQuickAct
                b.mode = "c1"
                
                b = p:Add("DButton")
                b:Dock(TOP)
                b:SetText("Dectivate all cards")
                b:DockMargin(0,0,0,12)
                b.DoClick = btnQuickAct
                b.mode = "c0"
                
                b = p:Add("DButton")
                b:Dock(TOP)
                b:SetText("Remove all units")
                b:DockMargin(0,0,0,4)
                b.DoClick = btnQuickAct
                b.mode = "runit"
                
                b = p:Add("DButton")
                b:Dock(TOP)
                b:SetText("Remove all buildings")
                b:DockMargin(0,0,0,4)
                b.DoClick = btnQuickAct
                b.mode = "rbuilding"
                
                b = p:Add("DButton")
                b:Dock(TOP)
                b:SetText("Remove all powers")
                b:DockMargin(0,0,0,4)
                b.DoClick = btnQuickAct
                b.mode = "rpower"
                
                b = p:Add("DButton")
                b:Dock(TOP)
                b:SetText("Remove all lanes")
                b:DockMargin(0,0,0,4)
                b.DoClick = btnQuickAct
                b.mode = "l"
            end
            
            local c3 = cats:Add("Permissions") do
                local p = vgui.Create("DPanel")
                p:DockPadding(8,8,8,8)
                c3:SetContents(p)
                
                local players
                
                local auth = vgui.Create("DListView",p)
                auth:SetPos(8,8)
                auth:SetSize(356/2-4,128-8)
                auth:InvalidateParent(true)
                auth:AddColumn("Name")
                auth:AddColumn("Steam ID")
                auth:SetMultiSelect(false)
                function auth:netRefresh()
                    auth:Clear()
                    for sid in pairs(qcwAuthList) do
                        if not idnames[sid] then
                            idnames[sid] = "Loading..."
                            local l = auth:AddLine(idnames[sid],sid)
                            l.sid = sid
                            steamworks.RequestPlayerInfo(util.SteamIDTo64(sid), function(n)
                                idnames[sid] = n
                                if IsValid(l) then
                                    l:SetColumnText(1,n)
                                end
                            end)
                        else
                            local l = auth:AddLine(idnames[sid],sid)
                            l.sid = sid
                        end
                    end
                end
                auth:netRefresh()
                function auth:DoDoubleClick(lid, line)
                    local _,l = players:GetSelectedLine()
                    if l then
                        l:SetSelected(false)
                    end
                    
                    if line.sid then
                        net.Start("qcw_communicate")
                            net.WriteUInt(5,3)
                            net.WriteString(line.sid)
                            net.WriteBool(false)
                        net.SendToServer()
                    end
                end
                qcwNetRefreshables[auth] = 1
                
                players = vgui.Create("DListView",p)
                players:SetPos(8+356/2+2,8)
                players:SetSize(356/2-4,128-8)
                players:InvalidateParent(true)
                players:AddColumn("Name")
                players:AddColumn("Friend")
                players:SetMultiSelect(false)
                players.t = {}
                function players:Think()
                    local needRebuild = false
                    if not needRebuild then
                        for pl in pairs(self.t) do if not IsValid(pl) then self.t[pl] = 0 end end
                        for id,pl in ipairs(player.GetHumans()) do
                            local nick = pl:Nick()
                            if self.t[pl]~=nick then
                                needRebuild = true
                            end
                            self.t[pl] = nick
                        end
                        for pl,v in pairs(self.t) do 
                            if v==0 then
                                self.t[pl] = nil
                                needRebuild = true
                            end
                        end
                    end
                    
                    if needRebuild then
                        self:Clear()
                        for pl in pairs(self.t) do
                            self:AddLine(pl:Nick(),pl==LocalPlayer() and "Maybe?" or (pl:GetFriendStatus() and "Yes" or "No")).pl = pl
                        end
                    end
                end
                function players:DoDoubleClick(lid, line)
                    local _,l = auth:GetSelectedLine()
                    if l then
                        l:SetSelected(false)
                    end
                    
                    if line.pl then
                        net.Start("qcw_communicate")
                            net.WriteUInt(5,3)
                            net.WriteString(line.pl:SteamID())
                            net.WriteBool(true)
                        net.SendToServer()
                    end
                end
                
                local label = vgui.Create("DLabel",p)
                label:SetPos(auth:GetX(),auth:GetY()+auth:GetTall()+4)
                label:SetText("Players on the left-hand list can edit and delete units on this server.\nDouble click any online player to make them authorized.\nDouble click an authorized player to remove their privileges.")
                label:SetSize(350,48)
                label:SetTextColor(color_black)
            end
        end    
        -- }}}
        
        -- Editables {{{
            
            local panels = {}
            local lists  = {}
            
            -- Units {{{
            do
                local p = sheets:Add("DPanel"); p.qcwType = "Unit"
                sheets:AddSheet("Units", p, "icon16/monkey.png",false,false,"Create & edit units to fight with."..(math.random()<0.034 and "\nThey have families. You monster." or ""))
                table.insert(panels,p)
            end
            -- }}}
            
            -- Buildings {{{
            do
                local p = sheets:Add("DPanel"); p.qcwType = "Building"
                sheets:AddSheet("Buildings", p, "icon16/bricks.png",false,false,"Create & edit buildings that provide benefits to units.")
                table.insert(panels,p)
            end
            -- }}}
            
            -- Powers {{{
            do
                local p = sheets:Add("DPanel"); p.qcwType = "Power"
                sheets:AddSheet(math.random()<0.005 and "Powerz" or "Powers", p, "icon16/lightning.png",false,false,"Create & edit powers with immediate effect.")
                table.insert(panels,p)
            end
            -- }}}
            
            -- Lanes {{{
            do
                local p = sheets:Add("DPanel"); p.qcwType = "Lane"
                sheets:AddSheet("Lanes", p, "icon16/map.png",false,false,"Create & edit lanes that you can put units on.")
                table.insert(panels,p)
            end
            -- }}}
            
            -- Locals {{{
                local c1, c2 = Color(255,255,255,150), Color(255,200,200,50)
                local linePaintOver = function(self,w,h)
                    local card  = self.qcwInfo
                    if card.active or self.qcwType=="lane" then
                        local color = color_black
                        if self.qcwType == "card" then
                            if card.type=="unit" then
                                if card.lane=="all" then
                                    color = qcwRainbow
                                else
                                    local lane = qcwLaneTypes[card.lane]
                                    if lane then
                                        color = getLaneColor(lane) or color_black
                                    end
                                end
                            else
                                color = card.type and (card.type=="building" and qcwBuilding or qcwPower) or color_black
                            end
                        else
                            color = getLaneColor(card)
                        end
                        
                        if card.nodeck then
                            surface.SetDrawColor(c2)
                            surface.DrawRect(0,0,w,h)
                        end
                        
                        draw.SimpleTextOutlined("•","ScoreboardDefault",self:GetChildren()[1]:GetWide()-h/2,h/2-2,color,1,1,1,color_black)
                    else
                        surface.SetDrawColor(c1)
                        surface.DrawRect(0,0,w,h)
                    end
                end
                
                local listNetRefresh = function(self)
                    local _,line = self:GetSelectedLine()
                    local info   = line and line.qcwInfo
                    local lclass = info and info.class
                    local ltype  = info and info.type
                    
                    self:Clear()
                    
                    if self.qcwType=="lane" then
                        for class,info in pairs(qcwLaneTypes) do
                            if class~="null" then
                                local l = self:AddLine(tostring(info.name),class)
                                l.PaintOver  = linePaintOver
                                l.qcwInfo = info
                                l.qcwType = "lane"
                                
                                if ltype=="lane" and lclass==class then
                                    self:SelectItem(l)
                                end
                            end
                        end
                    else
                        for class,info in pairs(qcwCards) do
                            if (not info.hidden) and info.type==self.qcwType then
                                local l = self:AddLine(tostring(info.name),class)
                                l.PaintOver  = linePaintOver
                                l.qcwInfo = info
                                l.qcwType = "card"
                                
                                if ltype~="lane" and lclass==class then
                                    self:SelectItem(l)
                                end
                            end
                        end
                    end
                    
                    self:SortByColumn(2)
                end
            -- }}}
            
            -- All panels {{{
            do
            
                -- Carrier networking {{{
                    
                    local cedit = Color(200,50,40)
                    local onEdit = function(self,carrier)
                        if self._tempNoEdit then
                            return
                        end
                        
                        local f = self.SetTextColor or self.SetColor
                        if self.edited then
                            if f then
                                f(self,cedit)
                            else
                                self:SetText("* "..self:GetText():gsub("^%* ",""))
                            end
                        elseif f then
                            f(self,color_black)
                        else
                            self:SetText(self:GetText():gsub("^%* ",""))
                        end
                        
                        carrier.item.edited = false
                        for id,elem in ipairs(carrier.editables) do
                            if elem:getFunc()~=elem.def then
                                carrier.item.edited = true
                                break
                            end
                        end
                    end
                    
                    local setNetworked = function(elem,carrier,item,i,key,valChangeFunc,type)
                        table.insert(carrier.editables, elem)
                        elem.info  = i
                        local info = elem.info
                        
                        elem.item = item
                        elem.key  = key
                        elem.def  = info[key]
                        elem.carrier = carrier
                        elem.type = type
                        
                        if type=="number" then
                            elem[valChangeFunc] = function(self,to)
                                local snap = self.snap or 1
                                to = math.Round(to/snap)*snap
                                if self:GetValue()~=to then
                                    self:SetValue(to)
                                end
                                
                                self.info[key] = to
                                self.edited = self.info[key] ~= self.def
                                onEdit(self,carrier)
                            end
                            elem.setFunc = elem.SetValue
                            elem.getFunc = elem.GetValue
                            
                            elem._tempNoEdit = true
                            elem:SetValue(elem.def)
                            elem._tempNoEdit = false
                            if elem.SetDefaultValue then
                                elem:SetDefaultValue(elem.def)
                            end
                        elseif type=="string" then
                            elem.def = tostring(elem.def or "")
                            if elem.SetUpdateOnType then
                                elem:SetUpdateOnType(true)
                            end
                            elem[valChangeFunc] = function(self,to)
                                to = utf8.sub(to:gsub("[\r\n\t]",""),1,self.limit or 24)
                                if self:GetText()~=to then
                                    local cp = self:GetCaretPos()
                                    self:SetText(to)
                                    self:SetCaretPos(math.Clamp(cp,0,utf8.len(to)))
                                end
                                
                                self.info[key] = to
                                self.edited = self.info[key] ~= self.def
                                onEdit(self,carrier)
                            end
                            elem.setFunc = elem.SetText
                            elem.getFunc = elem.GetText
                            elem._tempNoEdit = true
                            elem:SetText(elem.def)
                            elem._tempNoEdit = false
                        elseif type=="bool" then
                            elem[valChangeFunc] = function(self,to)
                                to = tobool(to)
                                if self:GetChecked()~=to then
                                    self:SetChecked(to)
                                end
                                
                                self.info[key] = to
                                self.edited = self.info[key] ~= self.def
                                onEdit(self,carrier)
                            end
                            elem.setFunc = elem.SetChecked
                            elem.getFunc = elem.GetChecked
                            elem:SetChecked(elem.def)
                        elseif type=="combobox" then
                            elem[valChangeFunc] = function(self,to,text,data)
                                self.info[key] = data
                                
                                if not self._blockEdit then
                                    self.edited = self.info[key] ~= self.def
                                    onEdit(self,carrier)
                                end
                            end
                            elem.setFunc = function(self,to)
                                for i=1,#self.Data do
                                    if self.Data[i]==to then
                                        self:ChooseOptionID(i)
                                        self:SetText(self:GetOptionText(i))
                                        break
                                    end
                                end
                            end
                            elem.getFunc = function(self)
                                self:GetOptionData(self:GetSelectedID())
                            end
                            
                            elem._blockEdit = true
                            elem:setFunc(elem.def)
                            elem._blockEdit = false
                        end
                    end
                    
                    local carrierNetRefresh = function(self)
                        local item, info = self.item, self.item.card
                        local t = info.type=="lane" and qcwLaneTypes or qcwCards
                        if not t[info.class] then
                            local tabs = item.Tab.m_pPropertySheet
                            if #tabs:GetItems()>1 then
                                tabs:CloseTab(item.Tab,true)
                            else
                                closeTab(tabs,item.Tab)
                            end
                        else
                            self.item.card = t[info.class]
                            local svData = t[info.class]
                            for id,editable in ipairs(self.editables) do
                                editable.item.card = svData
                                editable.def  = svData[editable.key]
                                editable.edited = editable.info[editable.key] ~= editable.def
                                if editable.item.saved then
                                    if editable.type == "string" then
                                        editable:setFunc(svData[editable.key] or "")
                                    else
                                        editable:setFunc(svData[editable.key])
                                    end
                                    editable.item.saved = false
                                end
                                onEdit(editable,editable.carrier)
                            end
                        end
                    end
                    
                -- }}}
                
                local prepCarrier = function(p)
                    local item, info = p.item, p.item.temp
                    qcwNetRefreshables[p] = 0
                    p.netRefresh = carrierNetRefresh
                    p.editables  = {}
                    
                    if info.type~="lane" then
                        local c1, c1p = p:Add("Basic"), vgui.Create("DPanel")
                        c1:SetContents(c1p); c1p:DockPadding(16,8,16,8)
                        
                        local cba = c1p:Add("DCheckBoxLabel")
                        cba:Dock(TOP)
                        cba:SetText("Active")
                        cba:SetTooltip("Unit will not appear in game at all if its inactive.")
                        cba:SetDark(true)
                        setNetworked(cba,p,item,info,"active","OnChange","bool")
                        cba:DockMargin(0,0,0,8)
                        
                        local cgd = c1p:Add("DCheckBoxLabel")
                        cgd:SetPos(cba:GetX()+108,8)
                        cgd:SetText("Doesn't generate in decks")
                        cgd:SetTooltip("If checked, this unit will not appear in game normally, and will be only\nobtainable via use of special abilities or other methods.")
                        cgd:SetDark(true)
                        setNetworked(cgd,p,item,info,"nodeck","OnChange","bool")
                        
                        local name = c1p:Add("DTextEntry")
                        name:Dock(TOP)
                        name:SetPlaceholderText("Visible name")
                        name:SetTall(24)
                        name:InvalidateParent()
                        setNetworked(name,p,item,info,"name","OnValueChange","string")
                        
                        if info.type=="unit" then
                            local lane = c1p:Add("DTextEntry")
                            lane:Dock(TOP)
                            lane:SetPlaceholderText("Lane type")
                            lane:SetTall(18)
                            lane:DockMargin(0,4,0,0)
                            lane:InvalidateParent()
                            setNetworked(lane,p,item,info,"lane","OnValueChange","string")
                        end
                        
                        local cost = c1p:Add("DNumSlider")
                        cost:Dock(TOP)
                        cost:SetText("MP Cost")
                        cost:SetDecimals(0)
                        cost:SetMinMax(1,20)
                        cost:SetDark(true)
                        setNetworked(cost,p,item,info,"cost","OnValueChanged","number")
                        local desc = c1p:Add("DTextEntry")
                        desc:SetMultiline(true)
                        desc:SetPaintBackground(false)
                        desc:Dock(TOP)
                        desc:SetTall(48)
                        function desc:AllowInput() return true end
                        function desc:Think()
                            local t = mulDescs[getMul(cost:GetValue())]
                            desc:SetText(t.base..t[info.type])
                        end
                        
                        if info.type~="power" then
                            if info.type=="unit" then
                                local atk = c1p:Add("DNumSlider")
                                atk:Dock(TOP)
                                atk:SetText("ATK")
                                atk:SetDecimals(0)
                                atk:SetMinMax(0,25)
                                atk:SetDark(true)
                                setNetworked(atk,p,item,info,"atk","OnValueChanged","number")
                                
                                local hp = c1p:Add("DNumSlider")
                                hp:Dock(TOP)
                                hp:SetText("HP")
                                hp:SetDecimals(0)
                                hp:SetMinMax(1,50)
                                hp:SetDark(true)
                                setNetworked(hp,p,item,info,"hp","OnValueChanged","number")
                                
                                local arm = c1p:Add("DNumSlider")
                                arm:Dock(TOP)
                                arm:SetText("Armor")
                                arm:SetDecimals(0)
                                arm:SetMinMax(0,15)
                                arm:SetDark(true)
                                arm:SetTooltip("Incoming damage will be reduced by this amount. Can't decrease below 1.")
                                setNetworked(arm,p,item,info,"armor","OnValueChanged","number")
                            end
                            
                            local c2, c2p = p:Add("Appearance"), vgui.Create("DPanel")
                            c2:SetContents(c2p)
                            
                            util.PrecacheModel(info.mdl)
                            
                            local mdl = vgui.Create("DModelPanel", c2p)
                            mdl.info = info
                            mdl:SetPos(16+221,8)
                            mdl:SetSize(120,162)
                            mdl:SetAnimated(false)
                            mdl:SetModel(info.mdl)
                            function mdl:PaintOver(w,h)
                                surface.SetDrawColor(0,0,0,75)
                                surface.DrawOutlinedRect(0,0,w,h,2)
                            end
                            function mdl:PreDrawModel(ent)
                                local card = self.info
                                ent.validModel = CurTime()%2<1 and card.mdlAlt or card.mdl
                                if ent:GetModel()~=ent.validModel then
                                    ent:SetModel(ent.validModel)
                                end
                                ent:SetMaterial(card.material)
                                ent:SetSequence(tonumber(card.mdlSeq) or (isstring(card.mdlSeq) and #card.mdlSeq>0 and card.mdlSeq) or 1)
                                ent:SetModelScale(0.5*(card.mdlScale or 1))
                                ent:SetAngles(Angle(0,(card.mdlYaw or 0)+15+(CurTime()*360*(card.spinning or 0)),0))
                                ent:SetPos(Vector(0,0,(card.elev or 0)*6+(tobool(card.float) and math.sin(CurTime()*5) or 0)-12))
                                mdl:SetLookAt(Vector(0,0,(card.elev or 0)*4))
                                mdl:SetFOV(30)
                                
                                render.SetColorModulation(card.cr or 1, card.cg or 1, card.cb or 1)
                                render.SetBlend(card.ca or 1)
                            end
                            
                            c2p:DockPadding(16,8+24+4,16,8)
                            
                            local mpath = c2p:Add("DTextEntry")
                            mpath:SetPos(16,8)
                            mpath:SetSize(128,24)
                            mpath:SetPlaceholderText("Path to model")
                            mpath:SetTooltip("Path to the model of this unit.")
                            mpath:InvalidateParent(true)
                            mpath:DockMargin(0,0,120+8,4)
                            mpath.limit = 128
                            setNetworked(mpath,p,item,info,"mdl","OnValueChange","string")
                            local mpath2 = c2p:Add("DTextEntry")
                            mpath2:SetPos(mpath:GetX()+mpath:GetWide()+4,mpath:GetY())
                            mpath2:SetSize(81,24)
                            mpath2:SetPlaceholderText("Alt. Model")
                            mpath2:SetTooltip("This model will be used if primary model isn't found.\nFor example if your model uses assets of another game (CSS, EP2, etc)\nthen not everyone will be able to see it. For compatibility, provide\nan alternative model here.")
                            mpath2:InvalidateParent()
                            mpath2:DockMargin(0,0,120+8,4)
                            mpath2.limit = 128
                            setNetworked(mpath2,p,item,info,"mdlAlt","OnValueChange","string")
                            
                            local mat = c2p:Add("DTextEntry")
                            mat:Dock(TOP)
                            mat:SetTall(18)
                            mat:SetPlaceholderText("Material")
                            mat:InvalidateParent()
                            mat:SetTooltip("Path to material. Leave blank for default material.")
                            mat:DockMargin(0,0,120+8,4)
                            mat.limit = 128
                            setNetworked(mat,p,item,info,"material","OnValueChange","string")
                            
                            local an = c2p:Add("DTextEntry")
                            an:Dock(TOP)
                            an:SetTall(18)
                            an:SetPlaceholderText("Animation (sequence ID or name)")
                            an:InvalidateParent()
                            an:SetTooltip("Animation ID. It can be a number or a name.")
                            an:DockMargin(0,0,120+8,4)
                            an.limit = 128
                            setNetworked(an,p,item,info,"mdlSeq","OnValueChange","string")
                            
                            local yaw = c2p:Add("DNumSlider")
                            yaw:Dock(TOP)
                            yaw:SetText("Rotation")
                            yaw:SetDecimals(0)
                            yaw:SetMinMax(-180,180)
                            yaw:SetDark(true)
                            yaw:DockMargin(0,0,120+8,0)
                            yaw.snap = 15
                            setNetworked(yaw,p,item,info,"mdlYaw","OnValueChanged","number")
                            
                            local scale = c2p:Add("DNumSlider")
                            scale:Dock(TOP)
                            scale:SetText("Scale")
                            scale:SetDecimals(2)
                            scale:SetMinMax(0.05,5)
                            scale:SetDark(true)
                            scale:DockMargin(0,0,120+8,0)
                            scale.snap = 0.05
                            setNetworked(scale,p,item,info,"mdlScale","OnValueChanged","number")
                            
                            local elev = c2p:Add("DNumSlider")
                            elev:Dock(TOP)
                            elev:SetText("Elevation")
                            elev:SetDecimals(0)
                            elev:SetMinMax(-32,32)
                            elev:DockMargin(0,0,120+8,8)
                            elev:SetDark(true)
                            setNetworked(elev,p,item,info,"elev","OnValueChanged","number")
                            
                            local cols = { Color(255,0,0), Color(0,255,0), Color(0,0,255), color_white }
                            local n = {"Red","Green","Blue","Opacity"}
                            for id,short in ipairs {"cr","cg","cb","ca"} do
                                local c = c2p:Add("DNumSlider")
                                c:Dock(TOP)
                                c:SetTall(18)
                                c:DockMargin(0,0,0,2)
                                c:SetText(n[id])
                                c:SetDecimals(1)
                                c:SetMinMax(0,id==4 and 1 or 5)
                                c:SetDark(true)
                                c.snap = 0.1
                                function c.Slider.Knob:Paint(w,h)
                                    draw.SimpleTextOutlined("⛊","QCWDesc",w/2,h/2,cols[id],1,1,1,color_black)
                                end
                                setNetworked(c,p,item,info,short,"OnValueChanged","number")
                            end
                            
                            local spin = c2p:Add("DNumSlider")
                            spin:Dock(TOP)
                            spin:SetText("Spinning")
                            spin:SetDecimals(2)
                            spin:SetMinMax(-5,5)
                            spin:DockMargin(0,0,0,4)
                            spin:SetDark(true)
                            spin.snap = 0.05
                            setNetworked(spin,p,item,info,"spinning","OnValueChanged","number")
                            
                            local float = c2p:Add("DCheckBoxLabel")
                            float:Dock(TOP)
                            float:SetText("Flying animation")
                            float:SetDark(true)
                            setNetworked(float,p,item,info,"float","OnChange","bool")
                                
                            if info.type=="unit" then
                                local c3, c3p = p:Add("Accuracy"), vgui.Create("DPanel")
                                c3:SetContents(c3p); c3p:DockPadding(16,8,16,8)
                                
                                local paintInfo = function(self,w,h)
                                    draw.SimpleText(self.text,"ScoreboardDefault",4,4,color_black)
                                    if self.miss and self.crit then
                                        local miss, crit = 
                                            math.Clamp(math.floor(0.2*self.miss:GetValue()*100)/100,0,1), 
                                            math.Clamp(math.floor(0.1*self.crit:GetValue()*100)/100,0,1)
                                        crit = math.Clamp(crit,0,1-miss)
                                        
                                        local bx,by,bw,bh = 0,30,w-0,h-34
                                        surface.SetDrawColor(0,0,0)
                                        surface.DrawRect(bx,by,bw,bh)
                                        
                                        bx,by,bw,bh = bx+2,by+2,bw-4,bh-4
                                        surface.SetDrawColor(63, 171, 54)
                                        surface.DrawRect(bx,by,bw,bh)
                                        surface.SetDrawColor(157, 42, 42)
                                        local xp1 = bx+bw*(1-miss)
                                        surface.DrawRect(xp1,by,math.ceil(bw*miss),bh)
                                        surface.SetDrawColor(51, 193, 255)
                                        if bw*miss>=18 then
                                            draw.SimpleTextOutlined((miss*100).."%","DermaDefault",xp1+bw*miss*0.5,by+bh/2,color_white,1,1,1,color_black)
                                        end
                                        local xp2 = xp1 - bw*crit
                                        surface.DrawRect(xp2,by,math.ceil(bw*crit),bh)
                                        surface.SetDrawColor(0,0,0)
                                        surface.DrawRect(xp1-1,by,2,bh)
                                        surface.DrawRect(xp2-1,by,2,bh)
                                        if bw*crit>=18 then
                                            draw.SimpleTextOutlined((crit*100).."%","DermaDefault",xp2+bw*crit*0.5,by+bh/2,color_white,1,1,1,color_black)
                                        end
                                        
                                        if (1-crit-miss)*bw>=18 then
                                            draw.SimpleTextOutlined(((1-crit-miss)*100).."%","DermaDefault",bw*(1-crit-miss)*0.5,by+bh/2,color_white,1,1,1,color_black)
                                        end
                                    end
                                end
                                
                                for i=1,2 do
                                    local ip = c3p:Add("DPanel")
                                    ip:Dock(TOP)
                                    ip:SetTall(58)
                                    ip.Paint = paintInfo  
                                    ip.text  = i==1 and "Unit's stats VS enemies:" or "Enemy stats VS this unit:"
                                    
                                    for j=1,2 do
                                        local what = (j==1 and "Miss" or "Crit")
                                        
                                        local m = c3p:Add("DNumSlider")
                                        m:Dock(TOP)
                                        m:SetTall(18)
                                        m:DockMargin(0,2,0,2)
                                        m:SetText(what.." Chance Multiplier")
                                        m:SetDecimals(2)
                                        m:SetMinMax(0,j==1 and 3 or 6)
                                        m:SetDark(true)
                                        m.snap = 0.01
                                        ip[j==1 and "miss" or "crit"] = m
                                        
                                        setNetworked(m,p,item,info,
                                            (i==1 and "s" or "e") .. what .."Mul",
                                        "OnValueChanged","number")
                                    end
                                end
                            end
                        end
                        
                        local c, cp = p:Add("Special"), vgui.Create("DPanel")
                        c:SetContents(cp); cp:DockPadding(16,8,16,8)
                        
                        local order = {"special","specialOnce","specialKill","specialDeath"}
                        local names = {
                            special = info.type=="building" and "Passive Effect" or (info.type=="unit" and "Special Ability" or "Effect"),
                            specialOnce = "Effect on Unit",
                            specialDeath = info.type=="building" and "Effect on Unit Death" or "Effect on Death",
                            specialKill = info.type=="building" and "Effect on Unit Kill" or "Effect on Kill",
                        }
                        local tooltips = {
                            special = info.type=="building" and "Effect that occurs on the start of your every turn." or (info.type=="unit" and "Unit's special ability effect, price, activation mode, etc." or "Modify power's effect."),
                            specialOnce = "This effect happens when you place the building alongside a unit, or an unit gets placed on the same lane as this building.\nEither way, it doesn't trigger more than once per unit, and it DOESN'T trigger if the building was placed on an empty lane.",
                            specialDeath = info.type=="building" and "This effect is triggered when unit on the same lane with the building dies." or "This effect occurs on unit death.",
                            specialKill = info.type=="building" and "This effect is triggered when unit on the same lane with the building kills an enemy unit (via normal means)." or "This effect occurs when this unit kills an enemy unit via normal means."
                        }
                        
                        local desc = cp:Add("DTextEntry")
                        desc:Dock(TOP)
                        desc:SetPlaceholderText("Special Ability Description")
                        desc:SetTall(32)
                        desc:InvalidateParent()
                        desc:DockMargin(0,0,0,4)
                        desc.limit = 100
                        desc:SetMultiline(true)
                        setNetworked(desc,p,item,info,"sdesc","OnValueChange","string")
                        
                        if info.type == "power" then
                            order[3] = nil
                            order[4] = nil
                            order[2] = nil
                        elseif info.type == "unit" then
                            table.remove(order,2)
                            
                            local cost = cp:Add("DNumSlider")
                            cost:Dock(TOP)
                            cost:SetText("MP Cost")
                            cost:SetDecimals(0)
                            cost:SetMinMax(0,10)
                            cost:SetDark(true)
                            cost.snap = 1
                            setNetworked(cost,p,item,info,"scost","OnValueChanged","number")
                            
                            local uses = cp:Add("DNumSlider")
                            uses:Dock(TOP)
                            uses:SetText("Max uses")
                            uses:SetDecimals(0)
                            uses:SetMinMax(1,10)
                            uses:SetDark(true)
                            uses.snap = 1
                            setNetworked(uses,p,item,info,"suses","OnValueChanged","number")
                            
                            local pick = cp:Add("DNumSlider")
                            pick:Dock(TOP)
                            pick:SetText("Activation Mode")
                            pick:SetDecimals(0)
                            pick:SetMinMax(0,2)
                            pick:SetDark(true)
                            pick.snap = 1
                            setNetworked(pick,p,item,info,"spick","OnValueChanged","number")
                            local desc = cp:Add("DTextEntry")
                            desc:SetMultiline(true)
                            desc:SetPaintBackground(false)
                            desc:Dock(TOP)
                            desc:SetTall(24)
                            function desc:AllowInput() return true end
                            function desc:Think()
                                local t = pickDescs[pick:GetValue()]
                                desc:SetText(t)
                            end
                            
                            local cond = cp:Add("DComboBox")
                            cond:Dock(TOP)
                            cond:SetTooltip("Condition for activating the ability")
                            cond:AddChoice("No condition (trigger anytime)","C_Always")
                            cond:AddSpacer()
                            cond:AddChoice("An enemy has to be in front of this unit","C_EnemyFront")
                            cond:AddChoice("Your own unit has to be selected","C_AllySel")
                            cond:AddChoice("Select any of your units, except this one","C_AllySelNotSelf")
                            cond:AddSpacer()
                            cond:AddChoice("Your lane has a building","C_AllyBuilding")
                            cond:AddChoice("Enemy lane has a building","C_EnemyBuilding")
                            cond:AddSpacer()
                            cond:AddChoice("The lane is empty on your side","C_AllyEmptyLane")
                            cond:AddChoice("The lane is empty on enemy side","C_EnemyEmptyLane")
                            cond:AddChoice("Lane is empty on both sides","C_EmptyLane")
                            cond:DockMargin(0,0,0,16)
                            cond:SetSortItems(false)
                            setNetworked(cond,p,item,info,"specialCheck","OnSelect","combobox")
                        end
                        
                        local pover = function(b,w,h)
                            if b.info[b.type] then
                                surface.SetDrawColor(100,150,255)
                                surface.DrawOutlinedRect(2,2,w-4,h-4,2)
                            else
                                surface.SetDrawColor(255,255,255,20)
                                surface.DrawRect(2,2,w-4,h-4,2)
                            end
                        end
                        
                        for i,t in ipairs(order) do
                            local b = cp:Add("DButton")
                            b:Dock(TOP)
                            b:SetTall(24)
                            b:DockMargin(0,0,0,4)
                            b:SetText("Edit "..names[t])
                            b.type = t
                            b.info = info
                            b:SetTooltip(tooltips[t])
                            b.DoClick = openAbilEditor
                            b.PaintOver = pover
                            b.item = item
                        end
                    else
                        local c, cp = p:Add("Lane properties"), vgui.Create("DPanel")
                        c:SetContents(cp); cp:DockPadding(16,8,16,8)
                        
                        local name = cp:Add("DTextEntry")
                        name:Dock(TOP)
                        name:SetPlaceholderText("Visible lane name")
                        name:SetTall(24)
                        name:InvalidateParent()
                        name:DockMargin(0,0,0,8)
                        setNetworked(name,p,item,info,"name","OnValueChange","string")
                        
                        local desc = cp:Add("DTextEntry")
                        desc:Dock(TOP)
                        desc:SetPlaceholderText("Description")
                        desc:SetTall(64)
                        desc:InvalidateParent()
                        desc:DockMargin(0,0,0,8)
                        desc.limit = 250
                        desc:SetMultiline(true)
                        setNetworked(desc,p,item,info,"desc","OnValueChange","string")
                        
                        local vis = cp:Add("DPanel")
                        vis:Dock(TOP)
                        vis:SetTall(32)
                        vis:DockMargin(0,0,0,4)
                        vis:SetBackgroundColor(Color(0,0,0))
                        vis:SetTooltip(false)
                        
                        local cols = { Color(255,0,0), Color(0,255,0), Color(0,0,255) }
                        local n = {"Red","Green","Blue"}
                        for id,shorter in ipairs {"r","g","b"} do
                            local c = cp:Add("DNumSlider")
                            c:Dock(TOP)
                            c:SetTall(18)
                            c:DockMargin(0,0,0,2)
                            c:SetText(n[id])
                            c:SetDecimals(0)
                            c:SetMinMax(0,255)
                            c:SetDark(true)
                            function c.Slider.Knob:Paint(w,h)
                                vis:GetBackgroundColor()[shorter] = c:GetValue()
                                draw.SimpleTextOutlined("⛊","QCWDesc",w/2,h/2,cols[id],1,1,1,color_black)
                            end
                            setNetworked(c,p,item,info,"c"..shorter,"OnValueChanged","number")
                        end
                    end
                end
                
                local newClick = function(self)
                    local l = self.l
                    local cname = utf8.sub(self.entry:GetText():gsub(".",textValidator):lower(),1,16)
                    if cname == self.entry:GetText() then
                        if #cname>0 then
                            if (l.qcwType=="lane" and qcwLaneTypes or qcwCards)[cname] then
                                notification.AddLegacy("[QCW] "..(l.qcwType=="lane" and "Lane" or "Card").." with this class exists already!",1,3)
                            else
                                if l.qcwType == "lane" then
                                    net.Start("qcw_communicate")
                                        net.WriteUInt(1,3)
                                        net.WriteBool(true)
                                        net.WriteBool(false)
                                        net.WriteString(cname)
                                        net.WriteTable {
                                            name = "New lane"
                                        }
                                    net.SendToServer()
                                else
                                    net.Start("qcw_communicate")
                                        net.WriteUInt(1,3)
                                        net.WriteBool(true)
                                        net.WriteBool(true)
                                        net.WriteString(cname)
                                        net.WriteTable {
                                            name = "New "..l.qcwType,
                                            type = l.qcwType
                                        }
                                    net.SendToServer()
                                end
                                
                                timer.Simple(0.12,function()
                                    local sb = l:GetChildren()[4]
                                    if IsValid(l) then
                                        for id,line in ipairs(l:GetLines()) do
                                            if line.qcwInfo and line.qcwInfo.class==cname then
                                                l:SelectItem(line)
                                                if IsValid(sb) then
                                                    local sorted = {}
                                                    for id,line in ipairs(l:GetLines()) do
                                                        if line.qcwInfo then
                                                            table.insert(sorted,line.qcwInfo.class)
                                                        end
                                                    end
                                                    table.sort(sorted)
                                                    
                                                    local pos = 0
                                                    for i=1,#sorted do
                                                        if sorted[i]==cname then
                                                            pos = i
                                                            break
                                                        end
                                                    end
                                                    
                                                    local lc = #l:GetLines()
                                                    sb:AnimateTo(math.Remap(pos,1,lc,0,math.max(0,lc-20))*16-8, 0.12)
                                                end
                                                break
                                            end
                                        end
                                    end
                                end)
                                
                                self.entry:SetText("")
                            end
                        else
                            notification.AddLegacy("[QCW] Blank name",1,4)
                        end
                    else
                        notification.AddLegacy("[QCW] Invalid characters in the class name... somehow?",1,4)
                    end
                end
                
                local entryChange = function(self,to)
                    local cor = utf8.sub(self:GetText():gsub(".",textValidator):lower(),1,16)
                    if cor~=to then
                        local cp = self:GetCaretPos()
                        self:SetText(cor)
                        self:SetCaretPos(math.Clamp(cp,0,utf8.len(cor)))
                    end
                end
                
                local cediting = Color(255,60,55)
                local rowSelect = function(self,lid,line)
                    local card = line.qcwInfo
                    if card then
                        local tabs = self.tabs
                        local sb   = tabs:GetChildren()[1]
                        
                        local found = false
                        for id,item in ipairs(tabs:GetItems()) do
                            if item.Name == card.class then
                                tabs:SetActiveTab(item.Tab)
                                sb:ScrollToChild(item.Tab)
                                found = item
                            end
                        end
                        
                        if not found then
                            local cp = vgui.Create("DCategoryList")
                            local item  = tabs:AddSheet(card.class,cp)
                            item.card   = card
                            item.temp   = table.Copy(card)
                            item.edited = false
                            item.Panel.item = item
                            item.Tab  .item = item
                            local old = item.Tab.Think
                            item.Tab.Think = function(self)
                                old(self)
                                
                                local b = self.item.edited
                                if self._e ~= b then
                                    self._e = b
                                    if b then
                                        tabs.editing = tabs.editing + 1
                                        self:SetTextColor(cediting)
                                        item.Name = self:GetText()
                                    else
                                        tabs.editing = tabs.editing - 1
                                        self:SetTextColor(color_white)
                                        item.Name = self:GetText()
                                    end
                                end
                            end
                            
                            prepCarrier(cp)
                            
                            tabs:SetActiveTab(item.Tab)
                            sb:ScrollToChild(item.Tab)
                            found = item
                        end
                        
                        for id,item in ipairs(tabs:GetItems()) do
                            if item~=found and not item.edited then
                                tabs:CloseTab(item.Tab,true)
                            end
                        end
                    end
                end
                
                for id,panel in ipairs(panels) do
                    -- List {{{
                        local l = panel:Add("DListView")
                        lists[id] = l
                        l.qcwType = panel.qcwType:lower()
                        
                        l:AddColumn(panel.qcwType)
                        l:AddColumn("Class")
                        l:SetPos(8,8)
                        l:SetSize(196,385)
                        l:SetMultiSelect(false)
                        l.OnRowSelected = rowSelect
                        l.netRefresh = listNetRefresh
                        
                        local new = panel:Add("DButton")
                        new:SetText("New")
                        new:SetPos(l:GetWide()-64+8,8+l:GetTall()+4)
                        new:SetSize(64,409-l:GetTall())
                        new.DoClick = newClick
                        new.l = l
                        
                        entry = panel:Add("DTextEntry")
                        entry:SetPlaceholderText("New class name")
                        entry:SetPos(8,new:GetY())
                        entry:SetSize(new:GetX()-l:GetX()-4,new:GetTall())
                        entry:SetUpdateOnType(true)
                        entry.OnValueChange = entryChange
                        new.entry = entry
                        
                        qcwNetRefreshables[l] = 0
                        listNetRefresh(l)
                    -- }}}
                    
                    -- Tabs {{{
                        local tabs = panel:Add("DPropertySheet")
                        tabs.editing = 0
                        tabs.list = l
                        l.tabs = tabs
                        
                        tabs:SetPos(8+196+4,8)
                        tabs:SetSize(408,385)
                        
                        local btnThink = function(self)
                            local mode, tab = self.mode, tabs:GetActiveTab()
                            if mode==0 then
                                self:SetEnabled(tab and tab.item.edited)
                            elseif mode==1 or mode==4 then
                                self:SetEnabled(tab)
                            elseif mode==2 then
                                local found = false
                                for id,item in ipairs(tabs:GetItems()) do
                                    if item.edited then
                                        found = true
                                        break
                                    end
                                end
                                self:SetEnabled(found)
                            elseif mode==3 then
                                self:SetEnabled(#tabs:GetItems()>=1)
                            end
                        end
                        
                        local btnClick = function(self)
                            local mode, tab = self.mode, tabs:GetActiveTab()
                            local card = tab.item.card
                            
                            if mode==0 then
                                tab.item.saved = true
                                net.Start("qcw_communicate")
                                    net.WriteUInt(1,3)
                                    net.WriteBool(true)
                                    net.WriteBool(l.qcwType~="lane")
                                    net.WriteString(tab.item.card.class)
                                    net.WriteTable(tab.item.temp)
                                net.SendToServer()
                            elseif mode==1 then
                                local n = #tabs:GetItems()
                                if n>1 then
                                    tabs:CloseTab(tab,true)
                                else
                                    closeTab(tabs,tab)
                                end
                            elseif mode==2 then
                                for id,item in ipairs(tabs:GetItems()) do
                                    if item.edited and item.card then
                                        local bool, data, class = l.qcwType~="lane", item.temp, item.card.class
                                        timer.Simple(0.15*id,function()
                                            if data and class then
                                                if IsValid(tab) then
                                                    tab.item.saved = true
                                                    tab.item.edited = false
                                                end
                                                
                                                net.Start("qcw_communicate")
                                                    net.WriteUInt(1,3)
                                                    net.WriteBool(true)
                                                    net.WriteBool(bool)
                                                    net.WriteString(class)
                                                    net.WriteTable(data)
                                                net.SendToServer()
                                            end
                                        end)
                                    end
                                end
                            elseif mode==3 then
                                local items = tabs:GetItems()
                                for id=#items,1,-1 do
                                    local item = items[id]
                                    if id==1 then
                                        closeTab(tabs,item.Tab)
                                    else
                                        tabs:CloseTab(item.Tab,true)
                                    end
                                end
                            elseif mode==4 then
                                if self:GetText()=="Confirm" then
                                    net.Start("qcw_communicate")
                                        net.WriteUInt(1,3)
                                        net.WriteBool(false)
                                        net.WriteBool(l.qcwType~="lane")
                                        net.WriteString(tab.item.card.class)
                                        net.WriteTable {}
                                    net.SendToServer()
                                    self:SetText("Remove")
                                else
                                    self:SetText("Confirm")
                                end
                            end
                        end
                        
                        local save = panel:Add("DButton")
                        save:SetText("Save")
                        save:SetPos(tabs:GetX(),tabs:GetY()+385+4)
                        save:SetSize(408/5,24)
                        save.DoClick = btnClick
                        save.Think   = btnThink
                        save.mode    = 0
                        local close = panel:Add("DButton")
                        close:SetText("Close")
                        close:SetPos(tabs:GetX()+408/5,tabs:GetY()+385+4)
                        close:SetSize(408/5,24)
                        close.DoClick = btnClick
                        close.Think   = btnThink
                        close.mode    = 1
                        local savea = panel:Add("DButton")
                        savea:SetText("Save All")
                        savea:SetPos(tabs:GetX()+408/5*2,tabs:GetY()+385+4)
                        savea:SetSize(408/5,24)
                        savea.DoClick = btnClick
                        savea.Think   = btnThink
                        savea.mode    = 2
                        local closea = panel:Add("DButton")
                        closea:SetText("Close All")
                        closea:SetPos(tabs:GetX()+408/5*3,tabs:GetY()+385+4)
                        closea:SetSize(408/5,24)
                        closea.DoClick = btnClick
                        closea.Think   = btnThink
                        closea.mode    = 3
                        local remove = panel:Add("DButton")
                        remove:SetText("Remove")
                        remove:SetPos(tabs:GetX()+408/5*4,tabs:GetY()+385+4)
                        remove:SetSize(408/5,24)
                        remove.DoClick = btnClick
                        remove.Think   = btnThink
                        remove.mode    = 4
                    -- }}}
                end
            end
            -- }}}
            
        -- }}}
    end

-- // }}}

-- // CVars & ToolMenu {{{

    hook.Add("AddToolMenuCategories", "qcwAddToolMenuCategories", function()
        spawnmenu.AddToolCategory("Utilities", "QCardWars", "QCardWars")
    end)

    hook.Add("PopulateToolMenu", "qcwPopulateToolMenu", function()
        spawnmenu.AddToolMenuOption("Utilities", "QCardWars", "QCardWarsMenu", "Open Menu", "qcw_menu")
    end)

    concommand.Add("qcw_menu", qcwOpenMenu)

-- // }}}
    
-- // Net {{{

    local lastRefreshes = {}
    qcwNetRefreshables  = {}
    function qcwNetRefresh(id)
        local fr = FrameNumber()
        for el,pr in pairs(qcwNetRefreshables) do
            if IsValid(el) and el.netRefresh then
                if pr==id or pr==-1 and (lastRefreshes[el]~=fr) then
                    el:netRefresh()
                    lastRefreshes[el] = fr
                end
            else
                lastRefreshes[el] = nil
                qcwNetRefreshables[el] = nil
            end
        end
    end

    local lastSoundTime = 0
    net.Receive("qcw_communicate", function(len, ply)
        local msgType = net.ReadUInt(3)
        if msgType == 0 then 
            -- // Receiving unit and lane data
            local mode = net.ReadUInt(2)
            if mode==0 then
                table.Empty(qcwCards)
            end
            if mode~=2 then
                for k,v in pairs(net.ReadTable()) do
                    qcwCards[k] = v
                end
            else
                qcwLaneTypes = net.ReadTable()
                qcwNetRefresh(0)
            end
        elseif msgType == 1 then
            -- // Server edit response
            notification.AddLegacy(net.ReadString(),3,4)
            if CurTime()-lastSoundTime>0.1 then
                surface.PlaySound("garrysmod/content_downloaded.wav")
                lastSoundTime = CurTime()
            end
            qcwNetRefresh(0,false)
        elseif msgType == 2 then
            -- // Receiving auth list
            qcwAuthList = net.ReadTable()
            qcwNetRefresh(1)
        elseif msgType == 3 then
            -- // Updating valid lanes
            local desk = net.ReadEntity()
            local lanesValid = net.ReadTable()
            desk.lanesValid = lanesValid
        end
    end)

-- }}}
