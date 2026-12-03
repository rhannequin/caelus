# frozen_string_literal: true

class HorizonEvents
  attr_reader :rising_time, :transit_time, :setting_time

  def self.on(target, observer:, date:, sky:)
    crossings = sky
      .over(observer)
      .rise_transit_set(target)
      .on(date, utc_offset: observer.utc_offset || 0)

    new(
      rising: crossings.find(&:rising?)&.instant,
      transit: crossings.find(&:transit?)&.instant,
      setting: crossings.find(&:setting?)&.instant
    )
  end

  def initialize(rising:, transit:, setting:)
    @rising_time = rising&.to_time&.round
    @transit_time = transit&.to_time&.round
    @setting_time = setting&.to_time&.round
  end
end
