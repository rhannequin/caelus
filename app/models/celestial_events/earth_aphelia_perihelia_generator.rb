# frozen_string_literal: true

module CelestialEvents
  class EarthApheliaPeriheliaGenerator
    ApsisEvent = Struct.new(:kind, :instant)

    def initialize(start_date, end_date)
      @start_date = start_date
      @end_date = end_date
    end

    def generate
      astronoby_events.each do |apsis_event|
        CelestialEvent.create!(
          kind: apsis_event.kind,
          peak_tt: apsis_event.instant.tt
        )
      end
    end

    private

    def astronoby_events
      aphelia + perihelia
    end

    def aphelia
      apsides(SPK.sky.earth.aphelia, CelestialEvent::EARTH_APHELION)
    end

    def perihelia
      apsides(SPK.sky.earth.perihelia, CelestialEvent::EARTH_PERIHELION)
    end

    def apsides(series, kind)
      series
        .between(@start_date, @end_date)
        .map { |event| ApsisEvent.new(kind, event.instant) }
    end
  end
end
