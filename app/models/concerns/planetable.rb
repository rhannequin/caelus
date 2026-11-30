# frozen_string_literal: true

module Planetable
  extend ActiveSupport::Concern

  include ObserverLocalTime

  class_methods do
    def planet_class
      raise NotImplementedError,
        "You must implement the .planet_class class method in #{name}"
    end

    def key
      raise NotImplementedError,
        "You must implement the .key class method in #{name}"
    end

    def planet_name
      I18n.t("models.planets.#{key}.name")
    end

    def astronoby_body
      planet_class
    end

    def at(time, observer:)
      new(observer: observer, time: time)
    end
  end

  included do
    attr_reader :time

    delegate :angular_diameter,
      :apparent,
      :approaching_primary?,
      :elongation,
      to: :planet

    def distance_from_earth
      @distance_from_earth ||=
        (planet.geometric.position - current_earth_geometric.position)
          .magnitude
    end

    def magnitude
      @magnitude ||= planet.apparent_magnitude
    end

    def illuminated_percentage
      @illuminated_percentage ||= planet.illuminated_fraction * 100
    end

    def rts
      @rts ||= Astronoby::RiseTransitSetCalculator.new(
        body: self.class.planet_class,
        observer: @observer,
        ephem: spk
      ).event_on(
        local_date(@time, @observer),
        utc_offset: utc_offset_of(@observer)
      )
    end

    def rising_azimuth
      @rising_azimuth ||= if rts.rising_time
        self.class
          .new(observer: @observer, time: rts.rising_time)
          .horizontal
          .azimuth
      end
    end

    def transit_altitude
      @transit_altitude ||= if rts.transit_time
        self.class
          .new(observer: @observer, time: rts.transit_time)
          .altitude
      end
    end

    def setting_azimuth
      @setting_azimuth ||= if rts.setting_time
        self.class
          .new(observer: @observer, time: rts.setting_time)
          .horizontal
          .azimuth
      end
    end

    def visibility
      @visibility ||= Visibility.new(
        body: self.class,
        observer: @observer,
        date: @time.to_date
      )
    end

    def topocentric
      @topocentric ||= planet.observed_by(@observer)
    end

    def horizontal
      @horizontal ||= above_horizon? ? true_horizontal.refract : true_horizontal
    end

    def altitude
      return horizontal.altitude unless above_horizon?

      [horizontal.altitude, Astronoby::Angle.zero].max
    end

    def above_horizon?
      true_horizontal.altitude > horizon_angle
    end

    def constellation
      @constellation ||= Constellation.from_astronoby(planet.constellation)
    end

    private

    def true_horizontal
      @true_horizontal ||= topocentric.horizontal
    end

    def horizon_angle
      Astronoby::Horizon.angle_for(
        body: self.class.planet_class,
        distance: topocentric.distance
      )
    end

    def planet
      @planet ||= self.class.planet_class.new(
        ephem: spk,
        instant: Astronoby::Instant.from_time(@time)
      )
    end

    def current_earth_geometric
      @current_earth_geometric ||= Astronoby::Earth.geometric(
        ephem: spk,
        instant: Astronoby::Instant.from_time(@time)
      )
    end

    def spk
      SPK.for_time(@time)
    end
  end
end
