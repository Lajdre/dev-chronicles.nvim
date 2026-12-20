local stub = require('luassert.stub')

describe('config.checks', function()
  local checks = require('dev-chronicles.config.checks')
  local config = require('dev-chronicles.config')
  local storage_paths = require('dev-chronicles.utils.storage_paths')

  ---@type string[]
  local notified

  before_each(function()
    notified = {}
    stub(vim, 'notify', function(msg)
      table.insert(notified, msg)
    end)
    stub(storage_paths, 'get_log_file', function()
      return '/tmp/dev-chronicles-tmp-spec.log'
    end)
  end)

  it('reports every panel violation once and fails once', function()
    local opts = vim.deepcopy(config.get_default_opts())
    opts.dashboard.bar_spacing = 'wide'
    opts.dashboard.bar_reprs = {}
    opts.dashboard.dashboard_months.n_by_default = 0
    opts.timeline.row_reprs = {}

    assert.error_matches(function()
      checks.check_panel_opts(opts)
    end, 'Failed to parse the panel config')

    assert.equal(5, #notified)
    assert.matches('bar_reprs', notified[1])
    assert.matches('bar_spacing', notified[2])
    assert.matches('dashboard_months', notified[3])
    assert.matches('row_reprs', notified[4])
    assert.matches('Failed to parse the panel config', notified[5])
  end)

  it('clamps n_by_default with a warning and stays valid', function()
    local opts = vim.deepcopy(config.get_default_opts())
    opts.track_days.optimize_storage_for_x_days = 5

    checks.check_panel_opts(opts)

    assert.equal(5, opts.dashboard.dashboard_days.n_by_default)
    assert.equal(1, #notified)
  end)

  it('skips checks inside a broken group', function()
    local opts = vim.deepcopy(config.get_startup_opts())
    opts.track_days = false

    assert.error_matches(function()
      checks.check_startup_opts(opts)
    end, 'Failed to parse the startup config')

    assert.equal(2, #notified)
    assert.matches('track_days', notified[1])
  end)

  it('validates optional fields only when present', function()
    local opts = vim.deepcopy(config.get_startup_opts())
    opts.backup.interval = nil

    checks.check_startup_opts(opts)

    assert.equal(0, #notified)

    opts.backup.interval = 'weekly'

    assert.error_matches(function()
      checks.check_startup_opts(opts)
    end, 'Failed to parse the startup config')

    assert.equal(2, #notified)
    assert.matches('backup%.interval', notified[1])
  end)
end)
