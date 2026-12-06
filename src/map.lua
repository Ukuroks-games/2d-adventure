-- services

local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")

--

local Calc = require(script.Parent.Calc)
local ExImage = require(script.Parent.ExImage)
local Object2d = require(script.Parent.Object2d)
local camera2d = require(script.Parent.camera2d)
local physic = require(script.Parent.physic)
local physicObject = require(script.Parent.physicObject)
local player2d = require(script.Parent.player)
local PhysicController = require(script.Parent.PhysicController)

--[=[
	Map class

	@class Map
]=]
local map = setmetatable({}, { __index = PhysicController })

export type MapStruct = {
	-- fields

	Image: ExImage.ExImage,

	cam: camera2d.Camera2d,

	ObjectMovement: RBXScriptSignal,

	ObjectMovementEvent: BindableEvent,

	StartPosition: Vector2?,

	PlayerSize: Vector3?,

	Connections: { RBXScriptConnection },
} & PhysicController.PhysicControllerStruct

export type Map = typeof(setmetatable({} :: MapStruct, { __index = map }))

--[[
	Calc position for move Player to position on the map

	Зачем? Игрок находится в центре а координаты от левого верхнего угла изображения
]]
function map.CalcPlayerPositionAbsolute(
	self: Map,
	player: player2d.Player2d,
	pos: Vector2
): Vector2
	return player.Image.ImageInstance.AbsolutePosition
		- (self.Image.ImageInstance.AbsolutePosition :: Vector2)
		- pos
end

--[[

]]
function map.CalcPlayerPosition(
	self: Map,
	player: player2d.Player2d,
	pos: Vector2
): Vector2
	return map.CalcPlayerPositionAbsolute(
		self,
		player,
		Calc.CalcPosition(pos, self.Image)
	)
end

--[[

]]
function map.GetSetPlayerPosTween(
	self: Map,
	player: player2d.Player2d,
	pos: Vector2
): Tween
	local p = map.CalcPlayerPosition(self, player, pos)

	return TweenService:Create(
		self.Image.ImageInstance,
		TweenInfo.new(self.cam.CameraMoveSpeed / pos.Magnitude),
		{
			["Position"] = UDim2.fromOffset(p.X, p.X),
		}
	)
end

function map.AddObject(
	self: Map,
	obj: physicObject.PhysicObject,
	index: string?
)
	obj:SetParent(self.Image)

	if index then
		if self.Objects[index] then
			index = index .. obj.ID
		end
		self.Objects[index] = obj
	else
		table.insert(self.Objects, obj)
	end
end

function map.Destroy(self: Map, Player: player2d.Player2d)
	self.ObjectMovementEvent:Destroy()
	self:Done(Player)

	table.clear(self)
end

--[[

]]
function map.SetPlayerPosition(
	self: Map,
	player: player2d.Player2d,
	pos: Vector2
)
	self.Image.ImageInstance.Position = UDim2.fromScale(0, 0)
	local p = map.CalcPlayerPosition(self, player, pos)

	self.Image.ImageInstance.Position = UDim2.fromOffset(p.X, p.Y)
end

--[[
	Init map
]]
function map.Init(self: Map, Player: player2d.Player2d, GameFrame: Frame)
	local function CalcPositions()
		self:CalcPositions()
		self:CalcZIndexs()

		local speed = Calc.CalcSize(
			Vector3.new(Player.WalkSpeed.X, Player.WalkSpeed.Y, 0),
			self.Image
		)

		Player.WalkSpeed.Calculated = Vector2.new(speed.X, speed.Y)
	end

	self.Image.ImageInstance.Parent = GameFrame

	self.Image.ImageInstance.Visible = true

	self:SetPlayer(Player)

	for _, v in pairs(self.Objects) do
		v:SetBackground(self.Image)
	end

	CalcPositions() -- первоначальный расчет

	self:SetPlayerPosition(Player, self.StartPosition or Vector2.new(0, 0))

	--[[
		расчет после изменения фрейма игры
	]]
	table.insert(
		self.Connections,
		GameFrame:GetPropertyChangedSignal("AbsoluteSize")
			:Connect(CalcPositions)
	)
end

--[[
	Done map.

	It needed for change map. After `Init` map must call `Done` method
]]
function map.Done(self: Map, Player: player2d.Player2d)
	self.Image.ImageInstance.Visible = false

	self:DeletePlayer(Player)

	for _, v in pairs(self.Connections) do
		if v then
			v:Disconnect()
		end
	end
end

