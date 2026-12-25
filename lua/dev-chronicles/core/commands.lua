local M = {}

---@param startup_opts chronicles.Options.Startup
function M.setup_commands(startup_opts)
  M._setup_the_command(startup_opts)
  M._setup_autocmds(startup_opts)
end

---@param startup_opts chronicles.Options.Startup
function M._setup_the_command(startup_opts)
  local api = require('dev-chronicles.api')
  local enums = require('dev-chronicles.core.enums')
  local notify = require('dev-chronicles.utils.notify')
  local storage_paths = require('dev-chronicles.utils.storage_paths')

  vim.api.nvim_create_user_command('DevChronicles', function(command_opts)
    local args = command_opts.fargs
    local first_arg = args[1]

    if #args == 0 then
      api.panel(enums.PanelType.Dashboard, enums.PanelSubtype.Days)
    elseif first_arg == 'all' then
      api.panel(enums.PanelType.Dashboard, enums.PanelSubtype.All)
    elseif first_arg == 'days' then
      api.panel(
        enums.PanelType.Dashboard,
        enums.PanelSubtype.Days,
        M._parse_period_args(args[2], args[3])
      )
    elseif first_arg == 'months' then
      api.panel(
        enums.PanelType.Dashboard,
        enums.PanelSubtype.Months,
        M._parse_period_args(args[2], args[3])
      )
    elseif first_arg == 'years' then
      api.panel(
        enums.PanelType.Dashboard,
        enums.PanelSubtype.Years,
        M._parse_period_args(args[2], args[3])
      )
    elseif first_arg == 'today' then
      api.panel(enums.PanelType.Dashboard, enums.PanelSubtype.Days, { start_offset = 0 })
    elseif first_arg == 'week' then
      api.panel(enums.PanelType.Dashboard, enums.PanelSubtype.Days, { start_offset = 6 })
    elseif first_arg == 'info' then
      local session_base, session_active = api.get_session_info()
      notify.notify(
        vim.inspect(
          session_active and vim.tbl_extend('error', session_active, session_base)
            or vim.tbl_extend('error', session_base, { is_tracking = false })
        )
      )
    elseif first_arg == 'list' then
      api.panel(enums.PanelType.List, enums.PanelSubtype.All, nil)
    elseif first_arg == 'abort' then
      api.abort_session()
      notify.notify('Session aborted')
    elseif first_arg == 'time' then
      require('dev-chronicles.displays.session_time').display_session_time()
    elseif first_arg == 'finish' then
      api.finish_session()
      notify.notify('Session finished')
    elseif first_arg == 'config' then
      if args[2] == 'default' then
        notify.notify(vim.inspect(require('dev-chronicles.config').get_default_opts()))
      elseif args[2] == 'startup' then
        notify.notify(vim.inspect(startup_opts))
      else
        notify.notify(vim.inspect(require('dev-chronicles.config').get_opts()))
      end
    elseif first_arg == 'clean' then
      api.clean_projects_day_data()
      notify.notify('Projects cleaned')
    elseif first_arg == 'logs' then
      if args[2] == 'clear' then
        require('dev-chronicles.utils').clear_logs()
      else
        require('dev-chronicles.displays.logs').display_logs()
      end
    elseif first_arg == 'validate' then
      require('dev-chronicles.utils').validate_data({ data_path = storage_paths.get_data_file() })
    elseif first_arg == 'timeline' or first_arg == 'tl' then
      if args[2] == 'days' then
        api.panel(
          enums.PanelType.Timeline,
          enums.PanelSubtype.Days,
          M._parse_period_args(args[3], args[4])
        )
      elseif args[2] == 'months' then
        api.panel(
          enums.PanelType.Timeline,
          enums.PanelSubtype.Months,
          M._parse_period_args(args[3], args[4])
        )
      elseif args[2] == 'years' then
        api.panel(
          enums.PanelType.Timeline,
          enums.PanelSubtype.Years,
          M._parse_period_args(args[3], args[4])
        )
      elseif args[2] == 'all' then
        api.panel(enums.PanelType.Timeline, enums.PanelSubtype.All)
      else
        api.panel(
          enums.PanelType.Timeline,
          enums.PanelSubtype.Days,
          M._parse_period_args(args[2], args[3])
        )
      end
    elseif first_arg == 'pause' then
      require('dev-chronicles.displays.paused').display_pause(startup_opts.extend_today_to_4am)
    elseif first_arg == 'showcase' then
      local second_arg = args[2]
      if second_arg == nil or second_arg == 'days' then
        require('dev-chronicles.displays.showcase').display_showcase(
          enums.PanelType.Dashboard,
          enums.PanelSubtype.Days
        )
      elseif second_arg == 'months' then
        require('dev-chronicles.displays.showcase').display_showcase(
          enums.PanelType.Dashboard,
          enums.PanelSubtype.Months
        )
      elseif second_arg == 'years' then
        require('dev-chronicles.displays.showcase').display_showcase(
          enums.PanelType.Dashboard,
          enums.PanelSubtype.Years
        )
      elseif second_arg == 'timeline' or second_arg == 'tl' then
        local third_arg = args[3]
        if third_arg == nil or third_arg == 'days' then
          require('dev-chronicles.displays.showcase').display_showcase(
            enums.PanelType.Timeline,
            enums.PanelSubtype.Days
          )
        elseif third_arg == 'months' then
          require('dev-chronicles.displays.showcase').display_showcase(
            enums.PanelType.Timeline,
            enums.PanelSubtype.Months
          )
        elseif third_arg == 'years' then
          require('dev-chronicles.displays.showcase').display_showcase(
            enums.PanelType.Timeline,
            enums.PanelSubtype.Years
          )
        end
      end
    else
      notify.notify(
        'Usage: :DevChronicles [all | days [offset|DD.MM.YYYY [offset|DD.MM.YYYY]] |'
          .. ' months [MM.YYYY|offset [MM.YYYY|offset]] | years [YYYY|offset [YYYY|offset]]'
          .. ' | today | week | info | abort | clean | logs | validate | pause]'
      )
    end
  end, {
    nargs = '*',
    complete = function(_arg_lead, cmd_line, _cursor_pos)
      local split = vim.split(cmd_line, '%s+')
      local n_splits = #split
      local period_hints = {
        days = { 'DD.MM.YYYY', 'N' },
        months = { 'MM.YYYY', 'N' },
        years = { 'YYYY', 'N' },
      }
      if n_splits == 2 then
        return {
          'days',
          'months',
          'years',
          'all',
          'timeline',
          'list',
          'time',
          'finish',
          'pause',
          'info',
          'abort',
          'config',
          'clean',
          'logs',
          'validate',
          'today',
          'week',
          'showcase',
        }
      elseif n_splits == 3 then
        if split[2] == 'timeline' or split[2] == 'tl' then
          return { 'days', 'months', 'years', 'all' }
        elseif split[2] == 'showcase' then
          return { 'days', 'months', 'years', 'timeline', 'tl' }
        elseif split[2] == 'config' then
          return { 'default' }
        elseif split[2] == 'logs' then
          return { 'clear' }
        else
          -- completing the start token of days/months/years
          return period_hints[split[2]]
        end
      elseif n_splits == 4 then
        if split[2] == 'showcase' then
          -- showcase takes no period arguments
          if split[3] == 'timeline' or split[3] == 'tl' then
            return { 'days', 'months', 'years' }
          end
          return
        end
        -- 'timeline|tl <unit> <start>' or '<days|months|years> <start> <end>'
        if split[2] == 'timeline' or split[2] == 'tl' then
          return period_hints[split[3]]
        end
        return period_hints[split[2]]
      elseif n_splits == 5 then
        if split[2] == 'timeline' or split[2] == 'tl' then
          -- completing the end token of 'timeline <days|months|years>'
          return period_hints[split[3]]
        end
      end
    end,
  })
