local Library = {}

local Services = setmetatable({}, { __index = function(_, name) return game:GetService(name) end })
local Players = Services.Players
local Mouse = Players.LocalPlayer:GetMouse()
local TweenService = Services.TweenService
local UserInputService = Services.UserInputService
local CoreGui = Services.CoreGui
local RunService = Services.RunService
local function playTween(obj, props, duration, easingStyle, easingDirection, repeatCount)
    repeatCount = repeatCount or 0
    local info = TweenInfo.new(duration or 0.3, 
                              easingStyle or Enum.EasingStyle.Quad, 
                              easingDirection or Enum.EasingDirection.Out,
                              repeatCount)
    local tween = TweenService:Create(obj, info, props)
    tween:Play()
    return tween
end

local function tweenFade(obj, targetTransparency, duration, style, dir)
    return playTween(obj, { Transparency = targetTransparency }, duration, style, dir)
end

local function tweenSize(obj, targetSize, duration, style, dir)
    return playTween(obj, { Size = targetSize }, duration, style, dir)
end

local function tweenPosition(obj, targetPos, duration, style, dir)
    return playTween(obj, { Position = targetPos }, duration, style, dir)
end

local function tweenColor(obj, targetColor, duration, style, dir)
    return playTween(obj, { BackgroundColor3 = targetColor }, duration, style, dir)
end

