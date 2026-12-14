--!strict

return table.freeze({
	Yaw = 45,
	Pitch = 30,
	FieldOfView = 12,

	-- * altura visivel do mundo em studs do mais perto ao mais longe
	ZoomLevels = table.freeze({ 35, 50, 70, 100, 140, 200 }),
	DefaultZoom = 3,
	ZoomRate = 10,

	FocusHeight = 2,
	FollowRate = 9,

	AimPanFactor = 0.4,
	AimPanMax = 22,
	AimPanRate = 7,

	FadeTransparency = 0.8,
	FadeRate = 14,
	FadeSpread = 2.5,
	CutawayRate = 20,
})
