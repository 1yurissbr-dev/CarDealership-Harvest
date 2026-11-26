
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
local ghostOn=false
local leafAutoOn=false

local function ui(c,p)
 local o=Instance.new(c)
 for k,v in pairs(p) do o[k]=v end
 return o
end

local function corner(o,r)
 ui("UICorner",{Parent=o,CornerRadius=UDim.new(0,r)})
end

local function box(p,s,pos,col)
 local o=ui("Frame",{Parent=p,Size=s,Position=pos,BackgroundColor3=col,BorderSizePixel=0})
 corner(o,12)
 return o
end

local function btn(p,t,s,pos,col)
 local o=ui("TextButton",{Parent=p,Text=t,Size=s,Position=pos,BackgroundColor3=col,TextColor3=Color3.new(1,1,1),TextSize=13,Font=Enum.Font.GothamBold,BorderSizePixel=0})
 corner(o,8)
 return o
end

local outer=box(G,UDim2.fromOffset(460,340),UDim2.new(.5,-230,.5,-170),Color3.fromRGB(17,17,17))
local main=box(outer,UDim2.new(1,-20,1,-20),UDim2.fromOffset(10,10),Color3.fromRGB(27,27,27))
ui("UIStroke",{Parent=main,Color=Color3.fromRGB(65,65,65),Thickness=1.5})

ui("TextLabel",{
 Parent=main,Position=UDim2.fromOffset(14,12),
 Size=UDim2.new(1,-90,0,35),BackgroundTransparency=1,
 Text="CAR DEALERSHIP",TextColor3=Color3.new(1,1,1),
 TextSize=17,Font=Enum.Font.GothamBold,
 TextXAlignment=Enum.TextXAlignment.Left
})

local mini=btn(main,"−",UDim2.fromOffset(50,30),UDim2.new(1,-64,0,12),Color3.fromRGB(35,105,65))

local function line(p,y)
 ui("Frame",{Parent=p,Position=UDim2.fromOffset(14,y),Size=UDim2.new(1,-28,0,2),BackgroundColor3=Color3.fromRGB(75,75,75),BorderSizePixel=0})
end
line(main,57)

local side=box(main,UDim2.new(0,135,1,-115),UDim2.fromOffset(14,75),Color3.fromRGB(35,35,35))
local harvest=btn(side,"HARVEST EVENT",UDim2.new(1,-16,0,42),UDim2.fromOffset(8,8),Color3.fromRGB(255,195,35))
harvest.TextColor3=Color3.fromRGB(55,30,0)
ui("UIStroke",{Parent=harvest,Color=Color3.fromRGB(220,55,20),Thickness=5})

