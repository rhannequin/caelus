# frozen_string_literal: true

class YearlyElevation
  include ObserverLocalTime

  ElevationPoint = Struct.new(:yday, :date, :elevation)

  def initialize(year:, body:, observer:, samples: 365)
    @year = year
    @body = body
    @observer = observer
    @samples = samples
  end

  def data
    @data ||= begin
      data_points = []

      (0...@samples).each do |day_offset|
        date = start_date + day_offset.days
        transit_time = transit_times[day_offset]
        elevation = elevation_at(transit_time)

        data_points << ElevationPoint.new(
          day_offset + 1,
          date,
          elevation
        )
      end

      data_points
    end
  end

  def minimum
    @minimum ||= data.min_by(&:elevation)
  end

  def maximum
    @maximum ||= data.max_by(&:elevation)
  end

  def current(time)
    current_day_of_year = time.yday
    data.find { |point| point.yday == current_day_of_year } ||
      data.first
  end

  private

  def start_date
    Date.new(@year, 1, 1)
  end

  def end_date
    start_date + @samples
  end

  def transit_times
    @transit_times ||= begin
      sky = SPK.sky_for(Time.utc(@year, 1, 1))
      sky
        .over(@observer)
        .transits(sky.public_send(@body.key))
        .between(
          local_midnight(start_date, @observer),
          local_midnight(end_date, @observer)
        )
        .map { |instant| instant.to_time.round }
    end
  end

  def elevation_at(time)
    elevation = @body.new(observer: @observer, time: time).altitude

    elevation.positive? ? elevation : Astronoby::Angle.zero
  end
end
