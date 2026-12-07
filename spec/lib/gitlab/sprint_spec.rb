# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Sprint, feature_category: :team_planning do
  describe '.title' do
    it 'uses the ISO year and week' do
      expect(described_class.title(Date.new(2026, 12, 7))).to eq('26.50')
      expect(described_class.title(Date.new(2027, 1, 1))).to eq('26.53')
      expect(described_class.title(Date.new(2027, 1, 4))).to eq('27.01')
    end
  end
end
