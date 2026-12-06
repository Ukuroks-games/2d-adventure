--!strict

local Calc = require(script.Parent.Calc)
local ExImage = require(script.Parent.ExImage)
local physicObject = require(script.Parent.physicObject)

--[=[
	Just static object.

	inherited from PhysicObject.

	@class Object2d
]=]
local Object2d = setmetatable({}, { __index = physicObject })

export type Object2dStruct = {

	--[[
		К каким пикселям на реальном изображении прикрутить объект

		то в каких координатах находился левый верхний угол изначально
	]]
	AnchorPosition: Vector2,
} & physicObject.PhysicObjectStruct

export type Object2d =
	Object2dStruct
	& typeof(Object2d)
	& physicObject.PhysicObject

--[[

]]
function Object2d.CalcSize(self: Object2d): Vector3
	if self.background then
		return Calc.CalcSize(self.Size, self.background)
	else
		error("self.background = nil")
	end
end

--[[

]]
function Object2d.CalcPosition(self: Object2d): Vector2
	if self.background then
		return Calc.CalcPosition(self.AnchorPosition, self.background)
	else
		error("self.background = nil")
	end
end

--[[

]]
function Object2d.SetPosition(self: Object2d, pos: Vector2)
	physicObject.SetPosition(self, pos)

	if self.background then
		self.AnchorPosition = self:GetCoordinates()
	end
end

--[[

]]
function Object2d.SetPositionRaw(self: Object2d, pos: Vector2)
	physicObject.SetPositionRaw(self, pos)

	if self.background then
		self.AnchorPosition = physicObject.GetCoordinates(self)
	end
end

--[[

]]
function Object2d.SetSize(self: Object2d, size: Vector3)
	if self.background then
		self.Size = Calc.ReturnSize(size, self.background)
	end
	physicObject.SetSize(self, size)
end

local function setup(self: physicObject.PhysicObject & Object2dStruct, Size: Vector3, AnchorPosition: Vector2?): Object2d
	setmetatable(self, {
		__index = Object2d,
	})

	self.AnchorPosition = AnchorPosition or self:GetCoordinates()
	self.Size = Size or self:GetSize()

	self.Image.ImageInstance.BackgroundTransparency = 1

	return self :: Object2d
end

function Object2d.fromExists(
	f: Frame,
	Size: Vector3,
	AnchorPosition: Vector2?
): Object2d
	local self = physicObject.fromExists(f)
	return setup(self, Size, AnchorPosition)
end

--[=[
	Constructor
]=]
function Object2d.new(
	AnchorPosition: Vector2,
	Size: Vector3,
	Image: ExImage.ExImage,
	isButton: boolean?,
	canCollide: boolean?,
	CheckTouchedSide: boolean?,
	anchored: boolean?
): Object2d
	local self = physicObject.new(Image, canCollide, CheckTouchedSide, anchored)

	return setup(self, Size, AnchorPosition)
end

return Object2d
