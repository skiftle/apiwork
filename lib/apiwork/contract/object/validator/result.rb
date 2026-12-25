# frozen_string_literal: true

module Apiwork
  module Contract
    class Object
      class Validator
        class Result
          attr_reader :decodes,
                      :issues,
                      :params

          def initialize(decodes: [], issues: [], params:)
            @decodes = decodes
            @issues = issues
            @params = params
          end

          def valid?
            issues.empty?
          end

          def invalid?
            issues.any?
          end
        end
      end
    end
  end
end
