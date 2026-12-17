--!strict
--!optimize 2
--!native

-- || Yuri || --

--//===---------------------------------===//
--// Services
--//===---------------------------------===//

const RunService		= game:GetService('RunService')
const PlayersService	= game:GetService('Players')
const LightingService	= game:GetService('Lighting')
const AssetService		= game:GetService('AssetService')
const CollectionService	= game:GetService('CollectionService')

--//===---------------------------------===//
--// Cone
--//===---------------------------------===//

const ConeDegrees	: float32_t	= 110
const ConeMinimum	: float32_t	= 30
const ConeSpeed		: float32_t	= 14
const ConeNight		: float32_t	= 0.7
const ConeIndoor	: float32_t	= 0.45
const EagleDegrees	: float32_t	= 135
const EagleSpeed	: float32_t	= 22

const RangeMinimum	: float32_t	= 55
const RangeMaximum	: float32_t	= 600
const RangeSlack	: float32_t	= 1.1
const RangeNight	: float32_t	= 0.55
const RangeIndoor	: float32_t	= 0.6
const RangeNear		: float32_t	= 2
const EyeHeight		: float32_t	= 4.4

--//===---------------------------------===//
--// Resolution
--//===---------------------------------===//

const BlockSize		: size_t	= 12
const Columns		: size_t	= 64
const Rows			: size_t	= 32
const PlateDistance	: float32_t	= 20

--//===---------------------------------===//
--// Tones
--//===---------------------------------===//

const OutsideNear	: float32_t	= 0.3
const OutsideFar	: float32_t	= 0.42
const ShadeNear		: float32_t	= 0.36
const ShadeFar		: float32_t	= 0.58
const ShadeDepth	: float32_t	= 14
const ShadeWall		: float32_t	= 0.04
const ShadeWalls	: size_t	= 3
const PoolTone		: float32_t	= 0.08
const DarkNight		: float32_t	= 1
const DarkDay		: float32_t	= 0.52
const EdgeDegrees	: float32_t	= 7
const EdgeStart		: float32_t	= 0.3

--//===---------------------------------===//
--// Ambient
--//===---------------------------------===//

const AmbientRate		: float32_t	= 0.1
const LightSpeed		: float32_t	= 3
const LightBrightness	: float32_t	= 2
const LightMaximum		: size_t	= 128
const PoolMaximum		: size_t	= 4
const PoolFactor		: float32_t	= 0.7
const ProbeRays			: size_t	= 32
const ProbeHeight		: float32_t	= 1.4
const ProbeRange		: float32_t	= 30
const ProbeCeiling		: float32_t	= 40
const ProbeClosed		: float32_t	= 0.05
const ProbeOpen			: float32_t	= 0.5
const ProbeSide			: float32_t	= 0.35
const RoomClosing		: float32_t	= 6
const RoomOpening		: float32_t	= 1.5
const FogWeight			: float32_t	= 2
const FogDarken			: float32_t	= 0.35
const FogShorten		: float32_t	= 0.55

--//===---------------------------------===//
--// Rays
--//===---------------------------------===//

const RayLength	: float32_t	= 3000
const FrameShare: float32_t	= 0.2
const FrameLimit: float32_t	= 0.008
const Tolerance	: float32_t	= 14
const MoveStep	: float32_t	= 0.05
const Ahead		: float32_t	= 0.35
const Parallax	: float32_t	= 0.35
const Walked	: float32_t	= 12
const Lifetime	: float32_t	= 4
const Rechecks	: size_t	= 400
const FloorStep	: float32_t	= 4
const WallTop	: float32_t	= 1.6
const CutFine	: float32_t	= 0.13
const CutFast	: float32_t	= 0.3
const HiddenAt	: float32_t	= 0.5

--//===---------------------------------===//
--// Entities
--//===---------------------------------===//

const EntityTag		: string	= 'Seeable'
const EntitySlices	: size_t	= 4
const EntityRadius	: float32_t	= 1.2
const EntityFloor	: float32_t	= 10
const EntitySpeed	: float32_t	= 24

--//===---------------------------------===//
--// Constants
--//===---------------------------------===//

const NodesU	: size_t	= Columns * 2 + 1
const NodesV	: size_t	= Rows * 2 + 1
const NodesTotal: size_t	= NodesU * NodesV
const RowPair	: size_t	= NodesU * 2
const Width		: size_t	= Columns * BlockSize
const Height	: size_t	= Rows * BlockSize
const BlockHalf	: size_t	= BlockSize // 2
const RowBytes	: size_t	= Width * 4
const Bands		: size_t	= 512

const None		: size_t	= -1
const Unmeasured: size_t	= -2
const ShadeGap	: float32_t	= Tolerance / 255
const NearEdge	: float32_t	= RangeNear + 0.5

const Plane	: vector	= vector.create(1, 0, 1)
const Up	: vector	= vector.create(0, 1, 0)
const Far	: vector	= vector.create(1e6, 0, 1e6)

const Solid	: size_t	= 1
const Ghost	: size_t	= 2
const Entity: size_t	= 3

--//===---------------------------------===//
--// Instances
--//===---------------------------------===//

const LocalPlayer	: Player		= PlayersService.LocalPlayer :: Player
const Camera		: Camera		= workspace.CurrentCamera :: Camera

const ImageSize		: Vector2		= Vector2.new(Width, Height)
const Image			: EditableImage	= AssetService:CreateEditableImage({ Size = ImageSize } :: auto) :: auto

const Plate: Part 	= Instance.new('Part')
Plate.Name 			= 'Cone'
Plate.Anchored 		= true
Plate.CanCollide 	= false
Plate.CanQuery 		= false
Plate.CanTouch 		= false
Plate.CastShadow 	= false
Plate.Transparency 	= 1
Plate.Parent 		= Camera

const Screen: SurfaceGui = Instance.new('SurfaceGui')
Screen.Name 		= 'Cone'
Screen.Face 		= Enum.NormalId.Front
Screen.SizingMode 	= Enum.SurfaceGuiSizingMode.FixedSize
Screen.CanvasSize 	= ImageSize
Screen.MaxDistance 	= 1000
Screen.LightInfluence = 0
Screen.Active 		= false
Screen.ResetOnSpawn = false
Screen.Enabled 		= false
Screen.Adornee 		= Plate

do
	const Label: ImageLabel = Instance.new('ImageLabel')
	Label.Size 				= UDim2.fromScale(1, 1)
	Label.BackgroundTransparency = 1
	Label.BorderSizePixel	= 0
	Label.ImageColor3 		= Color3.new(0, 0, 0)
	Label.ImageContent 		= Content.fromObject(Image)
	Label.Parent 			= Screen
	Screen.Parent 			= LocalPlayer:WaitForChild('PlayerGui')
end

const Cast	= workspace.Raycast

const CastParams: RaycastParams	= RaycastParams.new()
CastParams.FilterType = Enum.RaycastFilterType.Exclude
CastParams.RespectCanCollide = false

--//===---------------------------------===//
--// Structure of Arrays
--//===---------------------------------===//

const Grid	: array<array<auto>>	= {}
const Blank	: array<auto>			= {}

const function Field<T>(Value: T): array<T>
	const Values: array<T>	= table.create(NodesTotal + 1, Value)
	const Slot	: size_t	= #Grid + 1
	Grid[Slot], Blank[Slot] = Values, Value
	return Values
end

const Known		: array<boolean>	= Field(false)
const Point		: array<vector>		= Field(Far)
const Flat		: array<vector>		= Field(Far)
const Normal	: array<vector>		= Field(Up)
const SeenFrom	: array<vector>		= Field(Far)
const SeenAt	: array<float32_t>	= Field(0)

const Shade	: array<float32_t>		= Field(OutsideFar)
const Split	: array<boolean>		= Field(false)
const CutH	: array<float32_t>		= Field(None)
const CutV	: array<float32_t>		= Field(None)
const FormH	: array<float32_t>		= Field(Unmeasured)
const FormV	: array<float32_t>		= Field(Unmeasured)

const Lit		: array<boolean>	= Field(false)
const LitStamp	: array<size_t>		= Field(0)
const LitSplit	: array<boolean>	= Field(false)
const LitRecut	: array<boolean>	= Field(false)
const LitH		: array<float32_t>	= Field(None)
const LitV		: array<float32_t>	= Field(None)

const Tone	: array<float32_t>		= Field(0)
const Weight: array<float32_t>		= Field(0)
const Dirty	: array<boolean>		= Field(true)

const JobStamp: array<size_t> 	= Field(0)

const IsBlock	: array<boolean>	= table.create(NodesTotal, false)
const PixelAt	: array<size_t>		= table.create(NodesTotal, 0)
const OwnerA	: array<size_t>		= table.create(NodesTotal, 0)
const OwnerB	: array<size_t>		= table.create(NodesTotal, 0)
const OwnerC	: array<size_t>		= table.create(NodesTotal, 0)
const OwnerD	: array<size_t>		= table.create(NodesTotal, 0)
const Middles	: array<size_t>		= { 1, NodesU, NodesU + 1, NodesU + 2, RowPair + 1 }

do
	const function Owner(U: size_t, V: size_t): size_t
		return if U >= 0 and V >= 0 and U < NodesU - 1 and V < NodesV - 1 then V * NodesU + U + 1 else NodesTotal + 1
	end

	for Index: size_t = 1, NodesTotal do
		const U: size_t, V: size_t 			= (Index - 1) % NodesU, (Index - 1) // NodesU
		
		const OddU: size_t, OddV: size_t	= U % 2, V % 2
		const LowU: size_t, LowV: size_t 	= U - OddU, V - OddV
		const BackU: size_t, BackV: size_t 	= LowU - 2 + OddU * 2, LowV - 2 + OddV * 2
		
		IsBlock[Index] = OddU + OddV == 0 and U < NodesU - 1 and V < NodesV - 1
		PixelAt[Index] = V * BlockHalf * RowBytes + U * BlockHalf * 4 + 3
		
		OwnerA[Index], OwnerB[Index] = Owner(LowU, LowV), Owner(BackU, LowV)
		OwnerC[Index], OwnerD[Index] = Owner(LowU, BackV), Owner(BackU, BackV)
	end
