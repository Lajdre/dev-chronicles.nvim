local M = {}

---@return chronicles.ChroniclesData, integer mock_now
function M.get_sample_chronicles_data()
  local time_days = require('dev-chronicles.core.time.days')
  local mock_now = 1761876000 -- 31.10.2025 02:00:00 UTC

  local sample_data = {
    global_time = 811700,
    tracking_start = time_days.convert_day_str_to_timestamp('02.06.2025'),
    last_data_write = mock_now,
    schema_version = 1,
    projects = {
      ffmpeg = {
        total_time = 113700,
        by_year = {
          ['2025'] = {
            by_month = {
              ['06.2025'] = 12400,
              ['07.2025'] = 15800,
              ['08.2025'] = 6300,
              ['09.2025'] = 21500,
              ['10.2025'] = 57700,
            },
            total_time = 113700,
          },
        },
        by_day = {
          ['30.10.2025'] = 5400,
          ['29.10.2025'] = 7200,
          ['24.10.2025'] = 8100,
          ['22.10.2025'] = 5900,
          ['19.10.2025'] = 7800,
          ['16.10.2025'] = 6200,
          ['11.10.2025'] = 7400,
          ['06.10.2025'] = 5500,
          ['02.10.2025'] = 4200,
        },
        first_worked = time_days.convert_day_str_to_timestamp('05.06.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('31.10.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('30.10.2025', true),
        last_cleaned = time_days.convert_day_str_to_timestamp('30.10.2025'),
        color = 'E9842C',
      },
      xla = {
        total_time = 63200,
        by_year = {
          ['2025'] = {
            by_month = {
              ['06.2025'] = 2100,
              ['07.2025'] = 3400,
              ['08.2025'] = 1500,
              ['09.2025'] = 9500,
              ['10.2025'] = 46700,
            },
            total_time = 63200,
          },
        },
        by_day = {
          ['29.10.2025'] = 3600,
          ['27.10.2025'] = 4200,
          ['23.10.2025'] = 6100,
          ['20.10.2025'] = 4500,
          ['17.10.2025'] = 3800,
          ['14.10.2025'] = 4800,
          ['12.10.2025'] = 3300,
          ['08.10.2025'] = 5400,
          ['05.10.2025'] = 4100,
          ['03.10.2025'] = 3700,
          ['01.10.2025'] = 3200,
        },
        first_worked = time_days.convert_day_str_to_timestamp('12.06.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('29.10.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('29.10.2025'),
        last_cleaned = time_days.convert_day_str_to_timestamp('29.10.2025'),
        color = '67AB6F',
      },
      ratty = {
        total_time = 189200,
        by_year = {
          ['2025'] = {
            by_month = {
              ['06.2025'] = 32700,
              ['07.2025'] = 49800,
              ['08.2025'] = 14600,
              ['09.2025'] = 16700,
              ['10.2025'] = 75400,
            },
            total_time = 189200,
          },
        },
        by_day = {
          ['30.10.2025'] = 7200,
          ['27.10.2025'] = 6800,
          ['24.10.2025'] = 9000,
          ['21.10.2025'] = 7500,
          ['18.10.2025'] = 8200,
          ['15.10.2025'] = 6900,
          ['10.10.2025'] = 7800,
          ['07.10.2025'] = 8400,
          ['03.10.2025'] = 7100,
          ['01.10.2025'] = 6500,
        },
        first_worked = time_days.convert_day_str_to_timestamp('02.06.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('30.10.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('30.10.2025'),
        last_cleaned = time_days.convert_day_str_to_timestamp('30.10.2025'),
        color = 'C74F6D',
      },
      mpv = {
        total_time = 75200,
        by_year = {
          ['2025'] = {
            by_month = {
              ['06.2025'] = 9200,
              ['07.2025'] = 8700,
              ['08.2025'] = 3800,
              ['09.2025'] = 11900,
              ['10.2025'] = 41600,
            },
            total_time = 75200,
          },
        },
        by_day = {
          ['28.10.2025'] = 4500,
          ['21.10.2025'] = 1000,
          ['18.10.2025'] = 5900,
          ['16.10.2025'] = 6300,
          ['14.10.2025'] = 4700,
          ['11.10.2025'] = 5100,
          ['07.10.2025'] = 4900,
          ['04.10.2025'] = 5400,
          ['02.10.2025'] = 3800,
        },
        first_worked = time_days.convert_day_str_to_timestamp('09.06.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('28.10.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('28.10.2025'),
        last_cleaned = time_days.convert_day_str_to_timestamp('27.10.2025'),
        color = '2e77c1',
      },
      zellij = {
        total_time = 62200,
        by_year = {
          ['2025'] = {
            by_month = {
              ['06.2025'] = 5300,
              ['07.2025'] = 11200,
              ['08.2025'] = 2400,
              ['09.2025'] = 9900,
              ['10.2025'] = 33400,
            },
            total_time = 62200,
          },
        },
        by_day = {
          ['30.10.2025'] = 3300,
          ['26.10.2025'] = 3700,
          ['22.10.2025'] = 4100,
          ['19.10.2025'] = 3500,
          ['15.10.2025'] = 3900,
          ['11.10.2025'] = 4300,
          ['08.10.2025'] = 3200,
          ['04.10.2025'] = 3800,
          ['01.10.2025'] = 3600,
        },
        first_worked = time_days.convert_day_str_to_timestamp('16.06.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('30.10.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('30.10.2025'),
        last_cleaned = time_days.convert_day_str_to_timestamp('29.10.2025'),
        color = '9973f8',
      },
      jujitsu = {
        total_time = 38200,
        by_year = {
          ['2025'] = {
            by_month = {
              ['06.2025'] = 3800,
              ['07.2025'] = 5900,
              ['08.2025'] = 1900,
              ['09.2025'] = 8000,
              ['10.2025'] = 18600,
            },
            total_time = 38200,
          },
        },
        by_day = {
          ['27.10.2025'] = 2700,
          ['23.10.2025'] = 3200,
          ['17.10.2025'] = 2900,
          ['12.10.2025'] = 3400,
          ['05.10.2025'] = 3100,
          ['02.10.2025'] = 3300,
        },
        first_worked = time_days.convert_day_str_to_timestamp('21.06.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('27.10.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('27.10.2025'),
        last_cleaned = time_days.convert_day_str_to_timestamp('26.10.2025'),
        color = 'b09e5e',
      },
      graphene_os = {
        total_time = 103500,
        by_year = {
          ['2025'] = {
            by_month = {
              ['06.2025'] = 68400,
              ['07.2025'] = 35100,
            },
            total_time = 103500,
          },
        },
        by_day = {},
        first_worked = time_days.convert_day_str_to_timestamp('03.06.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('28.07.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('28.07.2025'),
        last_cleaned = time_days.convert_day_str_to_timestamp('26.10.2025'),
        color = 'a4e635',
      },
      temple_os = {
        total_time = 28300,
        by_year = {
          ['2025'] = {
            by_month = {
              ['06.2025'] = 28300,
            },
            total_time = 28300,
          },
        },
        by_day = {},
        first_worked = time_days.convert_day_str_to_timestamp('18.06.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('24.06.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('24.06.2025'),
        last_cleaned = time_days.convert_day_str_to_timestamp('26.10.2025'),
        color = '2dd4bf',
      },
      apollo_11 = {
        total_time = 49500,
        by_year = {
          ['2025'] = {
            by_month = {
              ['09.2025'] = 49500,
            },
            total_time = 49500,
          },
        },
        by_day = {},
        first_worked = time_days.convert_day_str_to_timestamp('04.09.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('30.09.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('30.09.2025'),
        last_cleaned = time_days.convert_day_str_to_timestamp('26.10.2025'),
        color = 'f9ca24',
      },
      openpilot = {
        total_time = 27500,
        by_year = {
          ['2025'] = {
            by_month = {
              ['09.2025'] = 27500,
            },
            total_time = 27500,
          },
        },
        by_day = {},
        first_worked = time_days.convert_day_str_to_timestamp('05.09.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('28.09.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('28.09.2025'),
        last_cleaned = time_days.convert_day_str_to_timestamp('26.10.2025'),
        color = '8b008b',
      },
      yazi = {
        total_time = 42700,
        by_year = {
          ['2025'] = {
            by_month = {
              ['09.2025'] = 42700,
            },
            total_time = 42700,
          },
        },
        by_day = {},
        first_worked = time_days.convert_day_str_to_timestamp('06.09.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('25.09.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('25.09.2025'),
        last_cleaned = time_days.convert_day_str_to_timestamp('26.09.2025'),
        color = '00d9ff',
      },
      hydra = {
        total_time = 18500,
        by_year = {
          ['2025'] = {
            by_month = {
              ['09.2025'] = 18500,
            },
            total_time = 18500,
          },
        },
        by_day = {},
        first_worked = time_days.convert_day_str_to_timestamp('05.09.2025'),
        last_worked = time_days.convert_day_str_to_timestamp('26.09.2025'),
        last_worked_canonical = time_days.convert_day_str_to_timestamp('26.09.2025'),
        last_cleaned = time_days.convert_day_str_to_timestamp('26.09.2025'),
        color = '9d5900',
      },
    },
  }

  return sample_data, mock_now
end

return M
