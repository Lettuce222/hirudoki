module RuboCop
  module Cop
    module Hirudoki
      module ModelNames
        FULL_NAMES = {
          "menu" => "daily_menu",
          "area" => "delivery_area",
          "setting" => "recurring_order_setting",
          "order_setting" => "recurring_order_setting",
          "recurring_setting" => "recurring_order_setting",
          "generation" => "recurring_order_generation",
          "order_generation" => "recurring_order_generation",
          "recurring_generation" => "recurring_order_generation",
          "invitation" => "registration_invitation"
        }.freeze

        # 正式名を先に照合し、other_daily_menu の末尾を再度展開しない。
        NAMES = Regexp.union(FULL_NAMES.values.uniq + FULL_NAMES.keys)
        MODEL = /(?<![[:alnum:]])(#{NAMES})(s?)(?=_|\z)/

        def self.expand(name)
          name.gsub(MODEL) do
            model, plural = Regexp.last_match.captures
            FULL_NAMES.fetch(model, model) + plural
          end
        end
      end
    end
  end
end
