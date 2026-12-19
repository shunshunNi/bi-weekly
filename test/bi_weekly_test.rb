# frozen_string_literal: true

require "minitest/autorun"
require "bi_weekly"

class BiWeeklyTest < Minitest::Test
  # Sunday
  FROM = Time.new(2026, 12, 20, 12, 0, 0, "+09:00")

  def test_biweekly_is_fixed_for_each_time_and_weekday
    assert_equal "0 9 * * fri%2", BiWeekly.biweekly(hour: 9, wday: :fri).to_s
    assert_equal "0 0 * * fri,mon", BiWeekly.biweekly(wday: :fri).to_s
  end

  def test_wday_accepts_names_and_numbers
    expected = BiWeekly.biweekly(wday: :fri).to_s

    assert_equal expected, BiWeekly.biweekly(wday: "Friday").to_s
    assert_equal expected, BiWeekly.biweekly(wday: 5).to_s
  end

  def test_to_s
    schedule = BiWeekly::Schedule.new(wdays: [5], interval: 2, hour: 9, minute: 30)

    assert_equal "30 9 * * fri%2", schedule.to_s
  end

  def test_each_counts_every_other_week_from_epoch
    times = BiWeekly::Schedule.new(wdays: [5], interval: 2, hour: 9).each(FROM).first(3)

    assert_equal [
      Time.new(2026, 12, 25, 9, 0, 0, "+09:00"),
      Time.new(2027, 1, 8, 9, 0, 0, "+09:00"),
      Time.new(2027, 1, 22, 9, 0, 0, "+09:00")
    ], times
  end

  def test_each_for_twice_a_week
    times = BiWeekly::Schedule.new(wdays: [1, 4], hour: 9).each(FROM).first(3)

    assert_equal [21, 24, 28], times.map(&:day)
  end

  def test_next_time_excludes_the_given_time
    schedule = BiWeekly::Schedule.new(wdays: [1])
    from = Time.new(2026, 12, 21, 0, 0, 0, "+09:00")

    assert_equal Time.new(2026, 12, 28, 0, 0, 0, "+09:00"), schedule.next_time(from)
  end

  def test_next_time_keeps_the_utc_offset
    assert_equal 0, BiWeekly::Schedule.new(wdays: [1]).next_time(Time.utc(2026, 12, 20)).utc_offset
  end

  def test_on_checks_the_date_only
    schedule = BiWeekly::Schedule.new(wdays: [1], interval: 2, hour: 9)

    assert schedule.on?(Date.new(2026, 12, 21))
    refute schedule.on?(Date.new(2026, 12, 28))
    refute schedule.on?(Date.new(2026, 12, 22))
    assert schedule.on?(Time.new(2026, 12, 21, 23, 59, 0))
    assert schedule === Date.new(2026, 12, 21)
  end

  def test_converts_to_string_implicitly
    assert_equal "schedule: 0 0 * * mon", "schedule: " + BiWeekly::Schedule.new(wdays: [1])
  end

  def test_invalid_arguments
    assert_raises(ArgumentError) { BiWeekly.biweekly(hour: 24) }
    assert_raises(ArgumentError) { BiWeekly.biweekly(minute: 60) }
    assert_raises(ArgumentError) { BiWeekly.biweekly(wday: :xyz) }
    assert_raises(ArgumentError) { BiWeekly.biweekly(wday: 7) }
    assert_raises(ArgumentError) { BiWeekly::Schedule.new(wdays: [:mon]) }
    assert_raises(ArgumentError) { BiWeekly::Schedule.new(wdays: [1], interval: 0) }
  end
end
