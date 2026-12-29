local wezterm = require('wezterm')
local fonts = require('config.fonts')

local M = {}

---@param argv string[]
---@return boolean
local function has_run_no_window_system(argv)
   for i = 2, #argv do
      if argv[i] == '-t' or argv[i] == '--tty' then
         return true
      end

      if argv[i] == '-nw' or argv[i] == '--no-window-system' then
         return true
      end
   end
   return false
end

---@param pane Pane
---@return boolean
local function is_emacsclient_tty(pane)
   local info = pane:get_foreground_process_info()
   if not info or not info.argv or #info.argv == 0 then
      return false
   end
   local base = (info.argv[1] or ''):match('([^/\\]+)$')
   if base ~= 'emacsclient' and base ~= 'emacs' then
      return false
   end
   return has_run_no_window_system(info.argv)
end

---@param opts? { emacs_size?: number, normal_size?: number }
M.setup = function(opts)
   opts = opts or {}
   local emacs_size = opts.emacs_size or 11
   local normal_size = opts.normal_size or 14

   wezterm.on('update-status', function(window, pane)
      local target = is_emacsclient_tty(pane) and emacs_size or normal_size

      local overrides = window:get_config_overrides() or {}
      if overrides.font_size == target then
         return
      end
      overrides.font_size = target
      window:set_config_overrides(overrides)
   end)
end

return M
