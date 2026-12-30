-- oink.industries
-- lua source: addons/[sent]_imagestickers-6849439/lua/imagestickers/gurl/gurl.lua
-- GMod URL whitelist and rewriter
-- Adapted from https://github.com/Metastruct/gurl (public domain), upstream commit 48f845f.
-- Changes from upstream:
--  * A whitelist is an instance (gurl.new(entries)) instead of module state, so it can be
--    rebuilt whenever the user edits their rules.
--  * normalize_entry/validate_entry/entry_key for user-supplied rules.
--  * make_downloadable also rewrites imgur, GitHub, Wikipedia/Wikimedia and Internet Archive page links to raw files.
--  * Removed the chat output, blocked-url history, sv_downloadurl rule and gurl_print_blocked convar.

if SERVER then AddCSLuaFile() end

local TYPE_SIMPLE = 1
local TYPE_PATTERN = 2
local TYPE_BLACKLIST = 3
local _M = {
  TYPE_SIMPLE = TYPE_SIMPLE,
  TYPE_PATTERN = TYPE_PATTERN,
  TYPE_BLACKLIST = TYPE_BLACKLIST,
  TYPE_NAMES = {
    [TYPE_SIMPLE] = "simple",
    [TYPE_PATTERN] = "pattern",
    [TYPE_BLACKLIST] = "blacklist",
  },
}

_M.default_entries = include("url_whitelist.lua")

---@return string pattern, boolean isBlacklist
local function compile(typ, txt)
  if typ == TYPE_SIMPLE then
    return "^" .. string.PatternSafe(txt) .. "/.*", false
  elseif typ == TYPE_PATTERN then
    return "^" .. txt .. "$", false
  elseif typ == TYPE_BLACKLIST then
    return "^" .. string.PatternSafe(txt) .. ".*", true
  end
end

