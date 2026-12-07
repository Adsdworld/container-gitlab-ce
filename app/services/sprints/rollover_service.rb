# frozen_string_literal: true

module Sprints
  # Moves the unfinished issues of past sprints to the current one. Done and Backlog stay.
  class RolloverService
    def initialize(group, date: Date.current)
      @group = group
      @date = date
    end

    def execute
      current = EnsureMilestonesService.new(@group, date: @date).execute
      past = @group.milestones.select do |milestone|
        milestone.title.match?(::Gitlab::Sprint::TITLE_FORMAT) && milestone.due_date&.before?(@date)
      end

      Issue.opened.where(milestone_id: past.map(&:id)).find_each do |issue|
        next if issue.labels.any? { |label| finished_titles.include?(label.title) }

        issue.update!(milestone: current)
      end
    end

    private

    def finished_titles
      [::Gitlab::Sprint::DONE, ::Gitlab::Sprint::BACKLOG]
    end
  end
end
