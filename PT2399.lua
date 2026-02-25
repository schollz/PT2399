-- PT2399 v0.1.0
--
--
-- llllllll.co/t/PT2399
--
--
--
--    ▼ instructions below ▼
--
-- E1: select pattern
-- E2: select parameter
-- E3: change parameter
-- K3: toggle play
-- K1+K3: toggle play all
-- top left going down:
-- pattern id
-- length
-- volume
-- duration
-- wet
--
musicutil = require("musicutil")
installer_ = include("lib/scinstaller")
installer = installer_:new{
  requirements={"PT2399UGen"},
  zip="https://github.com/schollz/pt2399-sc/releases/download/v1.0.0/PT2399-linux-armhf.zip"
}
engine.name = installer:ready() and 'PT2399' or nil
current_monitor_level = 0

local params_menu = {
  {
    id="input_db",
    name="input",
    min=-96,
    max=24,
    exp=false,
    div=1,
    default=0,
    formatter=function(param)
      local v = param:get() > 0 and "+" or "";
      return string.format("%s%2.0f dB", v, param:get())
    end
  }, {
    id="dry_db",
    name="dry",
    min=-96,
    max=24,
    exp=false,
    div=1,
    default=0,
    formatter=function(param)
      local v = param:get() > 0 and "+" or "";
      return string.format("%s%2.0f dB", v, param:get())
    end
  }, {
    id="wet_db",
    name="wet",
    min=-96,
    max=24,
    exp=false,
    div=1,
    default=0,
    formatter=function(param)
      local v = param:get() > 0 and "+" or "";
      return string.format("%s%2.0f dB", v, param:get())
    end
  }, {id="delay_time", name="delay time", min=35, max=600, exp=false, div=1, default=250, unit="ms"}, {
    id="feedback_hpf",
    name="feedback hpf",
    min=1,
    max=60,
    exp=false,
    div=0.1,
    default=10,
    val=function(x)
      return musicutil.note_num_to_freq(x)
    end,
    formatter=function(param)
      return math.floor(musicutil.note_num_to_freq(math.floor(param:get()))) .. " Hz"
    end
  }, {
    id="feedback",
    name="feedback",
    min=0,
    max=200,
    exp=false,
    div=1,
    default=75,
    unit="%",
    val=function(x)
      return x / 100
    end
  } -- c3: 0-200,
  , {id="c3", name="c3", min=0, max=200, exp=false, div=1, default=100, unit="nF"} -- c6: 0-200,
  , {id="c6", name="c6", min=0, max=200, exp=false, div=1, default=100, unit="nF"} -- brightness: 0-100,
  , {id="brightness", name="brightness", min=0, max=100, exp=false, div=1, default=0, unit="%"}
}
function init()
  print(installer:ready())
  if not installer:ready() then
    print("[init] PT2399 not ready yet, waiting for installation to complete...")
    clock.run(function()
      while true do
        redraw()
        clock.sleep(1 / 10)
      end
    end)
    do return end
  else
    print("[init] PT2399 ready to go!")
  end

  current_monitor_level = params:get("monitor_level")
  params:set("monitor_level", -99)

  for _, pram in ipairs(params_menu) do
    local id = pram.id
    local name = pram.name
    params:add{
      type="control",
      id=id,
      name=name,
      controlspec=controlspec.new(pram.min, pram.max, pram.exp and "exp" or "lin", pram.div, pram.default,
                                  pram.unit or "", pram.div / (pram.max - pram.min)),
      formatter=pram.formatter
    }
    params:set_action(id, function(x)
      engine.set(0, pram.id, pram.val and pram.val(x) or x)
    end)
  end

  params:bang()
    clock.run(function()
      while true do
        redraw()
        clock.sleep(1 / 10)
      end
    end)

end

local last_feedback = 0
local last_dry = 0
local dry_toggled = false
function key(k, z)
  if not installer:ready() then
    installer:key(k, z)
    do return end
  end
  if k == 3 then
    if z == 1 then
      last_feedback = params:get("feedback")
      params:set("feedback", 0)
    else
      params:set("feedback", last_feedback)
    end
  elseif k == 2 then
    -- toggle dry on/off
    if z == 1 then
      if dry_toggled then
        params:set("dry_db", last_dry)
        dry_toggled = false
      else
        last_dry = params:get("dry_db")
        params:set("dry_db", -96)
        dry_toggled = true
      end
    end
  end
end

function enc(k, z)
  if not installer:ready() then do return end end
  if k == 1 then
    params:delta("feedback_hpf", z)
  elseif k == 2 then
    params:delta("delay_time", z)
  elseif k == 3 then
    params:delta("feedback", z)
  end
end

function cleanup()
  params:set("monitor_level", current_monitor_level)
end

function redraw()
  if not installer:ready() then
    installer:redraw()
    do return end
  end
  screen.clear()
  screen.aa(0)
  screen.font_face(68)
  screen.level(15)
  -- show all the parameters
  local y = 10
  for _, param in ipairs(params_menu) do
    screen.move(10, y)
    screen.text(param.name .. ": " .. params:string(param.id))
    y = y + 10
  end

  screen.update()

end
