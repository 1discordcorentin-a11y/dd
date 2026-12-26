-- oink.industries
-- lua source: addons/content_pr_lbdh/lua/entities/es_siren_base/cl_init.lua
include('shared.lua');

local RoundedBox = draw.RoundedBox;
local SimpleText = draw.SimpleText;
local SetDrawColor = surface.SetDrawColor;
local DrawRect = surface.DrawRect;
local Start3D2D = cam.Start3D2D;
local End3D2D = cam.End3D2D;

local Emerald = Color(46, 204, 113);
local Alizarin = Color(231, 76, 60);
local Clouds = Color(236, 240, 241);
local MidnightBlue = Color(44, 62, 80);

local RenderDistance = 128 ^ 2;
local RenderOffset = Vector(0, 0, 25);

local Title = 'SIRENE';
local Subtitle = 'ATTAQUE DE BASE';

surface.CreateFont('EmergencySiren.0', {
    font = 'DermaDefault',
    extended = false,
    size = 48,
    weight = 700
});

surface.CreateFont('EmergencySiren.1', {
    font = 'DermaDefault',
    extended = true,
    size = 24,
    weight = 600
});

surface.CreateFont('EmergencySiren.2', {
    font = 'DermaBold',
    extended = true,
    size = 21,
    weight = 700
});

surface.CreateFont('EmergencySiren.3', {
    font = 'DermaBold',
    extended = true,
    size = 14,
    weight = 700
});

surface.CreateFont('EmergencySiren.4', {
    font = 'DermaBold',
    extended = true,
    size = 18,
    weight = 800
});

language.Add('es_siren_airraid', 'STH-10');
killicon.Add('es_siren_airraid', 'killicons/es_sth10', Alizarin);

function ENT:Draw()
    self:DrawModel();
end

local Pawn, Trace, Siren, Info;

local function OnFixedThink()
    Pawn = LocalPlayer();
    if (!IsValid(Pawn)) then return end

    Trace = Pawn:GetEyeTrace();

    if (!Trace or !IsValid(Trace.Entity) or !Trace.Entity.EmergencySiren or Pawn:EyePos():DistToSqr(Trace.HitPos) >= RenderDistance) then
        Siren = nil;
        return
    end

    Siren = Trace.Entity;
    Info = Siren.EmergencySiren;
end

local Position, Angles, State, Damage, Damaged, Offset;

local function OnRender()
    if (!IsValid(Siren) or !IsValid(Pawn) or !Info) then
        return
    end

    Offset = Info.Offset or RenderOffset;

    Angles = Pawn:EyeAngles();
    Position = Siren:GetPos() + Offset.x * Angles:Forward() + Offset.y * Angles:Right() + Offset.z * Angles:Up();
    
    State = Siren:GetState();

    Angles:RotateAroundAxis(Angles:Forward(), 90);
    Angles:RotateAroundAxis(Angles:Right(), 90);

    Start3D2D(Position, Angle(0, Angles.y, 90), .1);
        SetDrawColor(Clouds);
        DrawRect(120, 0, 240, 50);

        SimpleText(Title, 'EmergencySiren.1', 170, 2, State and Emerald or Alizarin);
        SimpleText(Subtitle, 'EmergencySiren.1', 170, 23, MidnightBlue);

		RoundedBox(4, 125, 5, 40, 40, State and Emerald or Alizarin);
    End3D2D();
end

timer.Remove('EmergencySiren.FixedThink');
timer.Create('EmergencySiren.FixedThink', .25, 0, OnFixedThink);

hook.Add('PostDrawOpaqueRenderables', 'EmergencySiren', OnRender);
