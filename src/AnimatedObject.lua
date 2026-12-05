--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimationController = require(
	ReplicatedStorage.Packages["2d-adventure"].Animations.AnimationController
)
local Animation = require(script.Parent.Animations.Animation)
local ExImage = require(script.Parent.ExImage)

--[=[
	character animation controller

	@class AnimatedObject

	@external Gif https://ukuroks-games.github.io/giflib/api/gif
]=]
local animatedObject = setmetatable({}, { __index = AnimationController })

type AnimationsGroupDefault = { [string]: Animation.Animation }

--[=[
	@type Animations { Walk: {Up: Gif, Down: Gif, Right: Gif, Left: Gif, LeftUp: Gif, LeftDown: Gif, RightUp: Gif, RightDown: Gif}, Stay: {Up: Gif, Down: Gif, Right: Gif, Left: Gif, LeftUp: Gif, LeftDown: Gif, RightUp: Gif, RightDown: Gif}, IDLE: {[any]: Gif}}
	@within AnimatedObject
]=]
export type Animations = {
	Walk: {
		Up: Animation.Animation,
		Down: Animation.Animation,
		Right: Animation.Animation,
		Left: Animation.Animation,
		LeftUp: Animation.Animation,
		LeftDown: Animation.Animation,
		RightUp: Animation.Animation,
		RightDown: Animation.Animation,
	},

	Stay: {
		Up: Animation.Animation,
		Down: Animation.Animation,
		Right: Animation.Animation,
		Left: Animation.Animation,
		LeftUp: Animation.Animation,
		LeftDown: Animation.Animation,
		RightUp: Animation.Animation,
		RightDown: Animation.Animation,
	},

	IDLE: AnimationsGroupDefault,
}

--[[
	Animations controller
]]
export type AnimatedObject =
	AnimationController.AnimationController
	& typeof(animatedObject)

local function setup(
	self: AnimationController.AnimationController
): AnimatedObject
	setmetatable(self, { __index = animatedObject })

	self:UpdateParent()

	return self :: AnimatedObject
end

function animatedObject.Clone(self: AnimatedObject): AnimatedObject
	local copy = AnimationController.Clone(self)

	local function CheckGroup(name)
		if not copy.Animations[name] then
			copy.Animations[name] = {}
		end
	end

	CheckGroup("Walk")
	CheckGroup("Stay")
	CheckGroup("IDLE")

	return setup(copy)
end

--[=[
	`AnimatedObject` constructor

	@function new

	@param Animations ConstructorAnimations
	@param Parent ExImage
	@return AnimatedObjects

	@within AnimatedObject
]=]
function animatedObject.new(
	Animations: Animations,
	Parent: ExImage.ExImage
): AnimatedObject
	local self = AnimationController.new(Animations, Parent)

	return setup(self)
end

return animatedObject
