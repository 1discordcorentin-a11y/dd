-- oink.industries
-- lua source: addons/infantry_first_aid_kit_1144876357/lua/medic_quiz/cl_medic.lua
net.Receive("MedicQuiz_OpenUI", function()
    if not LimuleLib then return end

    if IsValid(MedicQuiz.ProgressBar) then MedicQuiz.ProgressBar:Close() end

    local victim = net.ReadEntity()
    local gameType = net.ReadUInt(4)
    local title = net.ReadString()
    
    local options = {}
    local count = net.ReadUInt(4)
    for i=1, count do
        local txt = net.ReadString()
        if gameType == 2 then
            -- PROCEDURE: Read correct index too
            local idx = net.ReadUInt(4)
            table.insert(options, {Text = txt, CorrectIndex = idx})
        else
            -- QUIZ: Just text
            table.insert(options, txt)
        end
    end
    
    
    -- LAYOUT CONSTANTS
    local btnH = 45
    local gap = 12
    local barH = 30 
    local padding = 25
    local headerStaticH = 50 -- Reduced drastically (was 90)
    
    local w = LimuleLib.UI.w1080ptoany(600)
    
    -- 1. CALCULATE TEXT HEIGHT
    surface.SetFont("LimuleLib_Font_Subtitle")
    local txtW = w - (padding*2)
    local wrappedTitle = LimuleLib.UI.WordWrap(title, "LimuleLib_Font_Subtitle", txtW)
    local _, txtH = surface.GetTextSize(wrappedTitle)
    txtH = math.max(30, txtH + 10) 
    
    -- 2. DETERMINE START Y
    local startY = headerStaticH + txtH + 20
    
    -- 3. TOTAL HEIGHT
    local contentH = startY + (#options * (btnH + gap)) + 20 + barH
    local h = contentH
    
    -- Utilisation de LimuleLib pour la Frame
    local pName = (IsValid(victim) and victim:Nick() or "Inconnu")
    local frameTitle = (gameType == 2 and "PROCÉDURE" or "DIAGNOSTIC") .. " - " .. pName
    
    local frame = LimuleLib.UI.CreateFrame(w, h, frameTitle)
    frame:MakePopup()
    LimuleLib.UI.AnimateAppear(frame)
    
    -- Timer Logic
    frame.StartTime = CurTime()
    frame.Duration = MedicQuiz.Config.TimeLimit or 15
    
    -- Draw Progress Bar (Timer)
    frame.PaintOver = function(s, w, h)
        local left = math.max(0, s.Duration - (CurTime() - s.StartTime))
        local pct = left / s.Duration
        
        -- Draw at very bottom
        LimuleLib.UI.DrawProgressBar(0, h - barH, w, barH, pct, nil, LimuleLib.UI.Colors.Accent)
        
        -- Handle Timeout
        if left <= 0 and s:IsValid() then
            s.QuizCompleted = true -- Mark handled
            s:Close()
            if LimuleLib and LimuleLib.Net then
                LimuleLib.Net.Start("MedicQuiz_SendAnswer")
                net.WriteUInt(0, 4) -- Fail
                LimuleLib.Net.SendServer()
            else
                net.Start("MedicQuiz_SendAnswer")
                net.WriteUInt(0, 4) -- Fail
                net.SendToServer()
            end
        end
    end
    
    -- Question / Instruction Title
    local lblQ = vgui.Create("DLabel", frame)
    lblQ:SetFont("LimuleLib_Font_Subtitle")
    lblQ:SetText(wrappedTitle)
    lblQ:SetTextColor(LimuleLib.UI.Colors.Text)
    lblQ:SetSize(txtW, txtH)
    lblQ:SetPos(padding, 45) -- Higher up
    lblQ:SetContentAlignment(7) 
    
    if gameType == 1 then
        -- MODE 1: QUIZ (Simple click)
        for i, ansText in ipairs(options) do
            local btn = LimuleLib.UI.CreateButton(frame, ansText, function()
                if LimuleLib and LimuleLib.Net then
                    LimuleLib.Net.Start("MedicQuiz_SendAnswer")
                    net.WriteUInt(i, 4)
                    LimuleLib.Net.SendServer()
                else
                    net.Start("MedicQuiz_SendAnswer")
                    net.WriteUInt(i, 4)
                    net.SendToServer()
                end
                frame.QuizCompleted = true
                frame:Close()
            end)
            btn:SetPos(padding, startY + (i-1)*(btnH+gap))
            btn:SetSize(w - (padding*2), btnH)
        end
        
    elseif gameType == 2 then
        -- MODE 2: PROCEDURE (Ordering) with HOLD BUTTONS & INSTANT RETRY
        -- instruction label removed for cleaner look
        
        local currentExpected = 1
        local buttons = {}
        
        -- Helper to reset
        local function ResetProcedure()
           currentExpected = 1
           for _, b in ipairs(buttons) do
               b.Locked = false
               b.Selected = false
               b:SetText(b.StepName)
               b:SetTextColor(LimuleLib.UI.Colors.Text)
               b.Progress = 0
               b.PressedEffect = false
           end
           if LimuleLib then LimuleLib.Notify(LocalPlayer(), "Mauvais ordre ! Recommencez.", LIMULE_NOTIFY_ERROR) end
        end

        for i, opt in ipairs(options) do
            local btn
            btn = LimuleLib.UI.CreateHoldButton(frame, opt.Text, function(s)
                if s.Locked then return end
                
                -- LOGIC CHECK (Instant)
                if s.CorrectIndex == currentExpected then
                    -- CORRECT
                    s.Locked = true
                    s.PressedEffect = true
                    
                    s:SetText(s.CorrectIndex .. ". " .. s.StepName)
                    s:SetTextColor(Color(255, 255, 255))
                    
                    currentExpected = currentExpected + 1
                    
                    -- Check Completion
                    if currentExpected > #options then
                         frame:SetMouseInputEnabled(false) 
                         
                         if LimuleLib and LimuleLib.Net then
                             LimuleLib.Net.Start("MedicQuiz_SendAnswer")
                                net.WriteUInt(#options, 4)
                                -- Send them in the CORRECT order (since validation passed)
                                for k=1, #options do
                                    for _, b in ipairs(buttons) do
                                        if b.CorrectIndex == k then
                                            net.WriteString(b.StepName)
                                            break
                                        end
                                    end
                                end
                             LimuleLib.Net.SendServer()
                         else
                             net.Start("MedicQuiz_SendAnswer")
                                net.WriteUInt(#options, 4)
                                -- Send them in the CORRECT order
                                for k=1, #options do
                                    for _, b in ipairs(buttons) do
                                        if b.CorrectIndex == k then
                                            net.WriteString(b.StepName)
                                            break
                                        end
                                    end
                                end
                             net.SendToServer()
                         end
                         frame.QuizCompleted = true
                         frame:Close() -- Close immediately on success
                    end
                else
                    -- WRONG
                    ResetProcedure()
                end
            end, 0.4)
            
            btn:SetPos(padding, startY + (i-1)*(btnH+gap))
            btn:SetSize(w - (padding*2), btnH)
            btn.StepName = opt.Text
            btn.CorrectIndex = opt.CorrectIndex
            btn.Locked = false
            
            -- Override Paint to keep Green when Locked
            local oldPaint = btn.Paint
            btn.Paint = function(s, w, h)
                if s.Locked then
                    draw.RoundedBox(4, 0, 0, w, h, LimuleLib.UI.Colors.Success)
                    surface.SetDrawColor(255, 255, 255, 50)
                    surface.DrawOutlinedRect(0, 0, w, h, 1)
                else
                    oldPaint(s, w, h)
                end
            end
            
            table.insert(buttons, btn)
        end
        
        frame.ResetProcedure = ResetProcedure
        MedicQuiz.CurrentFrame = frame
    end
    
    -- Handle Manual Close (Cleanup Server Session)
    local oldOnRemove = frame.OnRemove
    frame.OnRemove = function(s)
        if oldOnRemove then oldOnRemove(s) end
        
        -- If closed without completing (Manual X or other), tell server to Abort/Fail
        if not s.QuizCompleted then
            if LimuleLib and LimuleLib.Net then
                LimuleLib.Net.Start("MedicQuiz_SendAnswer")
                net.WriteUInt(0, 4) -- Fail/Abort
                LimuleLib.Net.SendServer()
            else
                net.Start("MedicQuiz_SendAnswer")
                net.WriteUInt(0, 4) -- Fail/Abort
                net.SendToServer()
            end
        end
    end
end)

net.Receive("MedicQuiz_HealingStatus", function(len, ply)
    local active = net.ReadBool()
    local duration = net.ReadFloat()
    
    
    if active then
        -- Create Persistent Notification
        if IsValid(MedicQuiz.healingPanel) then 
            -- UPDATE existing panel
            MedicQuiz.healingPanel:Setup("Traitement médical en cours...", LIMULE_NOTIFY_SUCCESS, duration)
            return 
        end
        
        if LimuleLib and LimuleLib.AddNotification then
             -- Use internal method to get panel reference
             -- Duration is now specific
             MedicQuiz.healingPanel = LimuleLib.AddNotification("Traitement médical en cours...", LIMULE_NOTIFY_SUCCESS, duration)
        end
    else
        -- Hide/Destroy Panel
        if IsValid(MedicQuiz.healingPanel) then
            MedicQuiz.healingPanel:Remove() -- Will trigger OnRemove and cleanup table
            MedicQuiz.healingPanel = nil
        end
    end    
end)

net.Receive("MedicQuiz_Retry", function()
    local frame = MedicQuiz.CurrentFrame
    if IsValid(frame) and frame.ResetProcedure then
        frame:SetMouseInputEnabled(true) -- Re-enable input
        frame.ResetProcedure()
    end
end)

net.Receive("MedicQuiz_ShowProgressBar", function()
    local duration = net.ReadFloat()
    local elapsed = net.ReadFloat()
    local text = net.ReadString()
    
    local frame = MedicQuiz.ProgressBar
    
    if IsValid(frame) then
        -- REUSE EXISTING (Update time)
        frame.StartTime = CurTime() - elapsed
        frame.Duration = duration
        -- Update text? Not storing label ref, but can repaint.
        frame.TextStr = text
    else
        -- CREATE NEW
        local w, h = 400, 70
        frame = vgui.Create("DFrame")
        frame:SetSize(w, h)
        frame:Center()
        frame:SetPos(ScrW()/2 - w/2, ScrH() * 0.75) -- Lower center
        frame:SetTitle("")
        frame:ShowCloseButton(false)
        frame:SetDraggable(false)
        frame.StartTime = CurTime() - elapsed
        frame.Duration = duration
        frame.TextStr = text
        
        frame.Paint = function(s, w, h)
            if not LimuleLib then return end
            
            -- Progress
            local progress = math.Clamp((CurTime() - s.StartTime) / s.Duration, 0, 1)
            
            -- Use Shared Component
            -- Adjust dimensions: Bar at bottom, textual label automatically placed above.
            -- Using 30px height for bar to match Wrench.
            local barH = 30
            local barY = h - barH
            
            LimuleLib.UI.DrawProgressBar(0, barY, w, barH, progress, string.upper(s.TextStr or ""))
            
            if progress >= 1 then
                s:Close()
                MedicQuiz.ProgressBar = nil
            end
        end
        
        MedicQuiz.ProgressBar = frame
        LimuleLib.UI.AnimateAppear(frame) -- ANIMATE NEW ONLY
    end
end)

