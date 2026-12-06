--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local player = require(StarterPlayer.StarterPlayerScripts.shared.player)
local dialoglib = require(ReplicatedStorage.DevPackages.dialoglib)
local InputLib = require(ReplicatedStorage.Packages.InputLib)
local adventure2d = require(ReplicatedStorage.Packages["2d-adventure"])

local Game = adventure2d.Game
local Object2d = adventure2d.Object2d
local camera2d = adventure2d.Camera2d
local map = adventure2d.Map
local ExImage = adventure2d.ExImage

--adventure2d.config.ShowHitboxes = true

local gui =
	Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ScreenGui")

local GameFrame = gui:WaitForChild("Frame") :: Frame

local DialogFrame = gui:WaitForChild("Dialog") :: Frame

local Pause = Players.LocalPlayer
	:WaitForChild("PlayerGui")
	:WaitForChild("ScreenUI")
	:WaitForChild("Pause") :: TextButton

local Coords = Players.LocalPlayer
	:WaitForChild("PlayerGui")
	:WaitForChild("ScreenUI")
	:WaitForChild("Coords") :: TextLabel

Coords.Visible = adventure2d.config.ShowHitboxes

local cam = camera2d.new(1)

local entranceAsset = GameFrame:WaitForChild("Entrace")
local entrance = map.fromExits(
	entranceAsset:IsA("ImageLabel") and entranceAsset or error("aaa"),
	Vector2.new(1, 1),
	cam
)

local shee = entrance.Objects["shee"] or error("Not found")
local changeMap = entrance.Objects["shee door"] or error("Not found")

local sheeApartmentAsset = GameFrame:WaitForChild("SheeApartment")
local sheeApartment = map.fromExits(
	sheeApartmentAsset:IsA("ImageLabel") and sheeApartmentAsset or error("aaa"),
	Vector2.new(1, 1),
	cam
)

local ChangeBack2 = sheeApartment.Objects["Exit"] or error("Not found")

print(entrance, sheeApartment)

local _game = Game.new(GameFrame, player, entrance)

_game:Loading().Done:Wait()

_game:Start()

changeMap.Touched:Connect(function(obj: adventure2d.PhysicObject)
	if obj.ID == player.ID then
		_game:SetMap(sheeApartment)
	end
end)

ChangeBack2.Touched:Connect(function(obj: adventure2d.PhysicObject)
	if obj.ID == player.ID then
		_game:SetMap(entrance)
	end
end)

local faceId: string = "rbxassetid://117978347308606"
local d = dialoglib.dialog.new(DialogFrame, {
	dialoglib.phrase.new(
		"This is a demo. Nothing",
		dialoglib.character.new(faceId)
	),
	dialoglib.phrase.new("test", dialoglib.character.new(faceId)),
	dialoglib.phrase.new("Go away!", dialoglib.character.new(faceId)),
})
d.Text.ZIndex = 999
d.CharFace.ZIndex = 999
d.MainFrame.Visible = false

local Paused = false

shee.Touched:Connect(function(_)
	if not d.MainFrame.Visible then
		d.MainFrame.Visible = true
		if not Paused then
			Paused = true
			_game:Pause()
		end

		d:Next()

		InputLib.OnUserInput({
			Enum.UserInputType.Touch,
			Enum.UserInputType.MouseButton1,
			Enum.UserInputType.Gamepad1,
		}, {}).Event
			:Wait()

		_game:Resume()
		Paused = false
		d.MainFrame.Visible = false
	end
end)

Pause.MouseButton1Click:Connect(function()
	if Paused then
		_game:Resume()
	else
		_game:Pause()
	end
	Paused = not Paused
end)

if Coords then
	local function OnMove(_)
		Coords.Text = tostring(player:GetCoordinates())
	end
	OnMove(nil)
	player.Move:Connect(OnMove)
end
