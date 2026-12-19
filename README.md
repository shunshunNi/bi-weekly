# bi-weekly

[![Gem Version](https://img.shields.io/gem/v/bi-weekly)](https://rubygems.org/gems/bi-weekly)
[![License](https://img.shields.io/github/license/shunshunNi/bi-weekly)](LICENSE)

Biweekly schedules for Ruby, literally.

## Install from source

```sh
gem build bi-weekly.gemspec
gem install ./bi-weekly-0.1.1.gem
```

## Ruby

```ruby
require "bi_weekly"

schedule = BiWeekly.biweekly(hour: 9, wday: :fri)
# => #<BiWeekly::Schedule 0 9 * * fri%2> or #<BiWeekly::Schedule 0 9 * * fri,mon>

schedule.next_time          # the next run after now
schedule.each.first(3)      # the next three runs
schedule.on?(Date.today)    # whether today is a run day

case Date.today
when schedule then DigestJob.perform_now
end
```

`biweekly` selects either every other week or twice a week. The choice is fixed for each time and weekday, so the same arguments give the same schedule across restarts.

Every other week is counted from Monday, 1970-01-05.

## With job schedulers

bi-weekly has no dependencies. `to_s` and `to_str` return a cron string such as `0 9 * * mon%2`. Solid Queue, sidekiq-cron and GoodJob parse cron with [Fugit](https://github.com/floraison/fugit#the-modulo-extension), so they accept this string.

```yaml
# config/recurring.yml (Solid Queue)
production:
  digest:
    class: DigestJob
    schedule: <%= BiWeekly.biweekly(hour: 9) %>
```

```ruby
# sidekiq-cron
Sidekiq::Cron::Job.create(name: "digest", class: "DigestJob",
                          cron: BiWeekly.biweekly(hour: 9).to_s)
```

Fugit counts every other week in its own way, so it may run one week apart from `next_time`. The system crontab does not understand `mon%2`.

## License

[MIT](LICENSE)
