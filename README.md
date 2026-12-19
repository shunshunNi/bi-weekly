# bi-weekly

Weekly and biweekly cron schedules for Ruby.

## Install from source

```sh
gem build bi-weekly.gemspec
gem install ./bi-weekly-0.1.0.gem
```

## Command line

```console
$ bi-weekly digest --hour 9 --wday fri
0 9 * * fri,mon
```

## Ruby

```ruby
require "bi_weekly"

schedule = BiWeekly.biweekly(:digest, hour: 9)
# => #<BiWeekly::Schedule 0 9 * * mon%2> or #<BiWeekly::Schedule 0 9 * * mon,thu>

schedule.next_time          # the next run after now
schedule.each.first(3)      # the next three runs
schedule.match?(Time.now)   # whether now is a run time

case Time.now
when schedule then DigestJob.perform_now
end

BiWeekly.weekly                  # every Monday
BiWeekly.weekly(2, wday: :fri)   # every other Friday
```

`biweekly` selects either every other week or twice a week. The choice is fixed for each name, so the same name gives the same schedule across restarts. Without a name, it is drawn every time.

Every other week is counted from Monday, 1970-01-05.

## With job schedulers

bi-weekly has no dependencies. A schedule converts to a cron string with `to_s` or `to_str`, which schedulers parsing cron with [Fugit](https://github.com/floraison/fugit#the-modulo-extension), such as Solid Queue, sidekiq-cron and GoodJob, understand.

```yaml
# config/recurring.yml (Solid Queue)
production:
  digest:
    class: DigestJob
    schedule: <%= BiWeekly.biweekly(:digest, hour: 9) %>
```

```ruby
# sidekiq-cron
Sidekiq::Cron::Job.create(name: "digest", class: "DigestJob",
                          cron: BiWeekly.biweekly(:digest, hour: 9).to_s)
```

Fugit counts every other week in its own way, so it may run one week apart from `next_time`. The system crontab does not understand `mon%2`.

## License

[MIT](LICENSE)
