-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/vote/sh_vote.lua
-- Vote for the server on Top-Serveurs, paid in coins. The player votes on their own page (never modified, never automated:
-- their rules forbid it), then the server asks their API if the vote exists and gives the coins (sv_vote.lua).
JailBreak.Vote = JailBreak.Vote or {}
local V = JailBreak.Vote

V.Url = "https://top-serveurs.net/garrys-mod/vote/fr-busted-prisonniers-vs-gardiens-jailbreak-custom-fun"
-- Address for one player. "?pseudo=" fills the "Votre pseudo" field (documented by the site, blog post of 2026-12-03) with
-- his SteamID64, the name the server looks for first (sv_vote.lua). "#vote-section" is their own anchor on the form.
function V:UrlOf(sid) return self.Url .. "?pseudo=" .. string.gsub(sid or "", "%D", "") .. "#vote-section" end

V.Reminder = 20 * 60     -- seconds between two chat reminders of /vote, only for players who can vote now (0 = never)
V.Reward = 20            -- coins per vote (user 2026-12-24), no daily limit
V.Delay = 2 * 3600       -- seconds between two votes: rule of the site
V.CheckGap = 10          -- seconds between two checks asked by one player
V.TopCount = 5           -- names in the ranking of the month

-- The NPC, placed with !jbedit (point type "voter")
V.Name = "Bureau de vote"
V.Model = "models/player/breen.mdl"
V.UseDistance = 130

