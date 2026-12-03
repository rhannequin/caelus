# frozen_string_literal: true

module CelestialEvents
  class OppositionsGenerator
    PLANETS = %w[Mars Jupiter Saturn Uranus Neptune].freeze

    def initialize(start_date, end_date)
      @start_date = start_date
      @end_date = end_date
    end

    def generate
      astronoby_events.each do |opposition|
        CelestialEvent.create!(
          kind: CelestialEvent::OPPOSITION,
          primary_body: opposition.body.name.demodulize,
          peak_tt: opposition.instant.tt
        )
      end
    end

    private

    def astronoby_events
      PLANETS.each_with_object([]) do |planet, events|
        events.concat(generate_oppositions_for_planet(planet))
      end
    end

    def generate_oppositions_for_planet(planet)
      SPK.sky.public_send(planet.downcase).oppositions.between(@start_date, @end_date)
    end
  end
end
