# frozen_string_literal: true

class SunController < ApplicationController
  def show
    @sun = Sun.new(observer: @observer, time: @time)
    @yesterday_sun = Sun.new(observer: @observer, time: @time - 1.day)
    @yearly_elevation = YearlyElevation.new(
      year: @time.year,
      body: Sun,
      observer: @observer,
      samples: Date.gregorian_leap?(@time.year) ? 366 : 365
    )
    @twilight_event = Rails.cache.fetch(
      "sun_twilight_event/#{observer_daily_cache_key}",
      expires_at: observer_end_of_day
    ) do
      Twilights.on(@time.to_date, observer: @observer, sky: sky)
    end

    @next_perihelion = Rails.cache.fetch(
      "sun_next_perihelion/#{observer_daily_cache_key}",
      expires_at: observer_end_of_day
    ) do
      SPK.sky_for(@time).earth.perihelia.from(@time).first
    end

    @next_aphelion = Rails.cache.fetch(
      "sun_next_aphelion/#{observer_daily_cache_key}",
      expires_at: observer_end_of_day
    ) do
      SPK.sky_for(@time).earth.aphelia.from(@time).first
    end
    @upcoming_seasons = UpcomingSeasons.new(time: @time)
    @golden_blue_hour_calculator = GoldenBlueHourCalculator.new(
      observer: @observer,
      date: @time.to_date
    )
    @zodiac_sign = ZodiacSign.for_date(@time.to_date)
    @sub_solar_observer = SubSolarObserver.from_sun(@sun)

    track_page_view("sun")
  end
end
