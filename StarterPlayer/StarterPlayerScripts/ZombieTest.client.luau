--!strict
--[[
	GameAnimeBase · Zero Interactive
	Essa base é da Zero Interactive. Criada pelo Jacket.

	Módulo:  StarterPlayer/StarterPlayerScripts/ZombieTest.luau
	Docs:    Documentação/
]]

-- USO
--   tecla Z liga e desliga os zumbis de teste durante o jogo
--   atributo Active deste script liga e desliga em tempo real
--   atributos Count e Radius mudam a quantidade e a distancia, valem no proximo ligar
--   Enabled = false neste script desliga o teste por completo

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")
const Workspace = game:GetService("Workspace")

type Zombie = { Model: Model, Target: Vector3, Speed: number }
type Horde = { Folder: Folder?, List: { Zombie }, Link: RBXScriptConnection?, Center: Vector3 }

const Player: Player = Players.LocalPlayer
const ToggleKey: Enum.KeyCode = Enum.KeyCode.Z
const DefaultCount: number = 40
const DefaultRadius: number = 70
const Dice: Random = Random.new()
const Block: Color3 = Color3.fromRGB(255, 255, 255)

const Horde: Horde = { Folder = nil, List = {}, Link = nil, Center = Vector3.zero }

const function ReadNumber(Name: string, Fallback: number): number
	const Value: unknown = script:GetAttribute(Name)
	return if typeof(Value) == "number" and Value == Value and Value > 0 then Value else Fallback
end

const function NewPart(Model: Model, Name: string, Size: Vector3, Color: Color3, Offset: Vector3, Origin: Vector3): Part
	const Item: Part = Instance.new("Part")
	Item.Name = Name
	Item.Size = Size
	Item.Color = Color
	Item.Anchored = true
	Item.CanCollide = false
	Item.Position = Origin + Offset
	Item.Parent = Model
	return Item
end

-- * bloco branco com o nome em cima, o Humanoid so existe porque e ele que o Cone procura para esconder e mostrar
const function Build(Origin: Vector3, Label: string): Model
	const Model: Model = Instance.new("Model")
	Model.Name = Label
	const Brain: Humanoid = Instance.new("Humanoid")
	Brain.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	Brain.Parent = Model
	const Root: Part = NewPart(Model, "HumanoidRootPart", Vector3.new(2, 2, 2), Block, Vector3.new(0, -2, 0), Origin)
	Root.Material = Enum.Material.SmoothPlastic
	const Tag: BillboardGui = Instance.new("BillboardGui")
	Tag.Size = UDim2.fromOffset(120, 24)
	Tag.StudsOffset = Vector3.new(0, 2, 0)
	Tag.Parent = Root
	const Text: TextLabel = Instance.new("TextLabel")
	Text.Size = UDim2.fromScale(1, 1)
	Text.BackgroundTransparency = 1
	Text.Text = Label
	Text.TextColor3 = Block
	Text.TextStrokeTransparency = 0.3
	Text.Font = Enum.Font.GothamBold
	Text.TextSize = 16
	Text.Parent = Tag
	Model.PrimaryPart = Root
	return Model
end

const function Wander(Radius: number): Vector3
	return Vector3.new(Horde.Center.X + Dice:NextNumber(-Radius, Radius), Horde.Center.Y, Horde.Center.Z + Dice:NextNumber(-Radius, Radius))
end

-- * anda em linha reta ate o alvo e sorteia outro ao chegar, sem fisica e sem desviar de parede
const function Step(DeltaTime: number)
	const Radius: number = ReadNumber("Radius", DefaultRadius)
	for _, Item in Horde.List do
		const From: Vector3 = Item.Model:GetPivot().Position
		const Delta: Vector3 = Vector3.new(Item.Target.X - From.X, 0, Item.Target.Z - From.Z)
		if Delta.Magnitude < 1 then
			Item.Target = Wander(Radius)
			continue
		end
		const To: Vector3 = From + Delta.Unit * math.min(Item.Speed * DeltaTime, Delta.Magnitude)
		Item.Model:PivotTo(CFrame.lookAt(To, To + Delta))
	end
end

const function Clear()
	const Link: RBXScriptConnection? = Horde.Link
	if Link then Link:Disconnect() end
	Horde.Link = nil
	const Folder: Folder? = Horde.Folder
	if Folder then Folder:Destroy() end
	Horde.Folder = nil
	table.clear(Horde.List)
end

const function Spawn()
	Clear()
	const Character: Model? = Player.Character
	const Root: Instance? = Character and Character:FindFirstChild("HumanoidRootPart")
	if not Root or not Root:IsA("BasePart") then return end
	const Folder: Folder = Instance.new("Folder")
	Folder.Name = "ZombieTest"
	Folder.Parent = Workspace
	Horde.Folder = Folder
	Horde.Center = Root.Position
	const Radius: number = ReadNumber("Radius", DefaultRadius)
	for Index = 1, math.floor(ReadNumber("Count", DefaultCount)) do
		const Start: Vector3 = Wander(Radius)
		const Model: Model = Build(Start, "Bloco " .. Index)
		Model.Parent = Folder
		table.insert(Horde.List, { Model = Model, Target = Wander(Radius), Speed = Dice:NextNumber(3, 8) })
	end
	Horde.Link = RunService.Heartbeat:Connect(Step)
end

const function Apply()
	if script:GetAttribute("Active") == true then Spawn() else Clear() end
end

if script:GetAttribute("Active") == nil then script:SetAttribute("Active", true) end
if script:GetAttribute("Count") == nil then script:SetAttribute("Count", DefaultCount) end
if script:GetAttribute("Radius") == nil then script:SetAttribute("Radius", DefaultRadius) end

script:GetAttributeChangedSignal("Active"):Connect(Apply)

UserInputService.InputBegan:Connect(function(Input: InputObject, Processed: boolean)
	if Processed or Input.KeyCode ~= ToggleKey then return end
	script:SetAttribute("Active", script:GetAttribute("Active") ~= true)
end)

script.Destroying:Connect(Clear)

-- * espera o personagem existir para ter o centro do teste
if not Player.Character then Player.CharacterAdded:Wait() end
task.wait(1)
Apply()
