# frozen_string_literal: true

class DeepSkyObjectPosition
  include ActiveModel::Model
  include ObserverLocalTime

  Culmination = Data.define(:position, :time)

  attr_accessor :deep_sky_object, :time, :observer, :use_ephem, :night

  def topocentric
    @topocentric ||= if use_ephem
      sky_target.at(instant).observed_by(observer)
    else
      deep_sky_object.astronoby_deep_sky_object.at(instant).observed_by(observer)
    end
  end

  def rts
    @rts ||= HorizonEvents.on(
      sky_target,
      observer: observer,
      date: local_date(time, observer),
      sky: sky
    )
  end

  def above_horizon?
    clear_of_horizon?(topocentric.horizontal)
  end

  def highest_altitude
    return unless culmination

    horizontal = culmination.position.horizontal
    return horizontal.altitude unless clear_of_horizon?(horizontal)

    horizontal.refract.altitude
  end

  def highest_altitude_time
    culmination&.time
  end

  def moon_separation
    return unless culmination
    return unless moon_at_culmination.above_horizon?

    @moon_separation ||= AngularSeparation.between(
      culmination.position.equatorial,
      moon_at_culmination.topocentric.equatorial
    )
  end

  private

  def culmination
    return if candidate_times.empty?

    @culmination ||= candidate_times
      .map { |candidate| Culmination.new(position_at(candidate), candidate) }
      .max_by { |candidate| candidate.position.horizontal.altitude }
  end

  def moon_at_culmination
    @moon_at_culmination ||= Moon.at(culmination.time, observer: observer)
  end

  def clear_of_horizon?(horizontal)
    horizontal.altitude > Astronoby::Horizon::REFRACTION_ANGLE
  end

  def candidate_times
    return [] unless night&.dark?

    @candidate_times ||=
      [night.range.begin, night.range.end] + transit_times_during_night
  end

  def transit_times_during_night
    [rts, next_day_rts]
      .filter_map(&:transit_time)
      .select { |transit_time| night.range.cover?(transit_time) }
  end

  def next_day_rts
    @next_day_rts ||= HorizonEvents.on(
      sky_target,
      observer: observer,
      date: local_date(time, observer) + 1,
      sky: sky
    )
  end

  def position_at(moment)
    sky_target
      .at(Astronoby::Instant.from_time(moment))
      .observed_by(observer)
  end

  def sky_target
    @sky_target ||= sky[deep_sky_object.astronoby_deep_sky_object]
  end

  def instant
    @instant ||= Astronoby::Instant.from_time(time)
  end

  def sky
    @sky ||= SPK.sky_for(time)
  end
end
