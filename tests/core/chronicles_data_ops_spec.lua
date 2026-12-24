local chronicles_data_ops = require('dev-chronicles.core.chronicles_data_ops')

local NOW_TS = 1767268800 -- 2026-01-01 12:00:00 UTC.
local DAY = 86400

describe('core.chronicles_data_ops.update_chronicles_data_with_session_data', function()
  ---@param last_cleaned integer
  ---@return chronicles.ChroniclesData.ProjectData
  local function make_project(last_cleaned)
    return {
      total_time = 100,
      by_year = { ['2020'] = { by_month = { ['01.2020'] = 100 }, total_time = 100 } },
      by_day = { ['01.01.2020'] = 100 },
      first_worked = NOW_TS - 100 * DAY,
      last_worked = NOW_TS - 100 * DAY,
      last_worked_canonical = NOW_TS - 100 * DAY,
      last_cleaned = last_cleaned,
    }
  end

  ---@param last_global_clean integer
  local function new_fixture(last_global_clean)
    ---@type chronicles.ChroniclesData
    local data = {
      global_time = 100,
      tracking_start = NOW_TS - 100 * DAY,
      last_data_write = NOW_TS - DAY,
      last_backup = NOW_TS - DAY,
      last_global_clean = last_global_clean,
      schema_version = 1,
      projects = {
        ['proj'] = make_project(NOW_TS - 31 * DAY),
      },
    }

    ---@type chronicles.SessionBase
    local session_base = {
      canonical_ts = NOW_TS,
      canonical_today_str = os.date('%d.%m.%Y', NOW_TS), ---@diagnostic disable-line: assign-type-mismatch
      canonical_month_str = os.date('%m.%Y', NOW_TS), ---@diagnostic disable-line:  assign-type-mismatch
      canonical_year_str = os.date('%Y', NOW_TS), ---@diagnostic disable-line: assign-type-mismatch
      now_ts = NOW_TS,
    }

    ---@type chronicles.SessionActive
    local session_active = {
      project_id = 'proj',
      project_name = 'proj',
      session_time = 60,
    }

    return {
      data = data,
      session_base = session_base,
      session_active = session_active,
      today_str = session_base.canonical_today_str,
    }
  end

  local function update(f, track_days)
    chronicles_data_ops.update_chronicles_data_with_session_data(
      f.data,
      f.session_active,
      f.session_base,
      track_days,
      true
    )
  end

  it('does not prune old day data when optimize_storage_for_x_days is nil', function()
    local f = new_fixture(NOW_TS)

    update(f, { enable = true })

    assert.are.equal(100, f.data.projects['proj'].by_day['01.01.2020'])
    assert.are.equal(60, f.data.projects['proj'].by_day[f.today_str])
  end)

  it('prunes day data older than optimize_storage_for_x_days', function()
    local f = new_fixture(NOW_TS)

    update(f, { enable = true, optimize_storage_for_x_days = 30 })

    assert.is_nil(f.data.projects['proj'].by_day['01.01.2020'])
    assert.are.equal(60, f.data.projects['proj'].by_day[f.today_str])
  end)

  it('lazy cleanup prunes only the current project and skips the global cleanup', function()
    local f = new_fixture(NOW_TS)
    f.data.projects['abandoned'] = make_project(NOW_TS - 40 * DAY)

    update(f, { enable = true, optimize_storage_for_x_days = 30 })

    assert.is_nil(f.data.projects['proj'].by_day['01.01.2020'])
    assert.are.equal(100, f.data.projects['abandoned'].by_day['01.01.2020'])
    assert.are.equal(NOW_TS, f.data.last_global_clean)
  end)

  it('global cleanup sweeps due projects, skips recently cleaned ones', function()
    -- 200 days - past the 6 months global interval
    local f = new_fixture(NOW_TS - 200 * DAY)
    -- current project cleaned 10 days ago: not due at window 30, should be skipped
    f.data.projects['proj'].last_cleaned = NOW_TS - 10 * DAY
    f.data.projects['abandoned'] = make_project(NOW_TS - 40 * DAY)

    update(f, { enable = true, optimize_storage_for_x_days = 30 })

    assert.are.equal(100, f.data.projects['proj'].by_day['01.01.2020'])
    assert.are.equal(60, f.data.projects['proj'].by_day[f.today_str])
    assert.is_nil(f.data.projects['abandoned'].by_day['01.01.2020'])
    assert.are.equal(NOW_TS, f.data.last_global_clean)
  end)
end)
