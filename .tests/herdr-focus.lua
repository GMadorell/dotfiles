local claimed = 0
package.loaded.wezterm = { home_dir = "/unused", procinfo = { pid = function() return 1 end } }
os.time = function() return 123 end
os.rename = function() claimed = claimed + 1; return false end
local notifications = dofile("config/wezterm/herdr_notifications.lua")
notifications.check_request()
notifications.check_request()
assert(claimed == 2, "A click between two status ticks must be seen on the second tick")

local attached, has_view = true, true
local reselected, activated, spawned, focused = 0, 0, 0, 0
local wezterm = package.loaded.wezterm
local window, pane = {}, {}
function pane:get_foreground_process_info()
  if not has_view then return end
  return { executable = "/bin/bash", argv = { "bash", "attach.sh" }, children = {
    [42] = { executable = "/bin/herdr", argv = { "herdr", "--remote", "box" }, children = {} },
  } }
end
function pane:is_alt_screen_active() return attached end
function pane:window() return window end
function pane:activate() activated = activated + 1 end
function window:get_workspace() return "remote" end
function window:active_workspace() return "remote" end
function window:gui_window() return window end
function window:focus() focused = focused + 1 end
function window:tabs() return { { panes = function() return { pane } end } } end
wezterm.mux = {
  all_windows = function() return has_view and { window } or {} end,
  spawn_window = function() spawned = spawned + 1; return {}, pane end,
}
wezterm.json_parse = function()
  return { time = 123, target = "box", workspace = "remote", agent_pane_id = "w1:p2",
           herdr = "/bin/herdr", focusing = true }
end
wezterm.background_child_process = function(args)
  assert(args[2] == "--select" and args[3] == "w1:p2")
  reselected = reselected + 1
end
local click = true
os.rename = function() local available = click; click = false; return available end
io.open = function() return { read = function() return "{}" end, close = function() end } end
os.remove = function() end
notifications = dofile("config/wezterm/herdr_notifications.lua")
notifications.check_request(window, pane)
assert(activated == 1 and focused == 1 and spawned == 0 and reselected == 0)
has_view, attached, click = false, false, true
notifications.check_request(window, pane)
assert(activated == 2 and focused == 2 and spawned == 1 and reselected == 0)
attached = true
notifications.check_request(window, pane)
notifications.check_request(window, pane)
assert(reselected == 1)
