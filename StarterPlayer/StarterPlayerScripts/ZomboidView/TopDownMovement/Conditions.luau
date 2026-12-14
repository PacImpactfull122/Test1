--!strict
--!native

const Settings = require(script.Parent.Settings)

type Tier = Settings.Tier

export type MoveState = {
	Used: number,
	Winded: boolean,
	Sneaking: boolean,
	Aiming: boolean,
}

const NO_TIER: Tier = table.freeze({ Over = 0, Speed = 1, CanRun = true })

const Conditions = {}
Conditions.State = { Used = 0, Winded = false, Sneaking = false, Aiming = false } :: MoveState

function Conditions.TierFor(Encumbrance: number): Tier
	for _, Entry in Settings.Tiers do
		if Encumbrance > Entry.Over then return Entry end
	end
	return NO_TIER
end

function Conditions.Reset()
	Conditions.State.Used = 0
	Conditions.State.Winded = false
end

function Conditions.CanRun(Tier: Tier, LegInjury: number): boolean
	return Tier.CanRun and not Conditions.State.Winded and LegInjury < Settings.LegInjuryNoRun
end

function Conditions.Gait(Moving: boolean, WantsRun: boolean, CanRun: boolean): string
	const State: MoveState = Conditions.State
	return if State.Sneaking then "Sneak"
		elseif Moving and WantsRun and CanRun and not State.Aiming then "Run"
		else "Walk"
end

-- * correr gasta resistencia, andar e parar recuperam, histerese entre cansado e recuperado
function Conditions.Drain(Gait: string, Moving: boolean, DeltaTime: number)
	const State: MoveState = Conditions.State
	const Drift: number = if Gait == "Run" then Settings.RunDrain
		elseif Moving then -Settings.WalkRegen
		else -Settings.IdleRegen
	State.Used = math.clamp(State.Used + Drift * DeltaTime, 0, 1)
	if State.Used >= Settings.WindedUsed then
		State.Winded = true
	elseif State.Used <= Settings.WindedRecover then
		State.Winded = false
	end
end

-- * velocidade final e o produto da marcha, resistencia, carga, perna ferida, mira e andar de costas mirando
function Conditions.Speed(Gait: string, Tier: Tier, LegInjury: number, Moving: boolean, Direction: Vector3, Facing: Vector3): number
	const State: MoveState = Conditions.State
	const Base: number = if Gait == "Run" then Settings.RunSpeed
		elseif Gait == "Sneak" then Settings.SneakSpeed
		else Settings.WalkSpeed
	const Endurance: number = if State.Winded then Settings.WindedSpeed
		elseif State.Used >= Settings.ExertedUsed then Settings.ExertedSpeed
		else 1
	const Injury: number = 1 - Settings.LegInjurySlow * LegInjury
	const Aim: number = if State.Aiming then Settings.AimSpeed else 1
	const Backpedal: number = if State.Aiming and Moving and Facing.Magnitude > 0 and Direction:Dot(Facing.Unit) < Settings.BackpedalDot
		then Settings.AimBackpedal
		else 1
	return Base * Endurance * Tier.Speed * Injury * Aim * Backpedal
end

return Conditions
