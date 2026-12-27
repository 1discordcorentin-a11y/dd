-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/loadout/cl_weapon_drop.lua
-- Drop key (default G, client setting jb_drop_key) and the "E  Ramasser" hint over weapons on the floor.
-- The hint is drawn in the HUD page (JailBreak.PickupHintMarkup, event "pickhint").

local keyVar = CreateClientConVar("jb_drop_key", "g", true, false, "Touche pour jeter l'arme en main")

hook.Add("PlayerButtonDown", "JailBreak:WeaponDrop_Key", function(ply, btn)
    if not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end
    if btn ~= input.GetKeyCode(keyVar:GetString()) then return end
    if gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) then return end
    RunConsoleCommand("jb_drop")
end)

JailBreak.PickupHintMarkup = {
    body = [==[<div id="pickhint" class="ph"><span class="ph-k" id="pickhint-k">E</span><span class="ph-t" id="pickhint-t">Ramasser</span><span class="ph-n" id="pickhint-n"></span></div>]==],
    css = [==[
.ph{position:absolute;left:50%;top:56%;transform:translateX(-50%);display:flex;align-items:center;padding:0.6vh 1.2vh;
  background:var(--hud-scrim);border-radius:2px;opacity:0;transition:opacity .12s;white-space:nowrap;font-family:var(--font-display)}
.ph.on{opacity:1}
.ph-k{min-width:2.4vh;height:2.4vh;padding:0 .6vh;display:flex;align-items:center;justify-content:center;border:1px solid var(--ink-muted);
  border-radius:2px;font-weight:700;font-size:1.4vh;color:#fff;margin-right:0.9vh}
.ph-t{font-weight:600;font-size:1.5vh;color:var(--ink-muted);margin-right:0.6vh}
.ph-n{font-weight:700;font-size:1.6vh;text-transform:uppercase;letter-spacing:.03em;color:#fff}
]==],
    js = [==[
(function () {
  var box = document.getElementById("pickhint"), name = document.getElementById("pickhint-n"),
    key = document.getElementById("pickhint-k"), verb = document.getElementById("pickhint-t");
  JB.on("pickhint", function (d) {
    if (d && d.name) { name.textContent = d.name; key.textContent = d.key || "E"; verb.textContent = d.verb || "Ramasser"; box.className = "ph on"; } else { box.className = "ph"; }
  });
})();
]==],
}

local last, nextCheck, lastGen = nil, 0, nil
JailBreak.AddHook("Think", function(self)
    if RealTime() < nextCheck then return end
    nextCheck = RealTime() + 0.1
    local ply = LocalPlayer()
    local name, key, verb = "", nil, nil
    if IsValid(ply) and ply:Alive() and not ply:GetNW2Bool("jb_crate") then -- hands full with a warehouse crate
        local wep = self:AimedGroundWeapon(ply)
        if wep then
            name = language.GetPhrase(((wep:GetPrintName() or wep:GetClass()):gsub("^#", "")))
            if wep:GetClass() == "weapon_jb_handcuffs" and ply:Team() ~= TEAM_GUARD then name = name .. " (inutilisables)" end -- guards only
            if self:CanSeizeTool(ply, wep) then name, verb = name .. " (+" .. self.PoliceConfig.toolBounty .. " $)", "Confisquer" end
        else
            local att = self:AimedAttachment(ply)
            if att then name = att:AttLabel() end
        end
        -- Pickpocket class, behind a guard (classes/sv_pickpocket.lua)
        local mark = name == "" and self:PickpocketTarget(ply)
        if mark and not (self.Pickpocket and self.Pickpocket.running) and CurTime() > (self.PickpocketWait[mark] or 0) then
            name, key, verb = mark:Nick(), "Maintenir E", "Faire les poches de"
        end
        -- Medic classes, painkillers in hand, hurt teammate in front (classes/sh_classes.lua)
        local held = ply:GetActiveWeapon()
        if name == "" and IsValid(held) and held:GetClass() == "weapon_jb_painkillers" then
            local hurt = self:MedicTarget(ply)
            if hurt then name, key, verb = hurt:Nick(), "Clic droit", "Soigner" end
        elseif name == "" and IsValid(held) and held:GetClass() == "weapon_jb_medkit" then -- medkit of the medic class
            local left = math.ceil(held:GetReadyAt() - CurTime())
            local hurt = left <= 0 and self:MedicTarget(ply)
            if left > 0 then name, key, verb = "Trousse", left .. " s", "Recharge :"
            elseif hurt then name, key, verb = hurt:Nick(), "Clic gauche", "Soigner" end
        end
    end
    local sig = name .. "|" .. (verb or "") .. "|" .. (key or "")
    if sig == last and lastGen == self.HUDGeneration then return end
    last, lastGen = sig, self.HUDGeneration
    if self.HUDEmit then self:HUDEmit("pickhint", { name = name, key = key, verb = verb }) end
end, "WeaponDrop_Hint")

