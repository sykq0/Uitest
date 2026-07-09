--[[
	==========================================================
	 ModernUI - Librería de interfaz para Roblox
	 Estilo: Moderno / Minimalista Oscuro
	==========================================================

	USO BÁSICO:

	local ModernUI = loadstring(game:HttpGet("URL_RAW_DE_TU_SCRIPT"))()
	-- o si lo tienes como ModuleScript:
	-- local ModernUI = require(ruta.al.modulo)

	local Window = ModernUI:CreateWindow({
		Title = "Mi Script",
		SubTitle = "v1.0.0",
	})

	local Tab = Window:CreateTab("Principal")
	local Section = Tab:CreateSection("General")

	Section:CreateButton({
		Name = "Saludar",
		Callback = function()
			print("¡Hola!")
		end,
	})

	Section:CreateToggle({
		Name = "Activar Vuelo",
		Default = false,
		Callback = function(state)
			print("Vuelo:", state)
		end,
	})

	Section:CreateSlider({
		Name = "Velocidad",
		Min = 0,
		Max = 100,
		Default = 16,
		Callback = function(value)
			print("Velocidad:", value)
		end,
	})

	Section:CreateDropdown({
		Name = "Modo",
		Options = {"Fácil", "Normal", "Difícil"},
		Default = "Normal",
		Callback = function(option)
			print("Modo:", option)
		end,
	})

	Section:CreateTextbox({
		Name = "Nombre de usuario",
		Placeholder = "Escribe aquí...",
		Callback = function(text)
			print("Texto:", text)
		end,
	})

	Section:CreateKeybind({
		Name = "Tecla de activación",
		Default = Enum.KeyCode.E,
		Callback = function(key)
			print("Tecla presionada:", key)
		end,
	})

	Section:CreateLabel("Esto es solo un texto informativo.")

	ModernUI:Notify({
		Title = "Bienvenido",
		Content = "La interfaz se cargó correctamente.",
		Duration = 4,
	})

	==========================================================
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ================== TEMA ==================
local Theme = {
	Background   = Color3.fromRGB(15, 15, 19),
	Secondary    = Color3.fromRGB(21, 21, 27),
	Tertiary     = Color3.fromRGB(28, 28, 36),
	Elevated     = Color3.fromRGB(34, 34, 43),
	Accent       = Color3.fromRGB(99, 102, 241),
	AccentHover  = Color3.fromRGB(129, 132, 255),
	Text         = Color3.fromRGB(232, 232, 237),
	TextMuted    = Color3.fromRGB(142, 142, 153),
	Border       = Color3.fromRGB(42, 42, 52),
	Success      = Color3.fromRGB(74, 222, 128),
	Error        = Color3.fromRGB(248, 113, 113),
	Font         = Enum.Font.Gotham,
	FontBold     = Enum.Font.GothamBold,
	FontSemibold = Enum.Font.GothamSemibold,
}

-- ================== UTILIDADES ==================
local function Create(class, props, children)
	local inst = Instance.new(class)
	for prop, value in pairs(props or {}) do
		if prop ~= "Parent" then
			inst[prop] = value
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function Tween(obj, props, duration, style, direction)
	duration = duration or 0.18
	style = style or Enum.EasingStyle.Quad
	direction = direction or Enum.EasingDirection.Out
	local tw = TweenService:Create(obj, TweenInfo.new(duration, style, direction), props)
	tw:Play()
	return tw
end

local function Corner(radius)
	return Create("UICorner", { CornerRadius = UDim.new(0, radius or 8) })
end

local function Stroke(color, thickness)
	return Create("UIStroke", {
		Color = color or Theme.Border,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function Padding(all, top, right, bottom, left)
	return Create("UIPadding", {
		PaddingTop = UDim.new(0, top or all or 0),
		PaddingRight = UDim.new(0, right or all or 0),
		PaddingBottom = UDim.new(0, bottom or all or 0),
		PaddingLeft = UDim.new(0, left or all or 0),
	})
end

local function MakeDraggable(dragHandle, target)
	local dragging = false
	local dragInput, dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ================== LIBRERÍA ==================
local ModernUI = {}
ModernUI.__index = ModernUI

local ScreenGui = Create("ScreenGui", {
	Name = "ModernUI",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = PlayerGui,
})
pcall(function()
	ScreenGui.IgnoreGuiInset = true
end)

-- ================== NOTIFICACIONES ==================
local NotifyHolder = Create("Frame", {
	Name = "Notifications",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -20, 1, -20),
	Size = UDim2.new(0, 300, 1, -40),
	Parent = ScreenGui,
}, {
	Create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})

function ModernUI:Notify(options)
	options = options or {}
	local title = options.Title or "Notificación"
	local content = options.Content or ""
	local duration = options.Duration or 4

	local frame = Create("Frame", {
		BackgroundColor3 = Theme.Secondary,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ClipsDescendants = true,
		Parent = NotifyHolder,
	}, { Corner(8), Stroke(Theme.Border), Padding(12) })

	Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = frame,
	})

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18),
		Font = Theme.FontBold,
		Text = title,
		TextColor3 = Theme.Text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		Parent = frame,
	})

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Font = Theme.Font,
		Text = content,
		TextColor3 = Theme.TextMuted,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 2,
		Parent = frame,
	})

	frame.BackgroundTransparency = 1
	for _, d in ipairs(frame:GetDescendants()) do
		if d:IsA("TextLabel") then d.TextTransparency = 1 end
		if d:IsA("UIStroke") then d.Transparency = 1 end
	end

	Tween(frame, { BackgroundTransparency = 0 }, 0.2)
	for _, d in ipairs(frame:GetDescendants()) do
		if d:IsA("TextLabel") then Tween(d, { TextTransparency = 0 }, 0.2) end
		if d:IsA("UIStroke") then Tween(d, { Transparency = 0 }, 0.2) end
	end

	task.delay(duration, function()
		Tween(frame, { BackgroundTransparency = 1 }, 0.25)
		for _, d in ipairs(frame:GetDescendants()) do
			if d:IsA("TextLabel") then Tween(d, { TextTransparency = 1 }, 0.25) end
			if d:IsA("UIStroke") then Tween(d, { Transparency = 1 }, 0.25) end
		end
		task.wait(0.3)
		frame:Destroy()
	end)