---Lua only reports malformed patterns once matching reaches the bad part, so check the syntax up front.
---@return string? err
local function pattern_error(pat)
  local i, n = 1, #pat
  local open, closed, captures = {}, {}, 0 -- captures are numbered in the order they open
  while i <= n do
    local c = pat:sub(i, i)
    if c == "%" then
      local nxt = pat:sub(i + 1, i + 1)
      if nxt == "" then return "pattern ends with '%'" end
      if nxt:match("%d") then
        -- back-references (%1-%9) must point at a capture that's already closed
        if not closed[tonumber(nxt)] then return "invalid capture index %" .. nxt end
        i = i + 2
      elseif nxt == "b" then
        if n < i + 3 then return "missing arguments to '%b'" end
        i = i + 4
      elseif nxt == "f" then
        if pat:sub(i + 2, i + 2) ~= "[" then return "missing '[' after '%f'" end
        i = i + 2
      else
        i = i + 2
      end
    elseif c == "[" then
      local j = i + 1
      if pat:sub(j, j) == "^" then j = j + 1 end
      if pat:sub(j, j) == "]" then j = j + 1 end -- a leading ']' is literal
      while true do
        local d = pat:sub(j, j)
        if d == "" then return "unfinished '['" end
        if d == "]" then break end
        j = j + (d == "%" and 2 or 1)
      end
      i = j + 1
    elseif c == "(" then
      captures = captures + 1
      if captures > 32 then return "too many captures" end
      open[#open + 1] = captures
      i = i + 1
    elseif c == ")" then
      if #open == 0 then return "unmatched ')'" end
      closed[table.remove(open)] = true
      i = i + 1
    else
      i = i + 1
    end
  end
  if #open ~= 0 then return "unfinished capture" end
end

---Stable identifier for an entry, used to remember which rules the user disabled.
function _M.entry_key(typ, txt)
  return typ .. ":" .. txt
end

---Cleans up a user-typed rule: trims it, strips a scheme or trailing slash and lowercases
---the host (urls are matched with a lowercase host).
---@return string
function _M.normalize_entry(typ, txt)
  txt = string.Trim(txt or "")
  if typ ~= TYPE_PATTERN then
    txt = txt:gsub("^%w-://", ""):gsub("/+$", "")
    local host, path = txt:match("^([^/]*)(.*)$")
    txt = host:lower() .. path
  end
  return txt
end

---@return boolean ok
---@return string? err
function _M.validate_entry(typ, txt)
  if not _M.TYPE_NAMES[typ] then return false, "unknown rule type" end
  if type(txt) ~= "string" or txt == "" then return false, "rule is empty" end
  if txt:find("%s") then return false, "rule must not contain whitespace" end
  if typ == TYPE_SIMPLE and txt:find("/$") then return false, "simple rules must not end with a slash" end

  -- simple/blacklist rules start with a plain host. Anything else (user@host, :port, ?#\) would make the
  -- rule look like one website while actually matching urls that connect somewhere else.
  if typ ~= TYPE_PATTERN and not txt:match("^([^/]*)"):match("^[%w%-_]+%.[%w%-_%.]*[%w%-_]$") then
    return false, "must start with a website, like i.example.com"
  end

  local compiled = compile(typ, txt)
  local err = pattern_error(compiled)
  if err then return false, "malformed Lua pattern: " .. err end
  if not pcall(string.match, "", compiled) then return false, "malformed Lua pattern" end

  return true
end

---@param url string
---@return string
function _M.make_downloadable(url)
  -- Also maintained in https://raw.githubusercontent.com/CapsAdmin/pac3/refs/heads/develop/lua/pac3/core/shared/http.lua
  url = url:Trim()
  url = url:gsub("[\"'<>\n\\]+", "")

  if url:find("dropbox", 1, true) then
    url = url:gsub([[^http%://dl%.dropboxusercontent%.com/]], [[https://dl.dropboxusercontent.com/]])
    url = url:gsub([[^https?://dl.dropbox.com/]], [[https://www.dropbox.com/]])
    url = url:gsub([[^https?://www.dropbox.com/s/(.+)%?dl%=[01]$]], [[https://dl.dropboxusercontent.com/s/%1]])
    url = url:gsub([[^https?://www.dropbox.com/s/(.+)$]], [[https://dl.dropboxusercontent.com/s/%1]])
    url = url:gsub([[^https?://www.dropbox.com/scl/(.+)$]], [[https://dl.dropboxusercontent.com/scl/%1]])
    return url
  end

  if url:find("drive.google.com", 1, true) then
    local id =
        url:match("https://drive.google.com/file/d/(.-)/") or
        url:match("https://drive.google.com/file/d/(.-)$") or
        url:match("https://drive.google.com/open%?id=(.-)$") or
        url:match("https://drive.google.com/uc%?export=download&id=(.-)$") or
        url:match("https://drive.google.com/uc%?id=(.-)&export=download$")
    if id then
      if not url:find("export=download", 1, true) then
        return "https://drive.google.com/uc?export=download&id=" .. id
      end
    end
    return url
  end

  if url:find("gitlab.com", 1, true) then
    return (url:gsub("^(https?://.-/.-/.-/)blob", "%1raw"))
  end

  -- Wikipedia / Wikimedia Commons file pages (and an article's #/media/ viewer) -> Special:FilePath, which redirects
  -- to the file itself. width= caps huge originals and makes SVGs come back as PNGs. Wikimedia rounds widths up
  -- to fixed thumbnail steps (2048 -> 3840), so 1920 is used since it's one of the steps.
  local wikiHost, wikiFile = url:match("^https?://([%w%-%.]+%.wiki[mp]edia%.org)/wiki/[^#?]*#/media/[^:/]+:([^?#]+)$")
  if not wikiHost then
    wikiHost, wikiFile = url:match("^https?://([%w%-%.]+%.wiki[mp]edia%.org)/wiki/File:([^?#]+)")
  end
  if not wikiHost then
    wikiHost, wikiFile = url:match("^https?://([%w%-%.]+%.wiki[mp]edia%.org)/wiki/Image:([^?#]+)")
  end
  if wikiHost then
    wikiHost = wikiHost:gsub("%.m%.", ".") -- mobile site
    return "https://" .. wikiHost .. "/wiki/Special:FilePath/" .. wikiFile .. "?width=1920"
  end

  -- Internet Archive: item pages -> the file download, Wayback captures -> the raw capture (im_)
  if url:find("archive.org", 1, true) then
    url = url:gsub("^(https?://)www%.archive%.org/", "%1archive.org/")
    url = url:gsub("^(https?://archive%.org/)details/([^/]+/.+)$", "%1download/%2")
    url = url:gsub("^(https?://web%.archive%.org/web/%d+)/", "%1im_/")
    return url
  end

  -- imgur.com/abc123 -> i.imgur.com/abc123.png (imgur serves the real format regardless of extension)
  local imgurID = url:match("^https?://imgur%.com/(%w+)$") or url:match("^https?://www%.imgur%.com/(%w+)$")
  if imgurID then
    return "https://i.imgur.com/" .. imgurID .. ".png"
  end

  -- github.com/user/repo/blob/branch/path -> raw.githubusercontent.com/user/repo/branch/path
  local ghUser, ghRepo, ghPath = url:match("^https?://github%.com/([^/]+)/([^/]+)/blob/([^?#]+)")
  if not ghUser then
    ghUser, ghRepo, ghPath = url:match("^https?://github%.com/([^/]+)/([^/]+)/raw/([^?#]+)")
  end
  if ghUser then
    return "https://raw.githubusercontent.com/" .. ghUser .. "/" .. ghRepo .. "/" .. ghPath
  end

  url = url:gsub([[^http%://onedrive%.live%.com/redir?]], [[https://onedrive.live.com/download?]])
  url = url:gsub("pastebin%.com/([a-zA-Z0-9]*)$", "pastebin.com/raw.php?i=%1")

  return url
end

---Splits a url into the "host/path" form the rules are matched against.
---@param url string
---@return string? site
function _M.site_of(url)
  if type(url) ~= "string" then return nil end

  if not string.match(url, "^(%w-)://") then
    url = "http://" .. url
  end

  local _, _, _, site, data = string.find(url, "^(%w-)://([^/]*)/?(.*)")
  if not site or site == "" then return nil end
  return site:lower() .. "/" .. (data or "")
end

local Whitelist = {}
Whitelist.__index = Whitelist

---Builds a whitelist from {type, text} entries. Invalid entries are skipped.
---@param entries table[]
function _M.new(entries)
  local wl = setmetatable({ whitelist = {}, blacklist = {} }, Whitelist)

  for _, entry in ipairs(entries) do
    local typ, txt = entry[1], entry[2]
    if _M.validate_entry(typ, txt) then
      local pat, isBlacklist = compile(typ, txt)
      local list = isBlacklist and wl.blacklist or wl.whitelist
      list[#list + 1] = pat
    end
  end

  return wl
end

---@return { whitelist: string[], blacklist: string[] }
function Whitelist:GetTable()
  return {
    whitelist = self.whitelist,
    blacklist = self.blacklist,
  }
end

---@param url string
---@return boolean ok
---@return string reason
function Whitelist:check_url(url)
  if type(url) ~= "string" then
    return false, "url is not a string"
  end

  if not string.match(url, "^(%w-)://") then
    url = "http://" .. url
  end

  local hookResult = hook.Run("CanAccessUrl", url)
  if hookResult == true then return true, "allowed by hook"
  elseif hookResult == false then
    return false, "blocked by hook"
  end

  local site = _M.site_of(url)
  if not site then
    return false, "malformed url"
  end

  -- A pattern that errors fails closed: a broken blacklist entry blocks, a broken whitelist entry allows nothing
  for _, pat in ipairs(self.blacklist) do
    local ok, matched = pcall(string.match, site, pat)
    if not ok or matched then
      return false, "blacklisted"
    end
  end

  for _, pat in ipairs(self.whitelist) do
    local ok, matched = pcall(string.match, site, pat)
    if ok and matched then
      return true, "allowed by whitelist"
    end
  end

  return false, "not whitelisted"
end

return _M

