
if not game:IsLoaded() then game.Loaded:Wait() end

local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local LP=Players.LocalPlayer

local G=Instance.new("ScreenGui")
G.Name="CarDealership"
G.ResetOnSpawn=false
G.Parent=(gethui and gethui()) or game:GetService("CoreGui")

local running=true
local SPEED=9999
local flightConnection
local flightModel

local function new(c,p)
	local o=Instance.new(c)
	for k,v in pairs(p) do o[k]=v end
	return o
end

local function frame(p,s,pos,col)
	local f=new("Frame",{
		Parent=p,Size=s,Position=pos,
		BackgroundColor3=col,BorderSizePixel=0
	})
	new("UICorner",{Parent=f,CornerRadius=UDim.new(0,6)})
	return f
end

local function btn(p,t,s,pos,col)
	return new("TextButton",{
		Parent=p,Text=t,Size=s,Position=pos,
		BackgroundColor3=col,TextColor3=Color3.new(1,1,1),
		TextSize=12,Font=Enum.Font.GothamBold,
		BorderSizePixel=0
	})
end

local main=frame(G,UDim2.fromOffset(460,300),UDim2.new(.5,-230,.5,-150),Color3.fromRGB(35,20,15))

local title=new("TextLabel",{
	Parent=main,Size=UDim2.new(1,-60,0,40),
	Text="CAR DEALERSHIP",BackgroundTransparency=1,
	TextColor3=Color3.new(1,1,1),TextSize=17,
	Font=Enum.Font.GothamBold
})

local mini=btn(main,"−",UDim2.fromOffset(45,25),UDim2.new(1,-55,0,7),Color3.fromRGB(210,120,20))

local side=frame(main,UDim2.fromOffset(135,205),UDim2.fromOffset(10,48),Color3.fromRGB(120,35,15))
local tab=btn(side,"HARVEST EVENT",UDim2.new(1,0,0,35),UDim2.new(),Color3.fromRGB(235,145,15))

local content=frame(main,UDim2.new(1,-165,1,-95),UDim2.fromOffset(155,48),Color3.fromRGB(40,35,30))
local listLayout=new("UIListLayout",{Parent=content,Padding=UDim.new(0,7)})

local function stopFlight()
	if flightConnection then
		flightConnection:Disconnect()
		flightConnection=nil
	end

	local model=flightModel
	flightModel=nil

	if model and model.Parent then
		for _,part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") then
				part.AssemblyLinearVelocity=Vector3.zero
			end
		end
	end
end

local function getFolder()
	local d=workspace:FindFirstChild("Destructibles")
	return d and d:FindFirstChild("Thanksgiving2026LeafPile")
end

local function getLeaves()
	local folder=getFolder()
	local found={}
	if not folder then return found end

	local function scan(parent)
		for _,obj in ipairs(parent:GetChildren()) do
			if obj:IsA("Model") or obj:IsA("BasePart") then
				table.insert(found,obj)
			elseif obj:IsA("Folder") then
				scan(obj)
			end
		end
	end

	scan(folder)
	table.sort(found,function(a,b)
		return a:GetFullName()<b:GetFullName()
	end)
	return found
end

local function getPosition(obj)
	if not obj or not obj.Parent then return nil end
	if obj:IsA("BasePart") then return obj.Position end
	if obj:IsA("Model") then return obj:GetPivot().Position end
end

local function getVehicle()
	local char=LP.Character
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	local seat=hum and hum.SeatPart

	if not seat or not seat:IsA("VehicleSeat") then return nil end

	local model=seat:FindFirstAncestorOfClass("Model")
	if not model then return nil end

	while model.Parent and model.Parent:IsA("Model") do
		model=model.Parent
	end

	return model
end

