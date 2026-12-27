-- oink.industries
-- lua source: addons/floridarp_discord_welcome/lua/autorun/floridarp_discord_welcome.lua
-- Florida RP : invitation Discord à la connexion, sans ouverture forcée du navigateur.
local URL = "https://discord.gg/TbJT5NUXhp"
local DELAY = 5 -- secondes après le chargement du joueur
local ID = "FloridaRP_DiscordWelcome"
local NET = ID .. "_Open"

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(NET)
    hook.Add("PlayerSay", ID .. "_Chat", function(ply, message)
        local text = string.lower(string.Trim(message))
        if text ~= "!discord" and text ~= "/discord" then return end
        if not IsValid(ply) or not ply:IsPlayer() then return "" end
        net.Start(NET)
        net.Send(ply)
        return ""
    end)
    print("[FloridaRP Discord] Invitation active : " .. URL)
    return
end

local frame
local shown = false
local scheduled = false

local C = {
    bg=Color(17,26,38), header=Color(25,41,60), text=Color(241,246,251),
    muted=Color(166,187,209), discord=Color(79,92,226),
    discordHover=Color(96,111,250), secondary=Color(34,54,76),
    secondaryHover=Color(44,68,94), line=Color(52,73,97)
}

surface.CreateFont(ID .. "_Title", {font="Roboto",size=29,weight=750,extended=true})
surface.CreateFont(ID .. "_Sub", {font="Roboto",size=18,weight=500,extended=true})
surface.CreateFont(ID .. "_Button", {font="Roboto",size=18,weight=700,extended=true})
surface.CreateFont(ID .. "_Small", {font="Roboto",size=15,weight=500,extended=true})

local function openWelcome()
    if IsValid(frame) then frame:MakePopup() return end
    shown = true
    frame = vgui.Create("DFrame")
    local w,h=math.min(590,ScrW()-30),math.min(360,ScrH()-30)
    frame:SetSize(w,h)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    frame:SetSizable(false)
    frame:SetDeleteOnClose(true)
    frame:MakePopup()
    local current = frame
    frame.Paint=function(self,width,height)
        draw.RoundedBox(12,0,0,width,height,C.bg)
        draw.RoundedBoxEx(12,0,0,width,96,C.header,true,true,false,false)
        draw.SimpleText("FLORIDA RP",ID.."_Small",22,20,C.muted,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        draw.SimpleText("Bienvenue sur Florida RP !",ID.."_Title",22,55,C.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        surface.SetDrawColor(C.line)
        surface.DrawLine(0,95,width,95)
    end
    frame.OnKeyCodePressed=function(self,key)
        if key==KEY_ESCAPE then self:Close() end
    end

    local subtitle=vgui.Create("DLabel",frame)
    subtitle:SetPos(22,108)
    subtitle:SetSize(w-44,64)
    subtitle:SetFont(ID.."_Sub")
    subtitle:SetTextColor(C.text)
    subtitle:SetWrap(true)
    subtitle:SetText("Rejoins notre Discord pour retrouver la communauté, les annonces du serveur et contacter le staff.")

    local link=vgui.Create("DTextEntry",frame)
    link:SetPos(22,180)
    link:SetSize(w-44,34)
    link:SetFont(ID.."_Small")
    link:SetText(URL)
    link:SetEditable(false)

    local function button(text,x,y,width,height,primary,action)
        local b=vgui.Create("DButton",current)
        b:SetPos(x,y)
        b:SetSize(width,height)
        b:SetText(text)
        b:SetFont(ID.."_Button")
        b:SetTextColor(C.text)
        b.Paint=function(self,bw,bh)
            local col=primary and (self:IsHovered() and C.discordHover or C.discord)
                or (self:IsHovered() and C.secondaryHover or C.secondary)
            draw.RoundedBox(7,0,0,bw,bh,col)
        end
        b.DoClick=action
        return b
    end

    button("Rejoindre le Discord",22,228,w-44,48,true,function()
        gui.OpenURL(URL) -- clic volontaire : le jeu peut demander une confirmation.
    end)
    local half=math.floor((w-54)/2)
    local copy
    copy=button("Copier le lien",22,286,half,42,false,function()
        SetClipboardText(URL)
        copy:SetText("Lien copié !")
        timer.Simple(2,function()
            if IsValid(copy) then copy:SetText("Copier le lien") end
        end)
    end)
    button("Continuer à jouer",32+half,286,w-54-half,42,false,function()
        if IsValid(current) then current:Close() end
    end)
end

-- Le client déclenche l'accueil après que LocalPlayer soit disponible.
-- Pas de relance à chaque mort, job ou spawn.
local function scheduleWelcome()
    if scheduled or shown then return end
    scheduled=true
    timer.Create(ID.."_Delay",DELAY,1,function()
        if shown then return end
        local focusWait = 0
        timer.Create(ID.."_WaitForGame",1,0,function()
            if shown then timer.Remove(ID.."_WaitForGame") return end
            if not IsValid(LocalPlayer()) or gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
            -- Éviter de couvrir le MOTD / une autre fenêtre d'accueil qui attend une saisie.
            local focus=vgui.GetKeyboardFocus()
            if IsValid(focus) and focus:IsVisible() and focusWait < 15 then
                focusWait=focusWait+1
                return
            end
            timer.Remove(ID.."_WaitForGame")
            openWelcome()
        end)
    end)
end
hook.Add("InitPostEntity",ID.."_Initial",scheduleWelcome)
net.Receive(NET,openWelcome)
concommand.Add("floridarp_discord",openWelcome)

