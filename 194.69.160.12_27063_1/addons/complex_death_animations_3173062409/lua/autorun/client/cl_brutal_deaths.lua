-- oink.industries
-- lua source: addons/complex_death_animations_3173062409/lua/autorun/client/cl_brutal_deaths.lua
--[[ LBDH (2026-09-12) : camera de mort coupee. L'ecran de mort de Limule
     (limule_deathscreen, CalcView "LimDeath_View") tient seul la vue du joueur
     mort : quatre CalcView de mort se la disputaient, et hook.Call garde le
     premier qui repond, dans un ordre non garanti. Les animations de mort
     (cote serveur) ne changent pas. Les options bd_firstperson et
     bd_customcamdisable du menu restent declarees mais n'ont plus d'effet. ]]--
CreateConVar("bd_firstperson", 0, {FCVAR_ARCHIVE, FCVAR_USERINFO}, "", 0, 1)
CreateConVar("bd_customcamdisable", 0, {FCVAR_ARCHIVE, FCVAR_USERINFO}, "", 0, 1)

-- Rechargement a chaud chez les joueurs deja connectes : on retire l'ancienne camera.
hook.Remove("CalcView", "RagDeath_Cam")

-- Le serveur envoie toujours l'index du ragdoll (sv_sdohnahyi.lua) : on le recoit
-- sans rien en faire, sinon la console signale un message net non traite.
net.Receive("BD.DeathCam", function() end)

local function divider(panel, title)
    local divider = vgui.Create("DHorizontalDivider", panel)
    function divider:Paint(w, h)
        if (title != nil) then
            surface.SetFont("GModToolHelp")
            local widthOfText = surface.GetTextSize(title)
            
            surface.SetDrawColor(200, 200, 200, 255)
            surface.DrawLine(0, h * 0.5, w * 0.5 - widthOfText, h * 0.5)
            surface.DrawLine(w * 0.5 + widthOfText, h * 0.5, w, h * 0.5)

            draw.SimpleTextOutlined(title, "GModToolHelp", w * 0.5, h * 0.5, Color(245, 245, 245, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 45))
        else
            surface.SetDrawColor(200, 200, 200, 255)
            surface.DrawLine(0, h * 0.5, w, h * 0.5)
        end
    end
    panel:AddItem(divider)
end

hook.Add("PopulateToolMenu", "BrutalDeathsBD", function()
    spawnmenu.AddToolMenuOption("Options", "Complex Death Animations", "CDA_BD", "Settings", "", "", function(panel)
        panel:ClearControls()
        if LocalPlayer():IsSuperAdmin() then
            divider(panel, "Server Settings")
            panel:CheckBox("Enable on Players?", "bd_enable_players")
            panel:ControlHelp("Enabling work of the system on players.")
            panel:CheckBox("Enable on NPCs?", "bd_enable_npcs")
            panel:ControlHelp("Enabling work of the system on players.")
            panel:CheckBox("Enable Semi-Generation?", "bd_generative_anims")
            panel:ControlHelp("Make anims with random velocities, bones rotating, trying to generate something new, based on default animations.")
            panel:CheckBox("Change Club damage to Bullet?", "bd_club_as_default")
            panel:ControlHelp("Changing club damage animations to bullet animations.")
            panel:CheckBox("Change Other damage to Bullet?", "bd_other_as_default")
            panel:ControlHelp("Changing other damage to bullet animations.")
            panel:CheckBox("Enable Face Expression?", "bd_face_expression")
            panel:ControlHelp("Changing face on death.")
            panel:CheckBox("Enable Death Sounds?", "bd_death_sounds")
            panel:ControlHelp("Playing random agony sounds on death.")
            panel:CheckBox("Enable Quicker Death?", "bd_quicker_ragdoll")
            panel:ControlHelp("Ragdoll transition will be faster.")
            panel:CheckBox("Disable Collision?", "bd_nocollision")
            panel:ControlHelp("Disable collision ragdolls with players and other things.")
            panel:NumSlider("Life Scale", "bd_life_scale", 0, 10, 2)
            panel:ControlHelp("Scaling health of ragdoll, because ragdoll can be killed.")
            panel:NumSlider("Crawl Chance", "bd_crawl_chance", 0, 100, 0)
            panel:ControlHelp("Changing chance of crawling state after bullet or slash damage.")
            panel:NumSlider("Anim Chance", "bd_anim_chance", 1, 100, 0)
            panel:ControlHelp("Changing chance of anim after death.")
            panel:NumSlider("Remove Time", "bd_remove_time", 0, 300, 0)
            panel:ControlHelp("Removing ragdoll after that time.\n0 - disable removing.")
            panel:Help("-----")
            panel:CheckBox("Enable Club Anims?", "bd_enableanim_club")
            panel:CheckBox("Enable Fire Anims?", "bd_enableanim_fire")
            panel:CheckBox("Enable Explosion Anims?", "bd_enableanim_explode")
            panel:CheckBox("Enable Bullet Anims?", "bd_enableanim_bullet")
            panel:CheckBox("Enable Moving Anims?", "bd_enableanim_moving")
            panel:CheckBox("Enable Headshot Anims?", "bd_enableanim_headshot")
        end
        divider(panel, "Client Settings")
        panel:CheckBox("Enable Firstperson?", "bd_firstperson")
        panel:ControlHelp("Enabling firstperson when you dead.")
        panel:CheckBox("Disable Custom Camera?", "bd_customcamdisable")
        panel:ControlHelp("Fixing camera for spectate mode and other things.")
    end)
end)
