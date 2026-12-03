# frozen_string_literal: true

class UpcomingSeasons
  include Enumerable

  Season = Struct.new(:name, :time)

  DEFAULT_COUNT = 4

  def initialize(time:, count: DEFAULT_COUNT)
    @time = time
    @count = count
  end

  def each(&block)
    upcoming.each(&block)
  end

  private

  def upcoming
    @upcoming ||= SPK
      .sky_for(@time)
      .seasons
      .from(@time)
      .first(@count)
      .map { |season| Season.new(season.kind, season.instant.to_time.round) }
  end
end
