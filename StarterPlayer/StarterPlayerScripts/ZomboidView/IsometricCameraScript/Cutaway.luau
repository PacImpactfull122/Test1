--!strict
--!native

const Workspace = game:GetService("Workspace")

const Settings = require(script.Parent.Settings)

type Clock = { Elapsed: number, Character: Model? }

const Camera: Camera = Workspace.CurrentCamera :: Camera
const Faded: { [BasePart]: number } = {}
const Wanted: { [BasePart]: boolean } = {}
const Extras: { [BasePart]: { Decal } } = {}
const Ticker: Clock = { Elapsed = 0, Character = nil }

const Tube: Part = Instance.new("Part")
Tube.Name = "CutawayTube"
Tube.Anchored = true
Tube.CanCollide = false
Tube.CanQuery = false
Tube.CanTouch = false
Tube.Transparency = 1
Tube.Size = Vector3.new(Settings.FadeSpread * 2, Settings.FadeSpread * 2, 10)
Tube.Parent = Camera

const Params: OverlapParams = OverlapParams.new()
Params.FilterType = Enum.RaycastFilterType.Exclude
Params.MaxParts = 256

const Cutaway = {}

-- * um unico GetPartsInPart com um tubo entre o foco e a camera acha tudo que atravessa, os decals da parte acompanham
const function Cast(Character: Model, Target: Vector3, Direction: Vector3, Distance: number)
	if Ticker.Character ~= Character then
		Ticker.Character = Character
		Params.FilterDescendantsInstances = { Character, Tube }
	end
	Tube.Size = Vector3.new(Settings.FadeSpread * 2, Settings.FadeSpread * 2, Distance)
	Tube.CFrame = CFrame.lookAt(Target + Direction * (Distance / 2), Target)
	table.clear(Wanted)
	for _, Part in Workspace:GetPartsInPart(Tube, Params) do
		const Owner: Instance? = Part.Parent
		if Part:IsA("Terrain") or (Owner ~= nil and Owner:FindFirstChildOfClass("Humanoid") ~= nil) then continue end
		Wanted[Part] = true
		if Faded[Part] == nil then
			Faded[Part] = Part.LocalTransparencyModifier
			const Decals: { Decal } = {}
			for _, Child in Part:GetChildren() do
				if Child:IsA("Decal") then table.insert(Decals, Child) end
			end
			Extras[Part] = Decals
		end
	end
end

const function SetFade(Part: BasePart, Value: number)
	Part.LocalTransparencyModifier = Value
	const Decals: { Decal }? = Extras[Part]
	if not Decals then return end
	for _, Decal in Decals do Decal.LocalTransparencyModifier = Value end
end

function Cutaway.Update(Character: Model, Target: Vector3, Direction: Vector3, Distance: number, DeltaTime: number)
	Ticker.Elapsed += DeltaTime
	if Ticker.Elapsed >= 1 / Settings.CutawayRate then
		Ticker.Elapsed = 0
		Cast(Character, Target, Direction, Distance)
	end
	const Alpha: number = 1 - math.exp(-Settings.FadeRate * DeltaTime)
	for Part, Value in Faded do
		if Part.Parent == nil then
			Faded[Part] = nil
			Extras[Part] = nil
			continue
		end
		const Goal: number = if Wanted[Part] then Settings.FadeTransparency else 0
		const Next: number = Value + (Goal - Value) * Alpha
		if Goal == 0 and Next < 0.01 then
			SetFade(Part, 0)
			Faded[Part] = nil
			Extras[Part] = nil
		else
			SetFade(Part, Next)
			Faded[Part] = Next
		end
	end
end

return Cutaway
