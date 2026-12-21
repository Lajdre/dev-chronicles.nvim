local stub = require('luassert.stub')
local notify = require('dev-chronicles.utils.notify')
local panels = require('dev-chronicles.panels')

describe('panels _validate_panel_subtype_args', function()
  local fatal_stub

  before_each(function()
    fatal_stub = stub(notify, 'fatal', function(msg)
      error(msg, 2)
    end)
  end)

  after_each(function()
    fatal_stub:revert()
  end)

  it('accepts nil', function()
    assert.no_error(function()
      panels._validate_panel_subtype_arg_types(nil)
    end)
  end)

  it('accepts the four known fields with correct types', function()
    assert.no_error(function()
      panels._validate_panel_subtype_arg_types({
        start_offset = 0,
        end_offset = 6,
        start_date = '01.06.2026',
        end_date = '15.06.2026',
      })
    end)
  end)

  it('throws when args itself is not a table', function()
    assert.error(function()
      panels._validate_panel_subtype_arg_types('days') ---@diagnostic disable-line: param-type-mismatch
    end)
  end)

  it('throws on an unknown field', function()
    assert.error(function()
      panels._validate_panel_subtype_arg_types({ start_ofset = 5 })
    end)
  end)

  it('throws on a wrong field type', function()
    assert.error(function()
      panels._validate_panel_subtype_arg_types({ start_offset = '5' }) ---@diagnostic disable-line: assign-type-mismatch
    end)
  end)
end)
