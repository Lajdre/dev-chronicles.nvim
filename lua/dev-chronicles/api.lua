local M = {}

---@param panel_type chronicles.Panel.Type
---@param panel_subtype chronicles.Panel.Subtype
---@param panel_subtype_args? chronicles.Panel.Subtype.Args
function M.panel(panel_type, panel_subtype, panel_subtype_args)
  require('dev-chronicles.panels').panel(panel_type, panel_subtype, panel_subtype_args)
end

---@return chronicles.SessionBase, chronicles.SessionActive?
function M.get_session_info()
  return require('dev-chronicles.core.state').get_session_info(
    require('dev-chronicles.config').get_startup_opts().extend_today_to_4am
  )
end

function M.start_session()
  require('dev-chronicles.core.state').start_session(
    require('dev-chronicles.config').get_startup_opts()
  )
end

function M.abort_session()
  require('dev-chronicles.core.state').abort_session()
end

function M.finish_session()
  local startup_opts = require('dev-chronicles.config').get_startup_opts()
  require('dev-chronicles.core.state').end_session(
    startup_opts.track_days,
    startup_opts.min_session_time,
    startup_opts.extend_today_to_4am,
    startup_opts.backup
  )
end

function M.clean_projects_day_data()
  local chronicles_data_ops = require('dev-chronicles.core.chronicles_data_ops')
  local data_utils = require('dev-chronicles.utils.data')
  local startup_opts = require('dev-chronicles.config').get_startup_opts()
  local optimize_storage_for_x_days = startup_opts.track_days.optimize_storage_for_x_days
  local now_ts = os.time()

  if not optimize_storage_for_x_days then
    require('dev-chronicles.utils.notify').warn(
      '[dev-chronicles: clean_projects_day_data] track_days.optimize_storage_for_x_days is set to nil and it needs to be an integer for this operation'
    )
    return
  end

  local data_file = require('dev-chronicles.utils.storage_paths').get_data_file()

  local data = data_utils.load_data(data_file)
  if not data then
    return
  end

  for _, project_data in pairs(data.projects) do
    chronicles_data_ops.cleanup_project_day_data(project_data, optimize_storage_for_x_days, now_ts)
  end

  data_utils.save_data(data, data_file, startup_opts.backup, now_ts)
end

return M
