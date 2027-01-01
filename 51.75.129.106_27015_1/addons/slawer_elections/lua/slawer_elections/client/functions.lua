-- oink.industries
-- lua source: addons/slawer_elections/lua/slawer_elections/client/functions.lua
surface.CreateFont("Slawer.Elections:B35", { font = "Rajdhani Bold", size = ScrH() * 0.035 })
surface.CreateFont("Slawer.Elections:B28", { font = "Rajdhani Bold", size = ScrH() * 0.028 })
surface.CreateFont("Slawer.Elections:B22", { font = "Rajdhani Bold", size = ScrH() * 0.022 })
surface.CreateFont("Slawer.Elections:M22", { font = "Rajdhani Medium", size = ScrH() * 0.022 })
surface.CreateFont("Slawer.Elections:M18", { font = "Rajdhani Medium", size = ScrH() * 0.018 })

surface.CreateFont("Slawer.Elections:A:B45", { font = "Rajdhani Bold", size = 45 })
surface.CreateFont("Slawer.Elections:A:B30", { font = "Rajdhani Bold", size = 30 })
surface.CreateFont("Slawer.Elections:A:M25", { font = "Rajdhani Medium", size = 25 })
surface.CreateFont("Slawer.Elections:A:M20", { font = "Rajdhani Medium", size = 20 })

function Slawer.Elections:DisplayPopup()
    if IsValid(Slawer.Elections.Popup) then return end
    
    Slawer.Elections.Popup = vgui.Create("Slawer.Elections:Popup")
end

function Slawer.Elections:ClosePopup()
    if IsValid(Slawer.Elections.Popup) then
        Slawer.Elections.Popup:Remove()
    end
end

function Slawer.Elections:ShowVotingMenu()
    if not LocalPlayer():Alive() or not next(self.Candidates) then return end
    if IsValid(Slawer.Elections.VotingMenu) then
        Slawer.Elections.VotingMenu:Remove()
    end

    Slawer.Elections.VotingMenu = vgui.Create("Slawer.Elections:Voting")
    Slawer.Elections.VotingMenu:Populate(Slawer.Elections.Candidates)
end

