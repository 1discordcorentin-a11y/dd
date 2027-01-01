-- oink.industries
-- lua source: lua/autorun/glide_tuning_00_core.lua

GlideTuning = GlideTuning or {}
GlideTuning.Registry = GlideTuning.Registry or {}

function GlideTuning.Register( mainModel, tuningModel, options )
    options = options or {}
    mainModel = string.lower( mainModel )

    GlideTuning.Registry[mainModel] = {
        model = tuningModel,
        offsetPos = ( options.offset and options.offset.pos ) or Vector( 0, 0, 0 ),
        offsetAng = ( options.offset and options.offset.ang ) or Angle( 0, 0, 0 )
    }
end

function GlideTuning.GetConfig( model )
    if not model then return nil end
    return GlideTuning.Registry[string.lower( model )]
end

function GlideTuning.FindTuningProp( veh )
    if not IsValid( veh ) then return nil end

    if IsValid( veh.TuningProp ) then return veh.TuningProp end

    local cfg = GlideTuning.GetConfig( veh:GetModel() )
    if not cfg then return nil end

    for _, child in ipairs( veh:GetChildren() ) do
        if IsValid( child ) and child:GetModel() == cfg.model then
            return child
        end
    end

    return nil
end

