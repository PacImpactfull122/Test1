--!strict
--!native

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Settings = require(script.Settings)
const Conditions = require(script.Conditions)
const Cursor = require(script.Cursor)

type PlayerModuleApi = {
	GetControls: (self: PlayerModuleApi) -> { Disable: (self: any) -> () },
}

type Published = { Character: Model?, Gait: string, Aiming: boolean, Winded: boolean }

const Player: Player = Players.LocalPlayer
const State = Conditions.State
const Shown: Published = { Character = nil, Gait = "", Aiming = false, Winded = false }

const function ReadAttribute(Name: string): number
	const Value: unknown = Player:GetAttribute(Name)
	return if typeof(Value) == "number" and Value == Value then Value else 0
end

const function Axis(Positive: Enum.KeyCode, Negative: Enum.KeyCode): number
	const Plus: number = if UserInputService:IsKeyDown(Positive) then 1 else 0
	const Minus: number = if UserInputService:IsKeyDown(Negative) then 1 else 0
	return Plus - Minus
end

-- * atributos so mudam quando o valor muda para nao gerar chamadas inuteis por frame
const function Publish(Character: Model, Gait: string)
	if Shown.Character ~= Character then
		Shown.Character = Character
		Shown.Gait = ""
		Shown.Aiming = not State.Aiming
		Shown.Winded = not State.Winded
	end
	if Shown.Gait ~= Gait then
		Shown.Gait = Gait
		Character:SetAttribute("Gait", Gait)
	end
	if Shown.Aiming ~= State.Aiming then
		Shown.Aiming = State.Aiming
		Character:SetAttribute("Aiming", State.Aiming)
	end
	if Shown.Winded ~= State.Winded then
		Shown.Winded = State.Winded
		Character:SetAttribute("Winded", State.Winded)
	end
end

-- * o corpo sempre vira para o cursor, e sem cursor valido vira para onde anda
const function Turn(Root: BasePart, Moving: boolean, Direction: Vector3, DeltaTime: number)
	const Position: Vector3 = Root.Position
	const Point: Vector3? = Cursor.OnGround(Position.Y)
	const Wanted: Vector3 = if Point then Vector3.new(Point.X - Position.X, 0, Point.Z - Position.Z)
		elseif Moving then Direction
		else Vector3.zero
	if Wanted.Magnitude <= 0.5 then return end
	const Yaw: number = Cursor.TurnToward(Cursor.YawOf(Root.CFrame.LookVector), Cursor.YawOf(Wanted), Settings.AimTurnRate, DeltaTime)
	Root.CFrame = CFrame.new(Position) * CFrame.Angles(0, Yaw, 0)
end

const function Update(DeltaTime: number)
	const Character: Model? = Player.Character
	const Humanoid: Humanoid? = Character and Character:FindFirstChildOfClass("Humanoid")
	const Root: Instance? = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Character or not Humanoid or not Root or not Root:IsA("BasePart") then return end
	if Humanoid.Health <= 0 then
		Conditions.Reset()
		return
	end

	Humanoid.AutoRotate = false
	Humanoid.UseJumpPower = false
	Humanoid.JumpHeight = 0

	const Typing: boolean = UserInputService:GetFocusedTextBox() ~= nil
	const Raw: Vector3 = if Typing
		then Vector3.zero
		else Vector3.new(Axis(Enum.KeyCode.D, Enum.KeyCode.A), 0, Axis(Enum.KeyCode.S, Enum.KeyCode.W))
	const Moving: boolean = Raw.Magnitude > 0
	const Direction: Vector3 = if Moving then Cursor.Basis(Settings.GridAligned):VectorToWorldSpace(Raw.Unit) else Vector3.zero

	const Tier = Conditions.TierFor(ReadAttribute("Encumbrance"))
	const LegInjury: number = math.clamp(ReadAttribute("LegInjury"), 0, 1)
	const WantsRun: boolean = not Typing and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
	const Gait: string = Conditions.Gait(Moving, WantsRun, Conditions.CanRun(Tier, LegInjury))
	Conditions.Drain(Gait, Moving, DeltaTime)

	const Look: Vector3 = Root.CFrame.LookVector
	Humanoid.WalkSpeed = Conditions.Speed(Gait, Tier, LegInjury, Moving, Direction, Vector3.new(Look.X, 0, Look.Z))
	Humanoid:Move(Direction, false)
	Turn(Root, Moving, Direction, DeltaTime)
	Publish(Character, Gait)
end

UserInputService.InputBegan:Connect(function(Input: InputObject, Processed: boolean)
	if Processed then return end
	if Input.UserInputType == Enum.UserInputType.MouseButton2 then
		State.Aiming = true
	elseif Input.KeyCode == Enum.KeyCode.C then
		State.Sneaking = not State.Sneaking
	end
end)

UserInputService.InputEnded:Connect(function(Input: InputObject)
	if Input.UserInputType == Enum.UserInputType.MouseButton2 then State.Aiming = false end
end)

RunService:BindToRenderStep("ZomboidMovement", Enum.RenderPriority.Input.Value + 1, Update)

-- ! o controle padrao do PlayerModule brigaria com o Move do humanoid
-- * neste place o PlayerModule fica fora do StarterPlayerScripts e pode nunca existir
task.spawn(function()
	const Module: Instance? = Player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 5)
	if Module and Module:IsA("ModuleScript") then
		const Api: PlayerModuleApi = require(Module) :: any
		Api:GetControls():Disable()
	end
end)
