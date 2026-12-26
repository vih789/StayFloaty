-- FlightPhysics: basic lift and drag with air density
-- Units: meters, seconds, kilograms, newtons, degrees for angle of attack
-- In Roblox, paste into a ModuleScript. 1 stud is about 0.28 m.

local FlightPhysics = {}

local SEA_LEVEL_DENSITY = 1.225 -- kg/m^3
local SEA_LEVEL_TEMP = 288.15 -- K
local LAPSE_RATE = 0.0065 -- K per meter

-- Standard atmosphere, valid from sea level to 11,000 m
function FlightPhysics.airDensity(altitude)
	local h = math.max(0, math.min(altitude, 11000))
	local temp = SEA_LEVEL_TEMP - LAPSE_RATE * h
	return SEA_LEVEL_DENSITY * (temp / SEA_LEVEL_TEMP) ^ 4.256
end

-- Simplified lift coefficient: linear up to the stall angle, then fades out
function FlightPhysics.liftCoefficient(angleOfAttack, stallAngle)
	stallAngle = stallAngle or 15
	local slope = 0.09 -- per degree
	local size = math.abs(angleOfAttack)
	local sign = angleOfAttack < 0 and -1 or 1

	if size <= stallAngle then
		return slope * angleOfAttack
	end

	local peak = slope * stallAngle
	local fade = math.max(0, 1 - (size - stallAngle) / stallAngle)
	return sign * peak * fade
end

-- aircraft = { wingArea, aspectRatio, cd0, efficiency, stallAngle }
function FlightPhysics.forces(aircraft, speed, altitude, angleOfAttack)
	local rho = FlightPhysics.airDensity(altitude)
	local q = 0.5 * rho * speed * speed -- dynamic pressure

	local cl = FlightPhysics.liftCoefficient(angleOfAttack, aircraft.stallAngle)
	local cd = aircraft.cd0 + (cl * cl) / (math.pi * aircraft.efficiency * aircraft.aspectRatio)

	local lift = q * aircraft.wingArea * cl
	local drag = q * aircraft.wingArea * cd
	return lift, drag
end

return FlightPhysics
