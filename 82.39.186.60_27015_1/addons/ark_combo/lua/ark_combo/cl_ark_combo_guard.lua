-- oink.industries
-- lua source: addons/ark_combo/lua/ark_combo/cl_ark_combo_guard.lua
-- Locomotion Blender mise de cote : combo M1 et garde classique au repos.
-- Ce fichier reste charge pour nettoyer une version deja active sans redemarrer.
local C=ARK_COMBO
if C.ClearMobileGuards then C.ClearMobileGuards() end
hook.Remove("Think","ArkCombo_MobileGuardCleanup")
hook.Remove("ShutDown","ArkCombo_MobileGuardCleanup")
for _,name in ipairs({"ClearMobileGuards","UpdateMobileGuard","GuardWalkOutgoing",
    "GuardComposesExit","StepGuardWalk","StepGuardMotion","MobileGuardEligible",
    "GuardWalkStrides","GuardRunStrides","GuardWalkSequences","LastMobileGuard"}) do
    C[name]=nil
end
-- La garde classique est declaree dans la fiche partagee ; aucun modele donneur.
for _,ply in ipairs(player.GetAll()) do
    if IsValid(ply) then
        if not ply.ArkCombo then ply:SetPlaybackRate(1) end
        ply:InvalidateBoneCache()
    end
end
function C.MobileGuardSnapshot() return {active=false,disabled=true} end
concommand.Add("ark_combo_guard_status",function()
    print("[M1 garde] Deplacements normaux ; garde classique au repos et combo conserves.")
end)

-- Comparaison locale des poses natives reperees dans l'animtool. Ce choix ne
-- remplace ni la locomotion ni les clips M1 et n'est pas envoye au serveur.
local presets={
    rengoku="arkaia_rengoku_a_p0012_v00_c00_basenut01_1",
    insect="arkaia_insect_a_p0011_v00_c00_basenut01_1",
    classique="arkaia_katana_common_idle"
}
function C.SelectPracticeGuard(name)
    if not game.SinglePlayer() then return false,"Comparaison reservee a la partie locale." end
    local sequence=presets[name]
    if not sequence then return false,"Choix : rengoku, insect ou classique." end
    local ply=LocalPlayer()
    local combo=ARK_COMBOS[C.PracticeComboName]
    if not IsValid(ply) or not combo then return false,"Joueur ou combo indisponible." end
    if ply.ArkCombo then return false,"Attends la fin du coup avant de changer de garde." end
    local index=ply:LookupSequence(sequence)
    if not index or index<0 then return false,"Sequence absente du modele : "..sequence end
    local duration=ply:SequenceDuration(index)
    if not duration or duration<=0 then return false,"Duree de sequence invalide." end
    combo.guardSequence=sequence
    combo.guardDuration=duration
    ply:InvalidateBoneCache()
    return true,"Garde "..name.." active au repos ; deplacements et M1 inchanges."
end
concommand.Add("ark_combo_garde",function(_,_,args)
    local _,message=C.SelectPracticeGuard(string.lower(args[1] or "rengoku"))
    print("[M1 garde] "..message)
end)


