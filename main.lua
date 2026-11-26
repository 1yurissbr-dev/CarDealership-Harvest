
local G=Instance.new("ScreenGui",game:GetService("CoreGui"))
G.Name="CarDealership"
local function new(c,p)
 local o=Instance.new(c)
 for k,v in pairs(p) do o[k]=v end
 return o
end
local function frame(p,s,pos,col)
 local f=new("Frame",{Parent=p,Size=s,Position=pos,BackgroundColor3=col,BorderSizePixel=0})
 new("UICorner",{Parent=f,CornerRadius=UDim.new(0,6)})
 return f
end
local function btn(p,t,s,pos,col)
 local b=new("TextButton",{Parent=p,Text=t,Size=s,Position=pos,BackgroundColor3=col,TextColor3=Color3.new(1,1,1),TextSize=12})
 return b
end
local main=frame(G,UDim2.fromOffset(460,300),UDim2.new(.5,-230,.5,-150),Color3.fromRGB(35,20,15))
local title=new("TextLabel",{Parent=main,Size=UDim2.new(1,-60,0,40),Text="CAR DEALERSHIP",BackgroundTransparency=1,TextColor3=Color3.new(1,1,1),TextSize=17})
local mini=btn(main,"−",UDim2.fromOffset(45,25),UDim2.new(1,-55,0,7),Color3.fromRGB(210,120,20))
local side=frame(main,UDim2.fromOffset(135,205),UDim2.fromOffset(10,48),Color3.fromRGB(120,35,15))
local tab=btn(side,"HARVEST EVENT",UDim2.new(1,0,0,35),UDim2.new(),Color3.fromRGB(235,145,15))
local content=frame(main,UDim2.new(1,-165,1,-95),UDim2.fromOffset(155,48),Color3.fromRGB(40,35,30))
local list=new("UIListLayout",{Parent=content,Padding=UDim.new(0,7)})
local function drawer(name,fields)
 local d=Instance.new("Frame",content)
 d.Size=UDim2.new(1,0,0,34)
 d.BackgroundTransparency=1
 local l=new("UIListLayout",{Parent=d,Padding=UDim.new(0,4)})
 local b=btn(d,name.."  +",UDim2.new(1,0,0,34),UDim2.new(),Color3.fromRGB(100,45,20))
 local body=Instance.new("Frame",d)
 body.Size=UDim2.new(1,0,0,0)
 body.BackgroundTransparency=1
 body.Visible=false
 local bl=new("UIListLayout",{Parent=body,Padding=UDim.new(0,4)})
 b.MouseButton1Click:Connect(function()
  body.Visible=not body.Visible
  b.Text=name..(body.Visible and "  −" or "  +")
  body.Size=body.Visible and UDim2.new(1,0,0,#fields*34) or UDim2.new(1,0,0,0)
  d.Size=UDim2.new(1,0,0,34+(body.Visible and #fields*34 or 0))
 end)
 for _,v in ipairs(fields) do
  if v=="INICIAR/PARAR" then
   local r=Instance.new("Frame",body)
   r.Size=UDim2.new(1,0,0,30)
   r.BackgroundTransparency=1
   btn(r,"INICIAR",UDim2.new(.49,0,1,0),UDim2.new(),Color3.fromRGB(190,105,10))
   btn(r,"PARAR",UDim2.new(.49,0,1,0),UDim2.new(.51,0,0,0),Color3.fromRGB(170,40,20))
  else
   new("TextBox",{Parent=body,Size=UDim2.new(1,0,0,30),PlaceholderText=v,Text="",BackgroundColor3=Color3.fromRGB(55,45,35),TextColor3=Color3.new(1,1,1)})
  end
 end
end
drawer("SPEED TRACK",{"Velocidade","Quantos ir","INICIAR/PARAR"})
drawer("LEAF",{"Quantas Leaf no mapa","Velocidade de TP","INICIAR/PARAR"})
drawer("GOLDEN TURKEY",{"Quantos tem no mapa","INICIAR/PARAR"})
local close=btn(main,"X",UDim2.fromOffset(25,25),UDim2.fromOffset(10,265),Color3.fromRGB(190,35,15))
close.MouseButton1Click:Connect(function() G:Destroy() end)
mini.MouseButton1Click:Connect(function() main.Visible=false end)
local float=btn(G,"🪙",UDim2.fromOffset(30,30),UDim2.new(0,20,.5,0),Color3.new(1,1,1))
float.TextSize=19
new("UICorner",{Parent=float,CornerRadius=UDim.new(0,5)})
local stroke=new("UIStroke",{Parent=float,Color=Color3.fromRGB(220,45,15),Thickness=2})
float.MouseButton1Click:Connect(function() main.Visible=true end)
