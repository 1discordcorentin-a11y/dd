-- oink.industries
-- lua source: addons/slawer_elections/lua/slawer_elections/client/nets.lua
Slawer.Elections:NetReceive("show_registration", function(tInfo)
    if IsValid(Slawer.Elections.RegistrationMenu) then
        Slawer.Elections.RegistrationMenu:Remove()
    end

    Slawer.Elections.RegistrationMenu = vgui.Create("Slawer.Elections:Registration")
end)

Slawer.Elections:NetReceive("show_voting", function(tInfo)
    Slawer.Elections.Candidates = Slawer.Elections:FromIDToPlayer(tInfo)

    Slawer.Elections:ShowVotingMenu()
end)

Slawer.Elections:NetReceive("sync_candidates", function(tInfo)
    Slawer.Elections.Candidates = Slawer.Elections:FromIDToPlayer(tInfo)

    hook.Run("Slawer.Elections:CandidatesUpdated", Slawer.Elections.Candidates)
end)

Slawer.Elections:NetReceive("show_popup", function()
    Slawer.Elections:DisplayPopup()
end)

Slawer.Elections:NetReceive("has_voted", function(tInfo)
    local pCandidate = tInfo.pCandidate

    if not IsValid(Player(pCandidate)) then return end

    Slawer.Elections.MyVoteInfo = {
        bVoted = true,
        pCandidate = Player(pCandidate)
    }
end)

Slawer.Elections:NetReceive("reset_my_votes", function(tInfo)
    Slawer.Elections.MyVoteInfo = nil
    Slawer.Elections:ClosePopup()
end)
