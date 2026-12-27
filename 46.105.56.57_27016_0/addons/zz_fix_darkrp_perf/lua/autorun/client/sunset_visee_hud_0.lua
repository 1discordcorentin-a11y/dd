-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/client/sunset_visee_hud.lua
-- =====================================================================
--  Sunset EasyRP — Une seule visee pour tous les affichages du HUD
--
--  SUNSET PERF 21/12/2026 : capture client du 21/12 a 21h32 (28 images par seconde) : le HUD Sunset
--  creait 108 Ko/s, presque tout dans LocalPlayer():GetEyeTrace(). DarkRP, FPP, le menu des contrats,
--  la chasse et l'ascenseur de la Residence demandent la meme visee dans la meme image : GMod ne la
--  calcule qu'une fois, mais il la refait a CHAQUE image, pour des textes (« Achetable », nom du
--  proprietaire...) qui n'en ont pas besoin.
--
--  Ici : au tout debut du HUDPaint, si la visee gardee par GMod a moins de 0,1 s, elle est marquee
--  comme etant celle de l'image en cours (champ LastPlayerTrace de GetEyeTrace, gamemode de base).
--  Une visee deja calculee plus tot dans l'image (arme, digicode...) est prise telle quelle.
--  Outil (gmod_tool) en main : rien ne change, ses apercus suivent la visee exacte.
--
--  Coupure : sunset_visee_hud 0 (console du joueur).
-- =====================================================================

local DELAI = 0.1

local cvOn = CreateClientConVar("sunset_visee_hud", "1", true, false,
    "1 = la visee des textes du HUD est refaite 10 fois par seconde, 0 = a chaque image", 0, 1)

local fProchain, tGardee = 0, nil

local function visee()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local t = ply:GetTable()
    local iImage = FrameNumber()
    if t.LastPlayerTrace == iImage then
        -- deja calculee dans cette image, donc toute fraiche
        tGardee, fProchain = t.PlayerTrace, RealTime() + DELAI
        return
    end

    if tGardee and t.PlayerTrace == tGardee and RealTime() < fProchain and cvOn:GetBool() then
        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" then
            t.LastPlayerTrace = iImage
            return
        end
    end

    tGardee = ply:GetEyeTrace()
    fProchain = RealTime() + DELAI
end

-- Avant tous les autres affichages (bibliotheque de hooks de Srlion ; sinon ordre normal)
hook.Add("HUDPaint", "SunsetViseeHUD", visee, HOOK_HIGH)