local content=ui("ScrollingFrame",{
 Parent=main,Position=UDim2.fromOffset(155,75),
 Size=UDim2.new(1,-165,1,-115),
 BackgroundColor3=Color3.fromRGB(35,35,35),
 BorderSizePixel=0,ScrollBarThickness=3,
 CanvasSize=UDim2.new()
})
corner(content,12)
ui("UIPadding",{Parent=content,PaddingTop=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
local contentLayout=ui("UIListLayout",{Parent=content,Padding=UDim.new(0,8)})

contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
 content.CanvasSize=UDim2.fromOffset(0,contentLayout.AbsoluteContentSize.Y+12)
end)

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

local function makeDrawer(name,order,height)
 local d=ui("Frame",{
  Parent=content,Size=UDim2.new(1,0,0,42),
  BackgroundTransparency=1,LayoutOrder=order
 })
 local b=btn(d,"  "..name.."                              ﹀",UDim2.new(1,0,0,42),UDim2.new(),Color3.fromRGB(53,53,53))
 b.TextXAlignment=Enum.TextXAlignment.Left
 local body=ui("Frame",{
  Parent=d,Position=UDim2.fromOffset(0,48),
  Size=UDim2.new(1,0,0,0),BackgroundTransparency=1,Visible=false
 })
 ui("UIListLayout",{Parent=body,Padding=UDim.new(0,5)})
 local opened=false
 b.MouseButton1Click:Connect(function()
  opened=not opened
  body.Visible=opened
  body.Size=UDim2.new(1,0,0,opened and height or 0)
  d.Size=UDim2.new(1,0,0,opened and height+50 or 42)
 end)
 return body
end

local function label(parent,text)
 return ui("TextLabel",{
  Parent=parent,Size=UDim2.new(1,0,0,28),
  BackgroundColor3=Color3.fromRGB(55,55,55),
  Text=text,TextColor3=Color3.new(1,1,1),
  TextSize=11,Font=Enum.Font.Gotham,
  TextXAlignment=Enum.TextXAlignment.Left
 })
end

local function textbox(parent,text)
 return ui("TextBox",{
  Parent=parent,Size=UDim2.new(1,0,0,28),
  BackgroundColor3=Color3.fromRGB(55,55,55),
  TextColor3=Color3.new(1,1,1),
  TextSize=11,Font=Enum.Font.Gotham,
  Text=text,ClearTextOnFocus=false
 })
end

-- SPEED TRACK
local speedBody=makeDrawer("SPEED TRACK",1,75)
local speedBox=textbox(speedBody,tostring(SPEED))
label(speedBody,"Velocidade compartilhada com Leaf e Golden")

speedBox.FocusLost:Connect(function()
 SPEED=math.clamp(math.floor(tonumber(speedBox.Text) or SPEED),0,9999)
 speedBox.Text=tostring(SPEED)
end)

-- LEAF
local leafBody=makeDrawer("LEAF",2,250)
local leafCount=label(leafBody,"Quantas Leaf no mapa: 0")

local leafSpeed=textbox(leafBody,tostring(SPEED))
leafSpeed.PlaceholderText="Velocidade de TP"

leafSpeed.FocusLost:Connect(function()
 SPEED=math.clamp(math.floor(tonumber(leafSpeed.Text) or SPEED),0,9999)
 leafSpeed.Text=tostring(SPEED)
 speedBox.Text=tostring(SPEED)
end)

local leafControls=ui("Frame",{Parent=leafBody,Size=UDim2.new(1,0,0,29),BackgroundTransparency=1})
local search=btn(leafControls,"PROCURAR",UDim2.new(.58,-3,1,0),UDim2.new(),Color3.fromRGB(190,105,10))
local stop=btn(leafControls,"PARAR",UDim2.new(.42,-3,1,0),UDim2.new(.58,3,0,0),Color3.fromRGB(170,40,20))

local leafAutoBtn=btn(leafBody,"LEAF AUTO TP: OFF",UDim2.new(1,0,0,30),UDim2.new(),Color3.fromRGB(170,40,20))

local leafList=ui("ScrollingFrame",{
 Parent=leafBody,Size=UDim2.new(1,0,0,100),
 BackgroundColor3=Color3.fromRGB(45,38,32),
 BorderSizePixel=0,ScrollBarThickness=3,CanvasSize=UDim2.new()
})
local leafLayout=ui("UIListLayout",{Parent=leafList,Padding=UDim.new(0,4)})

local function getLeaves()
 local d=workspace:FindFirstChild("Destructibles")
 local folder=d and d:FindFirstChild("Thanksgiving2026LeafPile")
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
 table.sort(found,function(a,b) return a:GetFullName()<b:GetFullName() end)
 return found
end

local function flyTo(obj,offset)
 local vehicle=getVehicle()
 local target=getPosition(obj)
 if not vehicle then
  leafCount.Text="Entre no carro primeiro!"
  return false
 end
 if not target then return false end
 stopFlight()
 flightModel=vehicle
 target=target+Vector3.new(0,offset or 2,0)

 flightConnection=RunService.Heartbeat:Connect(function(dt)
  if not running or not vehicle.Parent or not obj.Parent then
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
 return true
end

local function refreshLeaves()
 for _,child in ipairs(leafList:GetChildren()) do
  if child:IsA("Frame") then child:Destroy() end
 end
 local leaves=getLeaves()
 leafCount.Text="Quantas Leaf no mapa: "..#leaves
 for i,leaf in ipairs(leaves) do
  local row=ui("Frame",{
   Parent=leafList,Size=UDim2.new(1,-4,0,30),
   BackgroundColor3=Color3.fromRGB(65,50,38),
   BorderSizePixel=0,LayoutOrder=i
  })
  ui("TextLabel",{
   Parent=row,Size=UDim2.new(1,-65,1,0),
   Position=UDim2.fromOffset(5,0),BackgroundTransparency=1,
   Text="LEAF #"..i,TextColor3=Color3.new(1,1,1),
   TextSize=10,TextXAlignment=Enum.TextXAlignment.Left
  })
  local fly=btn(row,"VOAR",UDim2.fromOffset(55,24),UDim2.new(1,-59,.5,-12),Color3.fromRGB(205,125,35))
  fly.MouseButton1Click:Connect(function()
   flyTo(leaf,2)
  end)
 end
 task.defer(function()
  leafList.CanvasSize=UDim2.fromOffset(0,leafLayout.AbsoluteContentSize.Y+5)
 end)
end

search.MouseButton1Click:Connect(refreshLeaves)
stop.MouseButton1Click:Connect(function()
 leafAutoOn=false
 leafAutoBtn.Text="LEAF AUTO TP: OFF"
 leafAutoBtn.BackgroundColor3=Color3.fromRGB(170,40,20)
 stopFlight()
end)

leafAutoBtn.MouseButton1Click:Connect(function()
 leafAutoOn=not leafAutoOn
 leafAutoBtn.Text="LEAF AUTO TP: "..(leafAutoOn and "ON" or "OFF")
 leafAutoBtn.BackgroundColor3=leafAutoOn and Color3.fromRGB(35,145,85) or Color3.fromRGB(170,40,20)

 if leafAutoOn then
  ghostOn=false
  ghostBtn.Text="PEGAR GHOST: OFF"
  ghostBtn.BackgroundColor3=Color3.fromRGB(170,40,20)

  task.spawn(function()
   while leafAutoOn and running do
    local leaves=getLeaves()
    leafCount.Text="Quantas Leaf no mapa: "..#leaves
    local target=leaves[1]

    if not target then
     stopFlight()
     task.wait(.25)
    else
     if not flyTo(target,2) then
      leafAutoOn=false
      leafAutoBtn.Text="LEAF AUTO TP: OFF"
      leafAutoBtn.BackgroundColor3=Color3.fromRGB(170,40,20)
      break
     end

     while leafAutoOn and running and flightConnection do
      task.wait(.25)
     end

     while leafAutoOn and running and target.Parent do
      local stillAvailable=false
      for _,leaf in ipairs(getLeaves()) do
       if leaf==target then
        stillAvailable=true
        break
       end
      end
      if not stillAvailable then break end
      task.wait(.25)
     end

     if leafAutoOn then
      stopFlight()
      refreshLeaves()
      task.wait(.1)
     end
    end
   end
  end)
 end

 if not leafAutoOn then stopFlight() end
end)

-- GOLDEN TURKEY
local turkeyBody=makeDrawer("GOLDEN TURKEY",3,126)
local turkeyStats=label(turkeyBody,"Disponíveis: 0 | Ghosts: 0 | Total: 40")
local turkeyQty=textbox(turkeyBody,"40")
turkeyQty.PlaceholderText="Quantidade de Golden"
local turkeySpeed=textbox(turkeyBody,tostring(SPEED))
turkeySpeed.PlaceholderText="Velocidade de TP"

turkeySpeed.FocusLost:Connect(function()
 SPEED=math.clamp(math.floor(tonumber(turkeySpeed.Text) or SPEED),0,9999)
 turkeySpeed.Text=tostring(SPEED)
 speedBox.Text=tostring(SPEED)
 leafSpeed.Text=tostring(SPEED)
end)

local ghostBtn=btn(turkeyBody,"PEGAR GHOST: OFF",UDim2.new(1,0,0,30),UDim2.new(),Color3.fromRGB(170,40,20))

local function scanTurkey()
 local f=workspace:FindFirstChild("Collectibles")
 f=f and f:FindFirstChild("Thanksgiving2026")
 local available,ghosts=0,0
 if f then
  for _,o in ipairs(f:GetChildren()) do
   if tonumber(o.Name) then
    if o:FindFirstChild("Ghost") then
     ghosts+=1
    elseif o:FindFirstChild("Cosmetic") then
     available+=1
    end
   end
  end
 end
 turkeyStats.Text="Disponíveis: "..available.." | Ghosts: "..ghosts.." | Total: 40"
 return f
end

ghostBtn.MouseButton1Click:Connect(function()
 ghostOn=not ghostOn
 ghostBtn.Text="PEGAR GHOST: "..(ghostOn and "ON" or "OFF")
 ghostBtn.BackgroundColor3=ghostOn and Color3.fromRGB(35,145,85) or Color3.fromRGB(170,40,20)

 if not ghostOn then
  stopFlight()
  return
 end

 leafAutoOn=false
 leafAutoBtn.Text="LEAF AUTO TP: OFF"
 leafAutoBtn.BackgroundColor3=Color3.fromRGB(170,40,20)

 task.spawn(function()
  while ghostOn and running do
   local folder=scanTurkey()
   local ghosts={}
   if folder then
    for _,o in ipairs(folder:GetChildren()) do
     local ghost=o:FindFirstChild("Ghost")
     if ghost then
      table.insert(ghosts,{tonumber(o.Name) or 0,ghost})
     end
    end
   end
   table.sort(ghosts,function(a,b) return a[1]<b[1] end)

   local limit=math.max(0,math.floor(tonumber(turkeyQty.Text) or 40))
   for i,v in ipairs(ghosts) do
    if not ghostOn or not running or i>limit then break end
    if v[2].Parent then
     if not flyTo(v[2],5) then
      ghostOn=false
      ghostBtn.Text="PEGAR GHOST: OFF"
      ghostBtn.BackgroundColor3=Color3.fromRGB(170,40,20)
      break
     end
     while ghostOn and running and flightConnection do task.wait(.1) end
     if ghostOn then task.wait(.5) end
    end
   end
   task.wait(1)
  end
 end)
end)

task.spawn(function()
 while running do
  scanTurkey()
  task.wait(2)
 end
end)

-- INSPETOR DO CARRO
local inspectBody=makeDrawer("INSPETOR DO CARRO",4,165)
local inspectInfo=ui("TextLabel",{
 Parent=inspectBody,Size=UDim2.new(1,0,0,160),
 BackgroundColor3=Color3.fromRGB(45,45,45),
 TextColor3=Color3.new(1,1,1),
 TextSize=11,Font=Enum.Font.Gotham,
 TextXAlignment=Enum.TextXAlignment.Left,
 TextYAlignment=Enum.TextYAlignment.Top,
 TextWrapped=true
})

local lastSpeed=0
local lastTime=os.clock()
local lastVehicle

task.spawn(function()
 while running do
  local vehicle=getVehicle()
  if vehicle then
   local seat=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
   seat=seat and seat.SeatPart
   local root=vehicle.PrimaryPart or seat
   if not root then
    root=vehicle:FindFirstChildWhichIsA("BasePart",true)
   end

   if root then
    local velocity=root.AssemblyLinearVelocity
    local speed=velocity.Magnitude
    local now=os.clock()
    local dt=math.max(now-lastTime,.001)

    if vehicle~=lastVehicle then
     lastSpeed=speed
     lastVehicle=vehicle
    end

    local acceleration=(speed-lastSpeed)/dt
    lastSpeed=speed
    lastTime=now

    local pos=vehicle:GetPivot().Position
    local _,yaw,_=vehicle:GetPivot():ToOrientation()
    local parts=0
    for _,v in ipairs(vehicle:GetDescendants()) do
     if v:IsA("BasePart") then parts+=1 end
    end

    inspectInfo.Text=string.format(
     "CARRO: %s\nVELOCIDADE: %.1f studs/s\nKM/H estimado: %.1f\nACELERAÇÃO: %.1f studs/s²\nPOSIÇÃO: %.1f, %.1f, %.1f\nROTAÇÃO Y: %.1f°\nVELOCIDADE ANGULAR: %.1f\nMASSA: %.1f\nPEÇAS: %d",
     vehicle.Name,speed,speed*1.008,acceleration,
     pos.X,pos.Y,pos.Z,math.deg(yaw),
     root.AssemblyAngularVelocity.Magnitude,
     root.AssemblyMass,parts
    )
   else
    inspectInfo.Text="Veículo encontrado, mas sem peça principal."
   end
  else
   inspectInfo.Text="Entre em um veículo para inspecionar."
   lastVehicle=nil
   lastSpeed=0
   lastTime=os.clock()
  end
  task.wait(.2)
 end
end)

-- RODAPÉ E CONTROLES
line(main,main.AbsoluteSize.Y-68)
local close=btn(main,"X",UDim2.fromOffset(30,30),UDim2.new(0,14,1,-42),Color3.fromRGB(190,40,20))

local float=ui("TextButton",{
 Parent=G,Name="OpenButton",
 Size=UDim2.fromOffset(36,36),
 Position=UDim2.new(0,20,.5,-18),
 BackgroundColor3=Color3.fromRGB(25,110,65),
 BackgroundTransparency=.1,
 Text="🪙",TextSize=21,
 TextColor3=Color3.new(1,1,1),
 TextXAlignment=Enum.TextXAlignment.Center,
 TextYAlignment=Enum.TextYAlignment.Center,
 Font=Enum.Font.GothamBold,
 BorderSizePixel=0,AutoButtonColor=true
})
corner(float,7)
ui("UIStroke",{Parent=float,Color=Color3.fromRGB(30,190,100),Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})

mini.MouseButton1Click:Connect(function()
 outer.Visible=false
end)

float.MouseButton1Click:Connect(function()
 outer.Visible=true
end)

close.MouseButton1Click:Connect(function()
 running=false
 ghostOn=false
 leafAutoOn=false
 stopFlight()
 G:Destroy()
end)

refreshLeaves()
