# frozen_string_literal: true

require "etcetera"

module RDoculous
  module StateFolder
    APP = Etcetera::AppStrategyArgs.new(author: "setdef", app_name: "RDoculous")

    def self.of(convention = Etcetera.choose_app_strategy(APP)) = (convention.state_dir || convention.data_dir).to_s
  end
end
