-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_combattant_ruee.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

-- 09/12 (FPS, petits PC) : les etincelles de la Ruee (15 a l'elan, 25 a l'impact, 0,5 et 0,8 s, posees au monde) partent au PVS
-- et chaque client les creait quelle que soit la distance. Meme regle et meme API que les Natures V2 (ark_nv2/cl_vue.lua,
-- V.FxTrier) : un effet court (<= 2 s) a plus de 3 000 u de la vue principale ET du joueur local, avec une sphere de 1 000 u
-- autour du point entierement derriere le cone prudent de la vue, n'est pas cree (compte dans ARK_NV2_VUE.STATS). Vue absente
-- ou plus vieille que 1 s, Natures V2 absentes : tout est cree. Proches, devant, sons, secousse et voile rouge : inchanges.
-- Coupe-circuits : ark_classes_fx_loin (replique, cree par autorun/sh_class_init.lua) et ark_nv2_fx_loin ; 0 = comme avant.
local cvLoin
local function Loin(pos, duree)
    cvLoin = cvLoin or GetConVar("ark_classes_fx_loin")
    if not (cvLoin and cvLoin:GetBool()) then return false end
    local VUE = ARK_NV2_VUE
    return VUE ~= nil and VUE.FxTrier ~= nil and VUE.FxTrier("classes", nil, nil, pos, nil, nil, duree) == true
end

net.Receive("ARK_Class_RueeActivate", function()
    local attacker = net.ReadEntity()
    local startPos = net.ReadVector()
    local endPos = net.ReadVector()

    if not IsValid(attacker) then return end

    attacker:EmitSound("npc/fast_zombie/fz_scream1.wav", 75, 120, 0.8)

    timer.Simple(0.05, function()
        if not IsValid(attacker) then return end
        if Loin(attacker:GetPos() + Vector(0, 0, 40), 0.5) then return end

        local emitter = ParticleEmitter(attacker:GetPos())
        if emitter then
            for i = 1, 15 do
                local particle = emitter:Add("slayn/arkaia/arkaia_effects/spark", attacker:GetPos() + Vector(0, 0, 40))
                if particle then
                    particle:SetVelocity(VectorRand() * 100)
                    particle:SetLifeTime(0)
                    particle:SetDieTime(0.5)
                    particle:SetStartAlpha(200)
                    particle:SetEndAlpha(0)
                    particle:SetStartSize(8)
                    particle:SetEndSize(0)
                    particle:SetColor(255, 200, 100)
                    particle:SetGravity(Vector(0, 0, -200))
                end
            end
            emitter:Finish()
        end
    end)
end)

net.Receive("ARK_Class_RueeHit", function()
    local attacker = net.ReadEntity()
    local victim = net.ReadEntity()
    local hitPos = net.ReadVector()

    if IsValid(victim) then
        victim:EmitSound("physics/body/body_medium_impact_hard" .. math.random(1, 6) .. ".wav", 80, 100, 1.0)
    end

    timer.Simple(0.05, function()
        if Loin(hitPos, 0.8) then return end
        local emitter = ParticleEmitter(hitPos)
        if emitter then
            for i = 1, 25 do
                local particle = emitter:Add("slayn/arkaia/arkaia_effects/spark", hitPos)
                if particle then
                    particle:SetVelocity(VectorRand() * 200)
                    particle:SetLifeTime(0)
                    particle:SetDieTime(0.8)
                    particle:SetStartAlpha(255)
                    particle:SetEndAlpha(0)
                    particle:SetStartSize(10)
                    particle:SetEndSize(0)
                    particle:SetColor(255, 150, 50)
                    particle:SetGravity(Vector(0, 0, -300))
                end
            end
            emitter:Finish()
        end
    end)

    if IsValid(victim) and victim == LocalPlayer() then
        util.ScreenShake(victim:GetPos(), 10, 5, 1, 500)

        local flash = vgui.Create("DPanel")
        flash:SetSize(ScrW(), ScrH())
        flash:SetPos(0, 0)
        flash.Paint = function(self, w, h)
            local alpha = math.max(0, 200 - (CurTime() - self.StartTime) * 400)
            draw.RoundedBox(0, 0, 0, w, h, Color(255, 50, 50, alpha))
        end
        flash.StartTime = CurTime()

        timer.Simple(0.5, function()
            if IsValid(flash) then
                flash:Remove()
            end
        end)
    end
end)

concommand.Add("+ark_ruee", function()
    net.Start("ARK_Class_UseRuee")
    net.SendToServer()
end)

concommand.Add("-ark_ruee", function()

end)

