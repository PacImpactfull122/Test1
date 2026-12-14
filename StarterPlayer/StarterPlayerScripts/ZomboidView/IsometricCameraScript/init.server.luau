--!strict
--!native

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")
const Workspace = game:GetService("Workspace")

const Settings = require(script.Settings)
const Cutaway = require(script.Cutaway)

type CameraState = {
	Started: boolean,
	Focus: Vector3,
	Pan: Vector3,
	ZoomIndex: number,
	Height: number,
	Aiming: boolean,
}

const Player: Player = Players.LocalPlayer
const Camera: Camera = Workspace.CurrentCamera :: Camera

const State: CameraState = {
	Started = false,
	Focus = Vector3.zero,
	Pan = Vector3.zero,
	ZoomIndex = Settings.DefaultZoom,
	Height = Settings.ZoomLevels[Settings.DefaultZoom],
	Aiming = false,
}

const Yaw: number = math.rad(Settings.Yaw)
const Pitch: number = math.rad(Settings.Pitch)
const Direction: Vector3 = Vector3.new(math.cos(Pitch) * math.sin(Yaw), math.sin(Pitch), math.cos(Pitch) * math.cos(Yaw))

const function Blend(Rate: number, DeltaTime: number): number
	return 1 - math.exp(-Rate * DeltaTime)
end

-- * projeta o cursor no chao com a matematica da camera, sem criar Ray a cada frame
const function AimPan(RootPosition: Vector3): Vector3
	const Location: Vector2 = UserInputService:GetMouseLocation()
	const Size: Vector2 = Camera.ViewportSize
	const CameraFrame: CFrame = Camera.CFrame
	const TanY: number = math.tan(math.rad(Camera.FieldOfView) / 2)
	const Nx: number = Location.X / Size.X * 2 - 1
	const Ny: number = 1 - Location.Y / Size.Y * 2
	const Ray: Vector3 = CameraFrame.LookVector + CameraFrame.RightVector * (Nx * TanY * Size.X / Size.Y) + CameraFrame.UpVector * (Ny * TanY)
	if Ray.Y > -1e-4 then return Vector3.zero end
	const Along: number = (RootPosition.Y - CameraFrame.Position.Y) / Ray.Y
	const Ground: Vector3 = CameraFrame.Position + Ray * Along
	const Flat: Vector3 = Vector3.new(Ground.X - RootPosition.X, 0, Ground.Z - RootPosition.Z) * Settings.AimPanFactor
	return if Flat.Magnitude > Settings.AimPanMax then Flat.Unit * Settings.AimPanMax else Flat
end

const function Update(DeltaTime: number)
	const Character: Model? = Player.Character
	const Root: Instance? = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Character or not Root or not Root:IsA("BasePart") then return end

	if Camera.CameraType ~= Enum.CameraType.Scriptable then
		Camera.CameraType = Enum.CameraType.Scriptable
	end
	Camera.FieldOfView = Settings.FieldOfView

	const Target: Vector3 = Root.Position + Vector3.yAxis * Settings.FocusHeight
	if State.Started then
		State.Focus = State.Focus:Lerp(Target, Blend(Settings.FollowRate, DeltaTime))
	else
		State.Focus = Target
		State.Started = true
	end

	const WantedHeight: number = Settings.ZoomLevels[State.ZoomIndex]
	State.Height += (WantedHeight - State.Height) * Blend(Settings.ZoomRate, DeltaTime)

	const WantedPan: Vector3 = if State.Aiming then AimPan(Root.Position) else Vector3.zero
	State.Pan = State.Pan:Lerp(WantedPan, Blend(Settings.AimPanRate, DeltaTime))

	const Distance: number = State.Height / (2 * math.tan(math.rad(Settings.FieldOfView) / 2))
	const Center: Vector3 = State.Focus + State.Pan
	Camera.CFrame = CFrame.lookAt(Center + Direction * Distance, Center)

	Cutaway.Update(Character, Target, Direction, Distance, DeltaTime)
end

UserInputService.InputBegan:Connect(function(Input: InputObject, Processed: boolean)
	if Processed then return end
	if Input.UserInputType == Enum.UserInputType.MouseButton2 then State.Aiming = true end
end)

UserInputService.InputEnded:Connect(function(Input: InputObject)
	if Input.UserInputType == Enum.UserInputType.MouseButton2 then State.Aiming = false end
end)

UserInputService.InputChanged:Connect(function(Input: InputObject, Processed: boolean)
	if Processed or Input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
	-- * roda para cima aproxima e reduz a altura visivel
	const Next: number = State.ZoomIndex - math.sign(Input.Position.Z)
	State.ZoomIndex = math.clamp(Next, 1, #Settings.ZoomLevels)
end)

RunService:BindToRenderStep("ZomboidCamera", Enum.RenderPriority.Camera.Value + 1, Update)
