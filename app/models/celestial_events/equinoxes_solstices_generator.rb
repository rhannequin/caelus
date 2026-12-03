# frozen_string_literal: true

module CelestialEvents
  class EquinoxesSolsticesGenerator
    def initialize(start_date, end_date)
      @start_date = start_date
      @end_date = end_date
    end

    def generate
      astronoby_events.each do |season_event|
        CelestialEvent.create!(
          kind: season_event.kind,
          peak_tt: season_event.instant.tt
        )
      end
    end

    private

    def astronoby_events
      SPK.sky.seasons.between(@start_date, @end_date)
    end
  end
end