end

---@param startup_opts chronicles.Options.Startup
function M._setup_autocmds(startup_opts)
  local group = vim.api.nvim_create_augroup('DevChronicles', { clear = true })

  vim.api.nvim_create_autocmd('VimEnter', {
    group = group,
    callback = function()
      require('dev-chronicles.core.state').start_session(startup_opts)
    end,
  })

  vim.api.nvim_create_autocmd('VimLeavePre', {
    group = group,
    callback = function()
      require('dev-chronicles.core.state').end_session(
        startup_opts.track_days,
        startup_opts.min_session_time,
        startup_opts.extend_today_to_4am,
        startup_opts.backup
      )
    end,
  })
end

---@param start_token? string
---@param end_token? string
---@return chronicles.Panel.Subtype.Args panel_subtype_args
function M._parse_period_args(start_token, end_token)
  ---@type chronicles.Panel.Subtype.Args
  local args = {}

  local start_offset = start_token and start_token:match('^%d%d?%d?$')
  if start_offset then
    args.start_offset = tonumber(start_offset)
  else
    args.start_date = start_token
  end

  local end_offset = end_token and end_token:match('^%d%d?%d?$')
  if end_offset then
    args.end_offset = tonumber(end_offset)
  else
    args.end_date = end_token
  end

  return args
end

return M