local function drawer(name,fields)
	local d=Instance.new("Frame",content)
	d.Size=UDim2.new(1,0,0,34)
	d.BackgroundTransparency=1

	local b=btn(d,name.."  +",UDim2.new(1,0,0,34),UDim2.new(),Color3.fromRGB(100,45,20))

	local body=Instance.new("Frame",d)
	body.Position=UDim2.fromOffset(0,38)
	body.Size=UDim2.new(1,0,0,0)
	body.BackgroundTransparency=1
	body.Visible=false

	new("UIListLayout",{Parent=body,Padding=UDim.new(0,4)})

	b.MouseButton1Click:Connect(function()
		body.Visible=not body.Visible
		b.Text=name..(body.Visible and "  −" or "  +")
		body.Size=body.Visible and UDim2.new(1,0,0,#fields*34) or UDim2.new(1,0,0,0)
		d.Size=UDim2.new(1,0,0,34+(body.Visible and #fields*34+4 or 0))
	end)

	for _,v in ipairs(fields) do
		if v=="INICIAR/PARAR" then
			local r=Instance.new("Frame",body)
			r.Size=UDim2.new(1,0,0,30)
			r.BackgroundTransparency=1
			btn(r,"INICIAR",UDim2.new(.49,0,1,0),UDim2.new(),Color3.fromRGB(190,105,10))
			btn(r,"PARAR",UDim2.new(.49,0,1,0),UDim2.new(.51,0,0,0),Color3.fromRGB(170,40,20))
		else
			new("TextBox",{
				Parent=body,Size=UDim2.new(1,0,0,30),
				PlaceholderText=v,Text="",
				BackgroundColor3=Color3.fromRGB(55,45,35),
				TextColor3=Color3.new(1,1,1)
			})
		end
	end
end

drawer("SPEED TRACK",{"Velocidade","Quantos ir","INICIAR/PARAR"})

-- LEAF
local leafDrawer=Instance.new("Frame",content)
leafDrawer.Size=UDim2.new(1,0,0,34)
leafDrawer.BackgroundTransparency=1

local leafToggle=btn(
	leafDrawer,"LEAF  +",
	UDim2.new(1,0,0,34),UDim2.new(),
	Color3.fromRGB(100,45,20)
)

local leafBody=Instance.new("Frame",leafDrawer)
leafBody.Position=UDim2.fromOffset(0,38)
leafBody.Size=UDim2.new(1,0,0,0)
leafBody.BackgroundTransparency=1
leafBody.Visible=false

-- QUANTIDADE DE LEAF
local leafCount=new("TextLabel",{
	Parent=leafBody,
	Size=UDim2.new(1,0,0,28),
	BackgroundColor3=Color3.fromRGB(55,45,35),
	Text="Quantas Leaf no mapa: 0",
	TextColor3=Color3.new(1,1,1),
	TextSize=11,
	Font=Enum.Font.Gotham,
	TextXAlignment=Enum.TextXAlignment.Left
})

-- VELOCIDADE DE TP
local speedBox=new("TextBox",{
	Parent=leafBody,
	Size=UDim2.new(1,0,0,28),
	BackgroundColor3=Color3.fromRGB(55,45,35),
	TextColor3=Color3.new(1,1,1),
	PlaceholderText="Velocidade de TP",
	Text=tostring(SPEED),
	TextSize=11,
	ClearTextOnFocus=false
})

speedBox.FocusLost:Connect(function()
	local value=tonumber(speedBox.Text)
	if not value then
		speedBox.Text=tostring(SPEED)
		return
	end

	SPEED=math.clamp(math.floor(value),0,9999)
	speedBox.Text=tostring(SPEED)
end)

local controls=Instance.new("Frame",leafBody)
controls.Size=UDim2.new(1,0,0,29)
controls.BackgroundTransparency=1

local search=btn(
	controls,"PROCURAR",
	UDim2.new(.58,-3,1,0),UDim2.new(),
	Color3.fromRGB(190,105,10)
)

local stop=btn(
	controls,"PARAR",
	UDim2.new(.42,-3,1,0),UDim2.new(.58,3,0,0),
	Color3.fromRGB(170,40,20)
)

-- LISTA DE LEAF
local leafList=new("ScrollingFrame",{
	Parent=leafBody,
	Size=UDim2.new(1,0,0,100),
	BackgroundColor3=Color3.fromRGB(45,38,32),
	BorderSizePixel=0,
	ScrollBarThickness=3,
	CanvasSize=UDim2.new()
})

local leafLayout=new("UIListLayout",{
	Parent=leafList,
	Padding=UDim.new(0,4)
})

local function flyTo(leaf)
	local vehicle=getVehicle()
	local target=getPosition(leaf)

	if not vehicle then
		leafCount.Text="Entre no carro primeiro!"
		return
	end

	if not target then return end
	stopFlight()

	flightModel=vehicle
	target=target+Vector3.new(0,2,0)

	flightConnection=RunService.Heartbeat:Connect(function(dt)
		if not running or not vehicle.Parent or not leaf.Parent then
			stopFlight()
			return
		end

		local current=vehicle:GetPivot()
		local difference=target-current.Position
		local distance=difference.Magnitude

		if distance<=2 then
			vehicle:PivotTo(CFrame.new(target)*current.Rotation)
			stopFlight()
			return
		end

		local step=math.min(SPEED*dt,distance)
		if step>0 then
			local nextPosition=current.Position+difference.Unit*step
			vehicle:PivotTo(CFrame.new(nextPosition)*current.Rotation)
		end
	end)
end

local function refreshLeaves()
	for _,child in ipairs(leafList:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	local leaves=getLeaves()
	leafCount.Text="Quantas Leaf no mapa: "..#leaves

	for i,leaf in ipairs(leaves) do
		local row=Instance.new("Frame",leafList)
		row.Size=UDim2.new(1,-4,0,30)
		row.BackgroundColor3=Color3.fromRGB(65,50,38)
		row.BorderSizePixel=0
		row.LayoutOrder=i

		new("TextLabel",{
			Parent=row,
			Size=UDim2.new(1,-65,1,0),
			Position=UDim2.fromOffset(5,0),
			BackgroundTransparency=1,
			Text="LEAF #"..i,
			TextColor3=Color3.new(1,1,1),
			TextSize=10,
			TextXAlignment=Enum.TextXAlignment.Left
		})

		local fly=btn(
			row,"VOAR",
			UDim2.fromOffset(55,24),
			UDim2.new(1,-59,.5,-12),
			Color3.fromRGB(205,125,35)
		)

		fly.MouseButton1Click:Connect(function()
			flyTo(leaf)
		end)
	end

	task.defer(function()
		leafList.CanvasSize=UDim2.fromOffset(0,leafLayout.AbsoluteContentSize.Y+5)
	end)
end

leafToggle.MouseButton1Click:Connect(function()
	leafBody.Visible=not leafBody.Visible
	leafToggle.Text="LEAF"..(leafBody.Visible and "  −" or "  +")
	leafBody.Size=leafBody.Visible and UDim2.new(1,0,0,190) or UDim2.new(1,0,0,0)
	leafDrawer.Size=UDim2.new(1,0,0,232)
	if not leafBody.Visible then
		leafDrawer.Size=UDim2.new(1,0,0,34)
	end
end)

search.MouseButton1Click:Connect(refreshLeaves)
stop.MouseButton1Click:Connect(stopFlight)

drawer("GOLDEN TURKEY",{"Quantos tem no mapa","INICIAR/PARAR"})

local close=btn(main,"X",UDim2.fromOffset(25,25),UDim2.fromOffset(10,265),Color3.fromRGB(190,35,15))

close.MouseButton1Click:Connect(function()
	running=false
	stopFlight()
	G:Destroy()
end)

local minimized=false
mini.MouseButton1Click:Connect(function()
	minimized=not minimized
	main.Visible=not minimized
end)

local float=btn(G,"🪙",UDim2.fromOffset(30,30),UDim2.new(0,20,.5,0),Color3.new(1,1,1))
float.TextSize=19
new("UICorner",{Parent=float,CornerRadius=UDim.new(0,5)})
new("UIStroke",{Parent=float,Color=Color3.fromRGB(220,45,15),Thickness=2})

float.MouseButton1Click:Connect(function()
	main.Visible=true
	minimized=false
end)

refreshLeaves()
