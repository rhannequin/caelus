# frozen_string_literal: true

module CelestialEvents
  class MoonPhasesGenerator
    def initialize(start_date, end_date)
      @start_date = start_date
      @end_date = end_date
    end

    def generate
      astronoby_events.each do |moon_phase|
        CelestialEvent.create!(
          kind: moon_phase.phase.to_s,
          peak_tt: moon_phase.instant.tt
        )
      end
    end

    private

    def astronoby_events
      SPK.sky.moon.phases.between(
        @start_date.beginning_of_month,
        @end_date.end_of_month
      )
    end
  end
end
