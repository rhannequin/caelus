# frozen_string_literal: true

class Twilights
  def self.on(date, observer:, sky:)
    new(
      sky
        .over(observer)
        .twilights
        .on(date, utc_offset: observer.utc_offset || 0)
    )
  end

  def initialize(crossings)
    @crossings = crossings
  end

  %i[civil nautical astronomical].each do |kind|
    define_method(:"morning_#{kind}_twilight_time") { time_of(kind, :rising) }
    define_method(:"evening_#{kind}_twilight_time") { time_of(kind, :setting) }
  end

  private

  def time_of(kind, direction)
    @crossings
      .find { |crossing| crossing.kind == kind && crossing.direction == direction }
      &.instant
      &.to_time
      &.round
  end
end
