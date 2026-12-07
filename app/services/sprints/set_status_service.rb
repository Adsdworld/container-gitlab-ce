# frozen_string_literal: true

module Sprints
  # Gives an issue one status label, in place of the other status labels
  class SetStatusService
    def initialize(issue, current_user)
      @issue = issue
      @current_user = current_user
    end

    def execute(title)
      group = ::Gitlab::Sprint.group_for(@issue.project)
      return false unless group

      labels = group.labels.where(title: ::Gitlab::Sprint::STATUS_LABELS).to_a
      target = labels.find { |label| label.title == title }

      ::Issues::UpdateService.new(
        container: @issue.project,
        current_user: @current_user,
        params: { add_label_ids: [target.id], remove_label_ids: (labels - [target]).map(&:id) }
      ).execute(@issue)

      true
    end
  end
end
