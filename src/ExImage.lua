local AssetService = game:GetService("AssetService")

--[=[
	Extended Image.

	> Attributes?	NO!
	>
	> THIS SHIT?	YES!

	@class ExImage
]=]
local ExImage = {}

export type Image = ImageLabel

export type ExImageStruct = {
	--[[
		Real image resolution
	]]
	RealSize: Vector2,

	ImageInstance: Image,
}

export type ExImage = typeof(setmetatable(
	{} :: ExImageStruct,
	{ __index = ExImage }
))

--[=[
	Destroy `ExImage`
]=]
function ExImage.Destroy(self: ExImage)
	self.ImageInstance:Destroy()
end

--[=[
	Clone `ExImage`
]=]
function ExImage.Clone(self: ExImage): ExImage
	local c = table.clone(self)
	c.ImageInstance = self.ImageInstance:Clone()
	return c
end

local function GetResolution(id: Content, overrideSize: Vector2?): Vector2?
	if not overrideSize then
		local s, e = pcall(function(...)
			local editable = AssetService:CreateEditableImageAsync(id)

			local size = editable.Size

			editable:Destroy()

			return size
		end)

		if s then
			return e
		else
			warn(e)
		end
	end

	return overrideSize
end

--[=[
	Set id and recalc size
]=]
function ExImage.SetImage(self: ExImage, id: string, overrideSize: Vector2?)
	id = "rbxassetid://" .. id

	self.ImageInstance.Image = id

	self.RealSize = GetResolution(id, overrideSize)
		or error("Fail get resolution")
end

local function setup(
	ImageInstance: ImageLabel | ImageButton,
	realSize: Vector2?
): ExImage
	local self: ExImageStruct = {
		RealSize = realSize or (ImageInstance.Image ~= "" and GetResolution(
			ImageInstance.ImageContent
		)) or Vector2.new(),
		ImageInstance = ImageInstance,
	}

	setmetatable(self, { __index = ExImage })

	return self
end

function ExImage.fromExists(
	ImageInstance: ImageLabel | ImageButton,
	realSize: Vector2?
): ExImage
	return setup(ImageInstance, realSize)
end

--[=[
	ExImage constructor
]=]
function ExImage.new(
	id: string,
	isButton: boolean?,
	overrideSize: Vector2?
): ExImage
	local ImageInstance = Instance.new("Image" .. (function()
		if isButton == true then
			return "Button"
		else
			return "Label"
		end
	end)())

	local self = setup(ImageInstance)

	self:SetImage(id, overrideSize)

	return self
end

return ExImage
