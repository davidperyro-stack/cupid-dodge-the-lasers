
function love.load()
    gameOver = false
    score = 0

    -- Player
    x, y = 400, 300
    playerRadius = 24
    speed = 200

    -- power up
    invincible = false
    invincibleTimer = 0
    powerUp = nil
    powerUpSpawnTimer = 30

    -- Lasers
    math.randomseed(os.time())

    lasers = {}
    spawnTimer = 0
    spawnInterval = 1.5

    -- Warning circles
    circles = {}
    circleSpawnTimer = 0
    circleSpawnInterval = 2

    -- Restart button
    restartButton = {
        width = 180,
        height = 50
    }

    -- difficulty
    difficulty = 1
end

-- Create a random laser
function spawnLaser()
    local direction = math.random(1, 4)

    local laserWidth = math.random(100, 250)
    local laserHeight = math.random(8, 16)

    local laser = {
        width = laserWidth,
        height = laserHeight,
        speed = math.random(200, 300) * difficulty,
        direction = direction
    }

    if direction == 1 then
        -- Top
        laser.x = math.random(0, love.graphics.getWidth() - laserWidth)
        laser.y = -laserHeight

    elseif direction == 2 then
        -- Bottom
        laser.x = math.random(0, love.graphics.getWidth() - laserWidth)
        laser.y = love.graphics.getHeight()

    elseif direction == 3 then
        -- Left
        laser.width = laserHeight
        laser.height = laserWidth
        laser.x = -laser.width
        laser.y = math.random(0, love.graphics.getHeight() - laser.height)

    else
        -- Right
        laser.width = laserHeight
        laser.height = laserWidth
        laser.x = love.graphics.getWidth()
        laser.y = math.random(0, love.graphics.getHeight() - laser.height)
    end

    table.insert(lasers, laser)
end

-- restart game after died (boohoooo you died :C)
function restartGame()
    gameOver = false
    score = 0

    -- Difficulty
    difficulty = 1
    spawnInterval = 1.5
    circleSpawnInterval = 2

    -- player
    x, y = love.graphics.getWidth() / 2, love.graphics.getHeight() / 2

    -- powerup
    invincible = false
    invincibleTimer = 0
    powerUp = nil
    powerUpSpawnTimer = 30

    -- laser
    lasers = {}
    spawnTimer = 0

    --stupid circles that are annoying
    circles = {}
    circleSpawnTimer = 0
end

-- Create a warning circle
function spawnCircle()
    local radius = math.random(20, 45)

    local circle = {
        x = math.random(radius, love.graphics.getWidth() - radius),
        y = math.random(radius, love.graphics.getHeight() - radius),
        radius = radius,
        timer = 1,
        active = false,
        disappearTimer = 3
    }

    table.insert(circles, circle)
end

function spawnPowerUp()
    powerUp = {
        x = math.random(30, love.graphics.getWidth() - 30),
        y = math.random(30, love.graphics.getHeight() - 30),
        radius = 15
    }
end

function love.update(dt)
    if gameOver then
        return
    end

    -- Score
    score = score + dt

    -- difficulty (oh noes it getting difficult)
    difficulty = math.min(1 + score / 60, 2)
    spawnInterval = math.max(0.5, 1.5 - score / 100)
    circleSpawnInterval = math.max(0.8, 2 - score / 100)

    -- Player movement
    if love.keyboard.isDown("left") then
        x = x - speed * dt
    end

    if love.keyboard.isDown("right") then
        x = x + speed * dt
    end

    if love.keyboard.isDown("up") then
        y = y - speed * dt
    end

    if love.keyboard.isDown("down") then
        y = y + speed * dt
    end

    -- Screen boundaries
    x = math.max(playerRadius, math.min(x, love.graphics.getWidth() - playerRadius))
    y = math.max(playerRadius, math.min(y, love.graphics.getHeight() - playerRadius))

    -- powerup timer (insert invicible edit here)
    if invincible then
        invincibleTimer = invincibleTimer - dt

        if invincibleTimer <= 0 then
            invincible = false
            powerUpSpawnTimer = 30
        end
    end

    -- stupid power up appears and saves your life
    if not invincible and powerUp == nil then
        powerUpSpawnTimer = powerUpSpawnTimer - dt

        if powerUpSpawnTimer <= 0 then
            spawnPowerUp()
        end
    end

    -- collecting power up and be happy
    if powerUp then
        -- you are hapy :D
        local dx = x - powerUp.x
        local dy = y - powerUp.y
        local distance = math.sqrt(dx * dx + dy * dy)

        if distance < playerRadius + powerUp.radius then
            invincible = true
            invincibleTimer = 5
            powerUp = nil
        end
    end

    -- Spawn lasers
    spawnTimer = spawnTimer + dt

    if spawnTimer >= spawnInterval then
        spawnLaser()
        spawnTimer = 0
    end

    -- Update lasers and collision detection
    for i = #lasers, 1, -1 do
        local laser = lasers[i]

        if laser.direction == 1 then
            laser.y = laser.y + laser.speed * dt
        elseif laser.direction == 2 then
            laser.y = laser.y - laser.speed * dt
        elseif laser.direction == 3 then
            laser.x = laser.x + laser.speed * dt
        else
            laser.x = laser.x - laser.speed * dt
        end

        -- Remove lasers outside screen
        if laser.x > love.graphics.getWidth() or
           laser.x + laser.width < 0 or
           laser.y > love.graphics.getHeight() or
           laser.y + laser.height < 0 then

            table.remove(lasers, i)
        else
            -- Laser collision
            if not invincible and
               x + playerRadius > laser.x and
               x - playerRadius < laser.x + laser.width and
               y + playerRadius > laser.y and
               y - playerRadius < laser.y + laser.height then

                gameOver = true
            end
        end
    end

    -- Spawn warning circles
    circleSpawnTimer = circleSpawnTimer + dt

    if circleSpawnTimer >= circleSpawnInterval then
        spawnCircle()
        circleSpawnTimer = 0
    end

    -- Update circles
    for i = #circles, 1, -1 do
        local circle = circles[i]

        if not circle.active then
            circle.timer = circle.timer - dt

            if circle.timer <= 0 then
                circle.active = true
            end
        else
            circle.disappearTimer = circle.disappearTimer - dt

            if circle.disappearTimer <= 0 then
                table.remove(circles, i)
            end
        end

        -- Collision with active circles
        if circle.active and not invincible then
            local dx = x - circle.x
            local dy = y - circle.y
            local distance = math.sqrt(dx * dx + dy * dy)

            if distance < playerRadius + circle.radius then
                gameOver = true
            end
        end
    end
