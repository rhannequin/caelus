# frozen_string_literal: true

class LunarEclipseContact
  attr_reader :key, :instant, :geometry

  def initialize(key:, instant:, geometry:, observer:)
    @key = key
    @instant = instant
    @geometry = geometry
    @observer = observer
  end

  def time
    @time ||= @instant.to_time
  end

  delegate :position_angle, to: :@geometry
  delegate :altitude, :azimuth, to: :apparent_horizontal

  def above_horizon?
    horizontal.altitude > horizon_angle
  end

  private

  def horizon_angle
    Astronoby::Horizon.angle_for(
      body: Astronoby::Moon,
      distance: @geometry.moon_distance
    )
  end

  def topocentric
    @topocentric ||= Astronoby::Moon
      .new(ephem: SPK.for_time(time), instant: @instant)
      .observed_by(@observer)
  end

  def horizontal
    @horizontal ||= topocentric.horizontal
  end

  def apparent_horizontal
    @apparent_horizontal ||= topocentric.horizontal(refraction: above_horizon?)
  end
end
