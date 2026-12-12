module RuboCop
  module Cop
    module Hirudoki
      class ControllerActiveRecordRescue < Base
        RESTRICT_ON_SEND = %i[rescue_from].freeze
        MSG = "Handle Active Record errors in the model."

        def on_resbody(node)
          node.exceptions.each { |exception| check_exception(exception) }
        end

        def on_send(node)
          return unless node.receiver.nil? || node.receiver.self_type?

          node.arguments.each { |argument| check_exception(argument) }
        end

        private

        def check_exception(node)
          name = if node.const_type?
            node.const_name
          elsif node.str_type?
            node.value.delete_prefix("::")
          end
          return unless name&.start_with?("ActiveRecord::")
          return if name == "ActiveRecord::RecordNotFound"

          add_offense(node)
        end
      end
    end
  end
end
