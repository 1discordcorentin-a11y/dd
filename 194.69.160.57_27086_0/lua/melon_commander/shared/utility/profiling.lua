-- oink.industries
-- lua source: lua/melon_commander/shared/utility/profiling.lua
-- Profiling utilites
MelonCommander.Utility.Profiling = {
  Enabled = false,
  Sections = {}
}

function MelonCommander.Utility.Profiling.Begin(sectionName)
  if not MelonCommander.Utility.Profiling.Enabled then return end

  local call = {
    Start = 0,
    End = 0
  }

  local section = MelonCommander.Utility.Profiling.Sections[sectionName]
  if section == nil then
    section = {}
    MelonCommander.Utility.Profiling.Sections[sectionName] = section
  end

  call.Start = MelonCommander.Utility.Time.HighPrecisionMillis()
  local callIndex = table.insert(section, call)
  
  return callIndex
end

function MelonCommander.Utility.Profiling.End(sectionName, callIndex)
  if not MelonCommander.Utility.Profiling.Enabled then return end

  local call = MelonCommander.Utility.Profiling.Sections[sectionName][callIndex]
  if call == nil then return end

  call.End = MelonCommander.Utility.Time.HighPrecisionMillis()
end

function MelonCommander.Utility.Profiling.Report()
  print("--- MelonCommander performance report ---")

  for k, v in pairs(MelonCommander.Utility.Profiling.Sections) do
    local avg = 0
    for k, c in ipairs(v) do
      local delay = c.End - c.Start
      avg = avg + delay
    end

    avg = avg / #v

    print("\t"..k.."\t\t"..avg.."ms")
  end

  MelonCommander.Utility.Profiling.Sections = {}
end

