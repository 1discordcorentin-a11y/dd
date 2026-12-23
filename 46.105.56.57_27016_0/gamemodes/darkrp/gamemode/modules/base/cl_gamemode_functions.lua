-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/base/cl_gamemode_functions.lua
local GUIToggled = false
local mouseX, mouseY = ScrW() / 2, ScrH() / 2
function GM:ShowSpare1()
    local jobTable = LocalPlayer():getJobTable()

    -- We need to check for the existance of jobTable here, because in very rare edge cases, the player's team isn't set, when the getJobTable-function is called here.
    if jobTable and jobTable.ShowSpare1 then
        return jobTable.ShowSpare1(LocalPlayer())
    end

    GUIToggled = not GUIToggled

    if GUIToggled then
        gui.SetMousePos(mouseX, mouseY)
    else
        mouseX, mouseY = gui.MousePos()
    end
    gui.EnableScreenClicker(GUIToggled)
end

function GM:ShowSpare2()
    local jobTable = LocalPlayer():getJobTable()

    -- We need to check for the existance of jobTable here, because in very rare edge cases, the player's team isn't set, when the getJobTable-function is called here.
    if jobTable and jobTable.ShowSpare2 then
        return jobTable.ShowSpare2(LocalPlayer())
    end

    DarkRP.toggleF4Menu()
end

-- SUNSET PERF 22/12/2026 : le panneau vocal etait detruit a la fin du fondu et refabrique a chaque prise de parole
-- (4 ms en moyenne, jusqu'a 43). Il est maintenant cache puis remontre, comme un neuf : nom, couleur et avatar relus,
-- remis au bout de la liste. Refait pour de bon au bout de 10 minutes (avatar Steam change entre-temps).
SunsetPanneauxVocaux = SunsetPanneauxVocaux or {} -- [numero du joueur] = panneau cache (garde au lua refresh)
local tCaches = SunsetPanneauxVocaux
local function garderPanneauxVocaux()
    local tPanel = vgui.GetControlTable("VoiceNotify")
    if not tPanel or not tPanel.FadeOut or tPanel.SunsetGarde then return end
    tPanel.SunsetGarde = true

    local fFadeOut = tPanel.FadeOut
    function tPanel:FadeOut(anim, ...)
        if anim.Finished and self.plyIndex and IsValid(self.ply) then
            self.fSunsetNe = self.fSunsetNe or RealTime()
            if RealTime() - self.fSunsetNe < 600 then
                self.fadeAnim = nil
                self:SetVisible(false)
                self:InvalidateParent()
                tCaches[self.plyIndex] = self
                return
            end
        end
        return fFadeOut(self, anim, ...)
    end
end
hook.Add("InitPostEntity", "SunsetPanneauxVocaux", garderPanneauxVocaux)

function GM:PlayerStartVoice(ply)
    if ply == LocalPlayer() then
        ply.DRPIsTalking = true
        return -- Not the original rectangle for yourself! ugh!
    end
    self.Sandbox.PlayerStartVoice(self, ply)

    local iPly = IsValid(ply) and ply:EntIndex()
    local pnl = iPly and tCaches[iPly]
    if pnl and IsValid(g_VoicePanelList) then
        tCaches[iPly] = nil
        if not IsValid(pnl) then return end
        pnl:SetParent(vgui.GetWorldPanel()) -- sort puis rentre : repasse en dernier dans la liste
        pnl:SetParent(g_VoicePanelList)
        pnl.LastName = nil -- texte remis meme si le nom n'a pas change (tenue BAC : nom sans grade)
        pnl:Setup(ply, iPly)
        pnl:SetVisible(true)
        g_VoicePanelList:InvalidateLayout()
    end
end

-- SUNSET 22/12/2026 : le numero du joueur (2e argument) est transmis : sans lui, le panneau d'un joueur parti
-- en parlant n'etait jamais retire.
function GM:PlayerEndVoice(ply, ...)
    if ply == LocalPlayer() then
        ply.DRPIsTalking = false
        return
    end

    self.Sandbox.PlayerEndVoice(self, ply, ...)
end

function GM:OnPlayerChat()
end

local FKeyBinds = {
    ["gm_showhelp"] = "ShowHelp",
    ["gm_showteam"] = "ShowTeam",
    ["gm_showspare1"] = "ShowSpare1",
    ["gm_showspare2"] = "ShowSpare2"
}

function GM:PlayerBindPress(ply, bind, pressed)
    self.Sandbox.PlayerBindPress(self, ply, bind, pressed)

    local bnd = string.match(string.lower(bind), "gm_[a-z]+[12]?")
    if bnd and FKeyBinds[bnd] then
        hook.Call(FKeyBinds[bnd], GAMEMODE)
    end

    if not self.Config.deadvoice and not ply:Alive() and string.find(string.lower(bind), "voicerecord") then return true end
end

function GM:InitPostEntity()
    hook.Call("teamChanged", GAMEMODE, GAMEMODE.DefaultTeam, GAMEMODE.DefaultTeam)
end

function GM:teamChanged(before, after)
end

local function OnChangedTeam(um)
    local oldTeam, newTeam = um:ReadShort(), um:ReadShort()
    hook.Call("teamChanged", GAMEMODE, oldTeam, newTeam) -- backwards compatibility
    hook.Call("OnPlayerChangedTeam", GAMEMODE, LocalPlayer(), oldTeam, newTeam)
end
usermessage.Hook("OnChangedTeam", OnChangedTeam)

timer.Simple(0, function() GAMEMODE.ShowTeam = DarkRP.openKeysMenu end)

