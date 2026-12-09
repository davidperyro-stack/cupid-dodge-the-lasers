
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
end

-- Create a new random laser
function spawnLaser()
    local laserWidth = math.random(100, 250)
    local laserHeight = math.random(8, 16)

    local laser = {
        x = math.random(0, love.graphics.getWidth() - laserWidth),
        y = -laserHeight,
        width = laserWidth,
        height = laserHeight,
        speed = math.random(200, 300)
    }

    table.insert(lasers, laser)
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

    -- Update lasers and check collisions
    for i = #lasers, 1, -1 do
        local laser = lasers[i]

        laser.y = laser.y + laser.speed * dt

        -- Remove lasers outside screen
        if laser.y > love.graphics.getHeight() then
            table.remove(lasers, i)
        else
            -- Collision detection
            if x + playerRadius > laser.x and
               x - playerRadius < laser.x + laser.width and
               y + playerRadius > laser.y and
               y - playerRadius < laser.y + laser.height then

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