function Ripple(btn, mouseX, mouseY)
    task.spawn(function()
        btn.ClipsDescendants = true
        local ripple = Instance.new("ImageLabel")
        ripple.Name = "Ripple"
        ripple.Parent = btn
        ripple.BackgroundTransparency = 1
        ripple.ZIndex = 8
        ripple.Image = "rbxassetid://133143493484338"
        ripple.ImageTransparency = 0.6
        ripple.ScaleType = Enum.ScaleType.Fit
        ripple.ImageColor3 = Color3.fromRGB(139, 0, 255)
        local posX = (mouseX or Mouse.X - ripple.AbsolutePosition.X) / btn.AbsoluteSize.X
        local posY = (mouseY or Mouse.Y - ripple.AbsolutePosition.Y) / btn.AbsoluteSize.Y
        ripple.Position = UDim2.new(posX, 0, posY, 0)
        ripple.Size = UDim2.new(0, 0, 0, 0)
        -- 涟漪扩散 + 淡出
        local t1 = playTween(ripple, { 
            Position = UDim2.new(-5.5, 0, -5.5, 0), 
            Size = UDim2.new(12, 0, 12, 0),
            ImageTransparency = 0.4
        }, 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        t1.Completed:Wait()
        local t2 = playTween(ripple, { ImageTransparency = 1 }, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        t2.Completed:Wait()
        ripple:Destroy()
    end)
end

function drag(frame, handle)
    handle = handle or frame
    local dragging, dragInput, startPos, framePos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            startPos = input.Position
            framePos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - startPos
            frame.Position = UDim2.new(framePos.X.Scale, framePos.X.Offset + delta.X, framePos.Y.Scale, framePos.Y.Offset + delta.Y)
        end
    end)
end

function Library.new(windowTitle, scriptName, theme)
    for _, child in ipairs(CoreGui:GetChildren()) do
        if child.Name == "frosty" then child:Destroy() end
    end

    local primaryColor = Color3.fromRGB(139, 0, 255) 
    local secondaryColor = Color3.fromRGB(60, 60, 80)
    local backgroundColor = Color3.fromRGB(25, 25, 25)
    local highlightColor = Color3.fromRGB(180, 80, 255)
    local textColor = Color3.fromRGB(255, 255, 255)
    local subtleTransparency = 0.7

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "frosty"
    screenGui.Parent = CoreGui
    if syn and syn.protect_gui then syn.protect_gui(screenGui) end

    local mainFrame = Instance.new("Frame")
    mainFrame.Parent = screenGui
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.BackgroundColor3 = backgroundColor
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    mainFrame.Size = UDim2.new(0, 572, 0, 353)
    mainFrame.Active = true
    mainFrame.Draggable = true
    drag(mainFrame)

    local glass = Instance.new("Frame")
    glass.Parent = mainFrame
    glass.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    glass.BackgroundTransparency = 0.85
    glass.Size = UDim2.new(1, 0, 1, 0)
    glass.BorderSizePixel = 0

    local shadowHolder = Instance.new("Frame")
    shadowHolder.Parent = mainFrame
    shadowHolder.BackgroundTransparency = 1
    shadowHolder.Size = UDim2.new(1, 0, 1, 0)

    local shadow = Instance.new("ImageLabel")
    shadow.Parent = shadowHolder
    shadow.AnchorPoint = Vector2.new(0.5, 0.5)
    shadow.BackgroundTransparency = 1
    shadow.Position = UDim2.new(0.5, 0, 0.5, 0)
    shadow.Size = UDim2.new(1, 10, 1, 10)
    shadow.Image = "rbxassetid://133143493484338"
    shadow.ImageColor3 = Color3.fromRGB(255, 255, 255)
    shadow.SliceCenter = Rect.new(49, 49, 450, 450)

    local gradient = Instance.new("UIGradient")
    gradient.Parent = shadow
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.1, Color3.fromRGB(255, 127, 0)),
        ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.3, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0, 255, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 0, 255)),
        ColorSequenceKeypoint.new(0.6, primaryColor),
        ColorSequenceKeypoint.new(0.7, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.8, Color3.fromRGB(255, 127, 0)),
        ColorSequenceKeypoint.new(0.9, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 0)),
    })
    TweenService:Create(gradient, TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), {Rotation = 360}):Play()

    local sideBar = Instance.new("Frame")
    sideBar.Parent = mainFrame
    sideBar.BackgroundColor3 = secondaryColor
    sideBar.BackgroundTransparency = 0.6
    sideBar.Size = UDim2.new(0, 118, 0, 353)
    sideBar.BorderSizePixel = 0

    local sideInner = Instance.new("Frame")
    sideInner.Parent = sideBar
    sideInner.BackgroundTransparency = 1
    sideInner.Size = UDim2.new(1, 0, 1, 0)

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Parent = sideInner
    titleLabel.BackgroundTransparency = 1
    titleLabel.Position = UDim2.new(0, 10, 0, 8)
    titleLabel.Size = UDim2.new(0, 100, 0, 22)
    titleLabel.Font = Enum.Font.GothamSemibold
    titleLabel.Text = scriptName or "Frosty"
    titleLabel.TextColor3 = primaryColor
    titleLabel.TextSize = 16
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left

    local titleGradient = Instance.new("UIGradient")
    titleGradient.Parent = titleLabel
    task.spawn(function()
        local colors = {}
        for i = 1, 10 do
            table.insert(colors, Color3.fromHSV(i * 0.1, 1, 1))
        end
        local index = 1
        local dir = 1
        while task.wait(0.1) do
            index = index + dir
            if index > #colors - 2 then dir = -1 end
            if index < 1 then dir = 1 end
            titleGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, colors[index]),
                ColorSequenceKeypoint.new(0.5, colors[index+1]),
                ColorSequenceKeypoint.new(1, colors[index+2]),
            })
        end
    end)

    local tabBtnScroll = Instance.new("ScrollingFrame")
    tabBtnScroll.Parent = sideInner
    tabBtnScroll.Active = true
    tabBtnScroll.BackgroundTransparency = 1
    tabBtnScroll.Position = UDim2.new(0, 0, 0.12, 0)
    tabBtnScroll.Size = UDim2.new(0, 118, 0, 310)
    tabBtnScroll.CanvasSize = UDim2.new(0, 0, 1, 0)
    tabBtnScroll.ScrollBarThickness = 0

    local btnLayout = Instance.new("UIListLayout")
    btnLayout.Parent = tabBtnScroll
    btnLayout.SortOrder = Enum.SortOrder.LayoutOrder
    btnLayout.Padding = UDim.new(0, 8)

    btnLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        tabBtnScroll.CanvasSize = UDim2.new(0, 0, 0, btnLayout.AbsoluteContentSize.Y + 18)
    end)

    local tabContainer = Instance.new("Frame")
    tabContainer.Parent = mainFrame
    tabContainer.BackgroundTransparency = 1
    tabContainer.Position = UDim2.new(0.206, 0, 0, 0)
    tabContainer.Size = UDim2.new(0, 455, 0, 353)

    local toggleBtnHolder = Instance.new("Frame")
    toggleBtnHolder.Parent = screenGui
    toggleBtnHolder.BackgroundTransparency = 1
    toggleBtnHolder.Position = UDim2.new(0.008, 0, 0.3, 0)
    toggleBtnHolder.Size = UDim2.new(0, 50, 0, 50)

    local toggleBtn = Instance.new("ImageButton")
    toggleBtn.Parent = toggleBtnHolder
    toggleBtn.BackgroundTransparency = 1
    toggleBtn.Size = UDim2.new(0, 50, 0, 50)
    toggleBtn.Image = "rbxassetid://18107430261"
    toggleBtn.ImageColor3 = primaryColor

    toggleBtn.MouseButton1Click:Connect(function()
        mainFrame.Visible = not mainFrame.Visible
        if mainFrame.Visible then
            playTween(mainFrame, { BackgroundTransparency = 0.1 }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.LeftControl then
            mainFrame.Visible = not mainFrame.Visible
        end
    end)

    local UI = {
        flags = {},
        currentTab = nil,
        Destroy = function()
            screenGui:Destroy()
        end
    }

    function UI:Tab(tabName, iconId)
        local tabFrame = Instance.new("ScrollingFrame")
        tabFrame.Name = "Tab"
        tabFrame.Parent = tabContainer
        tabFrame.Active = true
        tabFrame.BackgroundTransparency = 1
        tabFrame.Size = UDim2.new(1, 0, 1, 0)
        tabFrame.ScrollBarThickness = 2
        tabFrame.Visible = false
        tabFrame.CanvasSize = UDim2.new(0, 0, 0, 0)

        local tabLayout = Instance.new("UIListLayout")
        tabLayout.Parent = tabFrame
        tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
        tabLayout.Padding = UDim.new(0, 6)

        tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            tabFrame.CanvasSize = UDim2.new(0, 0, 0, tabLayout.AbsoluteContentSize.Y + 8)
        end)

        local btnImage = Instance.new("ImageLabel")
        btnImage.Name = "TabIco"
        btnImage.Parent = tabBtnScroll
        btnImage.BackgroundTransparency = 1
        btnImage.Size = UDim2.new(0, 24, 0, 24)
        btnImage.Image = iconId and "rbxassetid://" .. tostring(iconId) or "rbxassetid://18107430261"
        btnImage.ImageTransparency = 0.3
        btnImage.ImageColor3 = primaryColor

        local btnText = Instance.new("TextLabel")
        btnText.Name = "TabText"
        btnText.Parent = btnImage
        btnText.BackgroundTransparency = 1
        btnText.Position = UDim2.new(1.4, 0, 0, 0)
        btnText.Size = UDim2.new(0, 80, 0, 24)
        btnText.Font = Enum.Font.GothamSemibold
        btnText.Text = tabName
        btnText.TextColor3 = textColor
        btnText.TextSize = 14
        btnText.TextXAlignment = Enum.TextXAlignment.Left
        btnText.TextTransparency = 0.3

        local btn = Instance.new("TextButton")
        btn.Name = "TabBtn"
        btn.Parent = btnImage
        btn.BackgroundTransparency = 1
        btn.Size = UDim2.new(0, 110, 0, 24)
        btn.AutoButtonColor = false
        btn.Text = ""

        btn.MouseEnter:Connect(function()
            playTween(btnText, { TextTransparency = 0 }, 0.15)
            playTween(btnImage, { ImageTransparency = 0 }, 0.15)
        end)
        btn.MouseLeave:Connect(function()
            if UI.currentTab ~= btnImage then
                playTween(btnText, { TextTransparency = 0.3 }, 0.15)
                playTween(btnImage, { ImageTransparency = 0.3 }, 0.15)
            end
        end)

        btn.MouseButton1Click:Connect(function()
            Ripple(btn)
            if UI.currentTab ~= btnImage then
                local oldTab = UI.currentTab
                if oldTab then
                    local oldFrame = oldTab[2]
                    playTween(oldFrame, { Position = UDim2.new(0.2, 0, 0, 0), Transparency = 1 }, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                    task.wait(0.15)
                    oldFrame.Visible = false
                end
                tabFrame.Visible = true
                tabFrame.Position = UDim2.new(0.2, 0, 0, 0)
                tabFrame.Transparency = 1
                playTween(tabFrame, { Position = UDim2.new(0, 0, 0, 0), Transparency = 0 }, 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                UI.currentTab = {btnImage, tabFrame}
                if oldTab then
                    playTween(oldTab[1], { ImageTransparency = 0.3 }, 0.2)
                    playTween(oldTab[1].TabText, { TextTransparency = 0.3 }, 0.2)
                end
                playTween(btnImage, { ImageTransparency = 0 }, 0.2)
                playTween(btnText, { TextTransparency = 0 }, 0.2)
            end
        end)

        if UI.currentTab == nil then
            UI.currentTab = {btnImage, tabFrame}
            tabFrame.Visible = true
            tabFrame.Position = UDim2.new(0, 0, 0, 0)
            tabFrame.Transparency = 0
            playTween(btnImage, { ImageTransparency = 0 }, 0)
            playTween(btnText, { TextTransparency = 0 }, 0)
        end

        local tabObj = {}

        function tabObj:section(sectionName, defaultOpen)
            local sectionFrame = Instance.new("Frame")
            sectionFrame.Name = "Section"
            sectionFrame.Parent = tabFrame
            sectionFrame.BackgroundTransparency = 1
            sectionFrame.ClipsDescendants = true
            sectionFrame.Size = UDim2.new(0.97, 0, 0, 36)

            local header = Instance.new("TextLabel")
            header.Name = "SectionText"
            header.Parent = sectionFrame
            header.BackgroundTransparency = 1
            header.Position = UDim2.new(0.05, 0, 0, 0)
            header.Size = UDim2.new(0, 400, 0, 36)
            header.Font = Enum.Font.GothamSemibold
            header.Text = sectionName
            header.TextColor3 = textColor
            header.TextSize = 16
            header.TextXAlignment = Enum.TextXAlignment.Left

            local arrow = Instance.new("ImageLabel")
            arrow.Name = "SectionArrow"
            arrow.Parent = header
            arrow.BackgroundTransparency = 1
            arrow.Position = UDim2.new(0, -30, 0, 10)
            arrow.Size = UDim2.new(0, 18, 0, 18)
            arrow.Image = "rbxassetid://18107430261"
            arrow.ImageColor3 = primaryColor
            arrow.Rotation = defaultOpen and 90 or 0

            local toggleBtnSec = Instance.new("TextButton")
            toggleBtnSec.Parent = header
            toggleBtnSec.BackgroundTransparency = 1
            toggleBtnSec.Size = UDim2.new(1, 0, 1, 0)
            toggleBtnSec.Text = ""

            local content = Instance.new("Frame")
            content.Name = "Objs"
            content.Parent = sectionFrame
            content.BackgroundTransparency = 1
            content.Position = UDim2.new(0, 6, 0, 36)
            content.Size = UDim2.new(0.95, 0, 0, 0)
            content.ClipsDescendants = true

            local contentLayout = Instance.new("UIListLayout")
            contentLayout.Name = "ObjsL"
            contentLayout.Parent = content
            contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
            contentLayout.Padding = UDim.new(0, 8)

            local isOpen = defaultOpen or false

            local function updateSection(animate)
                local targetHeight = isOpen and (36 + contentLayout.AbsoluteContentSize.Y + 8) or 36
                if animate then
                    playTween(sectionFrame, { Size = UDim2.new(0.97, 0, 0, targetHeight) }, 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    playTween(arrow, { Rotation = isOpen and 90 or 0 }, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                else
                    sectionFrame.Size = UDim2.new(0.97, 0, 0, targetHeight)
                    arrow.Rotation = isOpen and 90 or 0
                end
            end

            toggleBtnSec.MouseButton1Click:Connect(function()
                isOpen = not isOpen
                updateSection(true)
            end)

            contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if isOpen then
                    updateSection(true)
                else
                    sectionFrame.Size = UDim2.new(0.97, 0, 0, 36)
                end
            end)

            updateSection(false)

            local sectionObj = {}

            function sectionObj:Button(text, callback)
                callback = callback or function() end
                local module = Instance.new("Frame")
                module.Name = "BtnModule"
                module.Parent = content
                module.BackgroundTransparency = 1
                module.Size = UDim2.new(0, 428, 0, 38)

                local btn = Instance.new("TextButton")
                btn.Name = "Btn"
                btn.Parent = module
                btn.BackgroundColor3 = secondaryColor
                btn.BackgroundTransparency = 0.8
                btn.Size = UDim2.new(0, 428, 0, 38)
                btn.AutoButtonColor = false
                btn.Font = Enum.Font.GothamSemibold
                btn.Text = "   " .. text
                btn.TextColor3 = textColor
                btn.TextSize = 16
                btn.TextXAlignment = Enum.TextXAlignment.Left

                btn.MouseEnter:Connect(function()
                    playTween(btn, { BackgroundTransparency = 0.5, TextColor3 = highlightColor }, 0.2)
                end)
                btn.MouseLeave:Connect(function()
                    playTween(btn, { BackgroundTransparency = 0.8, TextColor3 = textColor }, 0.2)
                end)

                btn.MouseButton1Click:Connect(function()
                    Ripple(btn)
                    playTween(btn, { Size = UDim2.new(0, 428, 0, 34) }, 0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                    task.wait(0.1)
                    playTween(btn, { Size = UDim2.new(0, 428, 0, 38) }, 0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    task.spawn(callback)
                end)
            end

            function sectionObj:Label(text)
                local module = Instance.new("Frame")
                module.Name = "LabelModule"
                module.Parent = content
                module.BackgroundTransparency = 1
                module.Size = UDim2.new(0, 428, 0, 22)

                local label = Instance.new("TextLabel")
                label.Parent = module
                label.BackgroundColor3 = secondaryColor
                label.BackgroundTransparency = 0.6
                label.Size = UDim2.new(0, 428, 0, 22)
                label.Font = Enum.Font.Gotham
                label.Text = text
                label.TextColor3 = textColor
                label.TextSize = 14
                label.TextXAlignment = Enum.TextXAlignment.Left
                return label
            end

            function sectionObj:Toggle(text, flag, defaultValue, callback)
                defaultValue = defaultValue or false
                callback = callback or function() end
                UI.flags[flag] = defaultValue

                local module = Instance.new("Frame")
                module.Name = "ToggleModule"
                module.Parent = content
                module.BackgroundTransparency = 1
                module.Size = UDim2.new(0, 428, 0, 38)

                local btn = Instance.new("TextButton")
                btn.Name = "ToggleBtn"
                btn.Parent = module
                btn.BackgroundColor3 = secondaryColor
                btn.BackgroundTransparency = 0.8
                btn.Size = UDim2.new(0, 428, 0, 38)
                btn.AutoButtonColor = false
                btn.Font = Enum.Font.GothamSemibold
                btn.Text = "   " .. text
                btn.TextColor3 = textColor
                btn.TextSize = 16
                btn.TextXAlignment = Enum.TextXAlignment.Left

                btn.MouseEnter:Connect(function()
                    playTween(btn, { BackgroundTransparency = 0.5 }, 0.2)
                end)
                btn.MouseLeave:Connect(function()
                    playTween(btn, { BackgroundTransparency = 0.8 }, 0.2)
                end)

                local bg = Instance.new("Frame")
                bg.Name = "ToggleDisable"
                bg.Parent = btn
                bg.BackgroundColor3 = backgroundColor
                bg.BackgroundTransparency = 0.5
                bg.BorderSizePixel = 0
                bg.Position = UDim2.new(0.9, 0, 0.2, 0)
                bg.Size = UDim2.new(0, 40, 0, 22)

                local switch = Instance.new("Frame")
                switch.Name = "ToggleSwitch"
                switch.Parent = bg
                switch.BackgroundColor3 = secondaryColor
                switch.Size = UDim2.new(0, 24, 0, 22)
                switch.Position = UDim2.new(0, 0, 0, 0)

                local toggleObj = {
                    SetState = function(state)
                        if state == nil then state = not UI.flags[flag] end
                        if UI.flags[flag] ~= state then
                            UI.flags[flag] = state
                            local targetPos = state and 16 or 0
                            local targetColor = state and primaryColor or secondaryColor
                            playTween(switch, { Position = UDim2.new(0, targetPos, 0, 0), BackgroundColor3 = targetColor }, 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                            callback(state)
                        end
                    end,
                    Module = module,
                }

                if defaultValue then toggleObj:SetState(true) end

                btn.MouseButton1Click:Connect(function()
                    toggleObj:SetState()
                end)

                return toggleObj
            end

            function sectionObj:Keybind(text, defaultKey, callback)
                callback = callback or function() end
                local keyNames = {
                    RightControl = "Right Ctrl", LeftControl = "Left Ctrl",
                    LeftShift = "Left Shift", RightShift = "Right Shift",
                    Semicolon = ";", Quote = '"', LeftBracket = "[", RightBracket = "]",
                    Equals = "=", Minus = "-", RightAlt = "Right Alt", LeftAlt = "Left Alt",
                }
                local singleKeys = {Return=true, Space=true, Tab=true, Backquote=true, CapsLock=true, Escape=true}

                local displayName = keyNames[defaultKey.Name] or defaultKey.Name
                local module = Instance.new("Frame")
                module.Name = "KeybindModule"
                module.Parent = content
                module.BackgroundTransparency = 1
                module.Size = UDim2.new(0, 428, 0, 38)

                local btn = Instance.new("TextButton")
                btn.Name = "KeybindBtn"
                btn.Parent = module
                btn.BackgroundColor3 = secondaryColor
                btn.BackgroundTransparency = 0.8
                btn.Size = UDim2.new(0, 428, 0, 38)
                btn.AutoButtonColor = false
                btn.Font = Enum.Font.GothamSemibold
                btn.Text = "   " .. text
                btn.TextColor3 = textColor
                btn.TextSize = 16
                btn.TextXAlignment = Enum.TextXAlignment.Left

                btn.MouseEnter:Connect(function()
                    playTween(btn, { BackgroundTransparency = 0.5 }, 0.2)
                end)
                btn.MouseLeave:Connect(function()
                    playTween(btn, { BackgroundTransparency = 0.8 }, 0.2)
                end)

                local valueBtn = Instance.new("TextButton")
                valueBtn.Name = "KeybindValue"
                valueBtn.Parent = btn
                valueBtn.BackgroundColor3 = backgroundColor
                valueBtn.BackgroundTransparency = 0.5
                valueBtn.BorderSizePixel = 0
                valueBtn.Position = UDim2.new(0.76, 0, 0.26, 0)
                valueBtn.Size = UDim2.new(0, 100, 0, 28)
                valueBtn.AutoButtonColor = false
                valueBtn.Font = Enum.Font.Gotham
                valueBtn.Text = displayName
                valueBtn.TextColor3 = primaryColor
                valueBtn.TextSize = 14

                valueBtn:GetPropertyChangedSignal("TextBounds"):Connect(function()
                    valueBtn.Size = UDim2.new(0, valueBtn.TextBounds.X + 30, 0, 28)
                end)
                valueBtn.Size = UDim2.new(0, valueBtn.TextBounds.X + 30, 0, 28)

                local keyConnection
                keyConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
                    if gameProcessed then return end
                    if input.UserInputType == Enum.UserInputType.Keyboard then
                        if input.KeyCode == defaultKey then
                            callback(defaultKey.Name)
                        end
                    end
                end)

                valueBtn.MouseButton1Click:Connect(function()
                    valueBtn.Text = "..."
                    valueBtn.TextColor3 = highlightColor
                    local input = UserInputService.InputEnded:Wait()
                    if input and input.UserInputType == Enum.UserInputType.Keyboard then
                        local keyName = input.KeyCode.Name
                        if singleKeys[keyName] then
                            valueBtn.Text = displayName
                        else
                            defaultKey = Enum.KeyCode[keyName]
                            valueBtn.Text = keyNames[keyName] or keyName
                            valueBtn.TextColor3 = primaryColor
                        end
                    else
                        valueBtn.Text = displayName
                        valueBtn.TextColor3 = primaryColor
                    end
                end)

                return module
            end

            function sectionObj:Textbox(text, flag, defaultText, callback)
                callback = callback or function() end
                UI.flags[flag] = defaultText or ""

                local module = Instance.new("Frame")
                module.Name = "TextboxModule"
                module.Parent = content
                module.BackgroundTransparency = 1
                module.Size = UDim2.new(0, 428, 0, 38)

                local btn = Instance.new("TextButton")
                btn.Name = "TextboxBack"
                btn.Parent = module
                btn.BackgroundColor3 = secondaryColor
                btn.BackgroundTransparency = 0.8
                btn.Size = UDim2.new(0, 428, 0, 38)
                btn.AutoButtonColor = false
                btn.Font = Enum.Font.GothamSemibold
                btn.Text = "   " .. text
                btn.TextColor3 = textColor
                btn.TextSize = 16
                btn.TextXAlignment = Enum.TextXAlignment.Left

                local bg = Instance.new("TextButton")
                bg.Name = "BoxBG"
                bg.Parent = btn
                bg.BackgroundColor3 = backgroundColor
                bg.BackgroundTransparency = 0.5
                bg.BorderSizePixel = 0
                bg.Position = UDim2.new(0.76, 0, 0.26, 0)
                bg.Size = UDim2.new(0, 100, 0, 28)
                bg.AutoButtonColor = false
                bg.Font = Enum.Font.Gotham
                bg.Text = ""

                local box = Instance.new("TextBox")
                box.Parent = bg
                box.BackgroundTransparency = 1
                box.Size = UDim2.new(1, 0, 1, 0)
                box.Font = Enum.Font.Gotham
                box.Text = defaultText or ""
                box.TextColor3 = primaryColor
                box.TextSize = 14

                box:GetPropertyChangedSignal("TextBounds"):Connect(function()
                    bg.Size = UDim2.new(0, box.TextBounds.X + 30, 0, 28)
                end)
                bg.Size = UDim2.new(0, box.TextBounds.X + 30, 0, 28)

                box.FocusLost:Connect(function()
                    if box.Text == "" then box.Text = defaultText or "" end
                    UI.flags[flag] = box.Text
                    callback(box.Text)
                end)

                return box
            end

            function sectionObj:Slider(text, flag, default, min, max, decimal, callback)
                callback = callback or function() end
                min = min or 1
                max = max or 10
                default = default or min
                decimal = decimal or false
                UI.flags[flag] = default

                local module = Instance.new("Frame")
                module.Name = "SliderModule"
                module.Parent = content
                module.BackgroundTransparency = 1
                module.Size = UDim2.new(0, 428, 0, 38)

                local btn = Instance.new("TextButton")
                btn.Name = "SliderBack"
                btn.Parent = module
                btn.BackgroundColor3 = secondaryColor
                btn.BackgroundTransparency = 0.8
                btn.Size = UDim2.new(0, 428, 0, 38)
                btn.AutoButtonColor = false
                btn.Font = Enum.Font.GothamSemibold
                btn.Text = "   " .. text
                btn.TextColor3 = textColor
                btn.TextSize = 16
                btn.TextXAlignment = Enum.TextXAlignment.Left

                local bar = Instance.new("Frame")
                bar.Name = "SliderBar"
                bar.Parent = btn
                bar.AnchorPoint = Vector2.new(0, 0.5)
                bar.BackgroundColor3 = backgroundColor
                bar.BackgroundTransparency = 0.6
                bar.Position = UDim2.new(0.37, 40, 0.5, 0)
                bar.Size = UDim2.new(0, 140, 0, 8)

                local fill = Instance.new("Frame")
                fill.Name = "SliderFill"
                fill.Parent = bar
                fill.BackgroundColor3 = primaryColor
                fill.BorderSizePixel = 0
                fill.Size = UDim2.new(0, 54, 0, 8)

                local valueBg = Instance.new("TextButton")
                valueBg.Name = "SliderValBG"
                valueBg.Parent = btn
                valueBg.BackgroundColor3 = backgroundColor
                valueBg.BackgroundTransparency = 0.5
                valueBg.BorderSizePixel = 0
                valueBg.Position = UDim2.new(0.88, 0, 0.13, 0)
                valueBg.Size = UDim2.new(0, 44, 0, 28)
                valueBg.AutoButtonColor = false
                valueBg.Font = Enum.Font.Gotham
                valueBg.Text = ""

                local valueBox = Instance.new("TextBox")
                valueBox.Name = "SliderValue"
                valueBox.Parent = valueBg
                valueBox.BackgroundTransparency = 1
                valueBox.Size = UDim2.new(1, 0, 1, 0)
                valueBox.Font = Enum.Font.Gotham
                valueBox.Text = tostring(default)
                valueBox.TextColor3 = primaryColor
                valueBox.TextSize = 14

                local minusBtn = Instance.new("TextButton")
                minusBtn.Name = "MinSlider"
                minusBtn.Parent = module
                minusBtn.BackgroundTransparency = 1
                minusBtn.Position = UDim2.new(0.297, 40, 0.237, 0)
                minusBtn.Size = UDim2.new(0, 20, 0, 20)
                minusBtn.Font = Enum.Font.Gotham
                minusBtn.Text = "-"
                minusBtn.TextColor3 = textColor
                minusBtn.TextSize = 24
                minusBtn.TextWrapped = true

                local plusBtn = Instance.new("TextButton")
                plusBtn.Name = "AddSlider"
                plusBtn.Parent = module
                plusBtn.AnchorPoint = Vector2.new(0, 0.5)
                plusBtn.BackgroundTransparency = 1
                plusBtn.Position = UDim2.new(0.81, 0, 0.5, 0)
                plusBtn.Size = UDim2.new(0, 20, 0, 20)
                plusBtn.Font = Enum.Font.Gotham
                plusBtn.Text = "+"
                plusBtn.TextColor3 = textColor
                plusBtn.TextSize = 24
                plusBtn.TextWrapped = true

                local sliderObj = {
                    SetValue = function(val)
                        local ratio
                        if val then
                            ratio = (val - min) / (max - min)
                        else
                            ratio = math.clamp((Mouse.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                        end
                        ratio = math.clamp(ratio, 0, 1)
                        local newVal
                        if decimal then
                            newVal = val or tonumber(string.format("%.1f", min + (max - min) * ratio))
                        else
                            newVal = val or math.floor(min + (max - min) * ratio)
                        end
                        UI.flags[flag] = tonumber(newVal)
                        valueBox.Text = tostring(newVal)
                        playTween(fill, { Size = UDim2.new(ratio, 0, 1, 0) }, 0.1)
                        callback(tonumber(newVal))
                    end
                }

                minusBtn.MouseButton1Click:Connect(function()
                    local current = UI.flags[flag]
                    sliderObj:SetValue(math.clamp(current - 1, min, max))
                end)
                plusBtn.MouseButton1Click:Connect(function()
                    local current = UI.flags[flag]
                    sliderObj:SetValue(math.clamp(current + 1, min, max))
                end)

                sliderObj:SetValue(default)

                local dragging = false
                bar.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        sliderObj:SetValue()
                        dragging = true
                    end
                end)
                UserInputService.InputEnded:Connect(function(input)
                    if dragging and input.UserInputType == Enum.UserInputType.MouseButton1 then
                        dragging = false
                    end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                        sliderObj:SetValue()
                    end
                end)

                valueBox.FocusLost:Connect(function()
                    if valueBox.Text == "" then sliderObj:SetValue(default) end
                end)
                valueBox:GetPropertyChangedSignal("Text"):Connect(function()
                    local raw = valueBox.Text:gsub("%D+", "")
                    local num = tonumber(raw)
                    if num then
                        num = math.clamp(num, min, max)
                        valueBox.Text = tostring(num)
                        sliderObj:SetValue(num)
                    end
                end)

                return sliderObj
            end

            function sectionObj:Dropdown(text, flag, options, callback)
                callback = callback or function() end
                UI.flags[flag] = nil

                local module = Instance.new("Frame")
                module.Name = "DropdownModule"
                module.Parent = content
                module.BackgroundTransparency = 1
                module.ClipsDescendants = true
                module.Size = UDim2.new(0, 428, 0, 38)

                local top = Instance.new("TextButton")
                top.Name = "DropdownTop"
                top.Parent = module
                top.BackgroundColor3 = secondaryColor
                top.BackgroundTransparency = 0.8
                top.Size = UDim2.new(0, 428, 0, 38)
                top.AutoButtonColor = false
                top.Font = Enum.Font.GothamSemibold
                top.Text = ""
                top.TextColor3 = textColor
                top.TextSize = 16
                top.TextXAlignment = Enum.TextXAlignment.Left

                top.MouseEnter:Connect(function()
                    playTween(top, { BackgroundTransparency = 0.5 }, 0.2)
                end)
                top.MouseLeave:Connect(function()
                    playTween(top, { BackgroundTransparency = 0.8 }, 0.2)
                end)

                local openBtn = Instance.new("TextButton")
                openBtn.Name = "DropdownOpen"
                openBtn.Parent = top
                openBtn.AnchorPoint = Vector2.new(0, 0.5)
                openBtn.BackgroundTransparency = 1
                openBtn.Position = UDim2.new(0.92, 0, 0.5, 0)
                openBtn.Size = UDim2.new(0, 20, 0, 20)
                openBtn.Font = Enum.Font.Gotham
                openBtn.Text = "+"
                openBtn.TextColor3 = textColor
                openBtn.TextSize = 24
                openBtn.TextWrapped = true

                local textBox = Instance.new("TextBox")
                textBox.Name = "DropdownText"
                textBox.Parent = top
                textBox.BackgroundTransparency = 1
                textBox.Position = UDim2.new(0.04, 0, 0, 0)
                textBox.Size = UDim2.new(0, 184, 0, 38)
                textBox.Font = Enum.Font.GothamSemibold
                textBox.PlaceholderColor3 = primaryColor
                textBox.PlaceholderText = text
                textBox.Text = ""
                textBox.TextColor3 = primaryColor
                textBox.TextSize = 16
                textBox.TextXAlignment = Enum.TextXAlignment.Left

                local optionLayout = Instance.new("UIListLayout")
                optionLayout.Name = "DropdownModuleL"
                optionLayout.Parent = module
                optionLayout.SortOrder = Enum.SortOrder.LayoutOrder
                optionLayout.Padding = UDim.new(0, 4)

                local isOpen = false
                local optionButtons = {}

                local function filterOptions(filter)
                    filter = filter:lower()
                    for _, optBtn in ipairs(optionButtons) do
                        optBtn.Visible = filter == "" or optBtn.Text:lower():match(filter) ~= nil
                    end
                end

                local function toggleDropdown()
                    isOpen = not isOpen
                    local targetHeight = isOpen and (optionLayout.AbsoluteContentSize.Y + 4) or 38
                    playTween(module, { Size = UDim2.new(0, 428, 0, targetHeight) }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    playTween(openBtn, { Rotation = isOpen and 45 or 0 }, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    if isOpen then
                        for _, b in ipairs(optionButtons) do
                            playTween(b, { BackgroundTransparency = 0.8 }, 0.15)
                        end
                    end
                end

                openBtn.MouseButton1Click:Connect(toggleDropdown)
                textBox.Focused:Connect(function()
                    if not isOpen then toggleDropdown() end
                end)
                textBox:GetPropertyChangedSignal("Text"):Connect(function()
                    if isOpen then filterOptions(textBox.Text) end
                end)
                optionLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    if isOpen then
                        module.Size = UDim2.new(0, 428, 0, optionLayout.AbsoluteContentSize.Y + 4)
                    end
                end)

                local dropdownObj = {
                    AddOption = function(option)
                        local optBtn = Instance.new("TextButton")
                        optBtn.Name = "Option_" .. option
                        optBtn.Parent = module
                        optBtn.BackgroundColor3 = secondaryColor
                        optBtn.BackgroundTransparency = 0.8
                        optBtn.Size = UDim2.new(0, 428, 0, 26)
                        optBtn.AutoButtonColor = false
                        optBtn.Font = Enum.Font.Gotham
                        optBtn.Text = option
                        optBtn.TextColor3 = textColor
                        optBtn.TextSize = 14
                        optBtn.Visible = false  -- 初始隐藏，展开时显示
                        table.insert(optionButtons, optBtn)

                        optBtn.MouseEnter:Connect(function()
                            playTween(optBtn, { BackgroundTransparency = 0.4 }, 0.15)
                        end)
                        optBtn.MouseLeave:Connect(function()
                            playTween(optBtn, { BackgroundTransparency = 0.8 }, 0.15)
                        end)

                        optBtn.MouseButton1Click:Connect(function()
                            textBox.Text = optBtn.Text
                            UI.flags[flag] = optBtn.Text
                            callback(optBtn.Text)
                            if isOpen then toggleDropdown() end
                        end)
                    end,
                    RemoveOption = function(option)
                        local child = module:FindFirstChild("Option_" .. option)
                        if child then
                            child:Destroy()
                            optionButtons = {}
                            for _, c in ipairs(module:GetChildren()) do
                                if c:IsA("TextButton") and c.Name:match("Option_") then
                                    table.insert(optionButtons, c)
                                end
                            end
                        end
                    end,
                    SetOptions = function(optionList)
                        for _, child in ipairs(module:GetChildren()) do
                            if child:IsA("TextButton") and child.Name:match("Option_") then
                                child:Destroy()
                            end
                        end
                        optionButtons = {}
                        for _, opt in ipairs(optionList) do
                            dropdownObj:AddOption(opt)
                        end
                    end
                }

                if options then dropdownObj:SetOptions(options) end

                return dropdownObj
            end

            return sectionObj
        end

        return tabObj
    end

    return UI
end

return Library