local wezterm = require('wezterm')
local fonts = require('config.fonts')

local M = {}

---@param opts? { emacs_size?: number, normal_size?: number }
M.setup = function(opts)
   opts = opts or {}
   local emacs_size = opts.emacs_size or 11
   local normal_size = opts.normal_size or 14

   wezterm.on('update-status', function(window, pane)
      local name = pane:get_foreground_process_name() or ''
      -- matches emacs, emacs-pgtk, emacs-31.1-pgtk, ...
      local base = name:match('([^/\\]+)$') or ''
      local is_emacs = base:match('^%.?emacs') ~= nil
      local target = is_emacs and emacs_size or normal_size

      local overrides = window:get_config_overrides() or {}
      if overrides.font_size == target then
         return
      end
      overrides.font_size = target
      window:set_config_overrides(overrides)
   end)
end

return M
