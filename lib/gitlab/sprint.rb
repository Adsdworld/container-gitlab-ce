# frozen_string_literal: true

module Gitlab
  # Weekly sprints of this fork. A group takes part when it owns all the status labels.
  # Its sprints are group milestones named after the ISO week, for example 26.46.
  module Sprint
    DONE = 'Done'
    BACKLOG = 'Backlog'
    STATUS_LABELS = [BACKLOG, 'Available', 'Work in progress', 'Human review', DONE].freeze
    TITLE_FORMAT = /\A\d{2}\.\d{2}\z/

    def self.title(date)
      format('%02d.%02d', date.cwyear % 100, date.cweek)
    end

    def self.enabled?(group)
      group.present? && group.labels.where(title: STATUS_LABELS).count == STATUS_LABELS.size
    end

    # Closest group of the project, itself or an ancestor, which takes part
    def self.group_for(project)
      project.group&.self_and_ancestors(hierarchy_order: :asc)&.find { |group| enabled?(group) }
    end
  end
end
