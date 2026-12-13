-- Customize the buttons supplied by Omarchy's floating-titlebar setup.
-- Capture only its registration calls; retain native targeting and visibility.
local modes = require("default.hypr.workspace-modes")
local apply = modes.apply
modes.apply = function(...)
  local api = hl.plugin and hl.plugin.hyprbars
  if not api or type(api.add_button) ~= "function" then return apply(...) end
  local register = api.add_button
  local buttons = {}
  api.add_button = function(button) buttons[button.shape] = button end
  local ok, err = pcall(apply, ...)
  api.add_button = register
  if not ok then error(err) end
  for _, kind in ipairs({ "close", "minimize", "maximize" }) do
    local original = buttons[kind]
    if original then
      local colors = { close = "rgb(ff5f57)", minimize = "rgb(febc2e)", maximize = "rgb(28c840)" }
      register({
        bg_color = colors[kind], fg_color = "rgb(40322e)", size = 14,
        icon = kind == "close" and "×" or kind == "minimize" and "−" or "+",
        shape = "", action = original.action,
      })
    end
  end
end
