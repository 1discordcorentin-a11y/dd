-- oink.industries
-- lua source: addons/marnal_physblood/lua/ghm_physblood/sh_shaderver.lua
--[[ ============================================================================
  GHM PhysBlood  -  (c) 2026 Yosuf Nikchighamsari.  All rights reserved.

  This file is part of the published Garry's Mod addon "GHM PhysBlood".
  You are free to install and play with it in Garry's Mod.

  You may NOT decompile, deobfuscate, copy, re-pack, re-upload, resell, or
  redistribute this addon or any part of it, in any form, without the written
  permission of the author. Only the author holds the right to decompile or
  modify this source.

  If you want to use part of this in your own work, ask first.
============================================================================ ]]
GHMPB=GHMPB or{ }GHMPB.ShaderPrefix= "ghmpbb74_"GHMPB.ShaderPack= {version= "1.26.10" ,notes= "clear scarlet pools like 1.26.2 that stay red as they clot, and every blood type clearer; pools no longer see-through (opaque from 0.18 mm, thin smears still see-through); blood types from zombie up keep their own colour where two of them meet; blood on your screen blurs the world behind it like an eye focused on the drop; every blood type in its own colour, the flying drops in the same colour as the pools (synth, oil, and blue and purple for NPC packs); blood on your screen drawn as a liquid film that runs down the lens on the GPU (NVIDIA's gravity maps: big drops run in rivulets and leave a trail; thin smears tint the view, thick blood covers it); no more glitter of single white pixels where a pool reflects the sun; bullet holes on bodies (entry and exit); fresh blood looks wetter (it shines more until it gels); flowing pools show fine ripples carried with the flow, level inside; pools whose surface moves: drops send ring waves, flowing blood shows flow lines and catches the light, a pushing lip on pools a body bleeds into; floor-pools that keep flowing out from a bleeding body, big bubbles on fresh pools, brighter red spatter, no pale outline round dried blood, a see-through serum fringe only round pools a wound bled into" ,url= "https://drive.google.com/file/d/1uCtqrngXhVj_h3PHS8ekXseqFc-jQNYk/view?usp=sharing" ,page= "https://steamcommunity.com/sharedfiles/filedetails/?id=3824094759" ,files= {bake_ps30=617,bake_ps50=1627,blit_ps30=489,blit_ps50=397,bodyfilm_ps30=11943,bodyfilm_ps50=33986,bodystatic_ps30=11439,bodystatic_ps50=31349,clip_vs30=596,clip_vs50=565,copy_ps30=522,copy_ps50=540,drop_ps30=2213,drop_ps50=5551,drop_vs30=1066,drop_vs50=1753,dustaft_ps30=831,dustaft_ps50=1976,dustbody_ps30=3333,dustbody_ps50=8685,dustworld_ps30=3504,dustworld_ps50=9547,elem_ps30=2269,elem_ps50=3837,force_ps30=1685,force_ps50=3109,hole_ps30=2883,model_vs30=696,model_vs50=1208,modeldust_vs30=696,modeldust_vs50=1207,peek_ps30=543,peek_ps50=717,pforce_ps30=4500,pforce_ps50=7368,probeblur_ps30=1599,probeblur_ps50=2287,probeenv_ps30=832,probeenv_ps50=1023,reduce_ps30=1036,reduce_ps50=1791,screen_ps30=3448,sim_ps30=9046,sim_ps50=42367,simbody_ps30=7672,simbody_ps50=35741,stamp_ps30=9841,stamp_ps50=33254,surface_ps30=14722,surface_ps50=44550,surfstatic_ps30=13731,surfstatic_ps50=40886,unwrap_vs30=654,unwrap_vs50=861,world_vs30=753,world_vs50=1308,worlddust_vs30=753,worlddust_vs50=1308,
} ,
}

