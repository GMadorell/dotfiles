local wezterm = require("wezterm")
local mux = wezterm.mux
local request_path = wezterm.home_dir .. "/.local/state/herdr-wezterm/"
  .. wezterm.procinfo.pid() .. ".json"
local remote_notifier = wezterm.home_dir .. "/bin/herdr-remote-notify"
local pending
local remote_selection

local function read_request()
  local now = os.time()
  -- Claim by rename so a new click can publish while this one is read.
  local claimed = request_path .. ".reading"
  if not os.rename(request_path, claimed) then
    return
  end
  local file = io.open(claimed, "r")
  if not file then
    return
  end
  local contents = file:read("*a")
  file:close()
  os.remove(claimed)
  local ok, request = pcall(wezterm.json_parse, contents)
  if ok and type(request) == "table" and type(request.time) == "number"
      and math.abs(now - request.time) < 15 then
    return request
  end
end

local function has_remote_client(process, target)
  if not process then return false end
  local argv = process.argv
  if argv and process.executable:match("/herdr$")
      and argv[2] == "--remote" and argv[3] == target and argv[4] == nil then
    return true
  end
  -- Terminal launchers can own the foreground process group while Herdr runs as a child.
  for _, child in pairs(process.children or {}) do
    if has_remote_client(child, target) then return true end
  end
  return false
end

local function remote_pane(request, active_pane)
  if active_pane:window():get_workspace() == request.workspace
      and has_remote_client(active_pane:get_foreground_process_info(), request.target) then
    return active_pane, active_pane:is_alt_screen_active()
  end
  for _, window in ipairs(mux.all_windows()) do
    if window:get_workspace() == request.workspace then
      for _, tab in ipairs(window:tabs()) do
        for _, pane in ipairs(tab:panes()) do
          if has_remote_client(pane:get_foreground_process_info(), request.target) then
            return pane, pane:is_alt_screen_active()
          end
        end
      end
    end
  end

  local _, pane = mux.spawn_window({
    workspace = request.workspace,
    args = { request.herdr, "--remote", request.target },
    set_environment_variables = {
      CODER_SSH_DISABLE_AUTOSTART = "true",
      CODER_SSH_WAIT = "no",
    },
  })
  return pane
end

local function check_request(gui_window, active_pane)
  local request = read_request()
  if request then
    remote_selection = nil
    local pane
    if type(request.pane_id) == "number" then
      pane = mux.get_pane(request.pane_id)
    elseif type(request.workspace) == "string" and type(request.target) == "string"
        and type(request.herdr) == "string" and type(request.agent_pane_id) == "string"
        and request.agent_pane_id:match("^[A-Za-z0-9:_-]+$") then
      local attached
      pane, attached = remote_pane(request, active_pane)
      if pane and not (attached and request.focusing) then
        remote_selection = { pane = pane, agent_pane_id = request.agent_pane_id, deadline = os.time() + 30 }
      end
    end
    if pane then
      local window = pane:window()
      pane:activate()
      pending = { window = window, deadline = os.time() + 5 }
      local workspace = window:get_workspace()
      if gui_window:active_workspace() ~= workspace then
        gui_window:perform_action(wezterm.action.SwitchToWorkspace({ name = workspace }), active_pane)
      end
    end
  end

  if remote_selection then
    -- A newly spawned client must attach before the server can project focus into its view.
    if remote_selection.pane:is_alt_screen_active() then
      wezterm.background_child_process({ remote_notifier, "--select", remote_selection.agent_pane_id })
      remote_selection = nil
    elseif os.time() >= remote_selection.deadline then
      remote_selection = nil
    end
  end

  if pending then
    -- The new workspace's GUI window can take another status tick to appear.
    local ok, window = pcall(function() return pending.window:gui_window() end)
    if ok and window then
      window:focus()
      pending = nil
    elseif os.time() >= pending.deadline then
      pending = nil
    end
  end
end

return { check_request = check_request }
