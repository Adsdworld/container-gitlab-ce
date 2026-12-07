# frozen_string_literal: true

module Sprints
  # Creates the milestones of the current and of the next week, and returns the current one
  class EnsureMilestonesService
    def initialize(group, date: Date.current)
      @group = group
      @date = date
    end

    def execute
      ensure_milestone(@date + 7)
      ensure_milestone(@date)
    end

    private

    def ensure_milestone(date)
      title = ::Gitlab::Sprint.title(date)

      @group.milestones.find_by_title(title) ||
        @group.milestones.create!(title: title, start_date: date.beginning_of_week, due_date: date.end_of_week)
    rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
      # Created in the meantime by the worker or by another request
      @group.milestones.find_by_title(title) || raise
    end
  end
end
