--!strict

export type Tier = { Over: number, Speed: number, CanRun: boolean }

const Tiers: { Tier } = {
	table.freeze({ Over = 1.75, Speed = 0.25, CanRun = false }),
	table.freeze({ Over = 1.5, Speed = 0.44, CanRun = false }),
	table.freeze({ Over = 1.25, Speed = 0.63, CanRun = true }),
	table.freeze({ Over = 1.0, Speed = 0.81, CanRun = true }),
}

return table.freeze({
	GridAligned = true,

	SneakSpeed = 3.5,
	WalkSpeed = 7,
	RunSpeed = 13,

	AimSpeed = 0.6,
	AimBackpedal = 0.7,
	BackpedalDot = -0.3,

	AimTurnRate = 16,

	RunDrain = 0.04,
	WalkRegen = 0.03,
	IdleRegen = 0.08,
	ExertedUsed = 0.5,
	ExertedSpeed = 0.81,
	WindedUsed = 0.75,
	WindedRecover = 0.5,
	WindedSpeed = 0.44,

	LegInjurySlow = 0.6,
	LegInjuryNoRun = 0.5,

	Tiers = table.freeze(Tiers),
})
