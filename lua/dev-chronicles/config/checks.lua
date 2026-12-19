local M = {}

local notify = require('dev-chronicles.utils.notify')

---@param on_fail fun()
---@return fun(is_ok: boolean, message: string)
function M._closure_expect(on_fail)
  return function(is_ok, message)
    if not is_ok then
      notify.error(message)
      on_fail()
    end
  end
end

---@param potential_list any
---@return boolean
function M._is_string_list(potential_list)
  if type(potential_list) ~= 'table' then
    return false
  end
  for _, entry in ipairs(potential_list) do
    if type(entry) ~= 'string' then
      return false
    end
  end
  return true
end

---@param startup_opts chronicles.Options.Startup
function M.check_startup_opts(startup_opts)
  local is_valid = true
  local expect = M._closure_expect(function()
    is_valid = false
  end)

  for _, key in ipairs({
    'tracked_parent_dirs',
    'tracked_dirs',
    'exclude_subdirs_relative',
    'exclude_dirs_absolute',
  }) do
    local paths = startup_opts[key]
    local paths_ok = type(paths) == 'table'
    expect(paths_ok, key .. ' should be a table of paths')
    if paths_ok then
      for _, path in ipairs(paths) do
        expect(
          type(path) == 'string' and #path > 0,
          key .. ' should only contain non-empty strings'
        )
      end
    end
  end

  expect(type(startup_opts.min_session_time) == 'number', 'min_session_time should be a number')

  local track_days_ok = type(startup_opts.track_days) == 'table'
  expect(track_days_ok, 'track_days should be a table')
  if track_days_ok then
    local optimize_storage_for_x_days = startup_opts.track_days.optimize_storage_for_x_days
    expect(
      optimize_storage_for_x_days == nil
        or (type(optimize_storage_for_x_days) == 'number' and optimize_storage_for_x_days > 0),
      'track_days.optimize_storage_for_x_days should be greater than 0'
    )
  end

  local backup_ok = type(startup_opts.backup) == 'table'
  expect(backup_ok, 'backup should be a table')
  if backup_ok then
    for _, key in ipairs({ 'interval', 'cleanup_interval' }) do
      local interval = startup_opts.backup[key]
      expect(
        interval == nil or type(interval) == 'number',
        'backup.' .. key .. ' should be a number'
      )
    end

    local cleanup_n_to_keep = startup_opts.backup.cleanup_n_to_keep
    expect(
      type(cleanup_n_to_keep) == 'number' and cleanup_n_to_keep >= 0,
      'backup.cleanup_n_to_keep should be a non-negative number'
    )
  end

  local storage_paths_ok = type(startup_opts.storage_paths) == 'table'
  expect(storage_paths_ok, 'storage_paths should be a table')
  if storage_paths_ok then
    for _, key in ipairs({ 'data_file', 'log_file', 'backup_dir' }) do
      local path = startup_opts.storage_paths[key]
      expect(
        type(path) == 'string' and #path > 0,
        'storage_paths.' .. key .. ' should be a non-empty string'
      )
    end
  end

  local runtime_opts_ok = type(startup_opts.runtime_opts) == 'table'
  expect(runtime_opts_ok, 'runtime_opts should be a table')
  if runtime_opts_ok then
    local for_dev_state_override = startup_opts.runtime_opts.for_dev_state_override
    expect(
      for_dev_state_override == nil or type(for_dev_state_override) == 'table',
      'runtime_opts.for_dev_state_override should be a table'
    )

    local parsed_exclude_subdirs_relative_map =
      startup_opts.runtime_opts.parsed_exclude_subdirs_relative_map
    expect(
      parsed_exclude_subdirs_relative_map == nil
        or type(parsed_exclude_subdirs_relative_map) == 'table',
      'runtime_opts.parsed_exclude_subdirs_relative_map should be a table'
    )
  end

  if not is_valid then
    notify.fatal('Failed to parse the startup config')
  end
end

