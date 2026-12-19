local M = {
  ---@type chronicles.Options.Startup?
  _startup_opts = nil,
  ---@type chronicles.Options?
  _user_opts = nil,
  ---@type chronicles.Options?
  _default_opts = nil,
  ---@type chronicles.Options?
  _options = nil,
  ---@type boolean
  _setup_called = false,
  ---@type boolean
  _resolving_startup = false,
  ---@type chronicles.Options.Startup
  _startup_opts_defaults = {
    tracked_parent_dirs = {},
    tracked_dirs = {},
    exclude_subdirs_relative = {},
    exclude_dirs_absolute = {},
    sort_tracked_parent_dirs = false,
    differentiate_projects_by_folder_not_path = true,
    min_session_time = 15,
    extend_today_to_4am = true,
    track_days = {
      enable = true,
      optimize_storage_for_x_days = 30,
    },
    backup = {
      interval = 1296000,
      cleanup_interval = 7776000,
      cleanup_n_to_keep = 10,
    },
    runtime_opts = {
      for_dev_state_override = nil,
      parsed_exclude_subdirs_relative_map = nil,
    },
    storage_paths = {
      data_file = 'dev-chronicles.json',
      log_file = 'log.dev-chronicles.log',
      backup_dir = 'backup_dev-chronicles/',
    },
  },
  ---@type chronicles.Options.Dashboard.DefaultVars
  _default_dashboard_vars = {
    bar_width = 9,
    bar_header_extends_by = 1,
    bar_footer_extends_by = 1,
    bar_spacing = 3,
  },
}

