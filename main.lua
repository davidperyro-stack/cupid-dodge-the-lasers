
function love.load()
  -- Player
  x, y = 400, 300
  playerRadius = 24
  speed = 200

  -- Laser
  laserX = 0
  laserY = 200
  laserWidth = 800
  laserHeight = 12
end

function love.update(dt)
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