end

-- ================== VENTANA ==================
function ModernUI:CreateWindow(options)
	options = options or {}
	local title = options.Title or "ModernUI"
	local subtitle = options.SubTitle or ""
	local size = options.Size or UDim2.new(0, 560, 0, 380)
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightControl

	local Window = {}
	Window.Tabs = {}

	local Main = Create("Frame", {
		Name = "Main",
		BackgroundColor3 = Theme.Background,
		Size = size,
		Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2),
		Parent = ScreenGui,
	}, { Corner(10), Stroke(Theme.Border, 1) })

	-- Barra de título
	local TitleBar = Create("Frame", {
		Name = "TitleBar",
		BackgroundColor3 = Theme.Secondary,
		Size = UDim2.new(1, 0, 0, 44),
		Parent = Main,
	}, { Corner(10) })

	-- Tapa la esquina inferior redondeada de la barra de título
	Create("Frame", {
		BackgroundColor3 = Theme.Secondary,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, -10),
		Size = UDim2.new(1, 0, 0, 10),
		Parent = TitleBar,
	})

	local TitleText = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, 0),
		Size = UDim2.new(1, -100, 1, 0),
		Font = Theme.FontBold,
		Text = title,
		TextColor3 = Theme.Text,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = TitleBar,
	})

	if subtitle ~= "" then
		TitleText.Size = UDim2.new(1, -100, 0, 20)
		TitleText.Position = UDim2.new(0, 16, 0, 4)
		Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 16, 0, 22),
			Size = UDim2.new(1, -100, 0, 14),
			Font = Theme.Font,
			Text = subtitle,
			TextColor3 = Theme.TextMuted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = TitleBar,
		})
	end

	local CloseBtn = Create("TextButton", {
		Name = "Close",
		BackgroundColor3 = Theme.Tertiary,
		Position = UDim2.new(1, -36, 0.5, -12),
		Size = UDim2.new(0, 24, 0, 24),
		Font = Theme.FontBold,
		Text = "×",
		TextColor3 = Theme.TextMuted,
		TextSize = 16,
		AutoButtonColor = false,
		Parent = TitleBar,
	}, { Corner(6) })

	local MinimizeBtn = Create("TextButton", {
		Name = "Minimize",
		BackgroundColor3 = Theme.Tertiary,
		Position = UDim2.new(1, -68, 0.5, -12),
		Size = UDim2.new(0, 24, 0, 24),
		Font = Theme.FontBold,
		Text = "–",
		TextColor3 = Theme.TextMuted,
		TextSize = 16,
		AutoButtonColor = false,
		Parent = TitleBar,
	}, { Corner(6) })

	for _, btn in ipairs({ CloseBtn, MinimizeBtn }) do
		btn.MouseEnter:Connect(function() Tween(btn, { BackgroundColor3 = Theme.Elevated }, 0.12) end)
		btn.MouseLeave:Connect(function() Tween(btn, { BackgroundColor3 = Theme.Tertiary }, 0.12) end)
	end

	MakeDraggable(TitleBar, Main)

	-- Barra lateral de pestañas
	local Sidebar = Create("Frame", {
		Name = "Sidebar",
		BackgroundColor3 = Theme.Secondary,
		Position = UDim2.new(0, 0, 0, 44),
		Size = UDim2.new(0, 140, 1, -44),
		Parent = Main,
	})

	Create("Frame", {
		BackgroundColor3 = Theme.Border,
		BorderSizePixel = 0,
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		Parent = Sidebar,
	})

	local TabList = Create("ScrollingFrame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 8),
		Size = UDim2.new(1, 0, 1, -8),
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Border,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = Sidebar,
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
		Padding(8),
	})

	-- Área de contenido
	local Content = Create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 140, 0, 44),
		Size = UDim2.new(1, -140, 1, -44),
		Parent = Main,
	})

	-- Minimizar / cerrar / mostrar-ocultar
	local minimized = false
	local originalSize = Main.Size
	MinimizeBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		if minimized then
			Tween(Main, { Size = UDim2.new(0, originalSize.X.Offset, 0, 44) }, 0.2)
			Sidebar.Visible = false
			Content.Visible = false
		else
			Tween(Main, { Size = originalSize }, 0.2)
			task.delay(0.05, function()
				Sidebar.Visible = true
				Content.Visible = true
			end)
		end
	end)

	CloseBtn.MouseButton1Click:Connect(function()
		Main.Visible = false
	end)

	UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe then return end
		if input.KeyCode == toggleKey then
			Main.Visible = not Main.Visible
		end
	end)

	-- =========== TABS ===========
	local firstTab = true

	function Window:CreateTab(name, icon)
		local Tab = {}
		Tab.Sections = {}

		local TabBtn = Create("TextButton", {
			BackgroundColor3 = Theme.Tertiary,
			BackgroundTransparency = firstTab and 0 or 1,
			Size = UDim2.new(1, 0, 0, 32),
			Font = firstTab and Theme.FontSemibold or Theme.Font,
			Text = "  " .. name,
			TextColor3 = firstTab and Theme.Text or Theme.TextMuted,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false,
			Parent = TabList,
		}, { Corner(6) })

		local Page = Create("ScrollingFrame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Border,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = firstTab,
			Parent = Content,
		}, {
			Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
			Padding(14),
		})

		firstTab = false

		TabBtn.MouseButton1Click:Connect(function()
			for _, t in pairs(Window.Tabs) do
				t.Page.Visible = false
				Tween(t.Button, { BackgroundTransparency = 1 }, 0.15)
				t.Button.Font = Theme.Font
				t.Button.TextColor3 = Theme.TextMuted
			end
			Page.Visible = true
			Tween(TabBtn, { BackgroundTransparency = 0 }, 0.15)
			TabBtn.Font = Theme.FontSemibold
			TabBtn.TextColor3 = Theme.Text
		end)

		TabBtn.MouseEnter:Connect(function()
			if TabBtn.BackgroundTransparency == 1 then
				Tween(TabBtn, { BackgroundTransparency = 0.5 }, 0.12)
			end
		end)
		TabBtn.MouseLeave:Connect(function()
			if TabBtn.TextColor3 == Theme.TextMuted then
				Tween(TabBtn, { BackgroundTransparency = 1 }, 0.12)
			end
		end)

		Tab.Button = TabBtn
		Tab.Page = Page
		table.insert(Window.Tabs, Tab)

		-- =========== SECTIONS ===========
		function Tab:CreateSection(name)
			local Section = {}

			local SectionFrame = Create("Frame", {
				BackgroundColor3 = Theme.Secondary,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = Page,
			}, { Corner(8), Stroke(Theme.Border) })

			Create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 12, 0, 10),
				Size = UDim2.new(1, -24, 0, 16),
				Font = Theme.FontSemibold,
				Text = name,
				TextColor3 = Theme.Text,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = SectionFrame,
			})

			local ItemHolder = Create("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 0, 34),
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = SectionFrame,
			}, {
				Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
				Padding(0, 0, 12, 12, 12),
			})

			-- ---------- BOTÓN ----------
			function Section:CreateButton(opts)
				opts = opts or {}
				local btn = Create("TextButton", {
					BackgroundColor3 = Theme.Tertiary,
					Size = UDim2.new(1, 0, 0, 34),
					Font = Theme.FontSemibold,
					Text = opts.Name or "Botón",
					TextColor3 = Theme.Text,
					TextSize = 13,
					AutoButtonColor = false,
					Parent = ItemHolder,
				}, { Corner(6), Stroke(Theme.Border) })

				btn.MouseEnter:Connect(function() Tween(btn, { BackgroundColor3 = Theme.Elevated }, 0.12) end)
				btn.MouseLeave:Connect(function() Tween(btn, { BackgroundColor3 = Theme.Tertiary }, 0.12) end)
				btn.MouseButton1Click:Connect(function()
					Tween(btn, { BackgroundColor3 = Theme.Accent }, 0.08)
					task.delay(0.08, function() Tween(btn, { BackgroundColor3 = Theme.Tertiary }, 0.15) end)
					if opts.Callback then
						local ok, err = pcall(opts.Callback)
						if not ok then warn("[ModernUI] Error en botón:", err) end
					end
				end)
				return btn
			end

			-- ---------- TOGGLE ----------
			function Section:CreateToggle(opts)
				opts = opts or {}
				local state = opts.Default or false

				local holder = Create("Frame", {
					BackgroundColor3 = Theme.Tertiary,
					Size = UDim2.new(1, 0, 0, 36),
					Parent = ItemHolder,
				}, { Corner(6), Stroke(Theme.Border), Padding(0, 0, 12, 0, 12) })

				Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -50, 1, 0),
					Font = Theme.Font,
					Text = opts.Name or "Toggle",
					TextColor3 = Theme.Text,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = holder,
				})

				local switch = Create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					BackgroundColor3 = state and Theme.Accent or Theme.Elevated,
					Size = UDim2.new(0, 38, 0, 20),
					Parent = holder,
				}, { Corner(10) })

				local knob = Create("Frame", {
					BackgroundColor3 = Theme.Text,
					Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
					Size = UDim2.new(0, 16, 0, 16),
					Parent = switch,
				}, { Corner(8) })

				local clickArea = Create("TextButton", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 1, 0),
					Text = "",
					Parent = holder,
				})

				local function setState(new)
					state = new
					Tween(switch, { BackgroundColor3 = state and Theme.Accent or Theme.Elevated }, 0.15)
					Tween(knob, { Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8) }, 0.15)
				end

				clickArea.MouseButton1Click:Connect(function()
					setState(not state)
					if opts.Callback then
						local ok, err = pcall(opts.Callback, state)
						if not ok then warn("[ModernUI] Error en toggle:", err) end
					end
				end)

				return { Set = setState, Get = function() return state end }
			end

			-- ---------- SLIDER ----------
			function Section:CreateSlider(opts)
				opts = opts or {}
				local min = opts.Min or 0
				local max = opts.Max or 100
				local value = math.clamp(opts.Default or min, min, max)

				local holder = Create("Frame", {
					BackgroundColor3 = Theme.Tertiary,
					Size = UDim2.new(1, 0, 0, 46),
					Parent = ItemHolder,
				}, { Corner(6), Stroke(Theme.Border), Padding(0, 8, 12, 8, 12) })

				Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -50, 0, 16),
					Font = Theme.Font,
					Text = opts.Name or "Slider",
					TextColor3 = Theme.Text,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = holder,
				})

				local valueLabel = Create("TextLabel", {
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 0, 0, 0),
					Size = UDim2.new(0, 50, 0, 16),
					Font = Theme.FontSemibold,
					Text = tostring(value),
					TextColor3 = Theme.TextMuted,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Right,
					Parent = holder,
				})

				local track = Create("Frame", {
					BackgroundColor3 = Theme.Elevated,
					Position = UDim2.new(0, 0, 1, -8),
					Size = UDim2.new(1, 0, 0, 6),
					Parent = holder,
				}, { Corner(3) })

				local fill = Create("Frame", {
					BackgroundColor3 = Theme.Accent,
					Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
					Parent = track,
				}, { Corner(3) })

				local dragging = false

				local function updateFromX(x)
					local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
					value = math.floor(min + (max - min) * rel + 0.5)
					fill.Size = UDim2.new(rel, 0, 1, 0)
					valueLabel.Text = tostring(value)
				end

				track.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						dragging = true
						updateFromX(input.Position.X)
					end
				end)

				UserInputService.InputChanged:Connect(function(input)
					if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
						updateFromX(input.Position.X)
						if opts.Callback then pcall(opts.Callback, value) end
					end
				end)

				UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						if dragging and opts.Callback then pcall(opts.Callback, value) end
						dragging = false
					end
				end)

				return {
					Set = function(v)
						value = math.clamp(v, min, max)
						local rel = (value - min) / (max - min)
						fill.Size = UDim2.new(rel, 0, 1, 0)
						valueLabel.Text = tostring(value)
					end,
					Get = function() return value end,
				}
			end

			-- ---------- DROPDOWN ----------
			function Section:CreateDropdown(opts)
				opts = opts or {}
				local options = opts.Options or {}
				local selected = opts.Default or options[1]
				local open = false

				local holder = Create("Frame", {
					BackgroundColor3 = Theme.Tertiary,
					Size = UDim2.new(1, 0, 0, 36),
					ClipsDescendants = true,
					ZIndex = 2,
					Parent = ItemHolder,
				}, { Corner(6), Stroke(Theme.Border) })

				local header = Create("TextButton", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 36),
					Text = "",
					ZIndex = 3,
					Parent = holder,
				})

				Create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 12, 0, 0),
					Size = UDim2.new(1, -50, 1, 0),
					Font = Theme.Font,
					Text = opts.Name or "Dropdown",
					TextColor3 = Theme.Text,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 3,
					Parent = holder,
				})

				local selectedLabel = Create("TextLabel", {
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -30, 0, 0),
					Size = UDim2.new(0, 100, 0, 36),
					Font = Theme.Font,
					Text = tostring(selected or ""),
					TextColor3 = Theme.TextMuted,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 3,
					Parent = holder,
				})

				local arrow = Create("TextLabel", {
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0, 18),
					Size = UDim2.new(0, 16, 0, 16),
					Font = Theme.Font,
					Text = "▾",
					TextColor3 = Theme.TextMuted,
					TextSize = 14,
					ZIndex = 3,
					Parent = holder,
				})

				local list = Create("Frame", {
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 0, 0, 40),
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					ZIndex = 3,
					Parent = holder,
				}, {
					Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
					Padding(0, 0, 8, 8, 8),
				})

				local function close()
					open = false
					Tween(holder, { Size = UDim2.new(1, 0, 0, 36) }, 0.15)
					Tween(arrow, { Rotation = 0 }, 0.15)
				end

				local function rebuildOptions()
					for _, c in ipairs(list:GetChildren()) do
						if c:IsA("TextButton") then c:Destroy() end
					end
					for _, opt in ipairs(options) do
						local optBtn = Create("TextButton", {
							BackgroundColor3 = Theme.Elevated,
							Size = UDim2.new(1, 0, 0, 28),
							Font = Theme.Font,
							Text = tostring(opt),
							TextColor3 = Theme.Text,
							TextSize = 12,
							AutoButtonColor = false,
							ZIndex = 3,
							Parent = list,
						}, { Corner(5) })

						optBtn.MouseEnter:Connect(function() Tween(optBtn, { BackgroundColor3 = Theme.Accent }, 0.1) end)
						optBtn.MouseLeave:Connect(function() Tween(optBtn, { BackgroundColor3 = Theme.Elevated }, 0.1) end)

						optBtn.MouseButton1Click:Connect(function()
							selected = opt
							selectedLabel.Text = tostring(opt)
							close()
							if opts.Callback then pcall(opts.Callback, opt) end
						end)
					end
				end
				rebuildOptions()

				header.MouseButton1Click:Connect(function()
					open = not open
					if open then
						local target = 40 + (#options * 32) + 8
						Tween(holder, { Size = UDim2.new(1, 0, 0, target) }, 0.18)
						Tween(arrow, { Rotation = 180 }, 0.18)
					else
						close()
					end
				end)

				return {
					Set = function(opt)
						selected = opt
						selectedLabel.Text = tostring(opt)
					end,
					Get = function() return selected end,
					Refresh = function(newOptions)
						options = newOptions
						rebuildOptions()
					end,
				}
			end

			-- ---------- TEXTBOX ----------
			function Section:CreateTextbox(opts)
				opts = opts or {}

				local holder = Create("Frame", {
					BackgroundColor3 = Theme.Tertiary,
					Size = UDim2.new(1, 0, 0, 36),
					Parent = ItemHolder,
				}, { Corner(6), Stroke(Theme.Border), Padding(0, 0, 12, 0, 12) })

				Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(0.4, 0, 1, 0),
					Font = Theme.Font,
					Text = opts.Name or "Textbox",
					TextColor3 = Theme.Text,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = holder,
				})

				local box = Create("TextBox", {
					BackgroundColor3 = Theme.Elevated,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.new(0.55, 0, 0, 26),
					Font = Theme.Font,
					PlaceholderText = opts.Placeholder or "",
					Text = opts.Default or "",
					TextColor3 = Theme.Text,
					PlaceholderColor3 = Theme.TextMuted,
					TextSize = 12,
					ClearTextOnFocus = false,
					Parent = holder,
				}, { Corner(5), Padding(0, 0, 8, 0, 8) })

				box.FocusLost:Connect(function(enterPressed)
					if opts.Callback then pcall(opts.Callback, box.Text, enterPressed) end
				end)

				return { Set = function(t) box.Text = t end, Get = function() return box.Text end }
			end

			-- ---------- KEYBIND ----------
			function Section:CreateKeybind(opts)
				opts = opts or {}
				local currentKey = opts.Default or Enum.KeyCode.Unknown
				local listening = false

				local holder = Create("Frame", {
					BackgroundColor3 = Theme.Tertiary,
					Size = UDim2.new(1, 0, 0, 36),
					Parent = ItemHolder,
				}, { Corner(6), Stroke(Theme.Border), Padding(0, 0, 12, 0, 12) })

				Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -90, 1, 0),
					Font = Theme.Font,
					Text = opts.Name or "Keybind",
					TextColor3 = Theme.Text,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = holder,
				})

				local keyBtn = Create("TextButton", {
					BackgroundColor3 = Theme.Elevated,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.new(0, 80, 0, 26),
					Font = Theme.FontSemibold,
					Text = currentKey.Name,
					TextColor3 = Theme.TextMuted,
					TextSize = 12,
					AutoButtonColor = false,
					Parent = holder,
				}, { Corner(5) })

				keyBtn.MouseButton1Click:Connect(function()
					listening = true
					keyBtn.Text = "..."
					keyBtn.TextColor3 = Theme.Accent
				end)

				UserInputService.InputBegan:Connect(function(input, gpe)
					if listening and input.UserInputType == Enum.UserInputType.Keyboard then
						currentKey = input.KeyCode
						keyBtn.Text = currentKey.Name
						keyBtn.TextColor3 = Theme.TextMuted
						listening = false
						if opts.Callback then pcall(opts.Callback, currentKey) end
					elseif not listening and not gpe and input.KeyCode == currentKey then
						if opts.OnPress then pcall(opts.OnPress) end
					end
				end)

				return {
					Set = function(key) currentKey = key; keyBtn.Text = key.Name end,
					Get = function() return currentKey end,
				}
			end

			-- ---------- LABEL ----------
			function Section:CreateLabel(text)
				local lbl = Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					Font = Theme.Font,
					Text = text or "",
					TextColor3 = Theme.TextMuted,
					TextSize = 12,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = ItemHolder,
				})
				return { Set = function(t) lbl.Text = t end }
			end

			table.insert(Tab.Sections, Section)
			return Section
		end

		return Tab
	end

	Window.Main = Main
	return Window
end

return ModernUI
