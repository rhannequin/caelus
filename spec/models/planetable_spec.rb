# frozen_string_literal: true

require "rails_helper"

RSpec.describe Planetable, type: :model do
  describe ".at" do
    it "positions a body the way a deep-sky object is positioned" do
      time = Time.utc(2026, 10, 6, 12)

      jupiter = Jupiter.at(time, observer: paris)

      expect(jupiter).to be_a(Jupiter)
      expect(jupiter.time).to eq(time)
    end

    it "gives every body the same way to reach its observed position" do
      time = Time.utc(2026, 10, 6, 12)
      bodies = [
        Jupiter,
        Moon,
        Sun,
        DeepSkyObjectsCatalog.find_by_designation("M81")
      ]

      altitudes = bodies.map do |body|
        body.at(time, observer: paris).topocentric.horizontal.altitude
      end

      expect(altitudes).to all(be_a(Astronoby::Angle))
    end
  end

  describe "#rts" do
    it "looks for the events on the observer's local day" do
      observer = Astronoby::Observer.new(
        latitude: Astronoby::Angle.from_degrees(34.0),
        longitude: Astronoby::Angle.from_degrees(-118.0),
        utc_offset: "-08:00"
      )

      setting_days = [Time.utc(2025, 3, 15, 20), Time.utc(2025, 3, 16, 3)]
        .map { |time| Sun.at(time, observer: observer).rts.setting_time }
        .map { |setting_time| setting_time.getlocal("-08:00").to_date }

      expect(setting_days).to all(eq(Date.new(2025, 3, 15)))
    end
  end

  describe "#above_horizon?" do
    it "agrees with the rising and setting times" do
      sunrise = Sun.at(Time.utc(2026, 3, 20, 12), observer: paris)
        .rts
        .rising_time
      sunset = Sun.at(Time.utc(2026, 3, 20, 12), observer: paris)
        .rts
        .setting_time

      expect(Sun.at(sunrise - 60, observer: paris)).not_to be_above_horizon
      expect(Sun.at(sunrise + 60, observer: paris)).to be_above_horizon
      expect(Sun.at(sunset - 60, observer: paris)).to be_above_horizon
      expect(Sun.at(sunset + 60, observer: paris)).not_to be_above_horizon
    end
  end

  describe "#horizontal" do
    it "lifts a body above the horizon by refraction" do
      sun = Sun.at(Time.utc(2026, 3, 20, 7), observer: paris)

      expect(sun.horizontal).to be_refracted
      expect(sun.horizontal.altitude)
        .to be > sun.topocentric.horizontal.altitude
    end

    it "keeps the true altitude of a body below the horizon" do
      sun = Sun.at(Time.utc(2026, 3, 20, 0), observer: paris)

      expect(sun.horizontal).not_to be_refracted
      expect(sun.horizontal.altitude)
        .to eq(sun.topocentric.horizontal.altitude)
    end
  end

  describe "#altitude" do
    it "never puts a risen body below the horizon" do
      moonrise = Moon.at(Time.utc(2026, 3, 20, 12), observer: paris)
        .rts
        .rising_time

      moon = Moon.at(moonrise + 30, observer: paris)

      expect(moon).to be_above_horizon
      expect(moon.altitude).to eq(Astronoby::Angle.zero)
    end
  end

  describe ".astronoby_body" do
    it "exposes the Astronoby class behind the model" do
      expect(Jupiter.astronoby_body).to eq(Astronoby::Jupiter)
      expect(Moon.astronoby_body).to eq(Astronoby::Moon)
    end
  end

  def paris
    Astronoby::Observer.new(
      latitude: Astronoby::Angle.from_degrees(48.85),
      longitude: Astronoby::Angle.from_degrees(2.35)
    )
  end
end