end

function love.draw()
    -- Player
    if invincible then
        love.graphics.setColor(0, 0.9, 1)
    else
        love.graphics.setColor(0.91, 0.29, 0.6)
    end

    love.graphics.circle("fill", x, y, playerRadius)

    -- Lasers
    love.graphics.setColor(1, 0, 0)

    for i, laser in ipairs(lasers) do
        love.graphics.rectangle("fill", laser.x, laser.y, laser.width, laser.height)
    end

    -- Warning circles
    for i, circle in ipairs(circles) do
        if circle.active then
            -- Dangerous solid circle
            love.graphics.setColor(1, 0, 0)
            love.graphics.circle("fill", circle.x, circle.y, circle.radius)
        else
            -- Warning outline
            love.graphics.setColor(1, 0.5, 0)
            love.graphics.setLineWidth(3)
            love.graphics.circle("line", circle.x, circle.y, circle.radius)
        end
    end

    -- power-up
    if powerUp then
        love.graphics.setColor(0, 0.9, 1)
        love.graphics.circle("fill", powerUp.x, powerUp.y, powerUp.radius)

        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("I", powerUp.x - 10, powerUp.y - 9, 20, "center")
    end

    -- Score
    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(love.graphics.newFont(22))
    love.graphics.print("Score: " .. math.floor(score), 10, 10)

    if invincible then
        love.graphics.setColor(0, 0.9, 1)
        love.graphics.print("INVINCIBLE: " .. math.ceil(invincibleTimer), 10, 40)
    end

    -- diffculty display
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Difficulty: " .. string.format("%.1f", difficulty) .. "x", 10, 70)

    -- Game Over
    if gameOver then
        love.graphics.setColor(0, 0, 0, 0.7)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())

        love.graphics.setColor(1, 1, 1)
        love.graphics.setFont(love.graphics.newFont(36))

        love.graphics.printf(
            "GAME OVER",
            0,
            love.graphics.getHeight() / 2 - 60,
            love.graphics.getWidth(),
            "center"
        )

        -- Restart button
        local buttonX = love.graphics.getWidth() / 2 - restartButton.width / 2
        local buttonY = love.graphics.getHeight() / 2 + 10

        love.graphics.setColor(0, 0.7, 0.9)
        love.graphics.rectangle("fill", buttonX, buttonY, restartButton.width, restartButton.height, 10, 10)

        love.graphics.setColor(1, 1, 1)
        love.graphics.setFont(love.graphics.newFont(22))

        love.graphics.printf(
            "RESTART",
            buttonX,
            buttonY + 12,
            restartButton.width,
            "center"
        )
    end

    love.graphics.setColor(1, 1, 1)
end

function love.keypressed(key)
    if key == "escape" then
        love.event.quit()
    end
end

function love.mousepressed(x, y, button)
    if button == 1 and gameOver then
        local buttonX = love.graphics.getWidth() / 2 - restartButton.width / 2
        local buttonY = love.graphics.getHeight() / 2 + 10

        if x >= buttonX and
           x <= buttonX + restartButton.width and
           y >= buttonY and
           y <= buttonY + restartButton.height then

            restartGame()
        end
    end
end
