local stub = require('luassert.stub')

describe('config.setup', function()
  ---@type string[]
  local notified

  local function fresh()
    for k in pairs(package.loaded) do
      if k:match('^dev%-chronicles') then
        package.loaded[k] = nil
      end
    end
  end

  it('fails setup on a broken startup config without recursing', function()
    fresh()
    notified = {}
    local config = require('dev-chronicles.config')
    local storage_paths = require('dev-chronicles.utils.storage_paths')
    local re_entries = 0
    stub(vim, 'notify', function(msg)
      table.insert(notified, msg)
    end)
    stub(storage_paths, 'get_log_file', function()
      re_entries = re_entries + 1
      config.get_startup_opts()
      return '/tmp/dev-chronicles-tmp-spec.log'
    end)

    assert.error_matches(function()
      config.setup({ tracked_dirs = 'projects', min_session_time = '15' }) ---@diagnostic disable-line: missing-fields, assign-type-mismatch
    end, 'Failed to parse the startup config')

    assert.equal(3, re_entries)
    assert.equal(3, #notified)
    assert.matches('tracked_dirs', notified[1])
    assert.is_nil(vim.api.nvim_get_commands()['DevChronicles'])

    -- after the failed setup the session runs on defaults, quietly
    local startup_opts = config.get_startup_opts()
    assert.equal(15, startup_opts.min_session_time)
    assert.equal(3, #notified)
  end)

  it('bans a second setup()', function()
    fresh()
    local config = require('dev-chronicles.config')
    local storage_paths = require('dev-chronicles.utils.storage_paths')
    stub(storage_paths, 'get_log_file', function()
      return '/tmp/dev-chronicles-tmp-spec.log'
    end)
    config.setup()

    assert.error_matches(function()
      config.setup()
    end, 'can only be called once')
  end)
end)