--[[
	Calc ZIndex for all objects on map
]]
function map.CalcZIndexs(self: Map)
	table.sort(
		self.Objects,
		function(
			a: physicObject.PhysicObject,
			b: physicObject.PhysicObject
		): boolean
			local A = a.physicImage.AbsolutePosition.Y
			local B = b.physicImage.AbsolutePosition.Y
			return A < B
		end
	)

	local i = 1
	for _, v in pairs(self.Objects) do
		v:SetZIndex(i + 1)

		if v.InFocus then
			for j = i + 1, #self.Objects do
				local f: physicObject.PhysicObject? = (
					self.Objects :: { physicObject.PhysicObject }
				)[j]

				if f then --  if v in the end
					if
						not f.InFocus
						and physic.CheckCollision(
							v.Image.ImageInstance,
							f.Image.ImageInstance
						)
					then
						f.Image.ImageInstance.ImageTransparency =
							f.TransparencyOnFocusedBack
					else
						f.Image.ImageInstance.ImageTransparency = 0
					end
				end
			end
		end
	end
end

function map.DeletePlayer(self: Map, Player: player2d.Player2d)
	local Objects = self.Objects

	local p = table.find(Objects, Player)

	if p then
		table.remove(Objects, p)
	end
end

function map.SetPlayer(
	self: Map,
	newPlayer: player2d.Player2d,
	oldPlayer: player2d.Player2d?
)
	if oldPlayer then
		self:DeletePlayer(oldPlayer)
	end

	newPlayer.Size = self.PlayerSize or newPlayer.Size
	newPlayer.background = self.Image

	table.insert(self.Objects, newPlayer) -- add player to objects for enable collision for player
end

--[=[
	@param Progress NumberValue

	@method Loading
	@within Map
]=]
function map.Loading(self: Map, Progress: NumberValue)
	local i = 0
	local PreloadList = { self.Image.ImageInstance }
	for _, v in pairs(self.Objects) do
		for _, j in pairs(v:Preload()) do
			table.insert(PreloadList, j)
		end

		i += 1
		Progress.Value = i / (#self.Objects + 1)
	end

	ContentProvider:PreloadAsync(PreloadList)

	Progress.Value = 1
end

local function setup(self: MapStruct): Map
	setmetatable(self, { __index = map })

	return self :: Map
end

local function tableSetup(
	ObjectMovementEvent: BindableEvent,
	Size: Vector2,
	cam: camera2d.Camera2d,
	BackgroundImage: ExImage.ExImage,
	startPosition: Vector2?,
	playerSize: Vector3?
): MapStruct
	local self: MapStruct = {
		Image = BackgroundImage,
		Objects = {},
		cam = cam,
		ObjectMovement = ObjectMovementEvent.Event,
		ObjectMovementEvent = ObjectMovementEvent,
		StartPosition = startPosition or Vector2.new(),
		PlayerSize = playerSize,
		Connections = {},
		PlayerIndex = nil,
	}

	return self
end

local function finalSetup(self: Map, Size)
	self.Image.ImageInstance.Size = UDim2.fromScale(Size.X, Size.Y)
	self.Image.ImageInstance.ScaleType = Enum.ScaleType.Fit
end

function map.fromExits(MapInstance: ImageLabel, Size, cam): Map
	local ObjectMovementEvent = Instance.new("BindableEvent")

	local StartPosition = MapInstance:FindFirstChild("StartPosition")

	local background = ExImage.fromExists(MapInstance)

	local self = setup(
		tableSetup(
			ObjectMovementEvent,
			Size,
			cam,
			background,
			StartPosition
					and StartPosition:IsA("GuiObject")
					and Calc.ReturnPosition(
						StartPosition.AbsolutePosition,
						background
					)
				or nil
		)
	)

	for _, instance in pairs(MapInstance:GetChildren()) do
		local v = instance:IsA("GuiObject") and instance or nil

		if v then
			local obj = Object2d.fromExists(v)
			self:AddObject(obj, v.Name)
		end
	end

	local startPosition = self.Objects["StartPosition"]
	if startPosition then
		startPosition.CanCollide = false
	end

	finalSetup(self, Size)

	return self
end

--[[
	Map constructor

	`Size` - Size of map. If you want that map scale to screen use Vector2.new(1, 1)
]]
function map.new(
	Size: Vector2,
	cam: camera2d.Camera2d,
	BackgroundImage: string,
	Objects: { [any]: Object2d.Object2d }?,
	startPosition: Vector2?,
	playerSize: Vector3?
): Map
	local ObjectMovementEvent = Instance.new("BindableEvent")

	local self = setup(
		tableSetup(
			ObjectMovementEvent,
			Size,
			cam,
			ExImage.new(BackgroundImage),
			startPosition,
			playerSize
		)
	)

	if Objects then
		for _, v in pairs(Objects) do
			self:AddObject(v)
		end
	end

	finalSetup(self, Size)

	return self
end

return map
