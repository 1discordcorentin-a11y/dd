-- oink.industries
-- lua source: addons/arc9_block_thirdperson_f1_ready/lua/autorun/client/cl_arc9_block_thirdperson.lua
--[[
    ARC9 Block ThirdPerson for !ThirdPerson / F1
    Installation :
    - Mets ce fichier dans lua/autorun/client/
    - Redémarre le serveur
    Effet :
    - Si le joueur tient une arme ARC9, la 3e personne F1 / !ThirdPerson est forcée en première personne.
    (Anciennement ciblé sur le pack TFA COD WW2, recentré sur ARC9 lors de la migration.)
]]--

if SERVER then return end

local BLOCK = {}

function BLOCK.IsARC9Weapon(wep)
    if not IsValid(wep) then return false end

    local class = string.lower(wep:GetClass() or "")
    local base = string.lower(tostring(wep.Base or ""))

    if wep.ARC9 then return true end

    -- Pack ARC9 (classes arc9_*) et dérivés de la base arc9_base
    if string.find(class, "arc9", 1, true) then return true end
    if string.find(base, "arc9", 1, true) then return true end

    if weapons and weapons.IsBasedOn then
        if weapons.IsBasedOn(class, "arc9_base") then return true end
    end

    return false
end

function BLOCK.HoldingARC9()
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end

    return BLOCK.IsARC9Weapon(ply:GetActiveWeapon())
end

-- Exception : conducteur d'un vehicule "ouvert" whiteliste (M16 MGMC, Sd.Kfz, halftrack /
-- M3 GMC...). Assis a ce poste, l'arme n'est pas en main : la vue est geree par le vehicule
-- (lbdh_gred_patch/gred_driver_thirdperson.lua), on ne doit donc PAS forcer la 1ere personne.
function BLOCK.VehicleTPBypass()
    local ply = LocalPlayer()

    -- Assis dans N'IMPORTE QUEL vehicule, on ne touche a rien. Cet addon n'a
    -- qu'un role : empecher la 3e personne F1 quand on tient une arme ARC9 A
    -- PIED. Dans un vehicule la vue appartient au vehicule.
    --
    -- Sans cette ligne, le hook CalcView plus bas renvoyait une vue des qu'une
    -- arme ARC9 etait en main, y compris assis dans un char : un abonne qui
    -- renvoie une valeur ARRETE la chaine, donc le CalcView de la base
    -- Gredwitch ne passait plus et le char affichait « one of your addons is
    -- breaking the CalcView hook, tank turret will not be useable »
    -- (signale le 01/10). L'exception d'origine ne couvrait que les vehicules
    -- OUVERTS whitelistes, pas les chars.
    if IsValid(ply) and ply:InVehicle() then return true end

    return LBDH_VehicleThirdPerson ~= nil
        and LBDH_VehicleThirdPerson.IsWhitelistedDriver(ply)
        or false
end

function BLOCK.Notify()
    if BLOCK.NextNotify and BLOCK.NextNotify > CurTime() then return end
    BLOCK.NextNotify = CurTime() + 2

    chat.AddText(
        Color(170, 40, 40), "[ARC9] ",
        Color(255, 255, 255), "La troisième personne est désactivée avec les armes ARC9."
    )
end

function BLOCK.ForceFirstPerson()
    if not BLOCK.HoldingARC9() then return end
    if BLOCK.VehicleTPBypass() then return end

    if GetConVar("thirdperson_view") and GetConVar("thirdperson_view"):GetBool() then
        RunConsoleCommand("thirdperson_view", "0")
    end
end

hook.Add("Think", "ARC9_BlockThirdPerson_ForceFirstPerson", BLOCK.ForceFirstPerson)

hook.Add("PlayerBindPress", "ARC9_BlockThirdPerson_Binds", function(ply, bind, pressed)
    if not pressed then return end
    if not BLOCK.HoldingARC9() then return end
    if BLOCK.VehicleTPBypass() then return end

    bind = string.lower(bind or "")

    if string.find(bind, "thirdperson", 1, true)
    or string.find(bind, "gm_showhelp", 1, true)
    or string.find(bind, "showhelp", 1, true) then
        BLOCK.ForceFirstPerson()
        BLOCK.Notify()
        return true
    end
end)

hook.Add("ShouldDrawLocalPlayer", "ARC9_BlockThirdPerson_ShouldDraw", function()
    if BLOCK.VehicleTPBypass() then return end
    if BLOCK.HoldingARC9() then
        return false
    end
end)

hook.Add("CalcView", "ARC9_BlockThirdPerson_CalcView", function(ply, pos, ang, fov)
    if not BLOCK.HoldingARC9() then return end
    if BLOCK.VehicleTPBypass() then return end

    return {
        origin = pos,
        angles = ang,
        fov = fov,
        drawviewer = false
    }
end)

timer.Create("ARC9_BlockThirdPerson_PatchAddon", 1, 0, function()
    if not THIRDPERSON then return end

    if THIRDPERSON.bindThirdPerson and not BLOCK.OldBindThirdPerson then
        BLOCK.OldBindThirdPerson = THIRDPERSON.bindThirdPerson

        hook.Remove("Think", "THIRDPERSON.bindThirdPerson")

        THIRDPERSON.bindThirdPerson = function()
            if BLOCK.HoldingARC9() and not BLOCK.VehicleTPBypass() then
                BLOCK.ForceFirstPerson()
                return
            end

            return BLOCK.OldBindThirdPerson()
        end

        hook.Add("Think", "THIRDPERSON.bindThirdPerson", THIRDPERSON.bindThirdPerson)
    end

    if not BLOCK.TogglePatched then
        BLOCK.TogglePatched = true

        concommand.Add("thirdperson_toggle", function()
            if BLOCK.HoldingARC9() and not BLOCK.VehicleTPBypass() then
                BLOCK.ForceFirstPerson()
                BLOCK.Notify()
                return
            end

            local enabled = GetConVar("thirdperson_view") and GetConVar("thirdperson_view"):GetBool()

            if enabled then
                RunConsoleCommand("thirdperson_view", "0")
            else
                RunConsoleCommand("thirdperson_view", "1")
            end
        end)
    end
end)

