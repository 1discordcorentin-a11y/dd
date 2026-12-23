-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/client/vgui/robbery_progress.lua
local CONFIG = UBS_GLOBAL.Cfg

local UBS = {}
UBS.TraceEnts = {
    ["ubs_button"] = true,
    ["ubs_safebox"] = true,
    ["ubs_briefcase"] = true,
}

local mat = {
    circle_empty = Material("materials/ultimate_brinks_system/circle_empty_128p.png"),
    circle_full = Material("materials/ultimate_brinks_system/circle_full_128p.png"),
    loading = Material("materials/ultimate_brinks_system/circle_load_128p.png"),    
}

function UBS:DestroyProgressionGUI()
    if IsValid(UBS.CircularProgress) then
        UBS.CircularProgress:Remove()
    end

    UBS.CircularProgress = nil
    UBS.ProgressReady = nil

    timer.Destroy("UBS_CircularProgress")
end

function UBS:CreateProgressionGUI(delay)
    if (IsValid(UBS.CircularProgress)) then
        return UBS:DestroyProgressionGUI()
    end

    UBS_GLOBAL:InitFonts()

    UBS.CircularProgress = vgui.Create("DPanel")
    UBS.CircularProgress:SetSize((ScrH()*.12), (ScrH()*.12))
    UBS.CircularProgress:SetPos((ScrW()*.5) - (UBS.CircularProgress:GetWide()*.5), (ScrH()*.5) - (UBS.CircularProgress:GetTall()*.5))

    local max = delay
    local lerpAlpha = 0
    local lerpLoading = 0

    timer.Create("UBS_CircularProgress", max, 1, function() UBS.ProgressReady = true end)

    function UBS.CircularProgress:Paint(w, h)
        local time = (timer.TimeLeft("UBS_CircularProgress") || 0)

        if (UBS.ProgressReady) then
            surface.SetDrawColor(CONFIG.Colors[2])
            surface.SetMaterial(mat["circle_full"])
            surface.DrawTexturedRect(0, 0, w, h)

            surface.SetDrawColor(CONFIG.Colors[7])
            surface.SetMaterial(mat["circle_empty"])
            surface.DrawTexturedRect(0, 0, w, h)

            draw.SimpleText("READY", "UBS.Big", (w*.5), (h*.5), CONFIG.Colors[7], 1, 1)
        else
            if (time>=0) then
                local CircleScale = (h-(time*h)/max)

                lerpAlpha = Lerp(RealFrameTime()*10, lerpAlpha, (CircleScale*255)/h)
                lerpLoading = Lerp(RealFrameTime()*2, lerpLoading, (h*1.12))

                surface.SetDrawColor(ColorAlpha(CONFIG.Colors[1], lerpAlpha*.5))
                surface.SetMaterial(mat["circle_full"])
                surface.DrawTexturedRectRotated((w*.5), (h*.5), -CircleScale, -CircleScale, 0)

                surface.SetDrawColor(ColorAlpha(CONFIG.Colors[1], 255-lerpAlpha))
                surface.SetMaterial(mat["loading"])

                DisableClipping(true)
                    surface.DrawTexturedRectRotated((w*.5), (h*.5), lerpLoading, lerpLoading, CurTime()*120)
                DisableClipping(false)

                draw.SimpleText(math.Round(time), "UBS.Big", (w*.5), (h*.5), Color(255-lerpAlpha, 255-lerpAlpha, 255-lerpAlpha), 1, 1)
            end
        end

        local tr = LocalPlayer():GetEyeTrace()
        if (tr.Entity) then
            if !UBS.TraceEnts[tr.Entity:GetClass()] then
                UBS:DestroyProgressionGUI()
            else
                if (LocalPlayer():GetPos():Distance(tr.Entity:GetPos())>150) then
                    UBS:DestroyProgressionGUI()
                end
            end
        end
    end
end

function UBS:StartProgression(int, delay)
    if (int==1) && delay then
        UBS:CreateProgressionGUI(delay)
    elseif (int==2) then
        UBS:DestroyProgressionGUI()
    end
end

--| _G

function UBS_GLOBAL:StartProgression(int, delay) return UBS:StartProgression(int, delay) end
