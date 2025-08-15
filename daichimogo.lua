-- Función para obtener la moneda más cercana
function AutoFarm:getNearestCoin()
    local closest_coin, min_distance = nil, math.huge
    for _, model in pairs(workspace:GetChildren()) do
        if model:FindFirstChild("CoinContainer") then
            for _, coin in pairs(model.CoinContainer:GetChildren()) do
                if coin:GetAttribute("CoinID") == self.ToFarm and coin:FindFirstChild("TouchInterest") then
                    local distance = (self.HumanoidRootPart.Position - coin.Position).Magnitude
                    if distance < min_distance then
                        closest_coin = coin
                        min_distance = distance
                    end
                end
            end
        end
    end
    return closest_coin, min_distance
end

-- Función para tweenear al objetivo (con control de velocidad)
function AutoFarm:tweenTo(position, baseSpeed)
    local adjustedSpeed = baseSpeed * (30 / self.speed) -- Ajuste inverso (mayor número = más lento)
    local tween = game:GetService("TweenService"):Create(
        self.HumanoidRootPart,
        TweenInfo.new(adjustedSpeed, Enum.EasingStyle.Linear),
        {CFrame = position}
    )
    tween:Play()
    return tween
end

-- Bucle principal del autofarm
function AutoFarm:startFarmingLoop()
    spawn(function()
        while self.Enabled do
            if not self.bag_full and self.Character and self.HumanoidRootPart then
                local coin, distance = self:getNearestCoin()
                if coin then
                    if distance > 150 then
                        self.HumanoidRootPart.CFrame = coin.CFrame
                    else
                        local tween = self:tweenTo(coin.CFrame, distance / 24) -- Base speed 50
                        repeat task.wait() until not coin:FindFirstChild("TouchInterest") or not self.Enabled
                        tween:Cancel()
                    end
                end
            end
            task.wait(0.1)
        end
    end)
end