end

--//===---------------------------------===//
--// Window
--//===---------------------------------===//

const SpanFrom	: array<size_t>	= table.create(NodesV, 0)
const SpanTo	: array<size_t>	= table.create(NodesV, -2)

const Corners	: array<size_t>	= {}
const Blocks	: array<size_t>	= {}

local CornerCount: size_t, BlockCount: size_t = 0, 0
local CheckCursor: size_t = 0

local Ready: boolean, Unseen: boolean = false, true
local Lens: vector, Base: vector, Origin: vector = vector.zero, vector.zero, vector.zero
local AxisU: vector, AxisV: vector = vector.create(1, 0, 0), vector.create(0, 0, 1)
local StepU: vector, StepV: vector = vector.zero, vector.zero

local Fall: float32_t, Pitch: float32_t = 0, 0
local FirstU: size_t, FirstV: size_t = 0, 0

local PlateTurn: CFrame, PlateMiddle: vector, PlateScale: float32_t = CFrame.identity, vector.zero, 1
local LastFrame: CFrame, LastView: Vector2, LastLevel: float32_t 	= CFrame.identity, Vector2.zero, math.huge

--//===---------------------------------===//
--// Job
--//===---------------------------------===//

const Queue	: array<size_t>	= {}
const Full	: array<size_t>	= {}

local QueueCount: size_t, FullCount: size_t = 0, 0
local Phase: size_t, Cursor: size_t = 0, 1
local Expired: boolean, Drifted: boolean, Complete: boolean = false, false, false

local Casts: size_t, CastCost: float32_t, Pace: float32_t = 0, 3e-6, 1 / 60

const Kinds		: hash<Instance, size_t>	= {}
const Seen		: array<BasePart>			= {}
const SeenPlace	: array<CFrame>				= {}

local SeenCount: size_t, SeenCursor: size_t = 0, 0

--//===---------------------------------===//
--// Lights
--//===---------------------------------===//

const GlowCenter: array<vector>		= table.create(PoolMaximum, vector.zero)
const GlowRadius: array<float32_t>	= table.create(PoolMaximum, 0)

local GlowCount: size_t, GlowHeight: float32_t, GlowStamp: size_t 	= 0, 0, 1
local GlowPending: boolean, GlowExpired: boolean = true, false

--//===---------------------------------===//
--// Pose
--//===---------------------------------===//

local Root		: BasePart?	= nil
local RootFoot	: float32_t	= 3

local Eye: vector, Middle: vector = vector.zero, vector.create(0, 0, -1)
local Turn: float32_t, HalfAngle: float32_t, HalfCos: float32_t, HalfSin: float32_t = 0, 0, 1, 0
local Range: float32_t, Reach: float32_t = RangeMinimum, RangeMinimum
local TurnDegrees: float32_t, TurnSpeed: float32_t = ConeDegrees, ConeSpeed

local Light: float32_t, LightGoal: float32_t = 1, 1
local Room: float32_t, RoomGoal: float32_t, Fog: float32_t = 1, 1, 0
local Now: float32_t, Slice: size_t = 0, 0

--//===---------------------------------===//
--// Paint
--//===---------------------------------===//

const Pixels	: buffer		= buffer.create(Width * Height * 4)
const Between	: array<size_t>	= {}
const BandTone	: array<float32_t>	= table.create(Bands + 1, 0)
const BandForce	: array<float32_t>	= table.create(Bands + 1, 0)

local Repaint: boolean, Settled: boolean, Showing: boolean, Idle: float32_t = true, false, false, 0
local PaintEye: vector, PaintMiddle: vector = vector.zero, vector.zero
local PaintCos: float32_t, PaintRange: float32_t, PaintScale: float32_t = 0, 0, 0

const function Smooth(Value: float32_t): float32_t
	return Value * Value * (3 - 2 * Value)
end

for Band: size_t = 0, Bands do
	const Fraction: float32_t = Band / Bands
	BandTone[Band + 1] = math.lerp(OutsideNear, OutsideFar, Smooth(Fraction))
	BandForce[Band + 1] = 1 - Smooth(math.clamp((Fraction - EdgeStart) / (1 - EdgeStart), 0, 1))
end

--//===---------------------------------===//
--// Tracing
--//===---------------------------------===//

const function IsGhost(Part: BasePart): boolean
	return Part.Transparency >= HiddenAt or Part.LocalTransparencyModifier >= HiddenAt or Part:GetAttribute('SeeThrough') == true
end

const function Classify(Part: BasePart): size_t
	const Kind: size_t = if IsGhost(Part) then Ghost else Solid
	SeenCount += 1
	Kinds[Part], Seen[SeenCount], SeenPlace[SeenCount] = Kind, Part, Part.CFrame
	return Kind
end

const function Trace(From: vector, Along: vector): RaycastResult?
	for _ = 1, 24 do
		Casts += 1
		
		const Hit: RaycastResult? = Cast(workspace, From :: auto, Along :: auto, CastParams)
		
		if not Hit or (Kinds[Hit.Instance] or Classify(Hit.Instance :: BasePart)) == Solid then return Hit end
		
		const Next: vector	= (Hit.Position :: auto) + vector.normalize(Along) * 0.05
		const Rest: vector	= Along - (Next - From)
		
		if vector.dot(Rest, Along) <= 0 then return nil end
		
		From, Along = Next, Rest
	end
	
	return nil
end

const function Occlude(From: vector, Target: vector, Limit: size_t): (float32_t, size_t)
	const Offset: vector	= Target - From
	const Length: float32_t	= vector.magnitude(Offset)
	const Finish: float32_t	= Length * 0.9995 - 0.05
	const Along	: vector	= Offset / Length
	
	local Found: size_t, First: float32_t, Distance: float32_t = 0, 0, 0
	
	while Distance < Finish and Found < Limit do
		Casts += 1
		
		const Hit: RaycastResult? = Cast(workspace, (From + Along * Distance) :: auto, (Along * (Length - Distance)) :: auto, CastParams)
		
		if not Hit then break end
		
		Distance += Hit.Distance
		
		if Distance < Finish and (Kinds[Hit.Instance] or Classify(Hit.Instance :: BasePart)) == Solid then
			if Found == 0 then First = Distance end
			Found += 1
		end
		
		Distance += 0.08
	end
	
	if Found == 0 then return 0, 0 end
	
	return math.lerp(ShadeNear, ShadeFar, Smooth(math.min((Length - First) / ShadeDepth, 1))), Found
end

const function Look(Ground: vector): (vector, vector)
	const Along	: vector			= vector.normalize(Ground - Lens) * RayLength
	const Hit	: RaycastResult?	= Trace(Lens, Along)
	
	if not Hit then return Lens + Along, Up end
	
	const Place: vector, Face: vector = Hit.Position :: auto, Hit.Normal :: auto
	
	if Face.y > 0.9 and Place.y > Base.y + EyeHeight then
		const Back: vector			= AxisV * WallTop
		const Side: RaycastResult?	= Trace(Place + Back - Up * 0.25, -Back)
		if Side then return (Side.Position :: auto) + (Side.Normal :: auto) * 0.04, Side.Normal :: auto end
	end
	
	return Place + Face * 0.04, Face
end

--//===---------------------------------===//
--// Nodes
--//===---------------------------------===//

const function Mark(Index: size_t): ()
	Dirty[OwnerA[Index]], Dirty[OwnerB[Index]], Dirty[OwnerC[Index]], Dirty[OwnerD[Index]] = true, true, true, true
	Repaint = true
end

