# frozen_string_literal: true

class GoldenBlueHourCalculator
  GOLDEN_HOUR_ALTITUDE = Astronoby::Altitude.true(degrees: 6)
  BLUE_HOUR_ALTITUDES = [
    Astronoby::Altitude.true(degrees: -4),
    Astronoby::Altitude.true(degrees: -6)
  ].freeze

  def initialize(observer:, date:)
    @observer = observer
    @date = date
  end

  def morning_golden_hour
    [
      sun.rts.rising_time,
      crossing_time(GOLDEN_HOUR_ALTITUDE, :rising)
    ]
  end

  def evening_golden_hour
    [
      crossing_time(GOLDEN_HOUR_ALTITUDE, :setting),
      sun.rts.setting_time
    ]
  end

  def morning_blue_hour
    [
      crossing_time(BLUE_HOUR_ALTITUDES.second, :rising),
      crossing_time(BLUE_HOUR_ALTITUDES.first, :rising)
    ]
  end

  def evening_blue_hour
    [
      crossing_time(BLUE_HOUR_ALTITUDES.first, :setting),
      crossing_time(BLUE_HOUR_ALTITUDES.second, :setting)
    ]
  end

  private

  def sun
    @sun ||= Sun.new(
      observer: @observer,
      time: @date.to_time
    )
  end

  def crossing_time(altitude, direction)
    sky
      .over(@observer)
      .crossings(sky.sun, altitude)
      .on(@date, utc_offset: @observer.time_zone.formatted_offset)
      .find { |crossing| crossing.direction == direction }
      &.instant
      &.to_time
      &.round
  end

  def sky
    SPK.sky_for(@date.to_time)
  end
end
