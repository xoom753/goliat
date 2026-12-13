module AhoyTrackable
    extend ActiveSupport::Concern

    included do
        after_action :track_ahoy_action!
    end

    protected

    def track_ahoy_action!
        if track_controller?(controller_name) && track_action?(action_name)
            ahoy.track(
                "#{controller_name}/#{action_name}",
                ahoy_common_params.merge(ahoy_id_params)
            )
        end
    end

    def ahoy_common_params
        if controller_trackable_opts[:common_params].present?
            trackable_params
        else
            # default:
            request.parameters.except(*ahoy_configs[:except_params])
        end
    end

    def ahoy_id_params
        if action_name.in?(ahoy_configs[:include_id_param].map(&:to_s))
            { "id__#{action_name}" => params[:id] }
        else
            {}
        end
    end

    private

    def trackable_params
        controller_trackable_opts[:common_params].inject({}) do |memo, (key, rules_group)|
            if key == :attr
                track_attribute(memo: memo, attr_rules: rules_group)
            elsif key == :root
                memo = apply_tracking_rules(params, rules: rules_group)
            end
            memo
        end
    end

    def track_attribute(memo:, attr_rules:)
        attr_rules.each do |key, rules|
            if params[key].present?
                memo[key] = params[key]
                memo[key] = apply_tracking_rules(memo[key], rules: rules)
            end
        end
    end

    def apply_tracking_rules(param_value, rules:)
        # default:
        param_value = param_value.except(*ahoy_configs[:except_params])

        return param_value if rules.nil?
        if rules[:except].present?
            param_value = param_value.except(*rules[:except])
        end
        if rules[:only].present?
            param_value = param_value.slice(*rules[:only])
        end
        param_value
    end

    def controller_trackable_opts
        ahoy_configs[:controllers][controller_name.to_sym]
    end

    def track_action?(action_name)
        controller_trackable_opts[:actions].map(&:to_s).include?(action_name)
    end

    def track_controller?(controller_name)
        ahoy_configs[:controllers].keys.map(&:to_s).include?(controller_name)
    end

    def ahoy_configs
        @@ahoy_configs ||= Rails.application.config_for(:ahoy_configs).freeze
    end
end
