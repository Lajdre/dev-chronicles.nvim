local M = {
  ---@type table<string, string> Panel.Subtype.Args field types
  _panel_subtype_arg_types = {
    start_offset = 'number',
    end_offset = 'number',
    start_date = 'string',
    end_date = 'string',
  },
}

---@param panel_type chronicles.Panel.Type
---@param panel_subtype chronicles.Panel.Subtype
---@param panel_subtype_args? chronicles.Panel.Subtype.Args
function M.panel(panel_type, panel_subtype, panel_subtype_args)
  M._validate_panel_subtype_arg_types(panel_subtype_args)

  local storage_paths = require('dev-chronicles.utils.storage_paths')

  local data = require('dev-chronicles.utils.data').load_data(storage_paths.get_data_file())
  if not data then
    return
  end

  local render = require('dev-chronicles.core.render')
  local PanelType = require('dev-chronicles.core.enums').PanelType
  local chronicles_data_ops = require('dev-chronicles.core.chronicles_data_ops')
  local state = require('dev-chronicles.core.state')
  local opts = require('dev-chronicles.config').get_opts()

  panel_subtype_args = panel_subtype_args or {}

  local session_base, session_active = state.get_session_info(opts.extend_today_to_4am)
  if session_active then
    local forked_data =
      chronicles_data_ops.fork_chronicles_data_for_session(data, session_active.project_id)
    data = chronicles_data_ops.update_chronicles_data_with_session_data(
      forked_data,
      session_active,
      session_base,
      opts.track_days,
      false
    )
  end

  ---@type chronicles.Panel.Data?
  local panel_data

  if panel_type == PanelType.Dashboard then
    panel_data = require('dev-chronicles.panels.dashboard').dashboard(
      data,
      panel_subtype,
      panel_subtype_args,
      opts,
      session_base,
      session_active and session_active.session_time
    )
  elseif panel_type == PanelType.Timeline then
    panel_data = require('dev-chronicles.panels.timeline').timeline(
      data,
      panel_subtype,
      panel_subtype_args,
      opts,
      session_base,
      session_active and session_active.session_time
    )
  elseif panel_type == PanelType.List then
    panel_data = require('dev-chronicles.panels.project_list').project_list(data, opts)
  end

  if panel_data then
    render.render(panel_data)
  end
end

---@param panel_subtype_args? chronicles.Panel.Subtype.Args
function M._validate_panel_subtype_arg_types(panel_subtype_args)
  local notify = require('dev-chronicles.utils.notify')

  if panel_subtype_args == nil then
    return
  end

  if type(panel_subtype_args) ~= 'table' then
    notify.fatal(('panel_subtype_args must be a table, got %s'):format(type(panel_subtype_args)))
  end

  for key, value in pairs(panel_subtype_args) do
    local expected_type = M._panel_subtype_arg_types[key]
    if not expected_type then
      notify.fatal('Unknown Panel.Subtype.Args field: ' .. key)
    end
    if type(value) ~= expected_type then
      notify.fatal(
        ('Panel.Subtype.Args.%s must be a %s, got %s'):format(key, expected_type, type(value))
      )
    end
  end
end

return M
