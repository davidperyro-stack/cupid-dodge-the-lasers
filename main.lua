
function love.load()
    gameOver = false
    score = 0

    -- Player
    x, y = 400, 300
    playerRadius = 24
    speed = 200

    -- Lasers
    math.randomseed(os.time())

    lasers = {}
    spawnTimer = 0
    spawnInterval = 1.5

    -- Warning circles
    circles = {}
    circleSpawnTimer = 0
    circleSpawnInterval = 2
end

-- Create a random laser
function spawnLaser()
    local direction = math.random(1, 4)

    local laserWidth = math.random(100, 250)
    local laserHeight = math.random(8, 16)

    local laser = {
        width = laserWidth,
        height = laserHeight,
        speed = math.random(200, 300),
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

-- Create a warning circle
function spawnCircle()
    local radius = math.random(20, 45)

    local circle = {
        x = math.random(radius, love.graphics.getWidth() - radius),
        y = math.random(radius, love.graphics.getHeight() - radius),
        radius = radius,
        timer = 1,
        active = false
    }

    table.insert(circles, circle)
end

function love.update(dt)
    if gameOver then
        return
    end

    -- Score
    score = score + dt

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
            if x + playerRadius > laser.x and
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
        end

        -- Collision with active circles
        if circle.active then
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
    love.graphics.setColor(0.91, 0.29, 0.6)
    love.graphics.circle("fill", x, y, playerRadius)

    -- Lasers
    love.graphics.setColor(1, 0, 0)

    for i, laser in ipairs(lasers) do
        love.graphics.rectangle(
            "fill",
            laser.x,
            laser.y,
            laser.width,
            laser.height
        )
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

    -- Score
    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(love.graphics.newFont(22))
    love.graphics.print("Score: " .. math.floor(score), 10, 10)

    -- Game Over
    if gameOver then
        love.graphics.setFont(love.graphics.newFont(36))

        love.graphics.printf(
            "GAME OVER",
            0,
            love.graphics.getHeight() / 2 - 25,
            love.graphics.getWidth(),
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