---@param startup_opts_defaults chronicles.Options.Startup
---@param default_dashboard_vars chronicles.Options.Dashboard.DefaultVars
---@return chronicles.Options
function M._make_defaults_opts(startup_opts_defaults, default_dashboard_vars)
  local section_helpers = require('dev-chronicles.config.section_helpers')

  ---@type chronicles.Options.Panels
  local panel_opts_defaults = {
    dashboard = {
      bar_width = default_dashboard_vars.bar_width,
      bar_header_extends_by = default_dashboard_vars.bar_header_extends_by,
      bar_footer_extends_by = default_dashboard_vars.bar_footer_extends_by,
      bar_spacing = default_dashboard_vars.bar_spacing,
      bar_reprs = {
        { body = { '▉' } },
      },
      use_extra_default_dashboard_bar_reprs = true,
      dsh_days_today_force_precise_time = true,
      footer = {
        let_proj_names_extend_bars_by_one = true,
      },
      dashboard_days = section_helpers.make_dashboard_section({
        header = {
          window_title = ' Dev Chronicles Days ',
          period_indicator = {
            time_period_str = 'last %s days',
            time_period_str_singular = 'today',
          },
        },
        n_by_default = 30,
        dynamic_bar_height_thresholds = { 2, 3, 4 },
      }),
      dashboard_months = section_helpers.make_dashboard_section({
        header = {
          window_title = ' Dev Chronicles Months ',
          top_projects = { wide_bars = true },
        },
        n_by_default = 2,
        window_border = { '╬', '═', '╬', '║', '╬', '═', '╬', '║' },
        dynamic_bar_height_thresholds = nil, -- = { 15, 25, 40 },
      }),
      dashboard_years = section_helpers.make_dashboard_section({
        header = {
          window_title = ' Dev Chronicles Years ',
          top_projects = { super_extra_duper_wide_bars = true },
        },
        n_by_default = -1,
        sorting = { sort_by_last_worked_not_total_time = false },
        window_border = { '╬', '═', '╬', '║', '╬', '═', '╬', '║' },
      }),
      dashboard_all = section_helpers.make_dashboard_section({
        header = {
          window_title = ' Dev Chronicles All ',
          show_current_session_time = false,
          total_time = {
            format_str = 'global total time: %s',
          },
        },
        sorting = { sort_by_last_worked_not_total_time = false },
        window_height = 0.85,
        window_width = 0.99,
        window_border = { '╳', '━', '╳', '┃', '╳', '━', '╳', '┃' },
      }),
      extra_default_params_bar_reprs = {
        {
          header = { ' ▼ ' },
          body = {
            '███████',
            ' █████ ',
            '  ███  ',
            '  ███  ',
            ' █████ ',
            '███████',
          },
        },
        {
          header = { ' ╔══▣◎▣══╗ ' },
          body = { '║       ║' },
          footer = { ' ╚══▣◎▣══╝ ' },
        },
        {
          header = {
            '   ▃▃  ︸  ',
            '   ▌ ︷    ',
            '▄ ▄▌▄ ▄ ▄ ▄',
            '█████████',
          },
          body = {
            '▌▌ .    █',
            '▌▌  .󱇛  █',
            '▌▌.   . █',
            '▌▌󱇛  .  █',
            '▌▌ .    █',
            '▌▌    . █',
          },
          footer = { ' ▌▌ 󱠞    █ ' },
          weight = 0.2,
        },
      },
    },
    timeline = {
      row_reprs = { { body = '█' } },
      timeline_days = section_helpers.make_timeline_section({
        n_by_default = 30,
        window_width = 0.85,
        header = {
          period_indicator = {
            time_period_str = 'last %s days',
            time_period_str_singular = 'today',
          },
          window_title = ' Dev Chronicles Timeline Days ',
        },
        segment_abbr_labels = {
          date_abbrs = { 'su', 'mo', 'tu', 'we', 'th', 'fr', 'sa' },
        },
      }),
      timeline_months = section_helpers.make_timeline_section({
        bar_width = 8,
        n_by_default = 12,
        header = {
          period_indicator = {
            time_period_str = 'last %s months',
            time_period_str_singular = 'this month',
          },
          window_title = ' Dev Chronicles Timeline Months ',
        },
      }),
      timeline_years = section_helpers.make_timeline_section({
        bar_width = 12,
        n_by_default = 2,
        header = {
          period_indicator = {
            time_period_str = 'last %s years',
            time_period_str_singular = 'this years',
          },
          window_title = ' Dev Chronicles Timeline Years ',
        },
        segment_abbr_labels = {
          enable = false,
        },
      }),
      timeline_all = section_helpers.make_timeline_section({
        bar_width = 60,
        header = {
          window_title = ' Dev Chronicles Timeline All',
          show_current_session_time = false,
          total_time = {
            format_str = 'global total time: %s',
          },
        },
        segment_numeric_labels = {
          enable = false,
        },
      }),
    },
    project_list = {
      show_help_hint = true,
    },
    highlights = {
      DevChroniclesAccent = { fg = '#ffffff', bold = true },
      DevChroniclesChartFloor = { fg = '#b2bec3', bold = true },
      DevChroniclesGrayedOut = { fg = '#606065', bold = true },
      DevChroniclesLightGray = { fg = '#d3d3d3', bold = true },
      DevChroniclesWindowBG = { bg = '#100e18' },
      DevChroniclesWindowBorder = { fg = '#d3d3d3', bg = '#100e18', bold = true },
      DevChroniclesWindowTitle = { fg = '#d3d3d3', bg = '#100e18', bold = true },
      DevChroniclesBackupColor = { fg = '#fff588', bold = true },
    },
  }

  return vim.tbl_extend('force', vim.deepcopy(startup_opts_defaults), panel_opts_defaults)
end

---@param startup_opts_defaults chronicles.Options.Startup
---@param user_opts chronicles.Options?
---@return chronicles.Options.Startup
local function resolve_startup_opts(startup_opts_defaults, user_opts)
  user_opts = user_opts or {}
  ---@type string[]
  local startup_opts_defaults_keys = vim.tbl_keys(startup_opts_defaults)

  ---@generic K, V
  ---@param tbl table<K, V>
  ---@param keys K[]
  ---@return table<K, V>
  local function pick(tbl, keys)
    local result = {}
    for _, key in ipairs(keys) do
      result[key] = tbl[key]
    end
    return result
  end

  ---@type chronicles.Options.Startup
  local startup_opts = vim.tbl_deep_extend(
    'force',
    vim.deepcopy(startup_opts_defaults),
    vim.deepcopy(pick(user_opts, startup_opts_defaults_keys))
  )
  require('dev-chronicles.config.checks').check_startup_opts(startup_opts)

  local utils = require('dev-chronicles.utils')

  ---@param path_field_key string
  ---@param sort boolean?
  local function handle_paths_tbl_field(path_field_key, sort)
    local paths_tbl_field = startup_opts[path_field_key]
    for i = 1, #paths_tbl_field do
      paths_tbl_field[i] = utils.normalize_path(paths_tbl_field[i])
    end
    if sort then
      table.sort(paths_tbl_field, function(a, b)
        return #a > #b
      end)
    end
    startup_opts[path_field_key] = paths_tbl_field
  end

  handle_paths_tbl_field('tracked_parent_dirs', startup_opts.sort_tracked_parent_dirs)
  handle_paths_tbl_field('tracked_dirs')
  handle_paths_tbl_field('exclude_dirs_absolute')

  if not startup_opts.runtime_opts.parsed_exclude_subdirs_relative_map then
    ---@type table<string, boolean>
    local parsed_exclude_subdirs_relative_map = {}
    for _, subdir in ipairs(startup_opts.exclude_subdirs_relative) do
      parsed_exclude_subdirs_relative_map[utils.normalize_path(subdir)] = true
    end
    startup_opts.runtime_opts.parsed_exclude_subdirs_relative_map =
      parsed_exclude_subdirs_relative_map
  end

  return startup_opts
