-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/admin/sh_admin_warns.lua
-- Warning system (validated mockup 2026-12-20). Each warning gives points by severity; points expire.
-- Crossing a threshold of ACTIVE points kicks or bans automatically (bans go through SAM).
-- The points and the expiry are stored on each warning when it is given: changing this config later
-- does not change warnings that already exist.

JailBreak.WarnConfig = {
    -- severities, in menu order. perm = SAM permission needed to give it (see AdminPerms in sh_admin.lua)
    order = { "minor", "major", "severe" },
    levels = {
        minor = { name = "Mineur", pts = 1, days = 7, perm = "jb_warn", color = "#AEB9C4",
            reasons = { "Spam chat ou micro", "Insulte légère", "Pub pour un autre serveur", "Gêne volontaire", "Pseudo inapproprié" } },
        major = { name = "Majeur", pts = 3, days = 30, perm = "jb_warn", color = "#F5C542",
            reasons = { "Freekill (gardien)", "Kill sans raison", "Sortie de prison en gardien", "Exploit de map", "Insulte grave", "Refus d'obéir au staff" } },
        severe = { name = "Grave", pts = 6, days = 90, perm = "jb_warn_severe", color = "#FF5A5F",
            reasons = { "Racisme, homophobie", "Harcèlement", "Menace hors jeu", "Abus de bug volontaire", "Se faire passer pour le staff" } },
    },
    -- thresholds on active points, ascending. minutes = ban length. examine = flag the player in the journal.
    -- Already at or above the first threshold (the kick): every new warning kicks at least.
    thresholds = {
        { at = 3,  kind = "kick" },
        { at = 6,  kind = "ban", minutes = 1440 },
        { at = 10, kind = "ban", minutes = 10080 },
        { at = 15, kind = "ban", minutes = 43200, examine = true },
    },
    reasonMax = 80,          -- characters of a free reason
    noteMax = 200,           -- characters of the detail
    offlineListed = 60,      -- offline players with warnings shown in the menu (most recent first)
    noticeDelay = 8,         -- seconds after joining before a warning given while offline is shown
    appeal = "Contester : discord du serveur.", -- last line of the ban message
}

-- Display helpers (shared: the client builds the same sentences)
function JailBreak:WarnDuration(minutes)
    minutes = tonumber(minutes) or 0
    if minutes >= 1440 then
        local d = math.floor(minutes / 1440)
        return d .. (d > 1 and " jours" or " jour")
    end
    if minutes >= 60 then return math.floor(minutes / 60) .. " h" end
    return minutes .. " min"
end

-- Threshold reached by going from `before` to `after` active points (nil = no sanction)
function JailBreak:WarnSanction(before, after)
    local list, hit = self.WarnConfig.thresholds, nil
    for _, t in ipairs(list) do
        if before < t.at and after >= t.at then hit = t end
    end
    if not hit and list[1] and after >= list[1].at then hit = list[1] end
    return hit
end

function JailBreak:WarnNextThreshold(points)
    for _, t in ipairs(self.WarnConfig.thresholds) do
        if points < t.at then return t end
    end
end

