function love.load()
  -- Runs once when the game starts.
  x, y = 400, 300
  playerRadius = 24
  speed = 200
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
end

function love.draw()
  love.graphics.setColor(0.91, 0.29, 0.6)
  love.graphics.circle("fill", x, y, playerRadius)
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end
