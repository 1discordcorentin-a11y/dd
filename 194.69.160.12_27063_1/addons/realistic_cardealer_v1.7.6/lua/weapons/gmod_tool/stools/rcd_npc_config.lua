-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/weapons/gmod_tool/stools/rcd_npc_config.lua
--[[----------------------------------------------------------------------------
    Outil « Setup NPC » du concessionnaire.

    LBDH (11/11, lot 6 du plan de migration vers LimuleLib v3) : l'outil ne fait plus qu'ouvrir la gestion du parc
    (!parc, cl_parc_gestion.lua), sur le parc visé si le clic tombe sur un PNJ. Les anciens gestes (poser un PNJ
    « Default Name », le supprimer au clic droit sans confirmation, poser les plateformes au rechargement) et leur
    fenêtre d'origine (RCD.NPCMenu) sont retirés : la gestion fait tout cela, avec ses confirmations.
    Panneau de l'outil et écran du pistolet dessinés avec la lib (LimuleUIButton, UI.RoundRect, UI.TextMid).
------------------------------------------------------------------------------]]

AddCSLuaFile()

TOOL.Category = "Realistic Car Dealer"
TOOL.Name = "Setup NPC"
TOOL.Author = "Kobralost"

if CLIENT then
    TOOL.Information = {
        { name = "left" },
    }

    language.Add("tool.rcd_npc_config.name", RCD.GetSentence("toolName"))
    language.Add("tool.rcd_npc_config.desc", RCD.GetSentence("toolDesc"))
    language.Add("tool.rcd_npc_config.left", "Ouvrir la gestion du parc (sur le parc visé)")
end

local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.RoundRect and UI.Font and UI.DrawIcon and UI.S and UI.TextMid
        and UI.Wrap and UI.LineH and UI.Mix) then
        return nil
    end
    if not vgui.GetControlTable("LimuleUIButton") then return nil end
    return UI
end

local AIDE = {
    "Clic gauche sur un PNJ : la gestion s'ouvre sur ce parc.",
    "Placer un parc, ses plateformes et sa liste de véhicules : dans la gestion.",
}

function TOOL.BuildCPanel(CPanel)
    if not CLIENT then return end
    local UI = UIv3()
    local zone = vgui.Create("Panel")
    zone:SetTall(UI and UI.S(150) or 60)
    zone.Paint = function(s, w, h)
        local U = UIv3()
        if not U then
            draw.SimpleText("Interface indisponible : LimuleLib v3 n'est pas chargée.", "DermaDefault", 8, 8, color_white)
            return
        end
        local C = U.Colors
        local S = U.S
        local f13 = U.Font(13, 500)
        local y = S(58)
        for _, para in ipairs(AIDE) do
            for _, ligne in ipairs(U.Wrap(para, f13, w - S(16))) do
                U.TextMid(ligne, f13, S(8), y + U.LineH(f13) / 2, C.Text2)
                y = y + U.LineH(f13) + S(2)
            end
            y = y + S(6)
        end
    end
    if UI then
        local S = UI.S
        local b = vgui.Create("LimuleUIButton", zone)
        b:SetVariant("primary")
        b:SetIcon("garage")
        b:SetLabel("Ouvrir la gestion du parc")
        b:SetTall(S(40))
        b:SetPos(S(8), S(8))
        b.PerformLayout = function(s) s:SetWide(math.max(zone:GetWide() - S(16), S(120))) end
        b.DoClick = function()
            if RCD.ParcGestionDemander then RCD.ParcGestionDemander() end
        end
    end
    CPanel:AddItem(zone)
end

function TOOL:LeftClick(trace)
    if CLIENT then return true end

    local ply = self:GetOwner()
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if not RCD.EstGestionnaire(ply) then return false end

    ply.RCD = ply.RCD or {}
    local curTime = CurTime()
    ply.RCD["toolSpam"] = ply.RCD["toolSpam"] or 0
    if ply.RCD["toolSpam"] > curTime then return false end
    ply.RCD["toolSpam"] = curTime + 0.5

    local ent = trace and trace.Entity
    local parc = IsValid(ent) and ent:GetClass() == "rcd_cardealer" and isnumber(ent.NPCId) and ent.NPCId or nil
    if RCD.LBDH_EnvoyerGestion then RCD.LBDH_EnvoyerGestion(ply, parc) end
    return true
end

function TOOL:RightClick(trace) return false end
function TOOL:Reload(trace) return false end

function TOOL:DrawToolScreen(w, h)
    local UI = UIv3()
    if not UI then
        surface.SetDrawColor(30, 30, 30, 255)
        surface.DrawRect(0, 0, w, h)
        return
    end
    local C = UI.Colors
    UI.RoundRect(0, 0, w, h, 0, C.Surface1)
    local r = 34
    UI.RoundRect(w / 2 - r, h / 2 - r - 28, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
    UI.DrawIcon("garage", w / 2, h / 2 - 28, 18, C.Accent)
    UI.TextMid("Parc automobile", UI.Font(24, 700), w / 2, h / 2 + 34, C.Text, TEXT_ALIGN_CENTER)
    UI.TextMid("Setup NPC", UI.Font(14, 500), w / 2, h / 2 + 64, C.Text2, TEXT_ALIGN_CENTER)
end

