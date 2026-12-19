local M = {}

local notify = require('dev-chronicles.utils.notify')

---@alias chronicles.checks.Validator string|fun(value: any): boolean

---@param on_fail fun()
---@return fun(name: string, value: any, validator: chronicles.checks.Validator, optional: boolean?, message: string?): boolean
function M._closure_expect(on_fail)
  return function(name, value, validator, optional, message)
    local ok, err = pcall(vim.validate, name, value, validator, optional, message)
    if not ok then
      notify.error(err)
      on_fail()
    end
    return ok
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
    local paths_ok = expect(key, paths, 'table', false, 'a table of paths')
    if paths_ok then
      for _, path in ipairs(paths) do
        expect(key, path, function(p)
          return type(p) == 'string' and #p > 0
        end, false, 'a non-empty string')
      end
    end
  end

  expect('min_session_time', startup_opts.min_session_time, 'number')

  local track_days_ok = expect('track_days', startup_opts.track_days, 'table')
  if track_days_ok then
    expect(
      'track_days.optimize_storage_for_x_days',
      startup_opts.track_days.optimize_storage_for_x_days,
      function(n)
        return type(n) == 'number' and n > 0
      end,
      true,
      'a positive number'
    )
  end

  local backup_ok = expect('backup', startup_opts.backup, 'table')
  if backup_ok then
    for _, key in ipairs({ 'interval', 'cleanup_interval' }) do
      expect('backup.' .. key, startup_opts.backup[key], 'number', true)
    end

    expect('backup.cleanup_n_to_keep', startup_opts.backup.cleanup_n_to_keep, function(n)
      return type(n) == 'number' and n >= 0
    end, false, 'a non-negative number')
  end

  local storage_paths_ok = expect('storage_paths', startup_opts.storage_paths, 'table')
  if storage_paths_ok then
    for _, key in ipairs({ 'data_file', 'log_file', 'backup_dir' }) do
      expect('storage_paths.' .. key, startup_opts.storage_paths[key], function(p)
        return type(p) == 'string' and #p > 0
      end, false, 'a non-empty string')
    end
  end

  local runtime_opts_ok = expect('runtime_opts', startup_opts.runtime_opts, 'table')
  if runtime_opts_ok then
    expect(
      'runtime_opts.for_dev_state_override',
      startup_opts.runtime_opts.for_dev_state_override,
      'table',
      true
    )
    expect(
      'runtime_opts.parsed_exclude_subdirs_relative_map',
      startup_opts.runtime_opts.parsed_exclude_subdirs_relative_map,
      'table',
      true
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

  local dashboard_ok = expect('dashboard', opts.dashboard, 'table')
  if dashboard_ok then
    local bar_reprs = opts.dashboard.bar_reprs
    local bar_reprs_ok = expect('dashboard.bar_reprs', bar_reprs, function(list)
      return type(list) == 'table' and #list > 0
    end, false, 'a non-empty table of bar_reprs')

    if bar_reprs_ok then
      for i, bar_repr in ipairs(bar_reprs) do
        local prefix = 'dashboard.bar_reprs[' .. i .. ']'
        local bar_repr_ok = expect(prefix, bar_repr, 'table')

        if bar_repr_ok then
          expect(prefix .. '.body', bar_repr.body, M._is_string_list, false, 'a table of strings')
          for _, level_key in ipairs({ 'header', 'footer' }) do
            local rows = bar_repr[level_key]
            if rows ~= nil then
              expect(
                prefix .. '.' .. level_key,
                rows,
                M._is_string_list,
                false,
                'a table of strings'
              )
            end
          end
          expect(prefix .. '.weight', bar_repr.weight, 'number', true)
        end
      end
    end

    local footer_ok = expect('dashboard.footer', opts.dashboard.footer, 'table')
    if footer_ok then
      local bar_spacing_ok = expect(
        'dashboard.bar_spacing',
        opts.dashboard.bar_spacing,
        function(spacing)
          return type(spacing) == 'number' and spacing >= 0
        end,
        false,
        'a non-negative number'
      )
      if bar_spacing_ok then
        expect(
          'dashboard.bar_header_extends_by',
          opts.dashboard.bar_header_extends_by,
          function(extends_by)
            return extends_by * 2 <= opts.dashboard.bar_spacing
          end,
          false,
          'a number whose double does not exceed dashboard.bar_spacing'
        )
        expect(
          'dashboard.bar_footer_extends_by',
          opts.dashboard.bar_footer_extends_by,
          function(extends_by)
            return extends_by * 2 <= opts.dashboard.bar_spacing
          end,
          false,
          'a number whose double does not exceed dashboard.bar_spacing'
        )
        expect('dashboard.bar_spacing', opts.dashboard.bar_spacing, function(spacing)
          return spacing >= 2
        end, false, 'at least 2 when let_proj_names_extend_bars_by_one is set')
      end
    end

    local dashboard_months_ok =
      expect('dashboard.dashboard_months', opts.dashboard.dashboard_months, 'table')
    if dashboard_months_ok then
      expect(
        'dashboard.dashboard_months.n_by_default',
        opts.dashboard.dashboard_months.n_by_default,
        function(n)
          return type(n) == 'number' and n >= 1
        end,
        false,
        'at least 1'
      )
    end
  end

  local timeline_ok = expect('timeline', opts.timeline, 'table')
  if timeline_ok then
    local row_reprs = opts.timeline.row_reprs
    local row_reprs_ok = expect('timeline.row_reprs', row_reprs, function(list)
      return type(list) == 'table' and #list > 0
    end, false, 'a non-empty table of row_reprs')
    if row_reprs_ok then
      for i, row_repr in ipairs(row_reprs) do
        expect('timeline.row_reprs[' .. i .. '].body', row_repr.body, 'string')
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
      local section_ok = expect(prefix, section, 'table')
      if section_ok then
        local thresholds = section.dynamic_bar_height_thresholds
        if thresholds ~= nil then
          local thresholds_ok = expect(
            prefix .. '.dynamic_bar_height_thresholds',
            thresholds,
            function(list)
              if type(list) ~= 'table' then
                return false
              end
              for _, threshold in ipairs(list) do
                if type(threshold) ~= 'number' then
                  return false
                end
              end
              return true
            end,
            false,
            'a table of numbers'
          )
          if thresholds_ok then
            for _, threshold in ipairs(thresholds) do
              expect(prefix .. '.dynamic_bar_height_thresholds', threshold, 'number')
            end
          end
        end
      end
    end

    local dashboard_days_ok =
      expect('dashboard.dashboard_days', opts.dashboard.dashboard_days, 'table')
    local track_days_ok = expect('track_days', opts.track_days, 'table')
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