const function Observe(Index: size_t): boolean
	const Target: vector, Face: vector = Look(Origin + StepU * ((Index - 1) % NodesU) + StepV * ((Index - 1) // NodesU))
	const Drift: float32_t = vector.magnitude(Target - Point[Index])
	
	if Drift > 0.05 then
		JobStamp[Index], LitStamp[Index] 	= 0, 0
		GlowPending, Repaint 				= true, true
	end
	
	if Drift > 0 or vector.magnitude(Lens - SeenFrom[Index]) >= 0.5 then
		FormH[Index], FormH[math.max(Index - 1, 1)] 		= Unmeasured, Unmeasured
		FormV[Index], FormV[math.max(Index - NodesU, 1)] 	= Unmeasured, Unmeasured
	end
	
	Known[Index], Point[Index], Flat[Index], Normal[Index] = true, Target, Target * Plane, Face
	SeenFrom[Index], SeenAt[Index] = Lens, Now
	return Drift > 0.05
end

const function IsStale(Index: size_t): boolean
	const Moved: float32_t = vector.magnitude(Lens - SeenFrom[Index])
	return Moved > Walked or Now - SeenAt[Index] > Lifetime or Moved * math.abs(Point[Index].y - Base.y) > Parallax * (Lens.y - Base.y)
end

--//===---------------------------------===//
--// Grid
--//===---------------------------------===//

const function Rebuild(Level: float32_t, U: vector, V: vector, NewFall: float32_t, NewPitch: float32_t, Center: vector): ()
	const Inherit: boolean = Ready and Level == Base.y and vector.dot(U, AxisU) > 0.99999 and math.abs(NewFall - Fall) < 1e-3
	
	const OldKnown, OldPoint, OldNormal, OldShade, OldLit = table.clone(Known), table.clone(Point), table.clone(Normal), table.clone(Shade), table.clone(Lit)
	const OldOrigin: vector, OldU: float32_t, OldV: float32_t = Origin, Pitch, Pitch / Fall

	for Slot: size_t, Values: array<auto> in Grid do
		const Value: auto = Blank[Slot]
		for Index: size_t = 1, NodesTotal do Values[Index] = Value end
	end

	AxisU, AxisV, Fall, Pitch = U, V, NewFall, NewPitch
	
	StepU, StepV 	= U * (NewPitch / 2), V * (NewPitch / NewFall / 2)
	FirstU, FirstV 	= -(Columns // 2), -(Rows // 2)
	
	Base 		= vector.create(Center.x, Level, Center.z)
	Origin 		= Base + StepU * (FirstU * 2) + StepV * (FirstV * 2)
	
	Ready, Unseen, Repaint, GlowPending, Complete, Phase = true, true, true, true, false, 0

	PlateMiddle = (StepU * (NodesU - 1) + StepV * (NodesV - 1)) / 2
	PlateScale 	= PlateDistance / vector.magnitude(Origin + PlateMiddle - Lens)
	PlateTurn 	= CFrame.fromMatrix(vector.zero :: auto, (-U) :: auto, (-V) :: auto)
	Plate.Size 	= (vector.create(Columns * NewPitch, Rows * NewPitch / NewFall, 0) * PlateScale + vector.create(0, 0, 0.05)) :: auto

	if not Inherit then return end
	
	const Offset: vector = Origin - OldOrigin
	
	for Row: size_t = 0, NodesV - 1, 2 do
		const FromV: size_t = math.round((vector.dot(Offset, V) + Row / 2 * NewPitch / NewFall) / OldV) * 2
		
		if FromV < 0 or FromV >= NodesV then continue end
		
		for Column: size_t = 0, NodesU - 1, 2 do
			const FromU: size_t = math.round((vector.dot(Offset, U) + Column / 2 * NewPitch) / OldU) * 2
			const From: size_t, To: size_t = FromV * NodesU + FromU + 1, Row * NodesU + Column + 1
			
			if FromU < 0 or FromU >= NodesU or not OldKnown[From] then continue end
			
			Known[To], Point[To], Flat[To], Normal[To] = true, OldPoint[From], OldPoint[From] * Plane, OldNormal[From]
			Shade[To], Lit[To], SeenAt[To] = OldShade[From], OldLit[From], -math.huge
		end
	end
end

const function Carry(List: array<size_t>, Count: size_t, ShiftU: size_t, ShiftV: size_t, Done: size_t): (size_t, size_t)
	local Kept: size_t, Before: size_t = 0, 0
	
	for Slot: size_t = 1, Count do
		const U: size_t, V: size_t = (List[Slot] - 1) % NodesU - ShiftU, (List[Slot] - 1) // NodesU - ShiftV
		
		if U >= 0 and U < NodesU and V >= 0 and V < NodesV then
			Kept += 1
			List[Kept] = V * NodesU + U + 1
		end
		
		if Slot < Done then Before = Kept end
	end
	
	return Kept, Before + 1
end

const function Shift(BlocksU: size_t, BlocksV: size_t): ()
	const ShiftU: size_t, ShiftV: size_t = BlocksU * 2, BlocksV * 2
	
	const Offset	: size_t	= ShiftV * NodesU + ShiftU
	const RowFrom	: size_t	= if ShiftV > 0 then NodesV - ShiftV else 0
	const ColumnFrom: size_t	= if ShiftU > 0 then NodesU - ShiftU else 0
	
	for Slot: size_t, Values: array<auto> in Grid do
		const Value: auto = Blank[Slot]
		
		table.move(Values, 1 + math.max(Offset, 0), NodesTotal + math.min(Offset, 0), 1 + math.max(-Offset, 0))
		
		for Index: size_t = RowFrom * NodesU + 1, (RowFrom + math.abs(ShiftV)) * NodesU do Values[Index] = Value end
		for Row: size_t = ColumnFrom + 1, NodesTotal, NodesU do
			for Index: size_t = Row, Row + math.abs(ShiftU) - 1 do Values[Index] = Value end
		end
	end

	FirstU += BlocksU
	FirstV += BlocksV
	
	Origin = Base + StepU * (FirstU * 2) + StepV * (FirstV * 2)
	Unseen, Repaint, GlowPending, Complete = true, true, true, false

	local QueueCursor: size_t, FullCursor: size_t = 1, 1
	
	QueueCount, QueueCursor = Carry(Queue, QueueCount, ShiftU, ShiftV, Cursor)
	FullCount, FullCursor 	= Carry(Full, FullCount, ShiftU, ShiftV, Cursor)
	Cursor 					= if Phase == 3 then FullCursor else QueueCursor

	const Jump: size_t = (ShiftV * Width + ShiftU) * BlockHalf * 4
	buffer.copy(Pixels, math.max(-Jump, 0), Pixels, math.max(Jump, 0), Height * RowBytes - math.abs(Jump))
end

const PartCorners: array<vector> = {
	vector.one, vector.create(-1, 1, 1), vector.create(1, -1, 1), vector.create(-1, -1, 1),
	vector.create(1, 1, -1), vector.create(-1, 1, -1), vector.create(1, -1, -1), -vector.one,
}

const function Invalidate(Part: BasePart, Place: CFrame): ()
	const Half: vector = (Part.Size :: auto) / 2
	
	if not Ready or vector.magnitude(((Place.Position :: auto) - Eye) * Plane) > Range + vector.magnitude(Half) then return end
	
	Expired, GlowExpired = true, true

	local Low: vector, High: vector = vector.one * math.huge, vector.one * -math.huge
	
	for _, Corner: vector in PartCorners do
		const Along: vector = ((Place * ((Half * Corner) :: auto)) :: auto) - Lens
		if Along.y > -1 then return end
		const Ground: vector	= Lens + Along * ((Base.y - Lens.y) / Along.y) - Origin
		const Node	: vector	= vector.create(vector.dot(Ground, AxisU) * 2 / Pitch, 0, vector.dot(Ground, AxisV) * 2 * Fall / Pitch)
		Low, High = vector.min(Low, Node), vector.max(High, Node)
	end
	
	for Row: size_t = math.max(Low.z // 1, 0), math.min(math.ceil(High.z), NodesV - 1) do
		for Index: size_t = Row * NodesU + 1 + math.max(Low.x // 1, 0), Row * NodesU + 1 + math.min(math.ceil(High.x), NodesU - 1) do
			SeenAt[Index] = -math.huge
		end
	end
end

--//===---------------------------------===//
--// Pools
--//===---------------------------------===//

const function IsLit(Target: vector): boolean
	for Slot: size_t = 1, GlowCount do
		const Offset: vector = Target - GlowCenter[Slot]
		if vector.magnitude(Offset * Plane) <= GlowRadius[Slot] and not Trace(GlowCenter[Slot], Offset) then return true end
	end
	return false
end

const function IsClear(Target: vector): boolean
	const Offset: vector	= (Target - Eye) * Plane
	const Length: float32_t	= vector.magnitude(Offset)
	return Length <= 1.5 or not Trace(Eye, Offset * (1 - 1.5 / Length))
end

const function SliceLit(A: size_t, B: size_t): float32_t
	const Side: boolean = Lit[A]
	
	if Side == Lit[B] then return None end
	
	const From: vector, Along: vector = Point[A], Point[B] - Point[A]
	local Low: float32_t, High: float32_t = 0, 1
	
	while High - Low > CutFine do
		const Center: float32_t = (Low + High) / 2
		if IsLit(From + Along * Center) == Side then Low = Center else High = Center end
	end
	
	return (Low + High) / 2
end

const function Glow(Limit: size_t): ()
	for Slot: size_t = 1, CornerCount do
		const Index: size_t = Corners[Slot]
		if LitStamp[Index] == GlowStamp or not Known[Index] then continue end
		
		const Before: boolean, After: boolean = Lit[Index], IsLit(Point[Index])
		LitStamp[Index], Lit[Index] = GlowStamp, After
		
		if Before ~= After then Mark(Index) end
		
		if Before or After then
			LitRecut[OwnerA[Index]], LitRecut[OwnerB[Index]], LitRecut[OwnerC[Index]], LitRecut[OwnerD[Index]] = true, true, true, true
		end
		
		if Casts > Limit then return end
	end

	for Slot: size_t = 1, BlockCount do
		const Quad: size_t = Blocks[Slot]
		
		if not LitRecut[Quad] then continue end
		
		const First: boolean	= Lit[Quad]
		const Mixed: boolean	= Lit[Quad + 2] ~= First or Lit[Quad + RowPair] ~= First or Lit[Quad + RowPair + 2] ~= First
		
		for _, Step: size_t in Middles do
			const Index: size_t = Quad + Step
			
			if LitStamp[Index] == GlowStamp then continue end
			
			if Mixed then
				if not Known[Index] then Observe(Index) end
				LitStamp[Index], Lit[Index] = GlowStamp, IsLit(Point[Index])
			else
				Lit[Index] = First
			end
		end
		
		if Mixed then
			for Row: size_t = Quad, Quad + RowPair, NodesU do LitH[Row], LitH[Row + 1] = SliceLit(Row, Row + 1), SliceLit(Row + 1, Row + 2) end
			for Index: size_t = Quad, Quad + 2 do LitV[Index], LitV[Index + NodesU] = SliceLit(Index, Index + NodesU), SliceLit(Index + NodesU, Index + RowPair) end
		end
		
		if Mixed or LitSplit[Quad] then LitSplit[Quad], Dirty[Quad], Repaint = Mixed, true, true end
		
		LitRecut[Quad] = false
		
		if Casts > Limit then return end
	end
	GlowPending = false
end

--//===---------------------------------===//
--// Shadows
--//===---------------------------------===//

local Work: (Limit: size_t) -> ()
do
	const JobShade	: array<float32_t>	= Field(None)
	const JobSplit	: array<boolean>	= Field(false)
	const JobOpened	: array<size_t>		= Field(0)
	const JobForced	: array<size_t>		= Field(0)
	const JobH		: array<float32_t>	= Field(None)
	const JobV		: array<float32_t>	= Field(None)
	const JobStampH	: array<size_t>		= Field(0)
	const JobStampV	: array<size_t>		= Field(0)
	const Walls		: array<size_t>		= Field(0)
	const Steady	: array<boolean>	= Field(false)

	local JobEye: vector, JobStart: float32_t, JobCut: float32_t = vector.zero, 0, CutFast
	local Current: size_t, Whole: boolean, Recount: boolean		 = 1, false, false

	const function IsApart(A: size_t, B: size_t): boolean
		const Face	: vector	= Normal[A]
		const Alike	: float32_t	= vector.dot(Face, Normal[B])
		return Alike < 0.5 or math.abs(vector.dot(Point[B] - Point[A], Face)) > (if Alike > 0.95 then 0.25 else Pitch * 0.3)
	end

	const function Enqueue(Facing: float32_t): ()
		const Ground: vector = Eye * Plane
		const Finish: float32_t, Close: float32_t = Range + Pitch * 2, Pitch * 3
		
		QueueCount = 0
		
		for Slot: size_t = 1, CornerCount do
			const Index: size_t = Corners[Slot]
			if JobStamp[Index] == Current or not Known[Index] then continue end
			
			const Offset: vector	= Flat[Index] - Ground
			const Length: float32_t	= vector.magnitude(Offset)
			
			if Length < Close or (Length < Finish and vector.dot(Offset, Middle) > Facing * Length) then
				QueueCount += 1
				Queue[QueueCount] = Index
			end
		end
	end

	const function Darken(Index: size_t, Extra: float32_t): ()
		if JobStamp[Index] == Current then return end
		if IsStale(Index) then Observe(Index) end
		
		const Value: float32_t = Occlude(JobEye, Point[Index], 1)
		
		JobStamp[Index], JobShade[Index] = Current, if Value > 0 then Value + Extra else 0
		
		QueueCount += 1
		Queue[QueueCount] 		= Index
	end

	const function Follow(Center: size_t, A: size_t, B: size_t, Next: size_t): ()
		const Value: float32_t = JobShade[Center]
		if math.min(math.abs(Value - JobShade[A]), math.abs(Value - JobShade[B])) <= ShadeGap or not IsBlock[Next] or JobForced[Next] == Current then return end
		
		JobForced[Next] = Current
		
		if JobOpened[Next] == Current and not JobSplit[Next] then
			QueueCount += 1
			Queue[QueueCount] = Next
		end
	end

	const function SliceEdge(A: size_t, B: size_t, Step: vector, Forms: array<float32_t>, Cuts: array<float32_t>, Stamps: array<size_t>): ()
		if Stamps[A] == Current then return end
		
		const PointA: vector, PointB: vector, ShadeA: float32_t, ShadeB: float32_t = Point[A], Point[B], JobShade[A], JobShade[B]
		local Low: float32_t, High: float32_t = 0, 1
		
		if Forms[A] == Unmeasured then
			Forms[A] = None
			
			if IsApart(A, B) then
				const FaceA: vector, FaceB: vector = Normal[A], Normal[B]
				const Ground: vector = Origin + StepU * ((A - 1) % NodesU) + StepV * ((A - 1) // NodesU)
				
				while High - Low > CutFine do
					const Center: float32_t = (Low + High) / 2
					const Target: vector, Face: vector = Look(Ground + Step * Center)
					const GapA: float32_t	= math.abs(vector.dot(Target - PointA, FaceA)) - vector.dot(Face, FaceA) * 4
					const GapB: float32_t	= math.abs(vector.dot(Target - PointB, FaceB)) - vector.dot(Face, FaceB) * 4
					if GapA <= GapB then Low = Center else High = Center end
				end
				
				Forms[A] = (Low + High) / 2
			end
		end
		
		Stamps[A], Cuts[A] = Current, Forms[A]
		
		if Forms[A] >= 0 or math.min(ShadeA, ShadeB) < 0 or math.abs(ShadeA - ShadeB) <= ShadeGap then return end
		
		const Along: vector, Border: float32_t, Rising: boolean = PointB - PointA, (ShadeA + ShadeB) / 2, ShadeA < ShadeB
		
		while High - Low > JobCut do
			const Center: float32_t = (Low + High) / 2
			if (Occlude(JobEye, PointA + Along * Center, 1) < Border) == Rising then Low = Center else High = Center end
		end
		
		Cuts[A] = (Low + High) / 2
	end

	function Work(Limit: size_t): ()
		if Phase == 0 then
			const Moved: boolean, Age: float32_t = vector.magnitude(Eye - JobEye) > MoveStep, Now - JobStart
			
			if Moved or Drifted or Expired or Age > Lifetime or (JobCut == CutFast and Age > 0.15) then
				Whole, Recount, JobCut = not Moved, not Moved or Expired, if Moved then CutFast else CutFine
				Drifted, Expired, Complete, JobEye, JobStart = false, false, false, Eye, Now
				Current += 1
			elseif Complete then
				return
			end
			
			Enqueue(math.cos(math.min(HalfAngle + Ahead, math.pi)))
			
			if QueueCount == 0 and not Moved then
				Enqueue(-2)
				Complete = QueueCount == 0
			end
			
			if QueueCount == 0 then return end
			FullCount, Phase, Cursor = 0, 1, 1
		end

		local Slot: size_t = Cursor
		
		if Phase == 1 then
			while Slot <= QueueCount and Casts < Limit do
				const Index	: size_t	= Queue[Slot]
				const Due	: boolean	= (Index // 2 + Current) % 3 == 0
				
				if Due or Recount or not Steady[Index] then
					const Before	: size_t	= Walls[Index]
					const Counting	: boolean	= Due or Before == 0
					const Value: float32_t, Found: size_t = Occlude(JobEye, Point[Index], if Counting then ShadeWalls else 1)
					const Depth: size_t = if Counting or Value == 0 then Found else Before
					Steady[Index], Walls[Index], JobShade[Index] = true, Depth, math.max(Value + (Depth - 1) * ShadeWall, 0)
				else
					JobShade[Index] = Shade[Index]
				end
				
				JobStamp[Index] = Current
				Slot += 1
			end
			
			if Slot > QueueCount then Phase, Slot = 2, 1 end
		end
		
		if Phase == 2 then
			while Slot <= QueueCount and Casts < Limit do
				const CornerA: size_t = Queue[Slot]
				Slot += 1
				
				if not IsBlock[CornerA] then continue end
				
				const CornerB: size_t, CornerC: size_t, CornerD: size_t = CornerA + 2, CornerA + RowPair, CornerA + RowPair + 2
				
				const ShadeA: float32_t, ShadeB: float32_t, ShadeC: float32_t, ShadeD: float32_t = JobShade[CornerA], JobShade[CornerB], JobShade[CornerC], JobShade[CornerD]
				const Lowest: float32_t, Highest: float32_t = math.min(ShadeA, ShadeB, ShadeC, ShadeD), math.max(ShadeA, ShadeB, ShadeC, ShadeD)
				
				JobOpened[CornerA], JobSplit[CornerA] = Current, false
				if Lowest < 0 then continue end

				const Extra	: float32_t	= math.max(Walls[CornerA], Walls[CornerB], Walls[CornerC], Walls[CornerD], 1) * ShadeWall - ShadeWall
				local Edge	: boolean	= Highest - Lowest > ShadeGap or JobForced[CornerA] == Current
				
				if not Edge then
					const ToneA: float32_t, ToneB: float32_t, ToneC: float32_t, ToneD: float32_t = Tone[CornerA], Tone[CornerB], Tone[CornerC], Tone[CornerD]
					Edge 	= math.max(ToneA, ToneB, ToneC, ToneD) - math.min(ToneA, ToneB, ToneC, ToneD) > Tolerance * 1.5 and (IsApart(CornerA, CornerB) or IsApart(CornerA, CornerC) or IsApart(CornerB, CornerD) or IsApart(CornerC, CornerD))
				end
				
				if not Edge and Whole then
					Darken(CornerA + NodesU + 1, Extra)
					Edge 	= math.abs(JobShade[CornerA + NodesU + 1] - ShadeA) > ShadeGap
				end
				
				if not Edge then continue end

				JobSplit[CornerA] = true
				Steady[CornerA], Steady[CornerB], Steady[CornerC], Steady[CornerD] = false, false, false, false
				FullCount += 1
				Full[FullCount] = CornerA
				
				for _, Step: size_t in Middles do Darken(CornerA + Step, Extra) end
				
				Follow(CornerA + 1, CornerA, CornerB, CornerA - RowPair)
				Follow(CornerA + NodesU, CornerA, CornerC, CornerA - 2)
				Follow(CornerB + NodesU, CornerB, CornerD, CornerB)
				Follow(CornerC + 1, CornerC, CornerD, CornerC)
			end
			
			if Slot > QueueCount then Phase, Slot = 3, 1 end
		end
		
		if Phase == 3 then
			while Slot <= FullCount and Casts < Limit do
				const Quad: size_t = Full[Slot]
				Slot += 1
				
				if not IsBlock[Quad] then continue end
				
				for Row: size_t = Quad, Quad + RowPair, NodesU do
					SliceEdge(Row, Row + 1, StepU, FormH, JobH, JobStampH)
					SliceEdge(Row + 1, Row + 2, StepU, FormH, JobH, JobStampH)
				end
				
				for Index: size_t = Quad, Quad + 2 do
					SliceEdge(Index, Index + NodesU, StepV, FormV, JobV, JobStampV)
					SliceEdge(Index + NodesU, Index + RowPair, StepV, FormV, JobV, JobStampV)
				end
			end
			if Slot > FullCount then Phase = 4 end
		end
		
		Cursor = Slot
		
		if Phase < 4 then return end

		for Place: size_t = 1, QueueCount do
			const Index: size_t = Queue[Place]
			
			if math.abs(Shade[Index] - JobShade[Index]) > 0.002 then
				Shade[Index] = JobShade[Index]
				Mark(Index)
			end
			
			if Split[Index] ~= JobSplit[Index] then Split[Index], Dirty[Index], Repaint = JobSplit[Index], true, true end
		end
		
		for Place: size_t = 1, FullCount do
			const Quad: size_t = Full[Place]
			
			if not IsBlock[Quad] then continue end
			
			for Row: size_t = Quad, Quad + RowPair, NodesU do
				for Index: size_t = Row, Row + 2 do
					if CutH[Index] ~= JobH[Index] or CutV[Index] ~= JobV[Index] then
						CutH[Index], CutV[Index] = JobH[Index], JobV[Index]
						Mark(Index)
					end
				end
			end
		end
		
		Phase = 0
	end
end

--//===---------------------------------===//
--// Entities
--//===---------------------------------===//

const EntityBody	: array<BasePart | false>	= {}
const EntityGoal	: array<float32_t>			= {}
const EntityFade	: array<float32_t>			= {}
local EntityCount	: size_t					= 0
const EntityOffsets	: array<vector>				= { vector.zero, vector.create(0, 1.4, 0), vector.create(0, -1.2, 0) }

const function IsSeen(Target: vector): boolean
	const Offset: vector	= (Target - Eye) * Plane
	const Length: float32_t	= vector.magnitude(Offset)
	
	if Length > Range + EntityRadius then return false end
	if Length > RangeNear + EntityRadius and math.abs(Offset.x * Middle.z - Offset.z * Middle.x) * HalfCos - vector.dot(Offset, Middle) * HalfSin > EntityRadius then return false end
	
	for _, Raise: vector in EntityOffsets do
		const Along: vector = Target - Eye + Raise
		if not Trace(Eye, Along * math.max(1 - EntityRadius * 0.5 / vector.magnitude(Along), 0.01)) then return true end
	end
	
	return false
end

--//===---------------------------------===//
--// Handling
--//===---------------------------------===//

local Apply: (Slot: size_t, Fade: float32_t, Before: float32_t) -> ()
do
	const Effects: hash<string, boolean> = {
		ParticleEmitter = true,
		Trail 			= true,
		Beam 			= true,
		PointLight 		= true,
		SpotLight 		= true,
		SurfaceLight 	= true,
		Highlight 		= true,
		Fire 			= true,
		Smoke 			= true,
		Sparkles 		= true,
		BillboardGui 	= true,
	}
	
	const EntitySlot	: hash<Instance, size_t>	= {}
	const EntityQueued	: hash<Instance, boolean>	= {}
	const EffectState	: hash<Instance, boolean>	= {}

	const EntityModel	: array<Instance>							= {}
	const EntityHumanoid: array<Humanoid | false>					= {}
	const EntityName	: array<Enum.HumanoidDisplayDistanceType>	= {}
	const EntitySkins	: array<array<auto>>						= {}
	const EntityEffects	: array<array<auto>>						= {}
	const EntityLinks	: array<array<RBXScriptConnection>>			= {}

	const EntityFields: array<array<auto>> = {
		EntityModel, EntityBody, EntityHumanoid, EntityName, EntitySkins,
		EntityEffects, EntityLinks, EntityGoal, EntityFade,
	} :: auto

	const Lamps		: array<Light>				= {}
	const LampSlot	: hash<Instance, size_t>	= {}
	local LampCount	: size_t					= 0
	
	const PoolCenter	: array<vector>		= table.create(PoolMaximum + 1, vector.zero)
	const PoolRadius	: array<float32_t>	= table.create(PoolMaximum + 1, 0)
	const PoolDistance	: array<float32_t>	= table.create(PoolMaximum + 1, math.huge)

	const ProbeDirections: array<vector> 	= table.create(ProbeRays, vector.zero)
	
	for Slot: size_t = 1, ProbeRays do
		const Angle: float32_t = Slot * 2 * math.pi / ProbeRays
		ProbeDirections[Slot] = vector.create(math.cos(Angle), 0, math.sin(Angle)) * ProbeRange
	end

	function Apply(Slot: size_t, Fade: float32_t, Before: float32_t): ()
		const Off: boolean = Fade >= 0.5
		EntityFade[Slot] = Fade
		
		for _, Skin: auto in EntitySkins[Slot] do Skin.LocalTransparencyModifier = Fade end
		
		if Off == (Before >= 0.5) then return end
		for _, Effect: auto in EntityEffects[Slot] do Effect.Enabled = not Off and EffectState[Effect] end
		
		if const Humanoid: Humanoid | false = EntityHumanoid[Slot] then
			Humanoid.DisplayDistanceType = if Off then Enum.HumanoidDisplayDistanceType.None else EntityName[Slot]
		end
	end

	const function Collect(Model: Instance): ()
		EntityQueued[Model] = nil
		
		const Slot: size_t? = EntitySlot[Model]
		
		if not Slot then return end

		for _, Skin: auto in EntitySkins[Slot] do Kinds[Skin] = nil end
		
		for _, Effect: auto in EntityEffects[Slot] do
			if not Effect:IsDescendantOf(Model) then EffectState[Effect] = nil end
		end

		const Skins: array<auto>, Glows: array<auto> 	= {}, {}
		local SkinCount: size_t, GlowsCount: size_t 	= 0, 0
		
		if Model:IsA('BasePart') then SkinCount, Skins[1], Kinds[Model] = 1, Model, Entity end
		
		for _, Item: Instance in Model:GetDescendants() do
			if Item:IsA('BasePart') then
				SkinCount += 1
				Skins[SkinCount], Kinds[Item] = Item, Entity
			elseif Item:IsA('Decal') then
				SkinCount += 1
				Skins[SkinCount] = Item
			elseif Effects[Item.ClassName] then
				GlowsCount += 1
				Glows[GlowsCount] = Item
				if EffectState[Item] == nil then EffectState[Item] = (Item :: auto).Enabled end
			end
		end

		const Humanoid: Humanoid? = Model:FindFirstChildOfClass('Humanoid')
		
		if Humanoid and Humanoid.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then EntityName[Slot] = Humanoid.DisplayDistanceType end
		
		EntityHumanoid[Slot], EntitySkins[Slot], EntityEffects[Slot] = Humanoid or false, Skins, Glows
		EntityBody[Slot] = Model:FindFirstChild('HumanoidRootPart') :: any or (Model :: auto):IsA('Model') and (Model :: auto).PrimaryPart or Skins[1] or false
		
		Apply(Slot, EntityFade[Slot], 0)
	end

	const function Release(Model: Instance): ()
		const Slot: size_t? = EntitySlot[Model]
		
		if not Slot then return end
		
		Apply(Slot, 0, EntityFade[Slot])
		
		for _, Link: RBXScriptConnection in EntityLinks[Slot] do Link:Disconnect() end
		for _, Skin: auto in EntitySkins[Slot] do Kinds[Skin] = nil end
		for _, Effect: auto in EntityEffects[Slot] do EffectState[Effect] = nil end
		
		EntitySlot[EntityModel[EntityCount]] = Slot
		EntitySlot[Model] = nil
		
		for _, Values: array<auto> in EntityFields do
			Values[Slot] = Values[EntityCount]
			Values[EntityCount] = nil
		end
		
		EntityCount -= 1
	end

	const function Acquire(Model: Instance): ()
		if EntitySlot[Model] then return end
		
		const function Request(): ()
			if EntityQueued[Model] then return end
			EntityQueued[Model] = true
			task.defer(Collect, Model)
		end
		
		EntityCount += 1
		
		const Slot: size_t = EntityCount
		
		EntitySlot[Model] 	= Slot
		EntityModel[Slot], EntityBody[Slot], EntityHumanoid[Slot], EntitySkins[Slot], EntityEffects[Slot] = Model, false, false, {}, {}
		EntityName[Slot], EntityGoal[Slot], EntityFade[Slot] = Enum.HumanoidDisplayDistanceType.None, 1, 1
		EntityLinks[Slot] 	= {
			Model.DescendantAdded:Connect(Request),
			Model.DescendantRemoving:Connect(Request),
			Model.AncestryChanged:Connect(function(): ()
				if not Model:IsDescendantOf(workspace) then Release(Model) end
			end),
		}
		
		Collect(Model)
	end

	const function Sense(): ()
		const Character	: Model?	= LocalPlayer.Character
		const Humanoid	: Humanoid?	= Character and Character:FindFirstChildOfClass('Humanoid')
		const Body		: BasePart?	= (Character and Character:FindFirstChild('HumanoidRootPart')) :: auto
		
		Root = Body
		
		if not Body or not Humanoid then return end

		const Eagle: boolean	= LocalPlayer:GetAttribute('EagleEyed')
		const Place: vector		= Body.Position :: auto
		
		RootFoot 				= Humanoid.HipHeight + Body.Size.Y / 2
		TurnDegrees, TurnSpeed 	= if Eagle then EagleDegrees else ConeDegrees, if Eagle then EagleSpeed else ConeSpeed

		local Count: size_t, Nearest: float32_t = 0, 0
		
		for Slot: size_t = 1, LampCount do
			const Lamp	: auto	= Lamps[Slot]
			const Holder: auto	= Lamp.Parent
			
			if not Holder or not Lamp.Enabled then continue end
			
			const Center: vector? = if Holder:IsA('BasePart') then Holder.Position elseif Holder:IsA('Attachment') then Holder.WorldPosition else nil
			
			if not Center then continue end
			
			const Distance: float32_t, Radius: float32_t = vector.magnitude((Center - Place) * Plane), math.max(Lamp.Range, 1)
			Nearest = math.max(Nearest, math.clamp(1 - Distance / Radius, 0, 1) * math.clamp(Lamp.Brightness / LightBrightness, 0, 1))
			
			if Distance > Range + Radius or (Count == PoolMaximum and Distance >= PoolDistance[PoolMaximum]) then continue end
			
			Count = math.min(Count + 1, PoolMaximum)
			
			local Spot: size_t = Count
			
			while Spot > 1 and PoolDistance[Spot - 1] > Distance do
				PoolCenter[Spot], PoolRadius[Spot], PoolDistance[Spot] = PoolCenter[Spot - 1], PoolRadius[Spot - 1], PoolDistance[Spot - 1]
				Spot -= 1
			end
			
			PoolCenter[Spot], PoolRadius[Spot], PoolDistance[Spot] = Center, math.clamp(Radius * PoolFactor, 4, 40), Distance
		end

		const Level: float32_t = if math.abs(Eye.y - GlowHeight) > 0.5 then Eye.y else GlowHeight
		local Glowing: size_t, Changed: boolean = 0, false
		
		for Slot: size_t = 1, Count do
			if not IsClear(PoolCenter[Slot]) then continue end
			Glowing += 1
			const Center: vector, Radius: float32_t = PoolCenter[Slot] * Plane + Up * Level, PoolRadius[Slot]
			if vector.magnitude(GlowCenter[Glowing] - Center) + math.abs(GlowRadius[Glowing] - Radius) > 0.1 then
				GlowCenter[Glowing], GlowRadius[Glowing], Changed = Center, Radius, true
			end
		end
		
		if Changed or Glowing ~= GlowCount then
			GlowCount, GlowHeight, GlowPending = Glowing, Level, true
			GlowStamp += 1
		end

		const From	: vector	= Place + Up * ProbeHeight
		local Sum	: float32_t	= 0
		
		for _, Along: vector in ProbeDirections do
			const Hit		: RaycastResult?	= Cast(workspace, From :: auto, Along :: auto, CastParams)
			const Fraction	: float32_t			= if Hit then Hit.Distance / ProbeRange else 1
			Sum += Fraction * Fraction
		end
		
		const Openness: float32_t = Smooth(math.clamp((Sum / ProbeRays - ProbeClosed) / (ProbeOpen - ProbeClosed), 0, 1))
		RoomGoal = if Cast(workspace, From :: auto, (Up * ProbeCeiling) :: auto, CastParams) then Openness else 1 - (1 - Openness) * ProbeSide

		const Clock		: float32_t		= LightingService.ClockTime
		const Atmosphere: Atmosphere?	= LightingService:FindFirstChildOfClass('Atmosphere')
		
		LightGoal 	= math.max(Smooth(math.clamp((Clock - 5) / 2.5, 0, 1)) * (1 - Smooth(math.clamp((Clock - 17.5) / 2.5, 0, 1))), Nearest)
		Fog 		= math.clamp(math.max((if Atmosphere then Atmosphere.Density else 0) * FogWeight, 1 - LightingService.FogEnd / 5000), 0, 1)
	end

	const function Filter(Character: Model): ()
		CastParams.FilterDescendantsInstances = { Character }
	end

	const function Enter(Item: Instance): ()
		if Item:IsA('BasePart') then
			if Item.CanQuery and not Kinds[Item] and not IsGhost(Item) then Invalidate(Item, Item.CFrame) end
		elseif Item:IsA('Humanoid') then
			const Model: Instance? = Item.Parent
			if Model and Model:IsA('Model') and PlayersService:GetPlayerFromCharacter(Model) ~= LocalPlayer then Acquire(Model) end
		elseif Item:IsA('Light') and LampCount < LightMaximum then
			LampCount += 1
			Lamps[LampCount], LampSlot[Item] = Item, LampCount
		end
	end

	const function Leave(Item: Instance): ()
		if const Slot: size_t? = LampSlot[Item] then
			const Last: Light = Lamps[LampCount]
			Lamps[Slot], LampSlot[Last] = Last, Slot
			Lamps[LampCount], LampSlot[Item] = nil :: auto, nil
			LampCount -= 1
		end
	end

	if LocalPlayer.Character then Filter(LocalPlayer.Character) end
	
	for _, Item: Instance in workspace:GetDescendants() do Enter(Item) end
	for _, Model: Instance in CollectionService:GetTagged(EntityTag) do Acquire(Model) end

	LocalPlayer.CharacterAdded:Connect(Filter)
	
	workspace.DescendantAdded:Connect(Enter)
	workspace.DescendantRemoving:Connect(Leave)
	
	CollectionService:GetInstanceAddedSignal(EntityTag):Connect(Acquire)

	const Sensing: thread = task.spawn(function(): ()
		while true do
			Sense()
			task.wait(AmbientRate)
		end
	end)
	
	script.Destroying:Connect(function(): ()
		RunService:UnbindFromRenderStep('Cone')
		
		task.cancel(Sensing)
		
		while EntityCount > 0 do Release(EntityModel[EntityCount]) end
		
		Screen:Destroy()
		Plate:Destroy()
		Image:Destroy()
	end)
end

--//===---------------------------------===//
--// Frame
--//===---------------------------------===//

RunService:BindToRenderStep('Cone', Enum.RenderPriority.Camera.Value + 2, function(Delta: float32_t): ()
	if not Root then return end
	
	Now 	+= Delta

	const Stand: CFrame = Root.CFrame
	const Place: vector, Facing: vector = Stand.Position :: auto, Stand.LookVector :: auto
	
	Light 	+= (LightGoal - Light) * (1 - math.exp(-LightSpeed * Delta))
	Room 	+= (RoomGoal - Room) * (1 - math.exp(-(if RoomGoal < Room then RoomClosing else RoomOpening) * Delta))
	Turn 	+= ((math.atan2(-Facing.x, -Facing.z) - Turn + math.pi) % (2 * math.pi) - math.pi) * (1 - math.exp(-TurnSpeed * Delta))
	
	HalfAngle 			= math.rad(math.max(ConeMinimum, TurnDegrees * math.lerp(ConeNight, 1, Light) * math.lerp(ConeIndoor, 1, Room))) / 2
	HalfCos, HalfSin 	= math.cos(HalfAngle), math.sin(HalfAngle)
	Middle 				= vector.create(-math.sin(Turn), 0, -math.cos(Turn))
	
	const Foot: vector 	= Place - Up * RootFoot
	
	Eye 	= Foot + Up * EyeHeight
	Slice 	= Slice % EntitySlices + 1
	
	for Slot: size_t = Slice, EntityCount, EntitySlices do
		const Body: BasePart | false = EntityBody[Slot]
		if not Body then continue end
		const Target: vector = Body.Position :: auto
		EntityGoal[Slot] = if math.abs(Target.y - Place.y) <= EntityFloor and (IsSeen(Target) or (IsLit(Target * Plane + Up * Eye.y) and IsClear(Target))) then 0 else 1
	end

	const Blend: float32_t = 1 - math.exp(-EntitySpeed * Delta)
	
	for Slot: size_t = 1, EntityCount do
		const Goal: float32_t, Fade: float32_t = EntityGoal[Slot], EntityFade[Slot]
		if Fade == Goal then continue end
		const Next: float32_t = math.lerp(Fade, Goal, Blend)
		Apply(Slot, if math.abs(Goal - Next) < 0.01 then Goal else Next, Fade)
	end
	
	const Frame: CFrame, View: Vector2 = Camera.CFrame, Camera.ViewportSize
	const Aim: vector 	= Frame.LookVector :: auto
	
	Lens 				= Frame.Position :: auto
	
	const Level	: float32_t	= if Ready and math.abs(Foot.y - Base.y) < FloorStep then Base.y else Foot.y
	const Above	: float32_t	= Lens.y - Level
	const Down	: boolean	= Aim.y < -0.2 and Above > 1
	
	if Down ~= Showing then Showing, Screen.Enabled = Down, Down end
	if not Down then return end

	if Frame ~= LastFrame or View ~= LastView or Level ~= LastLevel then
		LastFrame, LastView, LastLevel = Frame, View, Level
		
		const Tangent: float32_t 			= math.tan(math.rad(Camera.FieldOfView) / 2)
		
		const U: vector, Rise: vector 		= Frame.RightVector :: auto, (Frame.UpVector :: auto) * Tangent
		const V: vector, NewFall: float32_t = vector.normalize(vector.cross(U, Up)), -Aim.y
		
		const TopRay: vector, LowRay: vector 			= Aim + Rise, Aim - Rise
		const TopScale: float32_t, LowScale: float32_t 	= Above / math.max(-TopRay.y, 0.1), Above / math.max(-LowRay.y, 0.1)
		const Top: vector, Low: vector 					= Lens + TopRay * TopScale, Lens + LowRay * LowScale
		
		const Side: float32_t = Tangent * View.X / View.Y
		
		const TopHalf: float32_t, LowHalf: float32_t 	= Side * TopScale, Side * LowScale
		const Widest: float32_t, Center: vector 		= math.max(TopHalf, LowHalf), (Top + Low) / 2
		
		Reach = math.clamp(RangeSlack * math.max(vector.magnitude((Top + U * TopHalf - Foot) * Plane), vector.magnitude((Top - U * TopHalf - Foot) * Plane), vector.magnitude((Low + U * LowHalf - Foot) * Plane), vector.magnitude((Low - U * LowHalf - Foot) * Plane)), RangeMinimum, RangeMaximum)

		const Needed: float32_t = math.max(2 * Widest / (Columns - 4), vector.dot(Low - Top, V) * NewFall / (Rows - 4))
		
		if not Ready or Level ~= Base.y or Needed > Pitch or Needed < Pitch * 0.62 or vector.dot(U, AxisU) < 0.99999
			or math.abs(NewFall - Fall) > 1e-3 or vector.magnitude(Center - Origin - PlateMiddle) > Pitch * Rows / 2 then
			Rebuild(Level, U, V, NewFall, 2 ^ (math.ceil(math.log(Needed * 1.02, 2) * 4) / 4), Center)
		end

		const Across: float32_t = vector.dot(Top - Base, AxisU) / Pitch
		
		const Start: float32_t, Finish: float32_t = vector.dot(Top - Base, AxisV) * Fall / Pitch, vector.dot(Low - Base, AxisV) * Fall / Pitch
		
		const Spread: float32_t	= Widest / Pitch
		const ShiftU: size_t	= if math.abs(Across - FirstU - Columns / 2) > Columns / 2 - 0.5 - Spread then math.round(Across - Columns / 2) - FirstU else 0
		const ShiftV: size_t	= if Start < FirstV + 0.5 or Finish > FirstV + Rows - 0.5 then math.round((Start + Finish - Rows) / 2) - FirstV else 0
		
		if ShiftU ~= 0 or ShiftV ~= 0 then Shift(ShiftU, ShiftV) end

		const Margin	: float32_t	= 1 + math.abs(TopHalf - LowHalf) / (Finish - Start) / Pitch
		local Changed	: boolean	= false
		
		for Row: size_t = 1, NodesV, 2 do
			const Line	: float32_t	= (Row - 1) / 2 + FirstV
			const Inside: boolean	= Line >= Start - 1 and Line <= Finish + 1
			const Half	: float32_t	= math.lerp(TopHalf, LowHalf, (Line - Start) / (Finish - Start)) / Pitch + Margin
			const From	: size_t	= if Inside then math.max((Across - Half) // 1 - FirstU, 0) * 2 else 0
			const To	: size_t	= if Inside then math.min(math.ceil(Across + Half) - FirstU, Columns) * 2 else -2
			
			Changed = Changed or SpanFrom[Row] ~= From or SpanTo[Row] ~= To
			SpanFrom[Row], SpanTo[Row] = From, To
		end
		
		if Changed then
			Unseen, Repaint, GlowPending, Complete, CornerCount, BlockCount = true, true, true, false, 0, 0
			for Row: size_t = 1, NodesV, 2 do
				const First: size_t, From: size_t, To: size_t = (Row - 1) * NodesU + 1, SpanFrom[Row], SpanTo[Row]
				for Index: size_t = First + From, First + To, 2 do
					CornerCount += 1
					Corners[CornerCount] = Index
				end
				for Index: size_t = First + math.max(From, SpanFrom[Row + 2] or 0), First + math.min(To, SpanTo[Row + 2] or -2) - 2, 2 do
					BlockCount += 1
					Blocks[BlockCount] = Index
				end
			end
		end
		Plate.CFrame = PlateTurn + ((Lens + (Origin + PlateMiddle - Lens) * PlateScale - Up * 0.025) :: auto)
	end
	
	Range = math.max(RangeNear * 3, Reach * math.lerp(RangeNight, 1, Light) * math.lerp(RangeIndoor, 1, Room) * (1 - FogShorten * Fog))

	const Clock: float32_t = os.clock()
	Pace += (math.min(Delta, 0.1) - Pace) * 0.05
	
	const Budget: float32_t = math.clamp(Pace * FrameShare, 0.001, FrameLimit) / CastCost
	
	Casts = 0

	for _ = 1, math.min(SeenCount // 6 + 1, SeenCount) do
		SeenCursor = SeenCursor % SeenCount + 1
		const Part: BasePart, Was: CFrame 	= Seen[SeenCursor], SeenPlace[SeenCursor]
		const Before: size_t 				= Kinds[Part] or Ghost
		
		if Part.Parent and Before ~= Entity and SeenCount <= 1024 then
			const After: size_t, Is: CFrame = if IsGhost(Part) then Ghost else Solid, Part.CFrame
			const Still: boolean = Is:FuzzyEq(Was, 0.01)
			
			if Still and After == Before then continue end
			
			Kinds[Part], SeenPlace[SeenCursor] = After, Is
			
			if math.min(Before, After) ~= Solid then continue end
			
			Invalidate(Part, Is)
			if not Still then Invalidate(Part, Was) end
		else
			Seen[SeenCursor], SeenPlace[SeenCursor] = Seen[SeenCount], SeenPlace[SeenCount]
			Seen[SeenCount], SeenPlace[SeenCount] = nil :: auto, nil :: auto
			SeenCount -= 1
			
			if Before == Entity then continue end
			
			Kinds[Part] = nil
			if not Part.Parent then Invalidate(Part, Was) end
		end
	end

	if Unseen then
		Unseen = false
		for Slot: size_t = 1, CornerCount do
			if Known[Corners[Slot]] then continue end
			Drifted = Observe(Corners[Slot]) or Drifted
			if Casts > Budget * 3 then
				Unseen = true
				break
			end
		end
	end
	
	for _ = 1, math.min(Rechecks, CornerCount) do
		CheckCursor = CheckCursor % CornerCount + 1
		if not IsStale(Corners[CheckCursor]) then continue end
		Drifted = Observe(Corners[CheckCursor]) or Drifted
		if Casts > Budget * 0.35 then break end
	end
	
	if GlowExpired and not GlowPending then
		GlowExpired, GlowPending = false, GlowCount > 0
		GlowStamp += 1
	end
	
	if GlowPending then Glow(Budget * 0.5) end
	Work(Budget)
	
	if Casts > 100 then CastCost += (math.min((os.clock() - Clock) / Casts, 1e-5) - CastCost) * 0.05 end

	const Ground: vector	= Eye * Plane
	const Scale	: float32_t	= math.min(255 * math.lerp(DarkNight, DarkDay, Light) * (1 + FogDarken * Fog), 255)
	const Moved	: boolean	= vector.magnitude(Ground - PaintEye) * 100 + vector.magnitude(Middle - PaintMiddle) * 1000 + math.abs(HalfCos - PaintCos) * 1000 + math.abs(Range - PaintRange) * 50 + math.abs(Scale - PaintScale) * 5 > 1
	
	Idle = if Moved then 0 else Idle + Delta
	
	if Moved then PaintEye, PaintMiddle, PaintCos, PaintRange, PaintScale = Ground, Middle, HalfCos, Range, Scale end
	
	const Fine: boolean = Idle > 0.1
	
	if not (Moved or Repaint or (Fine and not Settled)) then return end
	Repaint, Settled = false, Fine

	const Flat: array<vector>, Shade: array<float32_t>, Lit: array<boolean>			= Flat, Shade, Lit
	const Tone: array<float32_t>, Weight: array<float32_t>, Dirty: array<boolean>	= Tone, Weight, Dirty
	
	const Split: array<boolean>, LitSplit: array<boolean>, Pixels: buffer 	= Split, LitSplit, Pixels
	const BandTone: array<float32_t>, BandForce: array<float32_t> 			= BandTone, BandForce
	
	const Forward: vector, EdgeCos: float32_t = Middle, HalfCos
	
	const EdgeScale: float32_t 	= 1 / (math.cos(math.max(HalfAngle - math.rad(EdgeDegrees), 0)) - EdgeCos)
	const BandScale: float32_t, PoolValue: float32_t = Bands / Range, PoolTone * Scale
	
	const Slack		: float32_t	= if Fine then 0.2 else 2.5
	const BlockDepth: float32_t	= Pitch / Fall

	local List: array<size_t>, Count: size_t = Corners, CornerCount
	
	for Pass: size_t = 1, 2 do
		for Slot: size_t = 1, Count do
			const Index	: size_t	= List[Slot]
			const Offset: vector	= Flat[Index] - Ground
			const Length: float32_t	= vector.magnitude(Offset)
			const Band	: size_t	= math.min(Length * BandScale // 1, Bands) + 1
			const Cover	: float32_t	= if Length <= NearEdge then 1 else (vector.dot(Offset, Forward) / Length - EdgeCos) * EdgeScale
			
			local Value: float32_t, Inside: float32_t = BandTone[Band] * Scale, 0
			
			if Cover > 0 and Band <= Bands then
				Inside = Smooth(math.min(Cover, 1))
				Value += Inside * BandForce[Band] * (Shade[Index] * Scale - Value)
			elseif Lit[Index] then
				Value = PoolValue
			end
			
			if Weight[Index] == Inside and math.abs(Value - Tone[Index]) <= Slack then continue end
			Tone[Index], Weight[Index] = Value, Inside
			Dirty[OwnerA[Index]], Dirty[OwnerB[Index]], Dirty[OwnerC[Index]], Dirty[OwnerD[Index]] = true, true, true, true
		end
		
		if Pass == 2 then break end
		List, Count = Between, 0
		
		for Slot: size_t = 1, BlockCount do
			const Quad: size_t 		= Blocks[Slot]
			
			if not (Split[Quad] or LitSplit[Quad]) then continue end
			
			const Touch: float32_t 	= Weight[Quad] + Weight[Quad + 2] + Weight[Quad + RowPair] + Weight[Quad + RowPair + 2]
			
			if not (if Touch > 0 then Split[Quad] else LitSplit[Quad]) then continue end
			
			for _, Step: size_t in Middles do
				Count += 1
				List[Count] = Quad + Step
			end
		end
	end

	local Painted: boolean = false
	
	for Slot: size_t = 1, BlockCount do
		const Quad: size_t = Blocks[Slot]
		
		if not (Moved or Dirty[Quad]) then continue end
		
		const InsideA: float32_t, InsideB: float32_t, InsideC: float32_t, InsideD: float32_t = Weight[Quad], Weight[Quad + 2], Weight[Quad + RowPair], Weight[Quad + RowPair + 2]
		
		const Even	: boolean	= InsideA == InsideB and InsideA == InsideC and InsideA == InsideD
		const Close	: boolean	= not (Even and InsideA == 1) and vector.magnitude(Flat[Quad] - Ground) < BlockDepth + NearEdge
		const Edge	: boolean	= Close or not Even
		
		if not (Edge or Dirty[Quad]) then continue end
		
		Dirty[Quad], Painted = false, true

		const Broken	: boolean	= if InsideA + InsideB + InsideC + InsideD > 0 then Split[Quad] else LitSplit[Quad]
		const Continuous: boolean	= Edge and math.max(vector.magnitude(Flat[Quad + RowPair + 2] - Flat[Quad]), vector.magnitude(Flat[Quad + RowPair] - Flat[Quad + 2])) < BlockDepth * 1.8
		
		const Span: size_t, Size: size_t = if Broken then 1 else 2, if Broken then BlockHalf else BlockSize
		
		const Share: float32_t	= 1 / Size
		
		for Quarter: size_t = 0, if Broken then 3 else 0 do
			const IndexA: size_t 		= Quad + Quarter % 2 + Quarter // 2 * NodesU
			const IndexB: size_t, IndexC: size_t = IndexA + Span, IndexA + Span * NodesU
			
			const IndexD	: size_t	= IndexC + Span
			const FirstByte	: size_t	= PixelAt[IndexA]
			const LastByte	: size_t	= FirstByte + (Size - 1) * RowBytes
			
			const WeightA: float32_t, WeightB: float32_t, WeightC: float32_t, WeightD: float32_t = Weight[IndexA], Weight[IndexB], Weight[IndexC], Weight[IndexD]
			
			const OnEdge: boolean 		= Continuous and (Close or WeightA ~= WeightB or WeightA ~= WeightC or WeightA ~= WeightD)
			
			local A: float32_t, B: float32_t, C: float32_t, D: float32_t = Tone[IndexA], Tone[IndexB], Tone[IndexC], Tone[IndexD]
			
			if OnEdge then A, B, C, D 	= Shade[IndexA] * Scale, Shade[IndexB] * Scale, Shade[IndexC] * Scale, Shade[IndexD] * Scale end
			
			local Cut: boolean 			= false
			
			local A2: float32_t, B2: float32_t, C2: float32_t, D2: float32_t = A, B, C, D
			local CoverA: float32_t, CoverB: float32_t, CoverC: float32_t, CoverD: float32_t = 0, 0, 0, 0
			
			if Broken then
				const InCone: boolean 		= WeightA + WeightB + WeightC + WeightD > 0
				
				const CutsH: array<float32_t>, CutsV: array<float32_t> = if InCone then CutH else LitH, if InCone then CutV else LitV
				
				const CutTop: float32_t 	= if math.abs(A - B) < Tolerance then None else CutsH[IndexA]
				const CutLow: float32_t 	= if math.abs(C - D) < Tolerance then None else CutsH[IndexC]
				const CutLeft: float32_t 	= if math.abs(A - C) < Tolerance then None else CutsV[IndexA]
				const CutRight: float32_t 	= if math.abs(B - D) < Tolerance then None else CutsV[IndexB]
				
				Cut = math.max(CutTop, CutLow, CutLeft, CutRight) >= 0
				
				if math.min(CutLeft, CutRight) >= 0 then
					CoverA, CoverB = 0.5 - CutLeft * Size, 0.5 - CutRight * Size
					CoverC, CoverD = CoverA + Size, CoverB + Size
					A2, B2, C, D = C, D, A, B
				elseif math.min(CutTop, CutLow) >= 0 then
					CoverA, CoverC = 0.5 - CutTop * Size, 0.5 - CutLow * Size
					CoverB, CoverD = CoverA + Size, CoverC + Size
					A2, C2, B, D = B, D, A, C
				elseif math.max(CutTop, CutLow) >= 0 and math.max(CutLeft, CutRight) >= 0 then
					const AtRight: size_t, AtLow: size_t = if CutRight >= 0 then 1 else 0, if CutLow >= 0 then 1 else 0
					
					const GapX: float32_t	= math.max(math.abs(AtRight - math.max(CutTop, CutLow)), 0.02)
					const GapY: float32_t	= math.max(math.abs(AtLow - math.max(CutLeft, CutRight)), 0.02)
					
					const Tall: float32_t	= GapX * GapY / vector.magnitude(vector.create(GapX, GapY, 0)) * Size
					
					const SlopeX: float32_t, SlopeY: float32_t = Tall / GapX, Tall / GapY
					
					CoverA = Tall + 0.5 - AtRight * SlopeX - AtLow * SlopeY
					CoverB = Tall + 0.5 - (1 - AtRight) * SlopeX - AtLow * SlopeY
					CoverC = Tall + 0.5 - AtRight * SlopeX - (1 - AtLow) * SlopeY
					CoverD = Tall + 0.5 - (1 - AtRight) * SlopeX - (1 - AtLow) * SlopeY
					
					local Lone: float32_t = 0
					
					if AtRight + AtLow == 2 then
						Lone, D = D, (B + C) * 0.5
					elseif AtRight == 1 then
						Lone, B = B, (A + D) * 0.5
					elseif AtLow == 1 then
						Lone, C = C, (A + D) * 0.5
					else
						Lone, A = A, (B + C) * 0.5
					end
					
					A2, B2, C2, D2 = Lone, Lone, Lone, Lone
				else
					Cut = false
				end
			end

			if not OnEdge and not Cut then
				const StepL: float32_t, StepR: float32_t 	= (C - A) * Share, (D - B) * Share
				local Left: float32_t, Right: float32_t 	= A + StepL * 0.5 + 0.5, B + StepR * 0.5 + 0.5
				
				for Row: size_t = FirstByte, LastByte, RowBytes do
					if Left // 1 == Right // 1 then
						buffer.fill(Pixels, Row - 3, Left // 1, Size * 4)
					else
						const Step	: float32_t	= (Right - Left) * Share
						local Value	: float32_t	= Left + Step * 0.5
						for Pixel: size_t = Row, Row + Size * 4 - 4, 4 do
							buffer.writeu8(Pixels, Pixel, Value)
							Value += Step
						end
					end
					Left += StepL
					Right += StepR
				end
				continue
			end
			
			local Left: vector, Right: vector = vector.create(A + 0.5, A2 + 0.5, CoverA), vector.create(B + 0.5, B2 + 0.5, CoverB)
			
			const StepL: vector	= (vector.create(C + 0.5, C2 + 0.5, CoverC) - Left) * Share
			const StepR: vector	= (vector.create(D + 0.5, D2 + 0.5, CoverD) - Right) * Share
			
			Left	+= StepL * 0.5
			Right	+= StepR * 0.5
			
			if not OnEdge then
				for Row: size_t = FirstByte, LastByte, RowBytes do
					const Step	: vector	= (Right - Left) * Share
					const Start	: vector	= Left + Step * 0.5
					
					const Step1: float32_t, Step2: float32_t, StepCover: float32_t = Step.x, Step.y, Step.z
					local Value1: float32_t, Value2: float32_t, Cover: float32_t = Start.x, Start.y, Start.z
					
					for Pixel: size_t = Row, Row + Size * 4 - 4, 4 do
						buffer.writeu8(Pixels, Pixel, Value1 + (Value2 - Value1) * math.clamp(Cover, 0, 1))
						Value1 += Step1
						Value2 += Step2
						Cover += StepCover
					end
					
					Left += StepL
					Right += StepR
				end
				continue
			end

			const Pool: boolean = Lit[IndexA] and Lit[IndexD]
			
			local GroundL: vector, GroundR: vector = Flat[IndexA] - Ground, Flat[IndexB] - Ground
			
			const DropL: vector, DropR: vector = (Flat[IndexC] - Ground - GroundL) * Share, (Flat[IndexD] - Ground - GroundR) * Share
			
			GroundL += DropL * 0.5
			GroundR += DropR * 0.5
			
			for Row: size_t = FirstByte, LastByte, RowBytes do
				const LengthL: float32_t, LengthR: float32_t = vector.magnitude(GroundL), vector.magnitude(GroundR)
				const BandL: size_t, BandR: size_t = math.min(LengthL * BandScale // 1, Bands) + 1, math.min(LengthR * BandScale // 1, Bands) + 1
				
				const OutsideL: float32_t	= (if Pool then PoolValue else BandTone[BandL] * Scale) + 0.5
				const OutsideR: float32_t	= (if Pool then PoolValue else BandTone[BandR] * Scale) + 0.5
				
				const ForceL: float32_t, ForceR: float32_t = BandForce[BandL], BandForce[BandR]
				
				const StepOutside	: float32_t	= (OutsideR - OutsideL) * Share
				local Outside		: float32_t	= OutsideL + StepOutside * 0.5
				
				if not Close and not Cut then
					const EdgeL: float32_t	= (vector.dot(GroundL, Forward) / LengthL - EdgeCos) * EdgeScale
					const EdgeR: float32_t	= (vector.dot(GroundR, Forward) / LengthR - EdgeCos) * EdgeScale
					
					const GainL: float32_t, GainR: float32_t = (Left.x - OutsideL) * ForceL, (Right.x - OutsideR) * ForceR
					const StepEdge: float32_t, StepGain: float32_t = (EdgeR - EdgeL) * Share, (GainR - GainL) * Share
					local Cover: float32_t, Gain: float32_t = EdgeL + StepEdge * 0.5, GainL + StepGain * 0.5
					
					for Pixel: size_t = Row, Row + Size * 4 - 4, 4 do
						buffer.writeu8(Pixels, Pixel, Outside + Smooth(math.clamp(Cover, 0, 1)) * Gain)
						
						Outside += StepOutside
						Cover += StepEdge
						Gain += StepGain
					end
				else
					const Step: vector, StepGround: vector = (Right - Left) * Share, (GroundR - GroundL) * Share
					local Values: vector, Here: vector = Left + Step * 0.5, GroundL + StepGround * 0.5
					
					for Pixel: size_t = Row, Row + Size * 4 - 4, 4 do
						const Length: float32_t	= vector.magnitude(Here)
						const Inside: float32_t	= if Length <= NearEdge then 1 else Smooth(math.clamp((vector.dot(Here, Forward) / Length - EdgeCos) * EdgeScale, 0, 1)) * ForceL
						buffer.writeu8(Pixels, Pixel, Outside + Inside * (math.lerp(Values.x, Values.y, math.clamp(Values.z, 0, 1)) - Outside))
						Outside += StepOutside
						Values += Step
						Here += StepGround
					end
				end
				Left += StepL
				Right += StepR
				GroundL += DropL
				GroundR += DropR
			end
		end
	end
	
	if Painted then Image:WritePixelsBuffer(Vector2.zero, ImageSize, Pixels) end
end)

--//===---------------------------------===//
--// Aliases
--//===---------------------------------===//

type auto 		= any
type size_t 	= number
type float32_t	= number

type array<T=size_t> = { T }
type hash<K=string,V=size_t> = { [K]: V }