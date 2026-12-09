
function love.load()
  gameOver = false
  -- Player
  x, y = 400, 300
  playerRadius = 24
  speed = 200

  -- Laser
  laserX = 0
  laserY = 200
  laserWidth = 800
  laserHeight = 12
  laserSpeed = 250
end

function love.update(dt)
  if gameOver then
    return
  end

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

  x = math.max(playerRadius, math.min(x, love.graphics.getWidth() - playerRadius))
  y = math.max(playerRadius, math.min(y, love.graphics.getHeight() - playerRadius))

  laserY = laserY + laserSpeed * dt
  if laserY > love.graphics.getHeight() then
    laserY = -laserHeight
end

  if x + playerRadius > laserX and
    x - playerRadius < laserX + laserWidth and
    y + playerRadius > laserY and
    y - playerRadius < laserY + laserHeight then
    gameOver = true
  end
end

function love.draw()
  -- Player
  love.graphics.setColor(0.91, 0.29, 0.6)
  love.graphics.circle("fill", x, y, playerRadius)

  -- Laser
  love.graphics.setColor(1, 0, 0)
  love.graphics.rectangle("fill", laserX, laserY, laserWidth, laserHeight)

  love.graphics.setColor(1, 1, 1)
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end
