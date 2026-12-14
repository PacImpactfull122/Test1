--!strict
--!native

const UserInputService = game:GetService("UserInputService")
const Workspace = game:GetService("Workspace")

const Camera: Camera = Workspace.CurrentCamera :: Camera

const Cursor = {}

function Cursor.OnGround(Height: number): Vector3?
	const Location: Vector2 = UserInputService:GetMouseLocation()
	const Size: Vector2 = Camera.ViewportSize
	const CameraFrame: CFrame = Camera.CFrame
	const TanY: number = math.tan(math.rad(Camera.FieldOfView) / 2)
	const Nx: number = Location.X / Size.X * 2 - 1
	const Ny: number = 1 - Location.Y / Size.Y * 2
	const Direction: Vector3 = CameraFrame.LookVector + CameraFrame.RightVector * (Nx * TanY * Size.X / Size.Y) + CameraFrame.UpVector * (Ny * TanY)
	if Direction.Y > -1e-4 then return nil end
	const Along: number = (Height - CameraFrame.Position.Y) / Direction.Y
	return CameraFrame.Position + Direction * Along
end

function Cursor.YawOf(Direction: Vector3): number
	return math.atan2(-Direction.X, -Direction.Z)
end

function Cursor.TurnToward(Current: number, Wanted: number, Rate: number, DeltaTime: number): number
	const Delta: number = (Wanted - Current + math.pi) % (2 * math.pi) - math.pi
	return Current + Delta * (1 - math.exp(-Rate * DeltaTime))
end

-- * direcao do WASD, no eixo do mundo ou acompanhando a camera
function Cursor.Basis(GridAligned: boolean): CFrame
	if GridAligned then return CFrame.identity end
	const Look: Vector3 = Camera.CFrame.LookVector
	const Flat: Vector3 = Vector3.new(Look.X, 0, Look.Z)
	if Flat.Magnitude < 1e-3 then return CFrame.identity end
	return CFrame.lookAt(Vector3.zero, Flat.Unit)
end

return Cursor
