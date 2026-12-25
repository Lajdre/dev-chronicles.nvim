<div align="center">
<img src="./assets/dev_chronicles_logo_1.png">
<br><br>

_Wouldn't you like to know..._
<br><br>

<img src="./assets/dev_chronicles_showcase_days_towers.png">

<br><br>
_...how much time you've spent working on your pet project / tweaking your Neovim or
OS config / writing your thesis or your novel / coding last year / fixing that bug /
how your latest project compares to the previous one that's still on your mind / how
your coding time was distributed across the months of the past two years / how much
time you've spent on coding throughout your life?_
<br><br>

<img src="./assets/dev_chronicles_showcase_tl_months.png">

<br><br>
_Hell, I would._  
_Your chronicles await you too. Turn your coding history into dynamic terminal art._

![Project start: 01.06.2025](https://img.shields.io/badge/project_start-01.06.2025-744882?style=for-the-badge&labelColor=28242C)
![Actual time spent: Xh](https://img.shields.io/badge/actual_time_spent-350.7h-A84661?style=for-the-badge&labelColor=28242C)
![Slop? No](https://img.shields.io/badge/Slop%3F-No-86651F?style=for-the-badge&labelColor=28242C)

</div>

### Design philosophy
- Dev Chronicles is built to have negligible impact on Neovim's performance:
  - Startup (VimEnter): It simply checks the cwd against the relevant portion of your
    config. It's lazy in that way. Only the minimal subset is merged. The full config
    only ever gets materialized when you actually call the plugin to see your art. Do
    not try to lazy-load it.
  - Shutdown (VimLeavePre): If working on a tracked project, write a few values to a
    bounded json.
- This plugin has nothing to do with tracking productivity.
- Zero dependencies.
- Complete customization.
- Record only what's worth keeping, and not a byte more.

### Install
#### vim.pack
```lua
vim.pack.add({'https://github.com/Lajdre/dev-chronicles.nvim'})
require('dev-chronicles').setup({ tracked_parent_dirs = { '~/projects/' } })
```
#### Lazy.nvim
```lua
return {
  'Lajdre/dev-chronicles.nvim',
  opts = {
    tracked_parent_dirs = { '~/projects/' },
  },
}
```
This declares that every subfolder of `~/projects/` should be treated as a project.
`~/projects/` itself will not be tracked.

You can use the `:DevChronicles showcase` command to see the visualizations with
example data before you accumulate yours. More in the [misc commands](#the-command)
section. I'm not gonna spoil all of them in the readme.

If you don't want to track specific subfolders of the folders declared in
`tracked_parent_dirs`, then use `exclude_subdirs_relative` to exclude them:
```lua
{
  tracked_parent_dirs = { '~/projects/', '~/work_projects/' },
  exclude_subdirs_relative = { 'no_go_zone/' },
}
```
This will exclude `no_go_zone` from all `tracked_parent_dirs` subdirectories. Since
different `tracked_parent_dirs` might have subfolders with the same name, and you
might want to track one, but not the other, there is also the `exclude_dirs_absolute`
opt:
```lua
{
  tracked_parent_dirs = { '~/projects/', '~/work_projects/' },
  exclude_dirs_absolute = { '~/work_projects/no_go_zone/' },
}
```

If you want to declare a specific folder to be a project, then use `tracked_dirs`:
```lua
{
  tracked_dirs = { '~/my_project/' },
}
```

By default projects are differentiated by the folder name, not the full path (the
setting below set to `true`). This is useful, for example, when moving projects across
your file system. It will still be treated as the same project. This also means that
two tracked folders with the same name share one history, even when they sit under
different parents. If you don't want this behaviour, set:
```lua
{
  differentiate_projects_by_folder_not_path = false,
}
```

> [!IMPORTANT]
> If you want to track nested `tracked_parent_dirs`, as in: `tracked_parent_dirs = {
> '~/projects/nvim-plugins/', '~/projects/' }`, then you need to pass the children
> before their parents (like in this example). Alternatively you can set
> `sort_tracked_parent_dirs` to `true` (`false` by default) instead and pay a tiny
> startup fee for automatic sorting.

> [!NOTE]
> The plugin does not force-load itself through a script in the `plugin/` dir.
> Calling `require('dev-chronicles').setup()` (what Lazy's `opts` does) wires up the
> `:DevChronicles` command and the automatic session tracking. Without setup, the lua
> api still works with the default opts. Why? Because this is one of those rare
> plugins that does not do anything unless you pass your custom opts to it. Does not
> make sense to force load it.

The plugin assumes that you have a patched Nerd Font installed. [A good resource if
you're troubleshooting that](https://github.com/MeanderingProgrammer/render-markdown.nvim/wiki/Fonts).
The plugin targets the latest stable Neovim release.

### The Command
All the functionality is under the `:DevChronicles` command.  
(You can also use the [lua api](#lua-api).)

Currently, there are two main panel types and a few support panels:
- **Dashboard panels** show time by projects (Days, Months, Years, and All).
- **Timeline panels** show time by day, month, or year, with an All panel for
  the overall total.
- **List** lets you view and manage projects

<details>

<summary>Period arguments</summary>

The `days`, `months`, and `years` subcommands take up to two period arguments: a start
and an end. They work the same on the dashboard and the timeline. Each argument is
either an offset or a date, and you can combine the two forms in any way.
  - An offset counts periods back from the current one. 0 is the current period. One period
    is a day for `days`, a month for `months`, and a year for `years`.
  - A date is written as `DD.MM.YYYY` for `days`, `MM.YYYY` for `months`, and `YYYY` for
    `years`.

When only a start is given, the end is the current period. When both are omitted, the
panel shows the last `n_by_default` periods of its section.

</details>

<details>

<summary>Dashboard</summary>

##### Days
- `:DevChronicles` or `:DevChronicles days`
  - Shows the last `dashboard_days.n_by_default` (30) days.
- `:DevChronicles days 6`
  - Shows the last 7 days.
- `:DevChronicles days 6 3`
  - Shows the 4 days from 6 days back to 3 days back.
- `:DevChronicles days 01.06.2026 14`
  - Shows from June 1st, 2026, to 14 days back from today.
- `:DevChronicles today`
  - Shows today. Same as `days 0`.
- `:DevChronicles week`
  - Shows the last 7 days. Same as `days 6`.
##### Months
- `:DevChronicles months`
  - Shows the last `dashboard_months.n_by_default` (2) months.
- `:DevChronicles months 3 1`
  - Shows the 3 months from 3 months back to last month.
- `:DevChronicles months 01.2026 03.2026`
  - Shows January through March 2026, inclusive.
##### Years
- `:DevChronicles years`
  - By default, `:DevChronicles years` shows the previous year (n_by_default=-1).
- `:DevChronicles years 2024 2026`
  - Shows 2024 through 2026, inclusive.
##### All
- `:DevChronicles all`
  - Displays all projects' data.

</details>

<details>

<summary>Timeline</summary>

`timeline` can be shortened to `tl` in all the commands below. The period arguments work the
same as with the dashboard.
##### Days
- `:DevChronicles timeline` or `:DevChronicles timeline days`
  - Shows the last `timeline_days.n_by_default` (30) days.
- `:DevChronicles tl days 6 3`
  - Shows the 4 days from 6 days back to 3 days back.
- `:DevChronicles tl 01.06.2026`
  - Shows from June 1st, 2026, to today.
##### Months
- `:DevChronicles timeline months`
  - Shows the last `timeline_months.n_by_default` (12) months.
- `:DevChronicles timeline months 3 1`
  - Shows the 3 months from 3 months back to last month.
##### Years
- `:DevChronicles timeline years`
  - Shows the last `timeline_years.n_by_default` (2) years.
- `:DevChronicles timeline years 2024`
  - Shows from 2024 to the current year.
##### All
- `:DevChronicles timeline all`
  - Shows all aggregated data.

</details>

<details>

<summary>Project List</summary>

- `:DevChronicles list`
  - Shows a list of all projects and allows you to perform the following actions:
    ```txt
    - I     - Show project information
    - C     - Change project color
    - D     - Mark project for deletion
    - Enter - Confirm changes
    - q/Esc - Exit without saving changes
    - ?     - Show this help message
    ```

</details>

<details>

<summary>Misc Commands</summary>

- `:DevChronicles time`
  - Display the current session's time, if in a session.
- `:DevChronicles finish`
  - Writes the current session into the data file and ends it. The same write also happens
    when you close Neovim.
- `:DevChronicles clean`
  - Cleans project day data. Does nothing unless `track_days.optimize_storage_for_x_days`
    is set, and it is nil by default. Deletes every project's day entries older than
    `optimize_storage_for_x_days` days. Day data is also cleaned lazily at the end of a
    session: the current project when it is due, and every project once per 6 months.
- `:DevChronicles validate`
  - Validates that each year's monthly times add up to its total_time, each project's
    yearly times add up to its total_time, and all project totals add up to
    global_time.
- `:DevChronicles pause`
  - Pauses the current session. Press Enter/q to resume.
- `:DevChronicles info`
  - Shows the current tracking state with realized variables based on that state. If in a
    session, shows the information about it.
- `:DevChronicles abort`
  - Aborts the session. Clears the state. Nothing will be written on close. Confirmed
    project list changes that were not saved yet are discarded too.
- `:DevChronicles config`
  - Shows the user config.
- `:DevChronicles config default`
  - Shows the default config.
- `:DevChronicles config startup`
  - Shows the small config subset that startup and shutdown use.
- `:DevChronicles logs`
  - Shows logs.
- `:DevChronicles logs clear`
  - Clears logs.
- `:DevChronicles showcase`
  - Shows a panel filled with sample data. `showcase days`, `showcase months`, and
    `showcase years` show dashboard panels. `showcase timeline`, `showcase timeline
    months`, and `showcase timeline years` show timeline panels.

</details>

### Configuration
The plugin is extremely configurable. Probably the most fun thing you can do is
create your own custom bars (see the full default opts).

Most important non-visual opts used at startup/shutdown (defaults):
```lua
opts = {
  tracked_parent_dirs = {},
  tracked_dirs = {},
  exclude_subdirs_relative = {},
  exclude_dirs_absolute = {},
  sort_tracked_parent_dirs = false,
  differentiate_projects_by_folder_not_path = true,
  min_session_time = 15, -- in seconds
  extend_today_to_4am = true, -- work past midnight counts as the previous day until 4am
  track_days = {
    enable = true,
    optimize_storage_for_x_days = nil, -- Lazy optimize. If working on a project, at
    -- the end of the session, check if this one project needs its day data cleaned
    -- based on its `last_cleaned` (At most half the window past the x, capped at 60
    -- days). By default (`nil`) it retains all of the days. This is because, what it
    -- stores is so minimal that you would have to use it for like 100 years to notice a
    -- performance hit when writing. You can set it to for example 30, to just keep the last
    -- 30 days. Regardless, once per 6 months it clears each project's day data if
    -- optimize_storage_for_x_days is set (The `optimize_storage_for_x_days`
    -- optimization is lazy, so abandoned projects would otherwise never have their day
    -- data cleaned).
  },
  backup = {
    interval = 1296000, -- every 15 days
    cleanup_interval = 7776000, -- every 90 days
    cleanup_n_to_keep = 10,
  },
}
```

<details>

<summary>All of the default opts (big boy)</summary>

You can pass only what you want to change to `setup()`.

```lua
---@type chronicles.Options
{
  tracked_parent_dirs = {},
  tracked_dirs = {},
  exclude_subdirs_relative = {},
  exclude_dirs_absolute = {},
  -- set to true to sort by path length instead of requiring children before parents in tracked_parent_dirs
  sort_tracked_parent_dirs = false,
  -- project id is the folder name, not the path, so moving a project keeps its history
  differentiate_projects_by_folder_not_path = true,
  min_session_time = 15, -- in seconds, shorter sessions are discarded
  extend_today_to_4am = true, -- work past midnight counts as the previous day until 4am
  track_days = {
    enable = true,
    -- explained above
    optimize_storage_for_x_days = nil,
  },
  backup = {
    interval = 1296000, -- every 15 days
    cleanup_interval = 7776000, -- every 90 days
    cleanup_n_to_keep = 10,
  },
  -- relative paths resolve under stdpath('data')/dev-chronicles/, the log file under stdpath('log')
  storage_paths = {
    data_file = 'dev-chronicles.json',
    log_file = 'log.dev-chronicles.log',
    backup_dir = 'backup_dev-chronicles/',
  },
  dashboard = {
    bar_width = 9,
    bar_header_extends_by = 1,
    bar_footer_extends_by = 1,
    bar_spacing = 3,
    bar_reprs = {
      { body = { '▉' } },
    },
    -- the extra bar art below is appended only when the four values above stay default
    use_extra_default_dashboard_bar_reprs = true,
    dsh_days_today_force_precise_time = true, -- for today, shows precise times instead of rounded hours
    footer = {
      let_proj_names_extend_bars_by_one = true,
    },
    -- Defaults shared by all four sections below.
    -- Override per section, inside dashboard_days/months/years/all.
    -- {
    --   header = {
    --     period_indicator = {
    --       date_range = true,
    --       days_count = true,
    --       time_period_str = nil,
    --       time_period_str_singular = nil,
    --     },
    --     show_current_session_time = true,
    --     prettify = true,
    --     window_title = ' Dev Chronicles ',
    --     total_time = {
    --       as_hours_max = true,
    --       as_hours_min = true,
    --       round_hours_ge_x = 1,
    --       format_str = 'total time: %s',
    --     },
    --     project_global_time = {
    --       enable = true,
    --       show_only_if_differs = true,
    --       color_like_bars = true,
    --       as_hours_max = true,
    --       as_hours_min = true,
    --       round_hours_ge_x = 1,
    --       color = '#b2bec3',
    --     },
    --     top_projects = {
    --       enable = true,
    --       extra_space_between_bars = false,
    --       wide_bars = false,
    --       super_extra_duper_wide_bars = false,
    --       min_top_projects_len_to_show = 1,
    --     },
    --   },
    --   sorting = {
    --     enable = true,
    --     sort_by_last_worked_not_total_time = true,
    --     ascending = true,
    --   },
    --   n_by_default = 2,
    --   random_bars_coloring = false,
    --   bars_coloring_follows_sorting_in_order = true,
    --   min_proj_time_to_display_proj = 0,
    --   window_height = 0.8, -- fraction of the editor window
    --   window_width = 0.8,
    --   window_border = nil, -- falls back to 'rounded'
    --   bar_reprs = nil, -- falls back to the dashboard-level bar_reprs
    --   project_total_time = {
    --     as_hours_max = true,
    --     as_hours_min = true,
    --     round_hours_ge_x = 1,
    --     color_like_bars = true,
    --     color = nil,
    --   },
    -- },

    dashboard_days = {
      header = {
        window_title = ' Dev Chronicles Days ',
        period_indicator = { time_period_str = 'last %s days', time_period_str_singular = 'today' },
      },
      n_by_default = 30,
    },
    dashboard_months = {
      header = {
        window_title = ' Dev Chronicles Months ',
        top_projects = { wide_bars = true },
      },
      n_by_default = 2,
      window_border = { '╬', '═', '╬', '║', '╬', '═', '╬', '║' },
    },
    dashboard_years = {
      header = {
        window_title = ' Dev Chronicles Years ',
        top_projects = { super_extra_duper_wide_bars = true },
      },
      n_by_default = -1, -- previous year
      sorting = { sort_by_last_worked_not_total_time = false },
      window_border = { '╬', '═', '╬', '║', '╬', '═', '╬', '║' },
    },
    dashboard_all = {
      header = {
        window_title = ' Dev Chronicles All ',
        show_current_session_time = false,
        total_time = { format_str = 'global total time: %s' },
      },
      sorting = { sort_by_last_worked_not_total_time = false },
      window_height = 0.85,
      window_width = 0.99,
      window_border = { '╳', '━', '╳', '┃', '╳', '━', '╳', '┃' },
    },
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
        header = { ' ╔═══◎═══╗ ' },
        body = { '║       ║' },
        footer = { ' ╚═══◎═══╝ ' },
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

    -- Defaults shared by all four sections below.
    -- Override per section, inside timeline_days/months/years/all.
    -- {
    --   bar_width = 4,
    --   bar_spacing = 1,
    --   row_reprs = nil, -- falls back to the timeline-level row_reprs
    --   n_by_default = 30,
    --   window_height = 0.85, -- fraction of the editor window
    --   window_width = 0.99,
    --   random_proj_coloring = false,
    --   header = {
    --     total_time = {
    --       as_hours_max = true,
    --       as_hours_min = true,
    --       round_hours_ge_x = 1,
    --       format_str = 'total time: %s',
    --     },
    --     period_indicator = {
    --       date_range = true,
    --       days_count = true,
    --       time_period_str = 'last %s days',
    --       time_period_str_singular = 'today',
    --     },
    --     show_current_session_time = true,
    --     window_title = ' Dev Chronicles Timeline ',
    --     project_prefix = '  ',
    --   },
    --   segment_time_labels = {
    --     as_hours_max = true,
    --     as_hours_min = true,
    --     round_hours_ge_x = 1,
    --     color = nil,
    --     color_like_top_segment_project = true,
    --     hide_when_empty = false,
    --   },
    --   segment_numeric_labels = {
    --     enable = true,
    --     color = nil,
    --     color_like_top_segment_project = true,
    --     hide_when_empty = false,
    --   },
    --   segment_abbr_labels = {
    --     enable = true,
    --     color = nil,
    --     color_like_top_segment_project = true,
    --     hide_when_empty = false,
    --     locale = nil,
    --     date_abbrs = nil,
    --   },
    -- },

    timeline_days = {
      n_by_default = 30,
      window_width = 0.85,
      header = {
        window_title = ' Dev Chronicles Timeline Days ',
      },
      segment_abbr_labels = {
        date_abbrs = { 'su', 'mo', 'tu', 'we', 'th', 'fr', 'sa' }, -- weekday abbreviations, Sunday first
      },
    },
    timeline_months = {
      bar_width = 8,
      n_by_default = 12,
      header = {
        window_title = ' Dev Chronicles Timeline Months ',
        period_indicator = { time_period_str = 'last %s months', time_period_str_singular = 'this month' },
      },
    },
    timeline_years = {
      bar_width = 12,
      n_by_default = 2,
      header = {
        window_title = ' Dev Chronicles Timeline Years ',
        period_indicator = { time_period_str = 'last %s years', time_period_str_singular = 'this year' },
      },
      segment_abbr_labels = { enable = false },
    },
    timeline_all = {
      bar_width = 60,
      header = {
        window_title = ' Dev Chronicles Timeline All',
        show_current_session_time = false,
        total_time = { format_str = 'global total time: %s' },
      },
      segment_numeric_labels = { enable = false },
    },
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
  runtime_opts = {
    for_dev_state_override = nil, -- for development
    -- prebuilt { ['subdir/'] = true } map for exclude_subdirs_relative. Skips building it at startup
    parsed_exclude_subdirs_relative_map = nil,
  },
}
```

</details>


### Lua API

```lua
local chronicles = require('dev-chronicles')

chronicles.setup(opts)

chronicles.panel('Dashboard', 'Days')
chronicles.panel('Dashboard', 'Months', { start_offset = 3, end_offset = 1 })
chronicles.panel('Timeline', 'Days', { start_date = '01.06.2026' })
chronicles.panel('Timeline', 'All')
chronicles.panel('List')
```

Panel types: `'Dashboard'`, `'Timeline'`, `'List'`. Subtypes: `'Days'`, `'Months'`,
`'Years'`, `'All'`. The third argument takes `start_offset`, `end_offset`, `start_date`,
and `end_date`, which work like the period arguments of the command. When the lua api
receives both an offset and a date for one boundary, the date wins.

```lua
local session_base, session_active = chronicles.get_session_info()
-- `session_active` is `nil` when no session is being tracked.
chronicles.start_session()
chronicles.finish_session() -- writes the session and ends it
chronicles.abort_session() -- discards the session
chronicles.clean_projects_day_data()
```

### Support

Any support is appreciated including starring the repo and reporting issues.

The plugin is stable, but there is still quite a bit left to do.
