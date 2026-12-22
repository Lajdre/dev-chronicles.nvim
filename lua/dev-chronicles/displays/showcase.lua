local M = {}

---@param panel_type chronicles.Panel.Type
---@param panel_subtype chronicles.Panel.Subtype
function M.display_showcase(panel_type, panel_subtype)
  local time_days = require('dev-chronicles.core.time.days')
  local time_months = require('dev-chronicles.core.time.months')
  local time_years = require('dev-chronicles.core.time.years')
  local PanelType = require('dev-chronicles.core.enums').PanelType
  local opts = vim.deepcopy(require('dev-chronicles.config').get_default_opts())
  opts.timeline.timeline_days.segment_abbr_labels.locale = 'C'
  opts.timeline.timeline_months.segment_abbr_labels.locale = 'C'
  opts.timeline.timeline_years.segment_abbr_labels.locale = 'C'

  if opts.dashboard.use_extra_default_dashboard_bar_reprs then
    vim.list_extend(opts.dashboard.bar_reprs, opts.dashboard.extra_default_params_bar_reprs)
  end

  local sample_data, mock_now =
    require('dev-chronicles.utils.sample_data').get_sample_chronicles_data()

  require('dev-chronicles.utils').validate_data({ data = sample_data })

  local canonical_ts, canonical_today_str =
    time_days.get_canonical_curr_ts_and_day_str(opts.extend_today_to_4am, mock_now)

  ---@type chronicles.SessionBase
  local mock_session_base = {
    canonical_ts = canonical_ts,
    canonical_today_str = canonical_today_str,
    canonical_month_str = time_months.get_month_str(canonical_ts),
    canonical_year_str = time_years.get_year_str(canonical_ts),
    now_ts = mock_now,
  }

  ---@type table<string, table<string, chronicles.Panel.Subtype.Args>>
  local showcase_subtype_args = {
    Dashboard = { Years = { start_offset = 0 } },
    Timeline = { Months = { start_offset = 4 }, Years = { start_offset = 0 } },
  }
  local subtype_args = (showcase_subtype_args[panel_type] or {})[panel_subtype] or {}

  ---@type chronicles.Panel.Data?
  local panel_data

  if panel_type == PanelType.Dashboard then
    panel_data = require('dev-chronicles.panels.dashboard').dashboard(
      sample_data,
      panel_subtype,
      subtype_args,
      opts,
      mock_session_base,
      5400
    )
  elseif panel_type == PanelType.Timeline then
    panel_data = require('dev-chronicles.panels.timeline').timeline(
      sample_data,
      panel_subtype,
      subtype_args,
      opts,
      mock_session_base,
      5400
    )
  end

  if panel_data then
    require('dev-chronicles.core.render').render(panel_data)
  end
end

return M
