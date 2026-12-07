# frozen_string_literal: true

module Sprints
  class RolloverWorker
    include ApplicationWorker
    include CronjobQueue # rubocop:disable Scalability/CronWorkerContext -- walks all the sprint groups

    data_consistency :sticky
    feature_category :team_planning
    idempotent!

    def perform
      group_ids = GroupLabel.where(title: ::Gitlab::Sprint::DONE).select(:group_id)

      Group.where(id: group_ids).find_each do |group|
        RolloverService.new(group).execute if ::Gitlab::Sprint.enabled?(group)
      end
    end
  end
end
