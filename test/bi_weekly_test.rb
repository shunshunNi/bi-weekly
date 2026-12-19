# frozen_string_literal: true

require "minitest/autorun"
require "open3"
require "bi_weekly"

class BiWeeklyTest < Minitest::Test
  # Sunday
  FROM = Time.new(2026, 12, 20, 12, 0, 0, "+09:00")

  def test_weekly_to_s
    assert_equal "0 0 * * mon", BiWeekly.weekly.to_s
    assert_equal "30 9 * * fri%2", BiWeekly.weekly(2, hour: 9, minute: 30, wday: :fri).to_s
  end

  def test_wday_accepts_names_and_numbers
    assert_equal "0 0 * * fri", BiWeekly.weekly(wday: "Friday").to_s
    assert_equal "0 0 * * fri", BiWeekly.weekly(wday: 5).to_s
  end

  def test_biweekly_is_fixed_for_each_name
    assert_equal "0 9 * * mon,thu", BiWeekly.biweekly(:digest, hour: 9).to_s
    assert_equal "0 9 * * mon%2", BiWeekly.biweekly(:report, hour: 9).to_s
    assert_equal BiWeekly.biweekly("digest").to_s, BiWeekly.biweekly(:digest).to_s
  end

  def test_biweekly_twice_a_week_wraps_around_the_week
    assert_equal "0 0 * * fri,mon", BiWeekly.biweekly(:digest, wday: :fri).to_s
  end

  def test_biweekly_without_name_draws_either_rule
    assert_includes ["0 0 * * mon%2", "0 0 * * mon,thu"], BiWeekly.biweekly.to_s
  end

  def test_each_counts_every_other_week_from_epoch
    times = BiWeekly.weekly(2, hour: 9, wday: :fri).each(FROM).first(3)

    assert_equal [
      Time.new(2026, 12, 25, 9, 0, 0, "+09:00"),
      Time.new(2027, 1, 8, 9, 0, 0, "+09:00"),
      Time.new(2027, 1, 22, 9, 0, 0, "+09:00")
    ], times
  end

  def test_each_for_twice_a_week
    times = BiWeekly.biweekly(:digest, hour: 9).each(FROM).first(3)

    assert_equal [21, 24, 28], times.map(&:day)
  end

  def test_next_time_excludes_the_given_time
    from = Time.new(2026, 12, 21, 0, 0, 0, "+09:00")

    assert_equal Time.new(2026, 12, 28, 0, 0, 0, "+09:00"), BiWeekly.weekly.next_time(from)
  end

  def test_next_time_keeps_the_utc_offset
    assert_equal 0, BiWeekly.weekly.next_time(Time.utc(2026, 12, 20)).utc_offset
  end

  def test_match
    schedule = BiWeekly.weekly(2, hour: 9)

    assert schedule.match?(Time.new(2026, 12, 21, 9, 0, 0))
    refute schedule.match?(Time.new(2026, 12, 28, 9, 0, 0))
    refute schedule.match?(Time.new(2026, 12, 21, 9, 1, 0))
    assert schedule === Time.new(2026, 12, 21, 9, 0, 0)
  end

  def test_converts_to_string_implicitly
    assert_equal "schedule: 0 0 * * mon", "schedule: " + BiWeekly.weekly
  end

  def test_invalid_arguments
    assert_raises(ArgumentError) { BiWeekly.weekly(0) }
    assert_raises(ArgumentError) { BiWeekly.weekly(hour: 24) }
    assert_raises(ArgumentError) { BiWeekly.weekly(minute: 60) }
    assert_raises(ArgumentError) { BiWeekly.weekly(wday: :xyz) }
    assert_raises(ArgumentError) { BiWeekly.weekly(wday: 7) }
  end

  def test_command_line
    exe = File.expand_path("../exe/bi-weekly", __dir__)
    lib = File.expand_path("../lib", __dir__)
    out, status = Open3.capture2("ruby", "-I", lib, exe, "digest", "--hour", "9", "--wday", "fri")

    assert status.success?
    assert_equal "0 9 * * fri,mon\n", out
  end
end