end

---@param startup_opts_defaults chronicles.Options.Startup
---@param default_dashboard_vars chronicles.Options.Dashboard.DefaultVars
---@param startup_opts chronicles.Options.Startup
---@param user_opts chronicles.Options?
---@return chronicles.Options, chronicles.Options: options, defaults
local function resolve_opts(startup_opts_defaults, default_dashboard_vars, startup_opts, user_opts)
  user_opts = user_opts or {}

  local default_opts = M._make_defaults_opts(startup_opts_defaults, default_dashboard_vars)

  ---@type chronicles.Options
  local merged_opts =
    vim.tbl_deep_extend('force', vim.deepcopy(default_opts), vim.deepcopy(user_opts))

  ---@type chronicles.Options
  merged_opts = vim.tbl_extend('force', merged_opts, startup_opts)

  if
    merged_opts.dashboard.use_extra_default_dashboard_bar_reprs
    and merged_opts.dashboard.bar_width == default_dashboard_vars.bar_width
    and merged_opts.dashboard.bar_header_extends_by == default_dashboard_vars.bar_header_extends_by
    and merged_opts.dashboard.bar_footer_extends_by == default_dashboard_vars.bar_footer_extends_by
    and merged_opts.dashboard.bar_spacing == default_dashboard_vars.bar_spacing
  then
    for _, extra_bar_repr in ipairs(merged_opts.dashboard.extra_default_params_bar_reprs) do
      table.insert(merged_opts.dashboard.bar_reprs, extra_bar_repr)
    end
  end

  require('dev-chronicles.config.checks').check_panel_opts(merged_opts)

  return merged_opts, default_opts
end

---@param opts? chronicles.Options
function M.setup(opts)
  if M._setup_called then
    require('dev-chronicles.utils.notify').fatal('setup() can only be called once')
  end
  M._user_opts = opts or {}
  M._options = nil
  M._default_opts = nil
  M._setup_called = true
  require('dev-chronicles.core').init(M.get_startup_opts())
end

---Returns the fully resolved options, treat as read-only
---@return chronicles.Options
function M.get_opts()
  if M._options then
    return M._options
  end
  local options, default_opts = resolve_opts(
    M._startup_opts_defaults,
    M._default_dashboard_vars,
    M.get_startup_opts(),
    M._user_opts
  )
  M._default_opts = default_opts
  M._options = options
  return options
end

---Returns the startup-relevant subset of the options, treat as read-only
---@return chronicles.Options.Startup
function M.get_startup_opts()
  if M._startup_opts then
    return M._startup_opts
  end
  if M._resolving_startup then
    return M._startup_opts_defaults
  end
  M._resolving_startup = true
  local startup_opts = resolve_startup_opts(M._startup_opts_defaults, M._user_opts)
  M._resolving_startup = false
  M._startup_opts = startup_opts
  return startup_opts
end

---@return chronicles.Options
function M.get_default_opts()
  if M._default_opts then
    return M._default_opts
  end
  local default_opts = M._make_defaults_opts(M._startup_opts_defaults, M._default_dashboard_vars)
  M._default_opts = default_opts
  return default_opts
end

return M
