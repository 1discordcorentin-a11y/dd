-- oink.industries
-- lua source: vcmod??init_hdl
if !VC.Loaded then VC.Loaded = {} end local id = "hdl" if VC.Loaded[id] then return end VC.Loaded[id] = CurTime()  VC.Versions.vcmod_hdl = 1.102 VCMod_Hdl = VC.Versions.vcmod_hdl vcmod_hdl = VC.Versions.vcmod_hdl  if SERVER then VC.Include("vcmod/server/main_hdl.lua") else VC.Include("vcmod/client/main_hdl.lua") end local rs7 = "vc.check_msg_work_ALS_k4"  
