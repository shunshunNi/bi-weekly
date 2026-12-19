# frozen_string_literal: true

require "date"
require "zlib"

module BiWeekly
  WDAYS = %w[sun mon tue wed thu fri sat].freeze
  # Weeks are counted from this Monday to decide "every other week".
  EPOCH = Date.new(1970, 1, 5)

  class Schedule
    attr_reader :wdays, :interval, :hour, :minute

    def initialize(wdays:, interval: 1, hour: 0, minute: 0)
      unless wdays.all? { |wday| wday.is_a?(Integer) && (0..6).cover?(wday) }
        raise ArgumentError, "wdays must be integers from 0 to 6"
      end
      unless interval.is_a?(Integer) && interval.positive?
        raise ArgumentError, "interval must be a positive number of weeks"
      end
      unless hour.is_a?(Integer) && (0..23).cover?(hour)
        raise ArgumentError, "hour must be an integer from 0 to 23"
      end
      unless minute.is_a?(Integer) && (0..59).cover?(minute)
        raise ArgumentError, "minute must be an integer from 0 to 59"
      end

      @wdays = wdays.dup.freeze
      @interval = interval
      @hour = hour
      @minute = minute
      freeze
    end

    def on?(date)
      date = date.to_date
      wdays.include?(date.wday) && ((date - EPOCH).to_i / 7 % interval).zero?
    end
    alias === on?

    def next_time(from = Time.now)
      each(from).first
    end

    def each(from = Time.now)
      return enum_for(:each, from) unless block_given?

      date = from.to_date
      loop do
        if on?(date)
          time = Time.new(date.year, date.month, date.day, hour, minute, 0, from.utc_offset)
          yield time if time > from
        end
        date += 1
      end
    end

    def to_s
      days = wdays.map { |wday| interval == 1 ? WDAYS[wday] : "#{WDAYS[wday]}%#{interval}" }
      "#{minute} #{hour} * * #{days.join(",")}"
    end
    alias to_str to_s

    def inspect
      "#<#{self.class} #{self}>"
    end
  end

  class << self
    def biweekly(hour: 0, minute: 0, wday: :mon)
      first = wday_index(wday)
      random = Random.new(Zlib.crc32([first, hour, minute].join(",")))

      if random.rand(2).zero?
        Schedule.new(wdays: [first], interval: 2, hour: hour, minute: minute)
      else
        Schedule.new(wdays: [first, (first + 3) % 7], hour: hour, minute: minute)
      end
    end

    private

    def wday_index(wday)
      index = wday.is_a?(Integer) ? wday : WDAYS.index(wday.to_s.downcase[0, 3])
      unless index && (0..6).cover?(index)
        raise ArgumentError, "wday must be 0 to 6 or a day name such as :mon"
      end

      index
    end
  end
end
