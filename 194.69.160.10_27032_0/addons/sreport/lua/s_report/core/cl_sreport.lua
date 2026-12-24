-- oink.industries
-- lua source: addons/sreport/lua/s_report/core/cl_sreport.lua
sReport = sReport or {} 
sReport.logs = sReport.logs or {}
sReport.reports = sReport.reports or {}
sReport.report_panels = sReport.report_panels or {}

net.Receive("sReport:Networking", function(_, ply)
    local action = net.ReadUInt(2)

    if action == 0 then -- Logging action
        local action = net.ReadUInt(2)
        local attacker = net.ReadEntity()

        table.insert(sReport.logs, {attacker = attacker, action = action})
    elseif action == 1 then -- Posting chat msg
        chat.AddText(sReport.config.chat_prefix[1], sReport.config.chat_prefix[2], color_white, net.ReadString())
    elseif action == 2 then -- Popup report
        local report_action = net.ReadUInt(2)

        if report_action == 0 then
            local text = net.ReadString()
            if sReport.HasPermission(LocalPlayer(), "sReport_CreateReport") then
                sReport.openReportMenu(text)
            end
        elseif report_action == 1 then
            local report_id = net.ReadUInt(16)
            local report_subaction = net.ReadUInt(2)



            local pnl = sReport.report_panels[report_id]

            if report_subaction == 0 then
                local data = {
                    reason = net.ReadUInt(5),
                    reporter = net.ReadString(),
                    offender = net.ReadString(),
                    reporterName = net.ReadString(),
                    offenderName = net.ReadString(),
                    comment = net.ReadString()
                }

                data.reporterID, data.offenderID = data.reporter, data.offender
                data.reporter = player.GetBySteamID64(data.reporterID)
                data.offender = player.GetBySteamID64(data.offenderID)
                sReport.reports[report_id] = data
                
                sReport.AddTicket(report_id)
            elseif report_subaction == 1 then
                local claimed = net.ReadString()
                if !sReport.reports[report_id] then return end
                sReport.reports[report_id].claimed = player.GetBySteamID64(claimed) or claimed

                if IsValid(pnl) and pnl.UpdateClaim then pnl:UpdateClaim() end
            elseif report_subaction == 2 then
                sReport.reports[report_id] = nil
                sReport.report_panels[report_id] = nil

                if IsValid(pnl) then
                    pnl:Remove()
                end
            end

            hook.Run("sR:ReportNetworked")

        elseif report_action == 2 then
            local report_id = net.ReadUInt(32)
            
            sReport.RequestRating(report_id)
        elseif report_action == 3 then
            if IsValid(sReport.report_menu) then
                sReport.report_menu.closing = SysTime()
                sReport.report_menu.frame:SetMouseInputEnabled(false)
            end
        end
    elseif action == 3 then -- Sit stuff
        local sit_action = net.ReadUInt(3)

        if sit_action == 0 then -- Sync sit
            local data = {}
            data.sit_id = net.ReadUInt(16)
            
            local participantCount = net.ReadUInt(5)

            for i = 1, participantCount do
                local participant = {
                    nick = net.ReadString(),
                    icons = {net.ReadUInt(2)},
                    creator = i == 1 or nil
                }

                local hasSID64 = net.ReadBool()

                if hasSID64 then
                    participant.sid64 = net.ReadString()
                else
                    participant.entIndex = net.ReadUInt(16)
                end

                table.insert(data, participant)
            end

            if sReport.IsSitActive != data.sit_id and sReport.ReleaseSitCursor then
                sReport.ReleaseSitCursor()
            end
            sReport.IsSitActive = data.sit_id

            sReport.sits.syncSit(data)
        elseif sit_action == 1 then -- Add new player
            local participant = {
                nick = net.ReadString(),
                icons = {net.ReadUInt(2)}
            }

            local ply = net.ReadEntity()

            if !IsValid(ply) or !ply:IsPlayer() then return end

            if !ply:IsBot() then
                participant.sid64 = ply:SteamID64()
            else
                participant.entIndex = ply:EntIndex()
            end

            local sit = sReport.sits[sReport.IsSitActive]
            if !sit or !IsValid(sReport.sit_menu) then return end
            table.insert(sit, participant)
            sReport.sits.AddPlayer(participant)
        elseif sit_action == 2 then -- Close sit
            if sReport.IsSitActive then sReport.sits[sReport.IsSitActive] = nil end
            sReport.sits.CloseSit()

            sReport.IsSitActive = nil
        elseif sit_action == 3 then
            local ply = net.ReadEntity()
            local var = net.ReadString()
            local val = net.ReadUInt(32)

            if IsValid(ply) then sReport.SetNetVar(ply, var, val) end
        elseif sit_action == 4 then
            local ply = net.ReadEntity()
            local sit_id = net.ReadUInt(16)

            sReport.sits.InvitePopup(ply, sit_id)
        elseif sit_action == 5 then
            local identifier = net.ReadString()

            sReport.sits.RemoveFromSit(sReport.IsSitActive, identifier)
        elseif sit_action == 6 then
            local todo = net.ReadBit()

            if todo == 0 then
                local statuses = {}

                for k,v in ipairs(player.GetAll()) do
                    local relationship = v:GetFriendStatus()

                    if relationship == "none" then continue end

                    table.insert(statuses, {v:EntIndex(), sReport.RelationsUnderstandingReverse[relationship]})
                end

                net.Start("sReport:Networking")
                net.WriteUInt(5, 3)
                net.WriteBit(1)
                net.WriteString(util.TableToJSON(statuses))
                net.SendToServer()
            else
                sReport.sits.OpenFriendRequest(util.JSONToTable(net.ReadString()))
            end
        end
    end
end)

concommand.Add("sreport_menu", function(_, _, _, arg_str)
    if !sReport.HasPermission(LocalPlayer(), "sReport_CreateReport") then return end
    sReport.openReportMenu(arg_str)
end)