---Checks a curated subset of the chronicles.Options.Panels opts
---@param opts chronicles.Options
function M.check_panel_opts(opts)
  local is_valid = true
  local expect = M._closure_expect(function()
    is_valid = false
  end)

  local dashboard_ok = type(opts.dashboard) == 'table'
  expect(dashboard_ok, 'dashboard should be a table')
  if dashboard_ok then
    local bar_reprs = opts.dashboard.bar_reprs
    local bar_reprs_is_a_table = type(bar_reprs) == 'table'
    expect(
      bar_reprs_is_a_table and #bar_reprs > 0,
      'dashboard.bar_reprs should be a non-empty table of bar_reprs'
    )
    if bar_reprs_is_a_table then
      for i, bar_repr in ipairs(bar_reprs) do
        local prefix = 'dashboard.bar_reprs[' .. i .. ']'
        local bar_repr_is_a_table = type(bar_repr) == 'table'
        expect(bar_repr_is_a_table, prefix .. ' should be a table')
        if bar_repr_is_a_table then
          expect(M._is_string_list(bar_repr.body), prefix .. '.body should be a table of strings')
          for _, level_key in ipairs({ 'header', 'footer' }) do
            local rows = bar_repr[level_key]
            if rows ~= nil then
              expect(
                M._is_string_list(rows),
                prefix .. '.' .. level_key .. ' should be a table of strings'
              )
            end
          end
          expect(
            bar_repr.weight == nil or type(bar_repr.weight) == 'number',
            prefix .. '.weight should be a number'
          )
        end
      end
    end

    local footer_ok = type(opts.dashboard.footer) == 'table'
    expect(footer_ok, 'dashboard.footer should be a table')
    if footer_ok then
      expect(
        not opts.dashboard.footer.let_proj_names_extend_bars_by_one
          or opts.dashboard.bar_spacing >= 2,
        'if let_proj_names_extend_bars_by_one is set to true then bar_spacing should be at least 2'
      )
    end

    local dashboard_months_ok = type(opts.dashboard.dashboard_months) == 'table'
    expect(dashboard_months_ok, 'dashboard.dashboard_months should be a table')
    if dashboard_months_ok then
      expect(
        opts.dashboard.dashboard_months.n_by_default >= 1,
        'dashboard.dashboard_months.n_by_default should be greater than 0'
      )
    end

    expect(opts.dashboard.bar_spacing >= 0, 'dashboard.bar_spacing should be a non-negative number')
    expect(
      opts.dashboard.bar_header_extends_by * 2 <= opts.dashboard.bar_spacing,
      'dashboard.bar_header_extends_by extends too much given dashboard.bar_spacing'
    )
    expect(
      opts.dashboard.bar_footer_extends_by * 2 <= opts.dashboard.bar_spacing,
      'dashboard.bar_footer_extends_by extends too much given dashboard.bar_spacing'
    )
  end

  local timeline_ok = type(opts.timeline) == 'table'
  expect(timeline_ok, 'timeline should be a table')
  if timeline_ok then
    local row_reprs = opts.timeline.row_reprs
    local row_reprs_is_a_table = type(row_reprs) == 'table'
    expect(
      row_reprs_is_a_table and #row_reprs > 0,
      'timeline.row_reprs should be a non-empty table of row_reprs'
    )
    if row_reprs_is_a_table then
      for i, row_repr in ipairs(row_reprs) do
        expect(
          type(row_repr) == 'table' and type(row_repr.body) == 'string',
          'timeline.row_reprs[' .. i .. '].body should be a string'
        )
      end
    end
  end

  if dashboard_ok then
    for _, section_key in ipairs({
      'dashboard_days',
      'dashboard_months',
      'dashboard_years',
      'dashboard_all',
    }) do
      local section = opts.dashboard[section_key]
      local prefix = 'dashboard.' .. section_key
      local section_ok = type(section) == 'table'
      expect(section_ok, prefix .. ' should be a table')
      if section_ok then
        local thresholds = section.dynamic_bar_height_thresholds
        if thresholds ~= nil then
          local thresholds_is_a_table = type(thresholds) == 'table'
          expect(
            thresholds_is_a_table,
            prefix .. '.dynamic_bar_height_thresholds should be a table of numbers'
          )
          if thresholds_is_a_table then
            for _, threshold in ipairs(thresholds) do
              expect(
                type(threshold) == 'number',
                prefix .. '.dynamic_bar_height_thresholds should only contain numbers'
              )
            end
          end
        end
      end
    end

    local dashboard_days_ok = type(opts.dashboard.dashboard_days) == 'table'
    local track_days_ok = type(opts.track_days) == 'table'
    if dashboard_days_ok and track_days_ok then
      local optimize_storage_for_x_days = opts.track_days.optimize_storage_for_x_days
      if
        optimize_storage_for_x_days
        and opts.dashboard.dashboard_days.n_by_default > optimize_storage_for_x_days
      then
        notify.warn(
          'dashboard.dashboard_days.n_by_default is greater than track_days.optimize_storage_for_x_days. Cannot show older days than the previous optimize_storage_for_x_days days. Setting it to the limit'
        )
        opts.dashboard.dashboard_days.n_by_default = optimize_storage_for_x_days
      end
    end
  end

  if not is_valid then
    notify.fatal('Failed to parse the panel config')
  end
end

return M
