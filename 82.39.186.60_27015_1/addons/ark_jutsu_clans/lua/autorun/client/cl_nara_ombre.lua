-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_nara_ombre.lua
-- Ombre du Nara (Kagemane), chez la victime : meme refus que le serveur (ARK_NaraTient, nara_kagemane.lua). Sans lui,
-- l'animation du double saut partait pour rien et la demande de dash allait au serveur pour etre refusee.
-- Le serveur reste seul juge ; il efface le drapeau des que la prise finit, lanceur mort ou parti compris.

if not CLIENT then return end

hook.Add("Ark_DeplacementRefuse", "Ark_Nara_Kagemane_Deplacement", function(ply, quoi)
    if quoi ~= "dash" and quoi ~= "double_saut" then return end
    if ply ~= LocalPlayer() or not ply:GetNWBool("Ark_Nara_Controlled", false) then return end
    if CurTime() >= ply:GetNWFloat("Ark_Nara_ControlEnd", 0) then return end
    if (tonumber(ARK_E and ARK_E("nara_ombre_deplacements")) or 1) == 0 then return end
    return true
end)

