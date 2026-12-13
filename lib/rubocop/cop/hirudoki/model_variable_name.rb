require_relative "model_names"

module RuboCop
  module Cop
    module Hirudoki
      class ModelVariableName < Base
        RESTRICT_ON_SEND = %i[let let! subject subject!].freeze

        def on_lvasgn(node)
          check_name(node.loc.name, node.loc.name.source) if node.loc.name
        end
        alias on_ivasgn on_lvasgn
        alias on_ivar on_lvasgn
        alias on_match_var on_lvasgn
        alias on_arg on_lvasgn
        alias on_optarg on_lvasgn
        alias on_restarg on_lvasgn
        alias on_kwarg on_lvasgn
        alias on_kwoptarg on_lvasgn
        alias on_kwrestarg on_lvasgn
        alias on_blockarg on_lvasgn
        alias on_shadowarg on_lvasgn

        def on_send(node)
          return if node.receiver

          argument = node.first_argument
          check_name(argument, argument.value.to_s) if argument&.type?(:sym, :str)
        end

        private

        def check_name(location, name)
          expected = ModelNames.expand(name)
          add_offense(location, message: "Use #{expected}.") unless expected == name
        end
      end
    end
  end
end
